class PeriodAnalyzer
  def initialize(client: OpenaiClient.new)
    @client = client
  end

  def analyze(user)
    messages = build_messages(user)
    @client.parse_structured(messages: messages, schema: response_schema)
  end

  private

  def build_messages(user)
    days = user.days.includes(:entries, :observations).order(date: :asc)

    entries_text = days.flat_map { |day|
      day.entries.map { |e|
        sphere_name = Sphereable::SPHERES.dig(e.sphere.to_sym, :name) || e.sphere
        "#{day.date} | #{sphere_name} | #{e.task} | #{e.feelings}"
      }
    }.join("\n")

    observations_text = days.flat_map { |day|
      day.observations.map { |o| "#{day.date} | #{o.title}: #{o.detail}" }
    }.join("\n")

    [
      {
        role: "system",
        content: <<~PROMPT
          Ты — аналитик дневника «Колесо баланса». На основе всех записей и наблюдений за период определи 5-8 сквозных паттернов. Каждый паттерн:
          - Имеет краткий заголовок
          - Содержит развёрнутое описание с конкретными примерами из записей
          - Показывает тенденцию или повторяющуюся тему

          Отвечай на русском языке.
        PROMPT
      },
      {
        role: "user",
        content: "Записи:\n#{entries_text}\n\nНаблюдения:\n#{observations_text}"
      }
    ]
  end

  def response_schema
    {
      type: "object",
      properties: {
        patterns: {
          type: "array",
          items: {
            type: "object",
            properties: {
              title: { type: "string" },
              detail: { type: "string" }
            },
            required: ["title", "detail"],
            additionalProperties: false
          }
        }
      },
      required: ["patterns"],
      additionalProperties: false
    }
  end
end
