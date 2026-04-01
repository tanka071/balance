puts "Creating demo users..."

anna = User.find_or_create_by!(email: "anna@example.com") do |u|
  u.name = "Анна"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.plan = :premium
end

free_user = User.find_or_create_by!(email: "demo@example.com") do |u|
  u.name = "Демо"
  u.password = "password123"
  u.password_confirmation = "password123"
  u.plan = :free
end

puts "Creating days for Anna..."

day1 = anna.days.find_or_create_by!(date: "2025-03-16") do |d|
  d.day_of_week = "Понедельник"
  d.dominant_emotion = "Бодрость, гордость"
  d.key_insight = "Продуктивный день — и работа, и здоровье получили внимание"
  d.processing_status = :completed
end

[
  { sphere: :health, task: "Сходил в зал, кардио 40 минут", feelings: "Бодрость, прилив сил" },
  { sphere: :work, task: "Рабочая встреча с командой", feelings: "Продуктивность" },
  { sphere: :work, task: "Написал отчёт за неделю", feelings: "Удовлетворённость" },
  { sphere: :family, task: "Сделал уроки с ребёнком", feelings: "Раздражение, но довольна" },
  { sphere: :household, task: "Помыл посуду, приготовил ужин", feelings: "Спокойствие" },
  { sphere: :relationships, task: "Позвонил маме", feelings: "Тепло, радость" }
].each do |entry_data|
  day1.entries.find_or_create_by!(task: entry_data[:task]) do |e|
    e.sphere = entry_data[:sphere]
    e.feelings = entry_data[:feelings]
  end
end

day1.recalculate_sphere_scores!

day1.observations.find_or_create_by!(title: "Спорт заряжает") do |o|
  o.detail = "После зала — прилив энергии на весь день. Паттерн: тренировка утром = продуктивный день."
end

day1.observations.find_or_create_by!(title: "Баланс работы и семьи") do |o|
  o.detail = "Удалось совместить работу и семейные дела. Раздражение при уроках — зона роста."
end

day2 = anna.days.find_or_create_by!(date: "2025-03-17") do |d|
  d.day_of_week = "Вторник"
  d.dominant_emotion = "Спокойствие, усталость"
  d.key_insight = "День отдыха важен не меньше продуктивного"
  d.processing_status = :completed
end

[
  { sphere: :leisure, task: "Смотрела сериал весь вечер", feelings: "Расслабление" },
  { sphere: :health, task: "Поспала днём полтора часа", feelings: "Восстановление" },
  { sphere: :growth, task: "Прочитала главу книги по психологии", feelings: "Интерес" },
  { sphere: :household, task: "Постирала и развесила бельё", feelings: "Нейтрально" }
].each do |entry_data|
  day2.entries.find_or_create_by!(task: entry_data[:task]) do |e|
    e.sphere = entry_data[:sphere]
    e.feelings = entry_data[:feelings]
  end
end

day2.recalculate_sphere_scores!

puts "Seed complete! Sign in as anna@example.com / password123 (premium) or demo@example.com / password123 (free)"
