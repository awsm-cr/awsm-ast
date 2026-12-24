require "../../spec_helper"

# The size in bytes that a load or store has in its name.
private def named_size(name : String) : Int32
  return $~[1].to_i * $~[2].to_i // 8 if name =~ /(?:load|store)(\d+)x(\d+)/
  return $~[1].to_i // 8 if name =~ /(?:load|store)(\d+)/
  name[/\d+/].to_i // 8
end

describe "access_size" do
  it "is given by the names of loads and stores" do
    {Awsm::AST::Opcode, Awsm::AST::SimdOpcode}.each do |type|
      sizes = 0
      type.each do |opcode|
        name = opcode.to_name
        if name =~ /^[ifv]\d+\.(load|store)/
          opcode.access_size.should eq(named_size(name))
          sizes += 1
        else
          opcode.access_size.should be_nil
        end
      end
      sizes.should eq(type == Awsm::AST::Opcode ? 23 : 22)
    end
  end
end
