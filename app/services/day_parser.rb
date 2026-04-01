class DayParser
  def initialize(client: OpenaiClient.new)
    @client = client
  end

  def parse(raw_input, date)
    messages = build_messages(raw_input, date)
    @client.parse_structured(messages: messages, schema: response_schema)
  end

  private

  def build_messages(raw_input, date)
    spheres_description = Sphereable::SPHERES.map { |key, s|
      "- #{key} (#{s[:name]}): #{s[:description]}"
    }.join("\n")

    [
      {
        role: "system",
        content: <<~PROMPT
          Ты — помощник для дневника «Колесо баланса». Пользователь описывает свой день свободным текстом. Твоя задача:

          1. Разбить текст на отдельные дела (entries). Каждое дело — одно конкретное действие.
          2. Классифицировать каждое дело в одну из 8 сфер жизни:
          #{spheres_description}

          3. Для каждого дела определить чувства (feelings) и заметки (notes). Если не упомянуты — оставь пустую строку.
          4. Написать 3-5 наблюдений (observations) — инсайты, паттерны, что бросается в глаза.
          5. Определить главную эмоцию дня (dominant_emotion) и ключевой инсайт (key_insight).

          Отвечай на русском языке. Будь точен в классификации сфер.
        PROMPT
      },
      {
        role: "user",
        content: "Дата: #{date}. Вот мой день:\n\n#{raw_input}"
      }
    ]
  end

  def response_schema
    {
      type: "object",
      properties: {
        entries: {
          type: "array",
          items: {
            type: "object",
            properties: {
              sphere: { type: "string", enum: Sphereable.sphere_keys },
              task: { type: "string" },
              feelings: { type: "string" },
              notes: { type: "string" }
            },
            required: %w[sphere task feelings notes],
            additionalProperties: false
          }
        },
        observations: {
          type: "array",
          items: {
            type: "object",
            properties: {
              title: { type: "string" },
              detail: { type: "string" }
            },
            required: %w[title detail],
            additionalProperties: false
          }
        },
        dominant_emotion: { type: "string" },
        key_insight: { type: "string" }
      },
      required: %w[entries observations dominant_emotion key_insight],
      additionalProperties: false
    }
  end
end
