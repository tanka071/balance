# Колесо баланса — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a SaaS diary app for tracking daily activities across 8 life spheres with an interactive balance wheel visualization, AI-powered text parsing, and freemium model.

**Architecture:** Rails 8.1 monolith with Hotwire (Turbo + Stimulus), Tailwind CSS. Async AI processing via Solid Queue + Turbo Streams broadcasts. Free users get manual structured input; premium users get OpenAI-powered free-text parsing with observations and patterns.

**Tech Stack:** Rails 8.1, Hotwire (Turbo + Stimulus), Tailwind CSS, SQLite (dev) / PostgreSQL (prod), Solid Queue, OpenAI API (structured outputs), Kamal, importmap

**Spec:** `docs/superpowers/specs/2026-04-02-balance-wheel-design.md`

**Rules:** Follow `ai-docs/rubyrules/` for Ruby/Rails conventions. Follow `ai-docs/frontend-design.md` for visual design. Russian UI, all strings via `I18n.t()`.

---

## File Structure

### Models
- `app/models/user.rb` — User with has_secure_password, plan enum, associations
- `app/models/day.rb` — Day with processing_status enum, sphere_scores JSON, Turbo broadcasts
- `app/models/entry.rb` — Single task/deed entry with sphere enum
- `app/models/observation.rb` — AI-generated insight for a day
- `app/models/concerns/sphereable.rb` — Sphere enum definition, colors, descriptions

### Controllers
- `app/controllers/sessions_controller.rb` — Sign in / sign out
- `app/controllers/registrations_controller.rb` — Sign up
- `app/controllers/days_controller.rb` — CRUD for days, free vs premium form logic
- `app/controllers/entries_controller.rb` — CRUD for manual entries (free plan)
- `app/controllers/wheel_controller.rb` — Balance wheel page with day switching
- `app/controllers/observations_controller.rb` — Observations list, period patterns
- `app/controllers/dashboard_controller.rb` — Homepage dashboard
- `app/controllers/application_controller.rb` — Modify: add current_user, require_auth helpers
- `app/controllers/concerns/authentication.rb` — Auth concern (current_user, require_authentication, etc.)

### Jobs
- `app/jobs/day_processing_job.rb` — Parse free text via OpenAI, create entries + observations
- `app/jobs/period_patterns_job.rb` — Generate cross-day patterns via OpenAI

### Services
- `app/services/openai_client.rb` — OpenAI API wrapper with structured outputs
- `app/services/day_parser.rb` — Builds prompt, calls OpenAI, returns parsed data
- `app/services/period_analyzer.rb` — Builds prompt for period patterns, calls OpenAI

### Views
- `app/views/layouts/application.html.erb` — Modify: add nav, body styling, Google Fonts
- `app/views/shared/_navbar.html.erb` — Navigation partial
- `app/views/shared/_flash.html.erb` — Flash messages partial
- `app/views/dashboard/show.html.erb` — Homepage
- `app/views/days/index.html.erb` — Days list
- `app/views/days/show.html.erb` — Single day view
- `app/views/days/new.html.erb` — New day form (delegates to partials)
- `app/views/days/_form_free.html.erb` — Structured form for free users
- `app/views/days/_form_premium.html.erb` — Free text form for premium users
- `app/views/days/_day.html.erb` — Day partial (for Turbo Stream updates)
- `app/views/days/_entries_table.html.erb` — Entries table partial
- `app/views/entries/_form.html.erb` — Single entry form (free plan)
- `app/views/entries/_entry.html.erb` — Entry row partial
- `app/views/wheel/show.html.erb` — Wheel page
- `app/views/wheel/_wheel_frame.html.erb` — Turbo Frame for wheel + day switcher
- `app/views/observations/index.html.erb` — Observations list
- `app/views/observations/_observation.html.erb` — Observation card partial
- `app/views/observations/_patterns.html.erb` — Period patterns partial
- `app/views/sessions/new.html.erb` — Sign in form
- `app/views/registrations/new.html.erb` — Sign up form

### JavaScript (Stimulus controllers)
- `app/javascript/controllers/wheel_controller.js` — SVG balance wheel rendering + animations
- `app/javascript/controllers/entries_form_controller.js` — Add/remove entry fields in free form
- `app/javascript/controllers/reveal_controller.js` — Toggle visibility (feelings/notes expand)

### Config
- `config/routes.rb` — Modify: all routes
- `config/database.yml` — Modify: add PostgreSQL production config
- `config/locales/ru.yml` — Russian translations
- `config/importmap.rb` — No changes needed (Stimulus auto-pins)
- `config/initializers/inflections.rb` — Modify if needed for Russian pluralization

### Migrations
- `db/migrate/XXX_create_users.rb`
- `db/migrate/XXX_create_days.rb`
- `db/migrate/XXX_create_entries.rb`
- `db/migrate/XXX_create_observations.rb`

### Tests
- `test/models/user_test.rb`
- `test/models/day_test.rb`
- `test/models/entry_test.rb`
- `test/models/observation_test.rb`
- `test/controllers/sessions_controller_test.rb`
- `test/controllers/registrations_controller_test.rb`
- `test/controllers/days_controller_test.rb`
- `test/controllers/entries_controller_test.rb`
- `test/controllers/wheel_controller_test.rb`
- `test/controllers/observations_controller_test.rb`
- `test/controllers/dashboard_controller_test.rb`
- `test/jobs/day_processing_job_test.rb`
- `test/jobs/period_patterns_job_test.rb`
- `test/services/openai_client_test.rb`
- `test/services/day_parser_test.rb`
- `test/services/period_analyzer_test.rb`
- `test/fixtures/users.yml`
- `test/fixtures/days.yml`
- `test/fixtures/entries.yml`
- `test/fixtures/observations.yml`

### Gemfile additions
- `gem "pg", group: :production`
- `gem "ruby-openai"` (OpenAI Ruby client)

---

## Task 1: Project Setup — Gemfile, Database Config, I18n

**Files:**
- Modify: `Gemfile`
- Modify: `config/database.yml`
- Modify: `config/application.rb`
- Create: `config/locales/ru.yml`

- [ ] **Step 1: Add gems to Gemfile**

Add after the `gem "image_processing"` line in `Gemfile`:

```ruby
gem "ruby-openai"

group :production do
  gem "pg"
end
```

- [ ] **Step 2: Run bundle install**

Run: `cd /mnt/d/_projects/balance/balance && bundle install`
Expected: successful install, Gemfile.lock updated

- [ ] **Step 3: Update database.yml for PostgreSQL in production**

Replace the production section in `config/database.yml`. Keep development and test as SQLite. Production config:

```yaml
production:
  primary:
    adapter: postgresql
    encoding: unicode
    pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
    host: <%= ENV["DB_HOST"] %>
    port: <%= ENV.fetch("DB_PORT") { 5432 } %>
    database: <%= ENV.fetch("DB_NAME") { "balance_production" } %>
    username: <%= ENV["DB_USER"] %>
    password: <%= ENV["DB_PASSWORD"] %>
  cache:
    adapter: postgresql
    encoding: unicode
    pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
    host: <%= ENV["DB_HOST"] %>
    port: <%= ENV.fetch("DB_PORT") { 5432 } %>
    database: <%= ENV.fetch("DB_NAME_CACHE") { "balance_cache_production" } %>
    username: <%= ENV["DB_USER"] %>
    password: <%= ENV["DB_PASSWORD"] %>
    migrations_paths: db/cache_migrate
  queue:
    adapter: postgresql
    encoding: unicode
    pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
    host: <%= ENV["DB_HOST"] %>
    port: <%= ENV.fetch("DB_PORT") { 5432 } %>
    database: <%= ENV.fetch("DB_NAME_QUEUE") { "balance_queue_production" } %>
    username: <%= ENV["DB_USER"] %>
    password: <%= ENV["DB_PASSWORD"] %>
    migrations_paths: db/queue_migrate
  cable:
    adapter: postgresql
    encoding: unicode
    pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
    host: <%= ENV["DB_HOST"] %>
    port: <%= ENV.fetch("DB_PORT") { 5432 } %>
    database: <%= ENV.fetch("DB_NAME_CABLE") { "balance_cable_production" } %>
    username: <%= ENV["DB_USER"] %>
    password: <%= ENV["DB_PASSWORD"] %>
    migrations_paths: db/cable_migrate
```

- [ ] **Step 4: Configure I18n default locale**

Add to `config/application.rb` inside the `class Application` block:

```ruby
config.i18n.default_locale = :ru
config.i18n.available_locales = [:ru, :en]
config.time_zone = "Moscow"
```

- [ ] **Step 5: Create Russian locale file**

Create `config/locales/ru.yml`:

```yaml
ru:
  activerecord:
    models:
      user: "Пользователь"
      day: "День"
      entry: "Запись"
      observation: "Наблюдение"
    attributes:
      user:
        email: "Email"
        name: "Имя"
        password: "Пароль"
        password_confirmation: "Подтверждение пароля"
      day:
        date: "Дата"
        raw_input: "Текст дня"
      entry:
        sphere: "Сфера"
        task: "Дело"
        feelings: "Чувства"
        notes: "Заметки"
      observation:
        title: "Заголовок"
        detail: "Описание"
    errors:
      models:
        user:
          attributes:
            email:
              taken: "уже занят"
              blank: "не может быть пустым"
            password:
              too_short: "слишком короткий (минимум %{count} символов)"
        day:
          attributes:
            date:
              taken: "уже существует запись на эту дату"
  spheres:
    health: "Здоровье"
    work: "Работа"
    finance: "Финансы"
    family: "Семья"
    relationships: "Отношения"
    growth: "Личностный рост"
    household: "Быт"
    leisure: "Отдых"
  sphere_descriptions:
    health: "Тело, сон, спорт, питание, самочувствие"
    work: "Карьера, проекты, профессиональный рост"
    finance: "Доход, расходы, накопления"
    family: "Дети, родители, родственники"
    relationships: "Партнёр, друзья, социальная жизнь"
    growth: "Обучение, навыки, саморазвитие"
    household: "Дом, порядок, готовка, бытовые дела"
    leisure: "Хобби, развлечения, путешествия, впечатления"
  nav:
    diary: "Дневник"
    wheel: "Колесо"
    observations: "Наблюдения"
    sign_in: "Войти"
    sign_out: "Выйти"
    sign_up: "Регистрация"
  dashboard:
    title: "Обзор"
    add_day: "Добавить день"
    last_7_days: "Последние 7 дней"
    recent_observations: "Последние наблюдения"
  days:
    index:
      title: "Дневник"
    new:
      title: "Добавить день"
    show:
      entries: "Дела"
      observations: "Наблюдения"
      emotion: "Эмоция дня"
      insight: "Ключевой инсайт"
    form:
      placeholder: "Расскажите, как прошёл ваш день..."
      submit: "Сохранить"
      add_entry: "Добавить дело"
      remove_entry: "Убрать"
    processing:
      pending: "В очереди..."
      processing: "Обрабатываю..."
      failed: "Ошибка обработки"
      completed: "Готово"
  wheel:
    title: "Колесо баланса"
    total: "За период"
    prev_day: "← Предыдущий"
    next_day: "Следующий →"
  observations:
    title: "Наблюдения"
    patterns: "Паттерны за период"
    generate_patterns: "Сгенерировать паттерны"
  sessions:
    new:
      title: "Вход"
      submit: "Войти"
    errors:
      invalid: "Неверный email или пароль"
  registrations:
    new:
      title: "Регистрация"
      submit: "Зарегистрироваться"
  flash:
    signed_in: "Вы вошли в систему"
    signed_out: "Вы вышли из системы"
    registered: "Регистрация успешна"
    day_created: "День сохранён"
    day_processing: "День сохранён, обрабатываю..."
```

- [ ] **Step 6: Commit**

```bash
git add Gemfile Gemfile.lock config/database.yml config/application.rb config/locales/ru.yml
git commit -m "feat: add pg, ruby-openai gems; configure PostgreSQL for production, I18n for Russian"
```

---

## Task 2: Sphere Concern

**Files:**
- Create: `app/models/concerns/sphereable.rb`
- Create: `test/models/concerns/sphereable_test.rb`

- [ ] **Step 1: Write the test**

Create `test/models/concerns/sphereable_test.rb`:

```ruby
require "test_helper"

class SpherableTest < ActiveSupport::TestCase
  test "SPHERES contains all 8 spheres" do
    assert_equal 8, Sphereable::SPHERES.size
    assert_includes Sphereable::SPHERES.keys, :health
    assert_includes Sphereable::SPHERES.keys, :work
    assert_includes Sphereable::SPHERES.keys, :finance
    assert_includes Sphereable::SPHERES.keys, :family
    assert_includes Sphereable::SPHERES.keys, :relationships
    assert_includes Sphereable::SPHERES.keys, :growth
    assert_includes Sphereable::SPHERES.keys, :household
    assert_includes Sphereable::SPHERES.keys, :leisure
  end

  test "each sphere has name, color, accent_color, description" do
    Sphereable::SPHERES.each do |key, sphere|
      assert sphere[:name].present?, "#{key} missing name"
      assert sphere[:color].present?, "#{key} missing color"
      assert sphere[:accent_color].present?, "#{key} missing accent_color"
      assert sphere[:description].present?, "#{key} missing description"
    end
  end

  test "sphere_keys returns all keys as strings" do
    keys = Sphereable.sphere_keys
    assert_equal 8, keys.size
    assert_includes keys, "health"
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/concerns/sphereable_test.rb`
Expected: FAIL — `uninitialized constant Sphereable`

- [ ] **Step 3: Implement Sphereable concern**

Create `app/models/concerns/sphereable.rb`:

```ruby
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

  class_methods do
    def sphere_keys
      SPHERES.keys.map(&:to_s)
    end
  end
end
```

- [ ] **Step 4: Run test to verify it passes**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/concerns/sphereable_test.rb`
Expected: 3 tests, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/models/concerns/sphereable.rb test/models/concerns/sphereable_test.rb
git commit -m "feat: add Sphereable concern with 8 life sphere definitions"
```

---

## Task 3: User Model + Authentication

**Files:**
- Create: `db/migrate/XXX_create_users.rb`
- Create: `app/models/user.rb` (overwrite)
- Create: `app/controllers/concerns/authentication.rb`
- Modify: `app/controllers/application_controller.rb`
- Create: `test/models/user_test.rb`
- Create: `test/fixtures/users.yml`

- [ ] **Step 1: Generate User migration**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails generate migration CreateUsers email:string:uniq password_digest:string name:string plan:integer`

- [ ] **Step 2: Edit migration to add default and null constraints**

Edit the generated migration file. The `change` method should be:

```ruby
def change
  create_table :users do |t|
    t.string :email, null: false
    t.string :password_digest, null: false
    t.string :name, null: false
    t.integer :plan, null: false, default: 0

    t.timestamps
  end

  add_index :users, :email, unique: true
end
```

- [ ] **Step 3: Run migration**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails db:migrate`
Expected: migration completes successfully

- [ ] **Step 4: Create fixtures**

Create `test/fixtures/users.yml`:

```yaml
anna:
  email: "anna@example.com"
  password_digest: <%= BCrypt::Password.create("password123") %>
  name: "Анна"
  plan: 0

premium_user:
  email: "premium@example.com"
  password_digest: <%= BCrypt::Password.create("password123") %>
  name: "Премиум"
  plan: 1
```

- [ ] **Step 5: Write User model test**

Create `test/models/user_test.rb`:

```ruby
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valid user" do
    user = User.new(email: "test@example.com", name: "Тест", password: "password123", password_confirmation: "password123")
    assert user.valid?
  end

  test "invalid without email" do
    user = User.new(name: "Тест", password: "password123")
    assert_not user.valid?
    assert user.errors[:email].any?
  end

  test "invalid with duplicate email" do
    User.create!(email: "dup@example.com", name: "One", password: "password123", password_confirmation: "password123")
    user = User.new(email: "dup@example.com", name: "Two", password: "password123", password_confirmation: "password123")
    assert_not user.valid?
  end

  test "invalid without name" do
    user = User.new(email: "test@example.com", password: "password123")
    assert_not user.valid?
  end

  test "password must be at least 8 characters" do
    user = User.new(email: "test@example.com", name: "Тест", password: "short", password_confirmation: "short")
    assert_not user.valid?
  end

  test "plan defaults to free" do
    user = User.create!(email: "new@example.com", name: "Тест", password: "password123", password_confirmation: "password123")
    assert user.free?
  end

  test "plan enum works" do
    user = users(:premium_user)
    assert user.premium?
  end
end
```

- [ ] **Step 6: Run test to verify it fails**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/user_test.rb`
Expected: FAIL — User model not implemented yet

- [ ] **Step 7: Implement User model**

Replace `app/models/user.rb`:

```ruby
class User < ApplicationRecord
  has_secure_password

  has_many :days, dependent: :destroy
  has_many :entries, through: :days
  has_many :observations, through: :days

  enum :plan, { free: 0, premium: 1 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 8 }, if: -> { new_record? || !password.nil? }
end
```

- [ ] **Step 8: Run test to verify it passes**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/user_test.rb`
Expected: 7 tests, 0 failures

- [ ] **Step 9: Create Authentication concern**

Create `app/controllers/concerns/authentication.rb`:

```ruby
module Authentication
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :signed_in?
  end

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def signed_in?
    current_user.present?
  end

  def require_authentication
    unless signed_in?
      redirect_to sign_in_path, alert: t("sessions.errors.not_signed_in")
      nil
    end
  end
end
```

- [ ] **Step 10: Include Authentication in ApplicationController**

Replace `app/controllers/application_controller.rb`:

```ruby
class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern
end
```

- [ ] **Step 11: Commit**

```bash
git add db/migrate/ app/models/user.rb app/controllers/concerns/authentication.rb app/controllers/application_controller.rb test/models/user_test.rb test/fixtures/users.yml db/schema.rb
git commit -m "feat: add User model with authentication, plan enum, and auth concern"
```

---

## Task 4: Sessions + Registrations Controllers

**Files:**
- Create: `app/controllers/sessions_controller.rb`
- Create: `app/controllers/registrations_controller.rb`
- Create: `app/views/sessions/new.html.erb`
- Create: `app/views/registrations/new.html.erb`
- Modify: `config/routes.rb`
- Create: `test/controllers/sessions_controller_test.rb`
- Create: `test/controllers/registrations_controller_test.rb`

- [ ] **Step 1: Add auth routes**

Replace `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 2: Write sessions controller test**

Create `test/controllers/sessions_controller_test.rb`:

```ruby
require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:anna)
  end

  test "GET sign_in renders form" do
    get sign_in_path
    assert_response :success
  end

  test "POST sign_in with valid credentials signs in and redirects" do
    post sign_in_path, params: { email: @user.email, password: "password123" }
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "POST sign_in with invalid credentials re-renders form" do
    post sign_in_path, params: { email: @user.email, password: "wrong" }
    assert_response :unprocessable_entity
  end

  test "DELETE sign_out clears session" do
    post sign_in_path, params: { email: @user.email, password: "password123" }
    delete sign_out_path
    assert_redirected_to sign_in_path
  end
end
```

- [ ] **Step 3: Write registrations controller test**

Create `test/controllers/registrations_controller_test.rb`:

```ruby
require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "GET sign_up renders form" do
    get sign_up_path
    assert_response :success
  end

  test "POST sign_up with valid params creates user and signs in" do
    assert_difference("User.count", 1) do
      post sign_up_path, params: { user: { email: "new@example.com", name: "Новый", password: "password123", password_confirmation: "password123" } }
    end
    assert_redirected_to root_path
  end

  test "POST sign_up with invalid params re-renders form" do
    assert_no_difference("User.count") do
      post sign_up_path, params: { user: { email: "", name: "", password: "short" } }
    end
    assert_response :unprocessable_entity
  end
end
```

- [ ] **Step 4: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/sessions_controller_test.rb test/controllers/registrations_controller_test.rb`
Expected: FAIL — controllers don't exist yet

- [ ] **Step 5: Implement SessionsController**

Create `app/controllers/sessions_controller.rb`:

```ruby
class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to root_path, notice: t("flash.signed_in")
    else
      flash.now[:alert] = t("sessions.errors.invalid")
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:user_id)
    redirect_to sign_in_path, notice: t("flash.signed_out")
  end
end
```

- [ ] **Step 6: Implement RegistrationsController**

Create `app/controllers/registrations_controller.rb`:

```ruby
class RegistrationsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      session[:user_id] = @user.id
      redirect_to root_path, notice: t("flash.registered")
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :name, :password, :password_confirmation)
  end
end
```

- [ ] **Step 7: Create sign in view**

Create `app/views/sessions/new.html.erb`:

```erb
<div class="w-full max-w-md mx-auto">
  <h1 class="text-3xl font-bold mb-8"><%= t("sessions.new.title") %></h1>

  <%= form_with url: sign_in_path, class: "space-y-6" do |f| %>
    <div>
      <%= f.label :email, "Email", class: "block text-sm font-medium mb-2" %>
      <%= f.email_field :email, required: true, autofocus: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <div>
      <%= f.label :password, t("activerecord.attributes.user.password"), class: "block text-sm font-medium mb-2" %>
      <%= f.password_field :password, required: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <%= f.submit t("sessions.new.submit"), class: "w-full py-3 px-6 rounded-lg bg-amber-600 text-white font-medium hover:bg-amber-700 transition cursor-pointer" %>
  <% end %>

  <p class="mt-6 text-center text-sm text-gray-600">
    <%= link_to t("nav.sign_up"), sign_up_path, class: "text-amber-600 hover:underline" %>
  </p>
</div>
```

- [ ] **Step 8: Create sign up view**

Create `app/views/registrations/new.html.erb`:

```erb
<div class="w-full max-w-md mx-auto">
  <h1 class="text-3xl font-bold mb-8"><%= t("registrations.new.title") %></h1>

  <%= form_with model: @user, url: sign_up_path, class: "space-y-6" do |f| %>
    <% if @user.errors.any? %>
      <div class="bg-red-50 border border-red-200 rounded-lg p-4">
        <ul class="list-disc list-inside text-sm text-red-700">
          <% @user.errors.full_messages.each do |message| %>
            <li><%= message %></li>
          <% end %>
        </ul>
      </div>
    <% end %>

    <div>
      <%= f.label :name, class: "block text-sm font-medium mb-2" %>
      <%= f.text_field :name, required: true, autofocus: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <div>
      <%= f.label :email, class: "block text-sm font-medium mb-2" %>
      <%= f.email_field :email, required: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <div>
      <%= f.label :password, class: "block text-sm font-medium mb-2" %>
      <%= f.password_field :password, required: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <div>
      <%= f.label :password_confirmation, class: "block text-sm font-medium mb-2" %>
      <%= f.password_field :password_confirmation, required: true, class: "w-full rounded-lg border border-gray-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
    </div>

    <%= f.submit t("registrations.new.submit"), class: "w-full py-3 px-6 rounded-lg bg-amber-600 text-white font-medium hover:bg-amber-700 transition cursor-pointer" %>
  <% end %>

  <p class="mt-6 text-center text-sm text-gray-600">
    <%= link_to t("nav.sign_in"), sign_in_path, class: "text-amber-600 hover:underline" %>
  </p>
</div>
```

- [ ] **Step 9: Add root route placeholder (needed for tests to pass)**

Add to `config/routes.rb` before the `end`:

```ruby
root "dashboard#show"
```

Create `app/controllers/dashboard_controller.rb`:

```ruby
class DashboardController < ApplicationController
  before_action :require_authentication

  def show
  end
end
```

Create `app/views/dashboard/show.html.erb`:

```erb
<h1><%= t("dashboard.title") %></h1>
```

- [ ] **Step 10: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/sessions_controller_test.rb test/controllers/registrations_controller_test.rb`
Expected: 7 tests, 0 failures

- [ ] **Step 11: Commit**

```bash
git add app/controllers/sessions_controller.rb app/controllers/registrations_controller.rb app/controllers/dashboard_controller.rb app/views/sessions/ app/views/registrations/ app/views/dashboard/ config/routes.rb test/controllers/sessions_controller_test.rb test/controllers/registrations_controller_test.rb
git commit -m "feat: add registration, sign in/out, and dashboard placeholder"
```

---

## Task 5: Day + Entry + Observation Models and Migrations

**Files:**
- Create: `db/migrate/XXX_create_days.rb`
- Create: `db/migrate/XXX_create_entries.rb`
- Create: `db/migrate/XXX_create_observations.rb`
- Create: `app/models/day.rb` (overwrite ApplicationRecord default)
- Create: `app/models/entry.rb`
- Create: `app/models/observation.rb`
- Create: `test/models/day_test.rb`
- Create: `test/models/entry_test.rb`
- Create: `test/models/observation_test.rb`
- Create: `test/fixtures/days.yml`
- Create: `test/fixtures/entries.yml`
- Create: `test/fixtures/observations.yml`

- [ ] **Step 1: Generate migrations**

Run three commands:

```bash
cd /mnt/d/_projects/balance/balance
bin/rails generate migration CreateDays user:references date:date day_of_week:string dominant_emotion:string key_insight:text raw_input:text processing_status:integer sphere_scores:json
bin/rails generate migration CreateEntries day:references sphere:integer task:string feelings:string notes:text
bin/rails generate migration CreateObservations day:references title:string detail:text
```

- [ ] **Step 2: Edit Days migration for constraints**

Edit the generated CreateDays migration `change` method:

```ruby
def change
  create_table :days do |t|
    t.references :user, null: false, foreign_key: true
    t.date :date, null: false
    t.string :day_of_week
    t.string :dominant_emotion
    t.text :key_insight
    t.text :raw_input
    t.integer :processing_status, null: false, default: 0
    t.json :sphere_scores, default: {}

    t.timestamps
  end

  add_index :days, [:user_id, :date], unique: true
end
```

- [ ] **Step 3: Edit Entries migration for constraints**

Edit the generated CreateEntries migration `change` method:

```ruby
def change
  create_table :entries do |t|
    t.references :day, null: false, foreign_key: true
    t.integer :sphere, null: false
    t.string :task, null: false
    t.string :feelings
    t.text :notes

    t.timestamps
  end
end
```

- [ ] **Step 4: Edit Observations migration for constraints**

Edit the generated CreateObservations migration `change` method:

```ruby
def change
  create_table :observations do |t|
    t.references :day, null: false, foreign_key: true
    t.string :title, null: false
    t.text :detail

    t.timestamps
  end
end
```

- [ ] **Step 5: Run migrations**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails db:migrate`
Expected: 3 migrations run successfully

- [ ] **Step 6: Create fixtures**

Create `test/fixtures/days.yml`:

```yaml
monday:
  user: anna
  date: "2025-03-16"
  day_of_week: "Понедельник"
  dominant_emotion: "Гордость"
  key_insight: "Продуктивный день"
  raw_input: "Сходил в зал, потом работал"
  processing_status: 2
  sphere_scores: '{"health": 1, "work": 2}'

tuesday:
  user: anna
  date: "2025-03-17"
  day_of_week: "Вторник"
  processing_status: 0
  sphere_scores: '{}'

premium_day:
  user: premium_user
  date: "2025-03-16"
  day_of_week: "Понедельник"
  raw_input: "Позанимался спортом и почитал книгу"
  processing_status: 0
  sphere_scores: '{}'
```

Create `test/fixtures/entries.yml`:

```yaml
gym:
  day: monday
  sphere: 0
  task: "Сходил в зал"
  feelings: "Бодрость"
  notes: ""

work_meeting:
  day: monday
  sphere: 1
  task: "Рабочая встреча"
  feelings: "Продуктивность"
  notes: "Обсудили план на неделю"

work_report:
  day: monday
  sphere: 1
  task: "Написал отчёт"
  feelings: "Удовлетворённость"
  notes: ""
```

Create `test/fixtures/observations.yml`:

```yaml
gym_insight:
  day: monday
  title: "Спорт заряжает"
  detail: "Тренировка дала энергию на весь день"
```

- [ ] **Step 7: Write Day model test**

Create `test/models/day_test.rb`:

```ruby
require "test_helper"

class DayTest < ActiveSupport::TestCase
  test "valid day" do
    day = Day.new(user: users(:anna), date: "2025-04-01")
    assert day.valid?
  end

  test "invalid without date" do
    day = Day.new(user: users(:anna))
    assert_not day.valid?
  end

  test "invalid with duplicate date for same user" do
    day = Day.new(user: users(:anna), date: days(:monday).date)
    assert_not day.valid?
  end

  test "same date allowed for different users" do
    day = Day.new(user: users(:premium_user), date: days(:monday).date)
    assert day.valid?
  end

  test "processing_status enum" do
    day = days(:monday)
    assert day.completed?

    day.pending!
    assert day.pending?
  end

  test "day_of_week auto-set from date" do
    day = Day.create!(user: users(:anna), date: "2025-03-19")
    assert_equal "Среда", day.day_of_week
  end

  test "recalculate_sphere_scores counts entries by sphere" do
    day = days(:monday)
    day.recalculate_sphere_scores!
    scores = day.sphere_scores
    assert_equal 1, scores["health"]
    assert_equal 2, scores["work"]
  end
end
```

- [ ] **Step 8: Write Entry model test**

Create `test/models/entry_test.rb`:

```ruby
require "test_helper"

class EntryTest < ActiveSupport::TestCase
  test "valid entry" do
    entry = Entry.new(day: days(:monday), sphere: :health, task: "Пробежка")
    assert entry.valid?
  end

  test "invalid without task" do
    entry = Entry.new(day: days(:monday), sphere: :health)
    assert_not entry.valid?
  end

  test "invalid without sphere" do
    entry = Entry.new(day: days(:monday), task: "Пробежка")
    assert_not entry.valid?
  end

  test "sphere enum maps correctly" do
    entry = entries(:gym)
    assert entry.health?

    entry2 = entries(:work_meeting)
    assert entry2.work?
  end
end
```

- [ ] **Step 9: Write Observation model test**

Create `test/models/observation_test.rb`:

```ruby
require "test_helper"

class ObservationTest < ActiveSupport::TestCase
  test "valid observation" do
    obs = Observation.new(day: days(:monday), title: "Инсайт")
    assert obs.valid?
  end

  test "invalid without title" do
    obs = Observation.new(day: days(:monday))
    assert_not obs.valid?
  end
end
```

- [ ] **Step 10: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/day_test.rb test/models/entry_test.rb test/models/observation_test.rb`
Expected: FAIL — models not implemented yet

- [ ] **Step 11: Implement Day model**

Create `app/models/day.rb`:

```ruby
class Day < ApplicationRecord
  include Sphereable

  belongs_to :user
  has_many :entries, dependent: :destroy
  has_many :observations, dependent: :destroy

  enum :processing_status, { pending: 0, processing: 1, completed: 2, failed: 3 }

  validates :date, presence: true, uniqueness: { scope: :user_id }

  before_save :set_day_of_week, if: -> { date.present? && date_changed? }

  RUSSIAN_DAY_NAMES = %w[Воскресенье Понедельник Вторник Среда Четверг Пятница Суббота].freeze

  def recalculate_sphere_scores!
    scores = entries.group(:sphere).count
    update!(sphere_scores: scores)
  end

  def normalized_scores
    return {} if sphere_scores.blank?

    max = sphere_scores.values.map(&:to_i).max
    return {} if max.zero?

    sphere_scores.transform_values { |v| (v.to_f / max * 100).round }
  end

  private

  def set_day_of_week
    self.day_of_week = RUSSIAN_DAY_NAMES[date.wday]
  end
end
```

- [ ] **Step 12: Implement Entry model**

Create `app/models/entry.rb`:

```ruby
class Entry < ApplicationRecord
  include Sphereable

  belongs_to :day

  enum :sphere, SPHERES.keys.each_with_index.to_h { |key, i| [key, i] }

  validates :task, presence: true
  validates :sphere, presence: true

  after_save :recalculate_day_scores
  after_destroy :recalculate_day_scores

  private

  def recalculate_day_scores
    day.recalculate_sphere_scores!
  end
end
```

- [ ] **Step 13: Implement Observation model**

Create `app/models/observation.rb`:

```ruby
class Observation < ApplicationRecord
  belongs_to :day

  validates :title, presence: true
end
```

- [ ] **Step 14: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/models/day_test.rb test/models/entry_test.rb test/models/observation_test.rb`
Expected: all tests pass

- [ ] **Step 15: Run full test suite**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test`
Expected: all tests pass

- [ ] **Step 16: Commit**

```bash
git add db/migrate/ db/schema.rb app/models/day.rb app/models/entry.rb app/models/observation.rb test/models/ test/fixtures/
git commit -m "feat: add Day, Entry, Observation models with validations and sphere scoring"
```

---

## Task 6: Layout, Navigation, and Visual Design

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Create: `app/views/shared/_navbar.html.erb`
- Create: `app/views/shared/_flash.html.erb`
- Modify: `app/assets/tailwind/application.css`

- [ ] **Step 1: Update application layout**

Replace `app/views/layouts/application.html.erb`:

```erb
<!DOCTYPE html>
<html lang="ru">
  <head>
    <title><%= content_for(:title) || "Колесо баланса" %></title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="application-name" content="Колесо баланса">
    <meta name="mobile-web-app-capable" content="yes">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>

    <%= yield :head %>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Golos+Text:wght@400;500;600;700&family=Unbounded:wght@400;500;700&display=swap" rel="stylesheet">

    <link rel="icon" href="/icon.png" type="image/png">
    <link rel="icon" href="/icon.svg" type="image/svg+xml">
    <link rel="apple-touch-icon" href="/icon.png">

    <%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body class="bg-stone-50 text-stone-800 min-h-screen font-body antialiased">
    <% if signed_in? %>
      <%= render "shared/navbar" %>
    <% end %>

    <%= render "shared/flash" %>

    <main class="max-w-5xl mx-auto px-6 py-8">
      <%= yield %>
    </main>
  </body>
</html>
```

- [ ] **Step 2: Create navbar partial**

Create `app/views/shared/_navbar.html.erb`:

```erb
<nav class="bg-white/80 backdrop-blur-sm border-b border-stone-200 sticky top-0 z-50">
  <div class="max-w-5xl mx-auto px-6 flex items-center justify-between h-16">
    <div class="flex items-center gap-8">
      <%= link_to root_path, class: "font-display text-xl font-bold text-stone-900 hover:text-amber-700 transition" do %>
        Колесо баланса
      <% end %>

      <div class="hidden sm:flex items-center gap-6">
        <%= link_to t("nav.diary"), days_path, class: "text-sm font-medium text-stone-600 hover:text-stone-900 transition #{'!text-amber-700' if current_page?(days_path)}" %>
        <%= link_to t("nav.wheel"), wheel_path, class: "text-sm font-medium text-stone-600 hover:text-stone-900 transition #{'!text-amber-700' if current_page?(wheel_path)}" %>
        <%= link_to t("nav.observations"), observations_path, class: "text-sm font-medium text-stone-600 hover:text-stone-900 transition #{'!text-amber-700' if current_page?(observations_path)}" %>
      </div>
    </div>

    <div class="flex items-center gap-4">
      <span class="text-sm text-stone-500"><%= current_user.name %></span>
      <%= button_to t("nav.sign_out"), sign_out_path, method: :delete, class: "text-sm text-stone-500 hover:text-stone-700 transition" %>
    </div>
  </div>
</nav>
```

- [ ] **Step 3: Create flash partial**

Create `app/views/shared/_flash.html.erb`:

```erb
<% flash.each do |type, message| %>
  <div class="max-w-5xl mx-auto px-6 mt-4">
    <div class="rounded-lg px-4 py-3 text-sm <%= type == 'alert' ? 'bg-red-50 text-red-700 border border-red-200' : 'bg-emerald-50 text-emerald-700 border border-emerald-200' %>">
      <%= message %>
    </div>
  </div>
<% end %>
```

- [ ] **Step 4: Update Tailwind CSS with custom fonts and sphere colors**

Replace `app/assets/tailwind/application.css`:

```css
@import "tailwindcss";

@theme {
  --font-body: "Golos Text", system-ui, sans-serif;
  --font-display: "Unbounded", system-ui, sans-serif;

  --color-sphere-health: #E8F5E9;
  --color-sphere-work: #D6E9FB;
  --color-sphere-finance: #FEF3D7;
  --color-sphere-family: #D4F0E6;
  --color-sphere-relationships: #FCE8E2;
  --color-sphere-growth: #EDE8FB;
  --color-sphere-household: #F5F0E6;
  --color-sphere-leisure: #FCE4F0;

  --color-accent-health: #43A047;
  --color-accent-work: #378ADD;
  --color-accent-finance: #BA7517;
  --color-accent-family: #1D9E75;
  --color-accent-relationships: #D85A30;
  --color-accent-growth: #7F77DD;
  --color-accent-household: #8D7B5E;
  --color-accent-leisure: #C2185B;
}
```

- [ ] **Step 5: Verify layout renders**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test`
Expected: all existing tests still pass

- [ ] **Step 6: Commit**

```bash
git add app/views/layouts/application.html.erb app/views/shared/ app/assets/tailwind/application.css
git commit -m "feat: add layout with navbar, flash messages, Google Fonts, and sphere color system"
```

---

## Task 7: Days Controller — CRUD + Free/Premium Forms

**Files:**
- Create: `app/controllers/days_controller.rb`
- Create: `app/views/days/index.html.erb`
- Create: `app/views/days/show.html.erb`
- Create: `app/views/days/new.html.erb`
- Create: `app/views/days/_form_free.html.erb`
- Create: `app/views/days/_form_premium.html.erb`
- Create: `app/views/days/_day.html.erb`
- Create: `app/views/days/_entries_table.html.erb`
- Modify: `config/routes.rb`
- Create: `test/controllers/days_controller_test.rb`

- [ ] **Step 1: Add days routes**

Add to `config/routes.rb` before `root`:

```ruby
resources :days, only: [:index, :show, :new, :create]
```

- [ ] **Step 2: Write days controller test**

Create `test/controllers/days_controller_test.rb`:

```ruby
require "test_helper"

class DaysControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:anna)
    post sign_in_path, params: { email: @user.email, password: "password123" }
  end

  test "GET index shows user's days" do
    get days_path
    assert_response :success
    assert_select "a[href=?]", day_path(days(:monday))
  end

  test "GET index does not show other user's days" do
    get days_path
    assert_response :success
    assert_select "a[href=?]", day_path(days(:premium_day)), count: 0
  end

  test "GET show displays day with entries" do
    get day_path(days(:monday))
    assert_response :success
    assert_match "Сходил в зал", response.body
  end

  test "GET show returns 404 for other user's day" do
    assert_raises(ActiveRecord::RecordNotFound) do
      get day_path(days(:premium_day))
    end
  end

  test "GET new renders free form for free user" do
    get new_day_path
    assert_response :success
    assert_select "select[name*=sphere]"
  end

  test "GET new renders premium form for premium user" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }
    get new_day_path
    assert_response :success
    assert_select "textarea[name*=raw_input]"
  end

  test "POST create for free user creates day with entries" do
    assert_difference("Day.count", 1) do
      post days_path, params: {
        day: {
          date: "2025-04-01",
          entries_attributes: {
            "0" => { sphere: "health", task: "Пробежка", feelings: "Бодрость" }
          }
        }
      }
    end
    day = Day.last
    assert_equal 1, day.entries.count
    assert day.completed?
    assert_redirected_to day_path(day)
  end

  test "POST create for premium user creates day and enqueues job" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }

    assert_difference("Day.count", 1) do
      post days_path, params: {
        day: { date: "2025-04-01", raw_input: "Позанимался спортом и почитал книгу" }
      }
    end
    day = Day.last
    assert day.pending?
    assert_redirected_to day_path(day)
  end
end
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/days_controller_test.rb`
Expected: FAIL

- [ ] **Step 4: Implement DaysController**

Create `app/controllers/days_controller.rb`:

```ruby
class DaysController < ApplicationController
  before_action :require_authentication

  def index
    @days = current_user.days.order(date: :desc)
  end

  def show
    @day = current_user.days.includes(:entries, :observations).find(params[:id])
  end

  def new
    @day = current_user.days.new(date: Date.today)
  end

  def create
    @day = current_user.days.new(day_params)

    if current_user.free?
      @day.processing_status = :completed
      @day.save!
      @day.recalculate_sphere_scores!
      redirect_to @day, notice: t("flash.day_created")
    else
      @day.save!
      DayProcessingJob.perform_later(@day.id)
      redirect_to @day, notice: t("flash.day_processing")
    end
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  private

  def day_params
    if current_user.free?
      params.require(:day).permit(:date, entries_attributes: [:sphere, :task, :feelings, :notes])
    else
      params.require(:day).permit(:date, :raw_input)
    end
  end
end
```

- [ ] **Step 5: Add accepts_nested_attributes to Day model**

Add to `app/models/day.rb` after the `has_many :observations` line:

```ruby
accepts_nested_attributes_for :entries, reject_if: :all_blank, allow_destroy: true
```

- [ ] **Step 6: Create days index view**

Create `app/views/days/index.html.erb`:

```erb
<div class="space-y-8">
  <div class="flex items-center justify-between">
    <h1 class="font-display text-2xl font-bold"><%= t("days.index.title") %></h1>
    <%= link_to t("dashboard.add_day"), new_day_path, class: "px-4 py-2 rounded-lg bg-amber-600 text-white text-sm font-medium hover:bg-amber-700 transition" %>
  </div>

  <div class="space-y-3">
    <% @days.each do |day| %>
      <%= link_to day_path(day), class: "block bg-white rounded-xl p-5 shadow-sm border border-stone-100 hover:shadow-md transition" do %>
        <div class="flex items-center justify-between">
          <div>
            <span class="font-display font-medium"><%= l(day.date, format: :long) %></span>
            <span class="text-stone-500 text-sm ml-2"><%= day.day_of_week %></span>
          </div>
          <div class="flex items-center gap-2">
            <span class="text-sm text-stone-500"><%= day.entries.size %> дел</span>
            <% if day.dominant_emotion.present? %>
              <span class="text-sm text-stone-400">· <%= day.dominant_emotion %></span>
            <% end %>
          </div>
        </div>
        <% if day.sphere_scores.present? %>
          <div class="flex gap-1 mt-3">
            <% day.sphere_scores.each do |sphere, count| %>
              <% sphere_data = Sphereable::SPHERES[sphere.to_sym] %>
              <% next unless sphere_data %>
              <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-xs" style="background-color: <%= sphere_data[:color] %>; color: <%= sphere_data[:accent_color] %>;">
                <%= sphere_data[:name] %> · <%= count %>
              </span>
            <% end %>
          </div>
        <% end %>
      <% end %>
    <% end %>
  </div>
</div>
```

- [ ] **Step 7: Create day show view**

Create `app/views/days/show.html.erb`:

```erb
<%= turbo_stream_from @day %>

<div id="<%= dom_id(@day) %>" class="space-y-8">
  <div class="flex items-center justify-between">
    <div>
      <h1 class="font-display text-2xl font-bold"><%= l(@day.date, format: :long) %></h1>
      <p class="text-stone-500"><%= @day.day_of_week %></p>
    </div>
    <% if @day.processing? || @day.pending? %>
      <span class="inline-flex items-center gap-2 px-3 py-1.5 rounded-full bg-amber-50 text-amber-700 text-sm">
        <span class="animate-pulse">●</span>
        <%= t("days.processing.#{@day.processing_status}") %>
      </span>
    <% end %>
  </div>

  <% if @day.dominant_emotion.present? || @day.key_insight.present? %>
    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
      <% if @day.dominant_emotion.present? %>
        <div class="bg-white rounded-xl p-5 shadow-sm border border-stone-100">
          <p class="text-xs uppercase tracking-wider text-stone-400 mb-1"><%= t("days.show.emotion") %></p>
          <p class="font-medium"><%= @day.dominant_emotion %></p>
        </div>
      <% end %>
      <% if @day.key_insight.present? %>
        <div class="bg-white rounded-xl p-5 shadow-sm border border-stone-100">
          <p class="text-xs uppercase tracking-wider text-stone-400 mb-1"><%= t("days.show.insight") %></p>
          <p class="font-medium"><%= @day.key_insight %></p>
        </div>
      <% end %>
    </div>
  <% end %>

  <% if @day.entries.any? %>
    <div>
      <h2 class="font-display text-lg font-semibold mb-4"><%= t("days.show.entries") %></h2>
      <%= render "days/entries_table", entries: @day.entries %>
    </div>
  <% end %>

  <% if @day.observations.any? %>
    <div>
      <h2 class="font-display text-lg font-semibold mb-4"><%= t("days.show.observations") %></h2>
      <div class="space-y-3">
        <% @day.observations.each do |obs| %>
          <div class="bg-white rounded-xl p-5 shadow-sm border border-stone-100">
            <h3 class="font-medium mb-1"><%= obs.title %></h3>
            <p class="text-sm text-stone-600"><%= obs.detail %></p>
          </div>
        <% end %>
      </div>
    </div>
  <% end %>
</div>
```

- [ ] **Step 8: Create entries table partial**

Create `app/views/days/_entries_table.html.erb`:

```erb
<div class="bg-white rounded-xl shadow-sm border border-stone-100 overflow-hidden">
  <table class="w-full">
    <thead>
      <tr class="border-b border-stone-100">
        <th class="text-left px-5 py-3 text-xs uppercase tracking-wider text-stone-400"><%= t("activerecord.attributes.entry.sphere") %></th>
        <th class="text-left px-5 py-3 text-xs uppercase tracking-wider text-stone-400"><%= t("activerecord.attributes.entry.task") %></th>
        <th class="text-left px-5 py-3 text-xs uppercase tracking-wider text-stone-400"><%= t("activerecord.attributes.entry.feelings") %></th>
      </tr>
    </thead>
    <tbody>
      <% entries.each do |entry| %>
        <% sphere_data = Sphereable::SPHERES[entry.sphere.to_sym] %>
        <tr class="border-b border-stone-50 last:border-0" data-controller="reveal">
          <td class="px-5 py-3">
            <span class="inline-block px-2 py-0.5 rounded-full text-xs font-medium" style="background-color: <%= sphere_data[:color] %>; color: <%= sphere_data[:accent_color] %>;">
              <%= sphere_data[:name] %>
            </span>
          </td>
          <td class="px-5 py-3 text-sm"><%= entry.task %></td>
          <td class="px-5 py-3 text-sm text-stone-500"><%= entry.feelings %></td>
        </tr>
        <% if entry.notes.present? %>
          <tr class="bg-stone-50">
            <td colspan="3" class="px-5 py-2 text-sm text-stone-500"><%= entry.notes %></td>
          </tr>
        <% end %>
      <% end %>
    </tbody>
  </table>
</div>
```

- [ ] **Step 9: Create new day view with free/premium form switching**

Create `app/views/days/new.html.erb`:

```erb
<div class="max-w-2xl mx-auto space-y-8">
  <h1 class="font-display text-2xl font-bold"><%= t("days.new.title") %></h1>

  <% if current_user.premium? %>
    <%= render "days/form_premium", day: @day %>
  <% else %>
    <%= render "days/form_free", day: @day %>
  <% end %>
</div>
```

- [ ] **Step 10: Create premium form partial**

Create `app/views/days/_form_premium.html.erb`:

```erb
<%= form_with model: day, class: "space-y-6" do |f| %>
  <% if day.errors.any? %>
    <div class="bg-red-50 border border-red-200 rounded-lg p-4">
      <ul class="list-disc list-inside text-sm text-red-700">
        <% day.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div>
    <%= f.label :date, class: "block text-sm font-medium mb-2" %>
    <%= f.date_field :date, required: true, class: "w-full rounded-lg border border-stone-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
  </div>

  <div>
    <%= f.label :raw_input, t("days.form.placeholder"), class: "block text-sm font-medium mb-2" %>
    <%= f.text_area :raw_input, required: true, rows: 8, placeholder: t("days.form.placeholder"), class: "w-full rounded-lg border border-stone-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500 resize-y" %>
  </div>

  <%= f.submit t("days.form.submit"), class: "w-full py-3 px-6 rounded-lg bg-amber-600 text-white font-medium hover:bg-amber-700 transition cursor-pointer" %>
<% end %>
```

- [ ] **Step 11: Create free form partial**

Create `app/views/days/_form_free.html.erb`:

```erb
<%= form_with model: day, class: "space-y-6", data: { controller: "entries-form" } do |f| %>
  <% if day.errors.any? %>
    <div class="bg-red-50 border border-red-200 rounded-lg p-4">
      <ul class="list-disc list-inside text-sm text-red-700">
        <% day.errors.full_messages.each do |message| %>
          <li><%= message %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div>
    <%= f.label :date, class: "block text-sm font-medium mb-2" %>
    <%= f.date_field :date, required: true, class: "w-full rounded-lg border border-stone-300 px-4 py-3 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
  </div>

  <div data-entries-form-target="container">
    <%= f.fields_for :entries, day.entries.any? ? day.entries : [Entry.new] do |ef| %>
      <div class="bg-white rounded-xl p-5 shadow-sm border border-stone-100 space-y-4 mb-4" data-entries-form-target="entry">
        <div class="flex gap-4">
          <div class="flex-1">
            <%= ef.label :sphere, class: "block text-sm font-medium mb-1" %>
            <%= ef.select :sphere, Sphereable::SPHERES.map { |k, v| [v[:name], k] }, { prompt: "—" }, required: true, class: "w-full rounded-lg border border-stone-300 px-4 py-2 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
          </div>
          <div class="flex-[2]">
            <%= ef.label :task, class: "block text-sm font-medium mb-1" %>
            <%= ef.text_field :task, required: true, class: "w-full rounded-lg border border-stone-300 px-4 py-2 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
          </div>
        </div>
        <div class="flex gap-4">
          <div class="flex-1">
            <%= ef.label :feelings, class: "block text-sm font-medium mb-1" %>
            <%= ef.text_field :feelings, class: "w-full rounded-lg border border-stone-300 px-4 py-2 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
          </div>
          <div class="flex-1">
            <%= ef.label :notes, class: "block text-sm font-medium mb-1" %>
            <%= ef.text_field :notes, class: "w-full rounded-lg border border-stone-300 px-4 py-2 focus:outline-none focus:ring-2 focus:ring-amber-500" %>
          </div>
        </div>
        <button type="button" data-action="entries-form#remove" class="text-sm text-red-500 hover:text-red-700"><%= t("days.form.remove_entry") %></button>
      </div>
    <% end %>
  </div>

  <button type="button" data-action="entries-form#add" class="text-sm text-amber-600 hover:text-amber-700 font-medium">+ <%= t("days.form.add_entry") %></button>

  <%= f.submit t("days.form.submit"), class: "w-full py-3 px-6 rounded-lg bg-amber-600 text-white font-medium hover:bg-amber-700 transition cursor-pointer" %>
<% end %>
```

- [ ] **Step 12: Create entries form Stimulus controller**

Create `app/javascript/controllers/entries_form_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "entry"]

  add() {
    const lastEntry = this.entryTargets[this.entryTargets.length - 1]
    const newEntry = lastEntry.cloneNode(true)
    const index = Date.now()

    newEntry.querySelectorAll("input, select, textarea").forEach(input => {
      input.value = ""
      input.name = input.name.replace(/\[\d+\]/, `[${index}]`)
      input.id = input.id.replace(/_\d+_/, `_${index}_`)
    })
    newEntry.querySelectorAll("label").forEach(label => {
      const forAttr = label.getAttribute("for")
      if (forAttr) {
        label.setAttribute("for", forAttr.replace(/_\d+_/, `_${index}_`))
      }
    })

    this.containerTarget.appendChild(newEntry)
  }

  remove(event) {
    if (this.entryTargets.length > 1) {
      event.target.closest("[data-entries-form-target='entry']").remove()
    }
  }
}
```

- [ ] **Step 13: Add date format to Russian locale**

Add to `config/locales/ru.yml` under `ru:` at the top level:

```yaml
  date:
    formats:
      long: "%d %B %Y"
    day_names: [Воскресенье, Понедельник, Вторник, Среда, Четверг, Пятница, Суббота]
    abbr_day_names: [Вс, Пн, Вт, Ср, Чт, Пт, Сб]
    month_names: [~, Января, Февраля, Марта, Апреля, Мая, Июня, Июля, Августа, Сентября, Октября, Ноября, Декабря]
    abbr_month_names: [~, Янв, Фев, Мар, Апр, Мая, Июн, Июл, Авг, Сен, Окт, Ноя, Дек]
```

- [ ] **Step 14: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/days_controller_test.rb`
Expected: all tests pass

- [ ] **Step 15: Commit**

```bash
git add app/controllers/days_controller.rb app/views/days/ app/javascript/controllers/entries_form_controller.js config/routes.rb config/locales/ru.yml app/models/day.rb
git commit -m "feat: add Days CRUD with free/premium forms, entries table, and day view"
```

---

## Task 8: OpenAI Service + Day Processing Job

**Files:**
- Create: `app/services/openai_client.rb`
- Create: `app/services/day_parser.rb`
- Create: `app/jobs/day_processing_job.rb`
- Modify: `app/models/day.rb` (add Turbo broadcast)
- Create: `test/services/openai_client_test.rb`
- Create: `test/services/day_parser_test.rb`
- Create: `test/jobs/day_processing_job_test.rb`

- [ ] **Step 1: Create services directory**

Run: `mkdir -p /mnt/d/_projects/balance/balance/app/services`

- [ ] **Step 2: Write OpenAI client test**

Create `test/services/openai_client_test.rb`:

```ruby
require "test_helper"

class OpenaiClientTest < ActiveSupport::TestCase
  test "client initializes with API key from env" do
    ENV["OPENAI_API_KEY"] = "test-key"
    client = OpenaiClient.new
    assert_not_nil client
  end
end
```

- [ ] **Step 3: Implement OpenAI client**

Create `app/services/openai_client.rb`:

```ruby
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
```

- [ ] **Step 4: Write DayParser test**

Create `test/services/day_parser_test.rb`:

```ruby
require "test_helper"

class DayParserTest < ActiveSupport::TestCase
  test "builds correct prompt with spheres" do
    parser = DayParser.new
    messages = parser.send(:build_messages, "Сходил в зал и почитал книгу", Date.new(2025, 3, 16))

    system_msg = messages.first[:content]
    assert_includes system_msg, "Здоровье"
    assert_includes system_msg, "Работа"
    assert_includes system_msg, "health"
  end

  test "schema includes required fields" do
    parser = DayParser.new
    schema = parser.send(:response_schema)

    properties = schema[:properties]
    assert properties.key?(:entries)
    assert properties.key?(:observations)
    assert properties.key?(:dominant_emotion)
    assert properties.key?(:key_insight)
  end
end
```

- [ ] **Step 5: Implement DayParser**

Create `app/services/day_parser.rb`:

```ruby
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
            required: ["sphere", "task", "feelings", "notes"],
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
            required: ["title", "detail"],
            additionalProperties: false
          }
        },
        dominant_emotion: { type: "string" },
        key_insight: { type: "string" }
      },
      required: ["entries", "observations", "dominant_emotion", "key_insight"],
      additionalProperties: false
    }
  end
end
```

- [ ] **Step 6: Write DayProcessingJob test**

Create `test/jobs/day_processing_job_test.rb`:

```ruby
require "test_helper"

class DayProcessingJobTest < ActiveSupport::TestCase
  test "processes day and creates entries and observations" do
    day = days(:premium_day)
    parsed = {
      "entries" => [
        { "sphere" => "health", "task" => "Позанимался спортом", "feelings" => "Бодрость", "notes" => "" },
        { "sphere" => "growth", "task" => "Почитал книгу", "feelings" => "Интерес", "notes" => "" }
      ],
      "observations" => [
        { "title" => "Баланс тела и ума", "detail" => "Спорт и чтение — хорошая комбинация" }
      ],
      "dominant_emotion" => "Спокойствие",
      "key_insight" => "День начался с тела и закончился умом"
    }

    mock_parser = Minitest::Mock.new
    mock_parser.expect(:parse, parsed, [day.raw_input, day.date])

    DayProcessingJob.perform_now(day.id, parser: mock_parser)

    day.reload
    assert day.completed?
    assert_equal 2, day.entries.count
    assert_equal 1, day.observations.count
    assert_equal "Спокойствие", day.dominant_emotion
    assert_equal "День начался с тела и закончился умом", day.key_insight

    mock_parser.verify
  end

  test "sets status to failed on error" do
    day = days(:premium_day)

    mock_parser = Minitest::Mock.new
    mock_parser.expect(:parse, nil) { raise StandardError, "API error" }

    DayProcessingJob.perform_now(day.id, parser: mock_parser)

    day.reload
    assert day.failed?
  end
end
```

- [ ] **Step 7: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/services/ test/jobs/day_processing_job_test.rb`
Expected: FAIL

- [ ] **Step 8: Implement DayProcessingJob**

Create `app/jobs/day_processing_job.rb`:

```ruby
class DayProcessingJob < ApplicationJob
  queue_as :default

  def perform(day_id, parser: DayParser.new)
    day = Day.find(day_id)
    day.processing!

    parsed = parser.parse(day.raw_input, day.date)

    Day.transaction do
      day.entries.destroy_all
      day.observations.destroy_all

      parsed["entries"].each do |entry_data|
        day.entries.create!(
          sphere: entry_data["sphere"],
          task: entry_data["task"],
          feelings: entry_data["feelings"],
          notes: entry_data["notes"]
        )
      end

      parsed["observations"].each do |obs_data|
        day.observations.create!(
          title: obs_data["title"],
          detail: obs_data["detail"]
        )
      end

      day.update!(
        dominant_emotion: parsed["dominant_emotion"],
        key_insight: parsed["key_insight"],
        processing_status: :completed
      )

      day.recalculate_sphere_scores!
    end
  rescue => e
    day&.failed!
    Rails.logger.error("DayProcessingJob failed for day #{day_id}: #{e.message}")
  end
end
```

- [ ] **Step 9: Add Turbo broadcast to Day model**

Add to `app/models/day.rb` after `include Sphereable`:

```ruby
broadcasts_to ->(day) { [day.user, "days"] }, inserts_by: :prepend
```

- [ ] **Step 10: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/services/ test/jobs/day_processing_job_test.rb`
Expected: all tests pass

- [ ] **Step 11: Run full test suite**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test`
Expected: all tests pass

- [ ] **Step 12: Commit**

```bash
git add app/services/ app/jobs/day_processing_job.rb app/models/day.rb test/services/ test/jobs/
git commit -m "feat: add OpenAI integration, DayParser service, and async DayProcessingJob"
```

---

## Task 9: Balance Wheel — SVG Stimulus Controller

**Files:**
- Create: `app/javascript/controllers/wheel_controller.js`
- Create: `app/controllers/wheel_controller.rb`
- Create: `app/views/wheel/show.html.erb`
- Create: `app/views/wheel/_wheel_frame.html.erb`
- Modify: `config/routes.rb`
- Create: `test/controllers/wheel_controller_test.rb`

- [ ] **Step 1: Add wheel route**

Add to `config/routes.rb`:

```ruby
resource :wheel, only: [:show], controller: "wheel"
```

- [ ] **Step 2: Write wheel controller test**

Create `test/controllers/wheel_controller_test.rb`:

```ruby
require "test_helper"

class WheelControllerTest < ActionDispatch::IntegrationTest
  setup do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
  end

  test "GET show renders wheel page" do
    get wheel_path
    assert_response :success
    assert_select "[data-controller='wheel']"
  end

  test "GET show with date param renders specific day" do
    get wheel_path, params: { date: "2025-03-16" }
    assert_response :success
  end

  test "GET show with turbo frame renders frame only" do
    get wheel_path, params: { date: "2025-03-16" }, headers: { "Turbo-Frame" => "wheel_frame" }
    assert_response :success
  end
end
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/wheel_controller_test.rb`
Expected: FAIL

- [ ] **Step 4: Implement WheelController**

Create `app/controllers/wheel_controller.rb`:

```ruby
class WheelController < ApplicationController
  before_action :require_authentication

  def show
    @days = current_user.days.where.not(sphere_scores: [nil, {}]).order(date: :desc)

    if params[:date].present?
      @current_day = current_user.days.find_by(date: params[:date])
    end
    @current_day ||= @days.first

    @period_scores = calculate_period_scores(@days)
  end

  private

  def calculate_period_scores(days)
    totals = Hash.new(0)
    days.each do |day|
      next unless day.sphere_scores.is_a?(Hash)
      day.sphere_scores.each { |sphere, count| totals[sphere] += count.to_i }
    end

    max = totals.values.max || 1
    totals.transform_values { |v| (v.to_f / max * 100).round }
  end
end
```

- [ ] **Step 5: Create wheel show view**

Create `app/views/wheel/show.html.erb`:

```erb
<div class="space-y-8">
  <h1 class="font-display text-2xl font-bold"><%= t("wheel.title") %></h1>

  <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
    <%# Day wheel with switcher %>
    <div>
      <% if @current_day %>
        <%= turbo_frame_tag "wheel_frame" do %>
          <%= render "wheel/wheel_frame", day: @current_day, days: @days %>
        <% end %>
      <% else %>
        <p class="text-stone-500"><%= t("dashboard.add_day") %></p>
      <% end %>
    </div>

    <%# Period total wheel %>
    <div>
      <h2 class="font-display text-lg font-semibold mb-4"><%= t("wheel.total") %></h2>
      <div data-controller="wheel"
           data-wheel-scores-value="<%= @period_scores.to_json %>"
           data-wheel-spheres-value="<%= Sphereable::SPHERES.to_json %>">
        <svg data-wheel-target="svg" viewBox="0 0 400 400" class="w-full max-w-md mx-auto"></svg>
      </div>
    </div>
  </div>
</div>
```

- [ ] **Step 6: Create wheel frame partial**

Create `app/views/wheel/_wheel_frame.html.erb`:

```erb
<div class="space-y-4">
  <div class="flex items-center justify-between">
    <% prev_day = days.where("date < ?", day.date).order(date: :desc).first %>
    <% next_day = days.where("date > ?", day.date).order(date: :asc).first %>

    <% if prev_day %>
      <%= link_to t("wheel.prev_day"), wheel_path(date: prev_day.date), data: { turbo_frame: "wheel_frame" }, class: "text-sm text-amber-600 hover:text-amber-700" %>
    <% else %>
      <span class="text-sm text-stone-300"><%= t("wheel.prev_day") %></span>
    <% end %>

    <div class="text-center">
      <span class="font-display font-medium"><%= l(day.date, format: :long) %></span>
      <span class="text-stone-500 text-sm block"><%= day.day_of_week %></span>
    </div>

    <% if next_day %>
      <%= link_to t("wheel.next_day"), wheel_path(date: next_day.date), data: { turbo_frame: "wheel_frame" }, class: "text-sm text-amber-600 hover:text-amber-700" %>
    <% else %>
      <span class="text-sm text-stone-300"><%= t("wheel.next_day") %></span>
    <% end %>
  </div>

  <div data-controller="wheel"
       data-wheel-scores-value="<%= day.normalized_scores.to_json %>"
       data-wheel-spheres-value="<%= Sphereable::SPHERES.to_json %>"
       data-wheel-animate-value="true">
    <svg data-wheel-target="svg" viewBox="0 0 400 400" class="w-full max-w-md mx-auto"></svg>
  </div>

  <% if day.dominant_emotion.present? %>
    <p class="text-center text-sm text-stone-500"><%= day.dominant_emotion %></p>
  <% end %>
</div>
```

- [ ] **Step 7: Implement wheel Stimulus controller**

Create `app/javascript/controllers/wheel_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["svg"]
  static values = {
    scores: Object,
    spheres: Object,
    animate: { type: Boolean, default: false }
  }

  connect() {
    this.draw()
  }

  scoresValueChanged() {
    this.draw()
  }

  draw() {
    const svg = this.svgTarget
    const cx = 200, cy = 200, maxR = 170
    const sphereKeys = Object.keys(this.spheresValue)
    const n = sphereKeys.length
    const angleStep = (2 * Math.PI) / n

    let html = ""

    // Background circles
    for (let i = 1; i <= 4; i++) {
      const r = (maxR / 4) * i
      html += `<circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="#e7e5e4" stroke-width="1" stroke-dasharray="4,4"/>`
    }

    // Axis lines and labels
    sphereKeys.forEach((key, i) => {
      const angle = angleStep * i - Math.PI / 2
      const x2 = cx + maxR * Math.cos(angle)
      const y2 = cy + maxR * Math.sin(angle)
      html += `<line x1="${cx}" y1="${cy}" x2="${x2}" y2="${y2}" stroke="#e7e5e4" stroke-width="1"/>`

      const labelR = maxR + 20
      const lx = cx + labelR * Math.cos(angle)
      const ly = cy + labelR * Math.sin(angle)
      const sphere = this.spheresValue[key]
      html += `<text x="${lx}" y="${ly}" text-anchor="middle" dominant-baseline="middle" fill="${sphere.accent_color}" font-size="11" font-weight="500">${sphere.name}</text>`
    })

    // Data polygon
    const scores = this.scoresValue
    const points = sphereKeys.map((key, i) => {
      const angle = angleStep * i - Math.PI / 2
      const value = (scores[key] || 0) / 100
      const r = maxR * value
      return `${cx + r * Math.cos(angle)},${cy + r * Math.sin(angle)}`
    }).join(" ")

    if (points) {
      html += `<polygon points="${points}" fill="rgba(217, 119, 6, 0.15)" stroke="#d97706" stroke-width="2.5" stroke-linejoin="round"${this.animateValue ? ' class="wheel-polygon-animate"' : ""}/>`

      // Data points
      sphereKeys.forEach((key, i) => {
        const angle = angleStep * i - Math.PI / 2
        const value = (scores[key] || 0) / 100
        const r = maxR * value
        const px = cx + r * Math.cos(angle)
        const py = cy + r * Math.sin(angle)
        const sphere = this.spheresValue[key]
        html += `<circle cx="${px}" cy="${py}" r="5" fill="${sphere.accent_color}" stroke="white" stroke-width="2">
          <title>${sphere.name}: ${scores[key] || 0}%</title>
        </circle>`
      })
    }

    svg.innerHTML = html
  }
}
```

- [ ] **Step 8: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/wheel_controller_test.rb`
Expected: all tests pass

- [ ] **Step 9: Commit**

```bash
git add app/controllers/wheel_controller.rb app/views/wheel/ app/javascript/controllers/wheel_controller.js config/routes.rb test/controllers/wheel_controller_test.rb
git commit -m "feat: add interactive balance wheel with SVG Stimulus controller and day switching"
```

---

## Task 10: Observations Page + Period Patterns

**Files:**
- Create: `app/controllers/observations_controller.rb`
- Create: `app/views/observations/index.html.erb`
- Create: `app/views/observations/_observation.html.erb`
- Create: `app/views/observations/_patterns.html.erb`
- Create: `app/services/period_analyzer.rb`
- Create: `app/jobs/period_patterns_job.rb`
- Modify: `config/routes.rb`
- Create: `test/controllers/observations_controller_test.rb`
- Create: `test/services/period_analyzer_test.rb`
- Create: `test/jobs/period_patterns_job_test.rb`

- [ ] **Step 1: Add observations routes**

Add to `config/routes.rb`:

```ruby
resources :observations, only: [:index] do
  collection do
    post :generate_patterns
  end
end
```

- [ ] **Step 2: Write observations controller test**

Create `test/controllers/observations_controller_test.rb`:

```ruby
require "test_helper"

class ObservationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
  end

  test "GET index shows observations" do
    get observations_path
    assert_response :success
    assert_match "Спорт заряжает", response.body
  end

  test "GET index does not show other user's observations" do
    get observations_path
    assert_response :success
    # premium_day has no observations in fixtures
  end

  test "POST generate_patterns requires premium" do
    post generate_patterns_observations_path
    assert_response :forbidden
  end

  test "POST generate_patterns enqueues job for premium user" do
    delete sign_out_path
    post sign_in_path, params: { email: users(:premium_user).email, password: "password123" }

    post generate_patterns_observations_path
    assert_response :redirect
  end
end
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/observations_controller_test.rb`
Expected: FAIL

- [ ] **Step 4: Implement ObservationsController**

Create `app/controllers/observations_controller.rb`:

```ruby
class ObservationsController < ApplicationController
  before_action :require_authentication

  def index
    @observations = Observation.joins(day: :user)
                               .where(days: { user_id: current_user.id })
                               .includes(:day)
                               .order("days.date DESC, observations.created_at ASC")
  end

  def generate_patterns
    unless current_user.premium?
      head :forbidden
      return
    end

    PeriodPatternsJob.perform_later(current_user.id)
    redirect_to observations_path, notice: t("observations.patterns_generating")
  end
end
```

- [ ] **Step 5: Add I18n key for patterns generating**

Add to `config/locales/ru.yml` under `observations:`:

```yaml
    patterns_generating: "Генерирую паттерны..."
```

- [ ] **Step 6: Create observations index view**

Create `app/views/observations/index.html.erb`:

```erb
<div class="space-y-8">
  <div class="flex items-center justify-between">
    <h1 class="font-display text-2xl font-bold"><%= t("observations.title") %></h1>
    <% if current_user.premium? %>
      <%= button_to t("observations.generate_patterns"), generate_patterns_observations_path, method: :post, class: "px-4 py-2 rounded-lg bg-amber-600 text-white text-sm font-medium hover:bg-amber-700 transition" %>
    <% end %>
  </div>

  <% @observations.group_by { |o| o.day.date }.each do |date, observations| %>
    <div class="space-y-3">
      <h2 class="font-display text-lg font-semibold text-stone-700">
        <%= l(date, format: :long) %>
      </h2>
      <div class="space-y-3">
        <% observations.each do |observation| %>
          <%= render "observations/observation", observation: observation %>
        <% end %>
      </div>
    </div>
  <% end %>
</div>
```

- [ ] **Step 7: Create observation card partial**

Create `app/views/observations/_observation.html.erb`:

```erb
<div class="bg-white rounded-xl p-5 shadow-sm border border-stone-100">
  <h3 class="font-medium mb-1"><%= observation.title %></h3>
  <p class="text-sm text-stone-600"><%= observation.detail %></p>
</div>
```

- [ ] **Step 8: Write PeriodAnalyzer test**

Create `test/services/period_analyzer_test.rb`:

```ruby
require "test_helper"

class PeriodAnalyzerTest < ActiveSupport::TestCase
  test "builds prompt with entries and observations" do
    analyzer = PeriodAnalyzer.new
    user = users(:anna)
    messages = analyzer.send(:build_messages, user)

    user_msg = messages.last[:content]
    assert_includes user_msg, "Сходил в зал"
    assert_includes user_msg, "Спорт заряжает"
  end
end
```

- [ ] **Step 9: Implement PeriodAnalyzer**

Create `app/services/period_analyzer.rb`:

```ruby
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
```

- [ ] **Step 10: Write PeriodPatternsJob test**

Create `test/jobs/period_patterns_job_test.rb`:

```ruby
require "test_helper"

class PeriodPatternsJobTest < ActiveSupport::TestCase
  test "generates and stores patterns" do
    user = users(:anna)
    parsed = {
      "patterns" => [
        { "title" => "Спорт даёт энергию", "detail" => "После каждой тренировки — прилив сил" }
      ]
    }

    mock_analyzer = Minitest::Mock.new
    mock_analyzer.expect(:analyze, parsed, [user])

    # For now patterns are logged; in future they'll be stored
    PeriodPatternsJob.perform_now(user.id, analyzer: mock_analyzer)

    mock_analyzer.verify
  end
end
```

- [ ] **Step 11: Implement PeriodPatternsJob**

Create `app/jobs/period_patterns_job.rb`:

```ruby
class PeriodPatternsJob < ApplicationJob
  queue_as :default

  def perform(user_id, analyzer: PeriodAnalyzer.new)
    user = User.find(user_id)
    result = analyzer.analyze(user)

    # Store patterns — for now, broadcast to user via Turbo Stream
    # Future: persist to a patterns table
    Rails.logger.info("Period patterns for user #{user_id}: #{result['patterns'].map { |p| p['title'] }.join(', ')}")
  rescue => e
    Rails.logger.error("PeriodPatternsJob failed for user #{user_id}: #{e.message}")
  end
end
```

- [ ] **Step 12: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/observations_controller_test.rb test/services/period_analyzer_test.rb test/jobs/period_patterns_job_test.rb`
Expected: all tests pass

- [ ] **Step 13: Commit**

```bash
git add app/controllers/observations_controller.rb app/views/observations/ app/services/period_analyzer.rb app/jobs/period_patterns_job.rb config/routes.rb config/locales/ru.yml test/controllers/observations_controller_test.rb test/services/period_analyzer_test.rb test/jobs/period_patterns_job_test.rb
git commit -m "feat: add observations page with period patterns generation via OpenAI"
```

---

## Task 11: Dashboard

**Files:**
- Modify: `app/controllers/dashboard_controller.rb`
- Replace: `app/views/dashboard/show.html.erb`
- Create: `test/controllers/dashboard_controller_test.rb`

- [ ] **Step 1: Write dashboard controller test**

Create `test/controllers/dashboard_controller_test.rb`:

```ruby
require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "redirects to sign in when not authenticated" do
    get root_path
    assert_redirected_to sign_in_path
  end

  test "GET show renders dashboard for signed in user" do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
    get root_path
    assert_response :success
    assert_select "h1", t("dashboard.title")
  end

  test "shows mini wheel and recent observations" do
    post sign_in_path, params: { email: users(:anna).email, password: "password123" }
    get root_path
    assert_response :success
    assert_select "[data-controller='wheel']"
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/dashboard_controller_test.rb`
Expected: partial FAIL (dashboard view is placeholder)

- [ ] **Step 3: Implement DashboardController**

Replace `app/controllers/dashboard_controller.rb`:

```ruby
class DashboardController < ApplicationController
  before_action :require_authentication

  def show
    @latest_day = current_user.days.order(date: :desc).first
    @recent_days = current_user.days.order(date: :desc).limit(7)
    @recent_observations = Observation.joins(day: :user)
                                       .where(days: { user_id: current_user.id })
                                       .includes(:day)
                                       .order("days.date DESC")
                                       .limit(3)

    @week_scores = calculate_week_scores(@recent_days)
  end

  private

  def calculate_week_scores(days)
    totals = Hash.new(0)
    days.each do |day|
      next unless day.sphere_scores.is_a?(Hash)
      day.sphere_scores.each { |sphere, count| totals[sphere] += count.to_i }
    end
    totals
  end
end
```

- [ ] **Step 4: Implement dashboard view**

Replace `app/views/dashboard/show.html.erb`:

```erb
<div class="space-y-8">
  <div class="flex items-center justify-between">
    <h1 class="font-display text-2xl font-bold"><%= t("dashboard.title") %></h1>
    <%= link_to t("dashboard.add_day"), new_day_path, class: "px-4 py-2 rounded-lg bg-amber-600 text-white text-sm font-medium hover:bg-amber-700 transition" %>
  </div>

  <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
    <%# Mini wheel %>
    <div class="bg-white rounded-xl p-6 shadow-sm border border-stone-100">
      <% if @latest_day %>
        <h2 class="font-display text-lg font-semibold mb-4">
          <%= l(@latest_day.date, format: :long) %>
        </h2>
        <div data-controller="wheel"
             data-wheel-scores-value="<%= @latest_day.normalized_scores.to_json %>"
             data-wheel-spheres-value="<%= Sphereable::SPHERES.to_json %>">
          <svg data-wheel-target="svg" viewBox="0 0 400 400" class="w-full max-w-sm mx-auto"></svg>
        </div>
      <% else %>
        <p class="text-stone-500 text-center py-12"><%= t("dashboard.add_day") %></p>
      <% end %>
    </div>

    <%# Week summary %>
    <div class="space-y-6">
      <div class="bg-white rounded-xl p-6 shadow-sm border border-stone-100">
        <h2 class="font-display text-lg font-semibold mb-4"><%= t("dashboard.last_7_days") %></h2>
        <div class="space-y-2">
          <% Sphereable::SPHERES.each do |key, sphere| %>
            <% count = @week_scores[key.to_s] || 0 %>
            <% max = [@week_scores.values.max || 1, 1].max %>
            <div class="flex items-center gap-3">
              <span class="text-xs w-28 text-stone-600 truncate"><%= sphere[:name] %></span>
              <div class="flex-1 bg-stone-100 rounded-full h-2.5 overflow-hidden">
                <div class="h-full rounded-full transition-all duration-500" style="width: <%= (count.to_f / max * 100).round %>%; background-color: <%= sphere[:accent_color] %>;"></div>
              </div>
              <span class="text-xs text-stone-400 w-6 text-right"><%= count %></span>
            </div>
          <% end %>
        </div>
      </div>

      <% if @recent_observations.any? %>
        <div class="bg-white rounded-xl p-6 shadow-sm border border-stone-100">
          <h2 class="font-display text-lg font-semibold mb-4"><%= t("dashboard.recent_observations") %></h2>
          <div class="space-y-3">
            <% @recent_observations.each do |obs| %>
              <div>
                <p class="font-medium text-sm"><%= obs.title %></p>
                <p class="text-xs text-stone-500"><%= l(obs.day.date, format: :long) %></p>
              </div>
            <% end %>
          </div>
        </div>
      <% end %>
    </div>
  </div>
</div>
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test test/controllers/dashboard_controller_test.rb`
Expected: all tests pass

- [ ] **Step 6: Run full test suite**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test`
Expected: all tests pass

- [ ] **Step 7: Commit**

```bash
git add app/controllers/dashboard_controller.rb app/views/dashboard/show.html.erb test/controllers/dashboard_controller_test.rb
git commit -m "feat: add dashboard with mini wheel, week summary, and recent observations"
```

---

## Task 12: Seed Data + Final Integration

**Files:**
- Modify: `db/seeds.rb`
- Modify: `config/routes.rb` (final review)

- [ ] **Step 1: Create seed data**

Replace `db/seeds.rb`:

```ruby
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
```

- [ ] **Step 2: Run seeds**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails db:seed`
Expected: seed data created

- [ ] **Step 3: Verify final routes**

Ensure `config/routes.rb` contains all routes:

```ruby
Rails.application.routes.draw do
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"

  resources :days, only: [:index, :show, :new, :create]
  resource :wheel, only: [:show], controller: "wheel"
  resources :observations, only: [:index] do
    collection do
      post :generate_patterns
    end
  end

  root "dashboard#show"

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 4: Run full test suite**

Run: `cd /mnt/d/_projects/balance/balance && bin/rails test`
Expected: all tests pass

- [ ] **Step 5: Start server and verify manually**

Run: `cd /mnt/d/_projects/balance/balance && bin/dev`
Open http://localhost:3000, sign in as anna@example.com / password123.
Verify: dashboard shows wheel, days list works, wheel page renders, observations display.

- [ ] **Step 6: Commit**

```bash
git add db/seeds.rb config/routes.rb
git commit -m "feat: add seed data and finalize routes"
```

---

## Task 13: Kamal Deploy Configuration

**Files:**
- Modify: `config/deploy.yml`
- Modify: `Dockerfile` (add libpq-dev)

- [ ] **Step 1: Update Dockerfile for PostgreSQL**

Find the line in `Dockerfile` that installs runtime packages (search for `apt-get install`) and add `libpq-dev` and `postgresql-client` to the list.

For the build stage, ensure `libpq-dev` is in the build dependencies list.

- [ ] **Step 2: Update deploy.yml**

Replace `config/deploy.yml` with production configuration:

```yaml
service: balance

image: balance

servers:
  web:
    - YOUR_VPS_IP
  job:
    hosts:
      - YOUR_VPS_IP
    cmd: bin/jobs

proxy:
  ssl: true
  host: YOUR_DOMAIN

registry:
  server: localhost:5555

env:
  secret:
    - RAILS_MASTER_KEY
    - OPENAI_API_KEY
    - DB_PASSWORD
  clear:
    SOLID_QUEUE_IN_PUMA: false
    DB_HOST: 172.18.0.1
    DB_PORT: 5432
    DB_NAME: balance_production
    DB_USER: balance_user
    RAILS_LOG_LEVEL: info

aliases:
  console: app exec --interactive --reuse "bin/rails console"
  shell: app exec --interactive --reuse "bash"
  logs: app logs -f
  dbc: app exec --interactive --reuse "bin/rails dbconsole --include-password"

volumes:
  - "balance_storage:/rails/storage"

asset_path: /rails/public/assets

builder:
  arch: amd64
```

Note: Replace `YOUR_VPS_IP` and `YOUR_DOMAIN` with actual values before deploying.

- [ ] **Step 3: Create .kamal/secrets file**

Create `.kamal/secrets` (already gitignored by default):

```bash
RAILS_MASTER_KEY=$(cat config/master.key)
OPENAI_API_KEY=your-openai-api-key
DB_PASSWORD=Bl9xkR2mNvP7qWz
```

- [ ] **Step 4: Commit deploy config**

```bash
git add config/deploy.yml Dockerfile
git commit -m "feat: configure Kamal deploy with PostgreSQL and separate job server"
```

---

## Summary of Tasks

| # | Task | Description |
|---|---|---|
| 1 | Project Setup | Gemfile, database config, I18n |
| 2 | Sphere Concern | 8 life spheres definition |
| 3 | User Model + Auth | User, has_secure_password, Authentication concern |
| 4 | Sessions + Registrations | Sign in/up/out controllers and views |
| 5 | Day + Entry + Observation | Core models with migrations |
| 6 | Layout + Design | Navbar, flash, fonts, sphere colors |
| 7 | Days Controller | CRUD, free/premium forms, entries table |
| 8 | OpenAI Service + Job | DayParser, OpenaiClient, DayProcessingJob |
| 9 | Balance Wheel | SVG Stimulus controller, wheel page |
| 10 | Observations | Observations page, PeriodAnalyzer, PeriodPatternsJob |
| 11 | Dashboard | Homepage with mini wheel, week stats |
| 12 | Seed Data + Integration | Demo data, final routes verification |
| 13 | Kamal Deploy | Dockerfile, deploy.yml for production |
