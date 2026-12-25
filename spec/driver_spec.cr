require "spec"
require "../conformance/driver"

describe Driver do
  it "returns what a program prints and how it ended" do
    outcome = Driver.run("sh", ["-c", "cat; echo problem >&2; exit 3"], input: "text")
    {outcome.output, outcome.error, outcome.ending, outcome.success?}.should eq({"text", "problem\n", "exit status 3", false})
  end

  it "stops a program that takes too long, and does not wait for what it started" do
    started = Time.instant
    outcome = Driver.run("sh", ["-c", "echo before; sleep 20 & sleep 20"], timeout: 200.milliseconds)
    (Time.instant - started).should be < 10.seconds
    {outcome.output, outcome.ending, outcome.success?}.should eq({"before\n", "timeout", false})
  end
end
