require "test_helper"

class OpenaiClientTest < ActiveSupport::TestCase
  test "client initializes with API key from env" do
    ENV["OPENAI_API_KEY"] = "test-key"
    client = OpenaiClient.new
    assert_not_nil client
  end
end
