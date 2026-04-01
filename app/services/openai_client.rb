class OpenaiClient
  def initialize
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def parse_structured(messages:, schema:, model: "gpt-4o-mini")
    response = @client.chat(
      parameters: {
        model: model,
        messages: messages,
        response_format: {
          type: "json_schema",
          json_schema: {
            name: "response",
            strict: true,
            schema: schema
          }
        }
      }
    )

    content = response.dig("choices", 0, "message", "content")
    JSON.parse(content)
  end
end
