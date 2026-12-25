# What the programs have in common that test awsm's shards against official test suites
# and other tools: starting many processes, comparing what they print, and fetching
# files. It is not a part of any library. Use it with
#
#     require "awsm-ast/conformance/driver"
require "digest/sha256"
require "option_parser"
require "random/pcg32"

module Driver
  extend self

  # What a process did.
  struct Outcome
    # Nil if it took too long and was stopped.
    getter status : Process::Status?
    getter bytes : Bytes
    # What it wrote to standard error. What is no UTF-8 is replaced.
    getter error : String

    def initialize(@status, @bytes, @error)
    end

    def success? : Bool
      @status.try(&.success?) || false
    end

    # Standard output. What is no UTF-8 is replaced.
    def output : String
      String.new(@bytes).scrub
    end

    # How it ended, in words.
    def ending : String
      return "timeout" unless status = @status
      (code = status.exit_code?) ? "exit status #{code}" : "signal #{status.exit_signal?}"
    end
  end

  # How long output may take to end after a program was stopped.
  private PATIENCE = 2.seconds

  # Runs a program to its end, or for *timeout* at most.
  def run(command : String, arguments : Enumerable(String) = [] of String, *, input : String | Bytes | Nil = nil,
          timeout : Time::Span = 10.minutes, env : Process::Env = nil, chdir : String? = nil) : Outcome
    process = Process.new(command, arguments.to_a, env: env, chdir: chdir,
      input: input ? Process::Redirect::Pipe : Process::Redirect::Close,
      output: Process::Redirect::Pipe, error: Process::Redirect::Pipe)
    written = Channel(Nil).new(1)
    spawn do
      if input
        process.input.write(input.to_slice)
        process.input.close
      end
    rescue IO::Error
      # It does not have to read everything.
    ensure
      written.send(nil)
    end
    output, error = read(process.output), read(process.error)
    ended = Channel({Process::Status, Bytes, Bytes}).new(1)
    spawn do
      # `Process#wait` closes all pipes, so it comes last.
      written.receive
      bytes, errors = output.receive, error.receive
      ended.send({process.wait, bytes, errors})
    end
    select
    when result = ended.receive
      status = result[0]
    when timeout(timeout)
      process.signal(:kill) unless process.terminated?
      select
      when result = ended.receive
      when timeout(PATIENCE)
        # A process that it started has its pipes, and still runs.
        {process.input?, process.output, process.error}.each { |pipe| pipe.try(&.close) }
        result = ended.receive
      end
      status = nil
    end
    Outcome.new(status, result[1], String.new(result[2]).scrub)
  end

  # Reads all of *io* on the side, so that no process waits for that.
  private def read(io : IO) : Channel(Bytes)
    channel = Channel(Bytes).new(1)
    spawn do
      bytes = IO::Memory.new
      begin
        IO.copy(io, bytes)
      rescue IO::Error
        # `run` closed it.
      end
      channel.send(bytes.to_slice)
    end
    channel
  end

  # The same for programs that must succeed. Ends this one otherwise.
  def run!(command : String, arguments : Enumerable(String) = [] of String, **options) : Outcome
    outcome = run(command, arguments, **options)
    unless outcome.success?
      fail("#{command} #{arguments.join(' ')} failed with #{outcome.ending}: #{outcome.error[-2000..]? || outcome.error}")
    end
    outcome
  end

  # Results of the block for *items* in their order, for *jobs* of them at a time. It
  # helps if the block waits for processes: all of it runs on one thread.
  def map(items : Enumerable(T), jobs : Int32 = System.cpu_count.to_i, &block : T -> U) : Array(U) forall T, U
    items = items.to_a
    results = Array(U?).new(items.size, nil)
    ended = Channel(Exception?).new
    following = 0
    workers = jobs.clamp(1, {items.size, 1}.max)
    workers.times do
      spawn do
        while (index = following) < items.size
          following += 1
          results[index] = block.call(items[index])
        end
        ended.send(nil)
      rescue error
        following = items.size
        ended.send(error)
      end
    end
    Array.new(workers) { ended.receive }.compact.first?.try { |error| raise error }
    results.map(&.as(U))
  end

  # Path of a program: the value of *variable* in the environment, or what `PATH` finds.
  def tool(variable : String, name : String) : String
    ENV[variable]?.presence || Process.find_executable(name) || fail("#{name} not found. Put it on PATH or in #{variable}.")
  end

  # A generator of random numbers that depends on *parts* only.
  def random(*parts) : Random::PCG32
    digest = Digest::SHA256.digest(parts.join(' '))
    state, sequence = {0, 8}.map { |at| IO::ByteFormat::LittleEndian.decode(UInt64, digest[at, 8]) }
    Random::PCG32.new(state, sequence)
  end

  # Ends the program with an error.
  def fail(message : String) : NoReturn
    STDOUT.flush
    abort(message)
  end

  # Checks out *commit* of *repository*, such as `WebAssembly/spec`, below *directory*.
  # Returns where. Nothing is fetched if it is there already. If a repository is large,
  # *only* names the paths that are needed.
  def checkout(directory : String, repository : String, commit : String, only : Array(String)? = nil) : String
    place = File.join(directory, repository.split('/').last)
    unless Dir.exists?(File.join(place, ".git"))
      Dir.mkdir_p(place)
      run!("git", ["-C", place, "init", "-q"])
      run!("git", ["-C", place, "remote", "add", "origin", "https://github.com/#{repository}.git"])
      if only
        run!("git", ["-C", place, "config", "remote.origin.promisor", "true"])
        run!("git", ["-C", place, "config", "remote.origin.partialclonefilter", "blob:none"])
        run!("git", ["-C", place, "sparse-checkout", "set", "--no-cone"] + only.map { |path| "/#{path}" })
      end
    end
    unless run("git", ["-C", place, "cat-file", "-e", commit]).success?
      run!("git", ["-C", place, "fetch", "-q", "--depth", "1", "origin", commit])
    end
    if run("git", ["-C", place, "rev-parse", "HEAD"]).output.strip != commit || Dir.children(place).size < 2
      run!("git", ["-C", place, "checkout", "-q", "--force", commit])
    end
    place
  end

  # Keeps other processes that use *directory* waiting during the block, and creates it
  # if necessary. Yields its full path.
  #
  # Programs keep what they generate in such a directory. The next run writes over it, so
  # nobody has to clean up, and what failed can be looked at.
  def locked(directory : String, & : String ->)
    Dir.mkdir_p(directory)
    File.open(File.join(directory, ".lock"), "w") do |file|
      file.flock_exclusive { yield File.realpath(directory) }
    end
  end

  # An empty directory for what programs generate: creates it, or deletes the files in it,
  # so that those of the last run do not count.
  def empty(directory : String) : String
    Dir.mkdir_p(directory)
    Dir.each_child(directory) do |name|
      path = File.join(directory, name)
      File.delete(path) if File.file?(path)
    end
    directory
  end

  # Prints failures, up to *most* of them.
  def report(failures : Enumerable(String), most : Int32 = 40) : Nil
    failures.first(most).each { |failure| puts "FAILED #{failure}" }
  end
end
