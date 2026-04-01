module Sphereable
  extend ActiveSupport::Concern

  SPHERES = {
    health: {
      name: "Здоровье",
      color: "#E8F5E9",
      accent_color: "#43A047",
      description: "Тело, сон, спорт, питание, самочувствие"
    },
    work: {
      name: "Работа",
      color: "#D6E9FB",
      accent_color: "#378ADD",
      description: "Карьера, проекты, профессиональный рост"
    },
    finance: {
      name: "Финансы",
      color: "#FEF3D7",
      accent_color: "#BA7517",
      description: "Доход, расходы, накопления"
    },
    family: {
      name: "Семья",
      color: "#D4F0E6",
      accent_color: "#1D9E75",
      description: "Дети, родители, родственники"
    },
    relationships: {
      name: "Отношения",
      color: "#FCE8E2",
      accent_color: "#D85A30",
      description: "Партнёр, друзья, социальная жизнь"
    },
    growth: {
      name: "Личностный рост",
      color: "#EDE8FB",
      accent_color: "#7F77DD",
      description: "Обучение, навыки, саморазвитие"
    },
    household: {
      name: "Быт",
      color: "#F5F0E6",
      accent_color: "#8D7B5E",
      description: "Дом, порядок, готовка, бытовые дела"
    },
    leisure: {
      name: "Отдых",
      color: "#FCE4F0",
      accent_color: "#C2185B",
      description: "Хобби, развлечения, путешествия, впечатления"
    }
  }.freeze

  def self.sphere_keys
    SPHERES.keys.map(&:to_s)
  end

  class_methods do
    def sphere_keys
      SPHERES.keys.map(&:to_s)
    end
  end
end
