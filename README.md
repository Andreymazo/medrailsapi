

 - Задача
        ![customuser](/media/Снимок%20экрана%20от%202025-10-02%2011-08-36.png)
        ![customuser](/media/Снимок%20экрана%20от%202025-10-02%2011-08-42.png)
        ![customuser](/media/Снимок%20экрана%20от%202025-10-02%2011-08-50.png)

https://www.ruby-lang.org/en/downloads/
ollama run  hf.co/t-tech/T-lite-it-1.0-Q8_0-GGUF:Q8_0
# Построение образа
docker compose build

# Запуск контейнеров
docker compose up

если хоти использовать енв файл:
docker compose -f docker-compose.yml -f docker-compose.override.yml up --build
redo smth in container
docker compose -f docker-compose.yml -f docker-compose.override.yml up --build --force-recreate web
docker compose -f docker-compose.yml -f docker-compose.override.yml logs web

docker-compose down && docker-compose up --build

docker image prune

the same
docker system prune -a

Тестовое задание на позицию Junior Backend Developer
Тестовое задание на позицию Junior Backend Developer
Задача

Rails 7.1.5.2 ruby 3.3.3. Модели Пациенты, Врачи и модель - таблица между ними. Связь многие-ко-многим.               

приложение создавалось командой rails new medrails --database=postgresql--api
Разворачиваем базу в контейнере:

docker run --name containerpostgres -e POSTGRES_PASSWORD=123456 -d -p 5432:5432 postgres

docker compose up
___________________________________________

We could not find your database: your_app_development. Available database configurations can be found in config/database.yml.
To resolve this error:
- Did you not create the database, or did you delete it? To create the database, run:
bin/rails db:create
- Has the database name changed? Verify that config/database.yml contains the correct database name.

_____________________________________
>>> применить возможно healthcheck
Для решения вашей задачи, давайте сначала исправим Dockerfile и Docker Compose файлы, а затем добавим healthcheck. Вот как это можно сделать:

### Исправленный Dockerfile

Ваш Dockerfile содержит команды для установки Node.js и npm, которые не требуются для Rails-приложения. Удалите их из Dockerfile, чтобы он выглядел следующим образом:

```dockerfile
# Используем базовый образ Ruby 3.3.3
FROM ruby:3.3.3

# Обновляем пакеты и устанавливаем необходимые зависимости
RUN apt-get update && \
    apt-get install -y build-essential libpq-dev nodejs

# Устанавливаем рабочую директорию
WORKDIR /app

# Копируем файл Gemfile и Gemfile.lock, затем выполняем установку зависимостей
COPY Gemfile /app/Gemfile
COPY Gemfile.lock /app/Gemfile.lock
RUN bundle install

# Копируем остальные файлы приложения
COPY . /app

# Подключаемся к базе данных при запуске сервера
CMD ["bin/rails", "server", "-b", "0.0.0.0"]

# Экспонируем порт 3000 для доступа к серверу
EXPOSE 3000
```

### Исправленный Docker Compose

Вам нужно использовать переменные окружения из `.env` файла в Docker Compose, а также добавить healthcheck и исправить конфигурацию базы данных:

```yaml
version: '3.8'

services:
  db:
    image: postgres:latest
    env_file:
      - .env
    ports:
      - "5432:5432"
    volumes:
      - db_data:/var/lib/postgresql/data

  web:
    build: .
    env_file:
      - .env
    command: bundle exec rails server -p 3000 -b '0.0.0.0'
    volumes:
      - .:/app
    ports:
      - "3000:3000"
    depends_on:
      - db
    environment:
      POSTGRES_USER: <%= ENV['POSTGRES_USER'] %>
      POSTGRES_PASSWORD: <%= ENV['POSTGRES_PASSWORD'] %>
      DATABASE_URL: postgres://db:5432/your_app_development
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U $POSTGRES_USER"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  db_data:
```

### Дополнительные изменения

1. **Создание базы данных**: 
   Вы можете создать базу данных `your_app_development` вручную или автоматически при запуске контейнера, используя скрипт. В вашем случае, добавьте следующий шаг в Dockerfile перед `CMD 
["bin/rails", "server"]`, чтобы создать базу данных:

   ```dockerfile
   RUN bundle exec rails db:create
   ```

2. **Запуск миграций**:
   Вы также можете автоматизировать запуск миграций, добавив следующую команду в Dockerfile или в скрипт `bin/setup`:

   ```bash
   RUN bundle exec rails db:migrate
   ```

_____________________________

Заходим, создаем, подключаемся и выхордим:

docker exec -it containerpostgres psql -U postgres
create database medrails; \c medrails
\q
test base clean
RAILS_ENV=test bundle exec rake db:reset
запуск сида после миграции базы данных для тестов
RAILS_ENV=test bundle exec rake db:migrate

docker run --name containerpostgres -e POSTGRES_PASSWORD=123456 -d -p 5433:5432 postgres
docker exec -it containerpostgres psql -U postgres

rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:decimal created_at:datetime updated_at:datetime
rails generate model Doctor first_name:string last_name:string middle_name:string
rails generate model PatientDoctor patient:references doctor:references
rails generate controller Api::V1::Patients --api 
rails generate controller Api::V1::Doctors --api
rails generate migration AddUniqueConstraintToPatients
надо вставить в миграцию
    def change
    add_index :patients, [:first_name, :last_name, :middle_name, :birthday], unique: true, name: 'index_patients_on_unique_fields'
  end
rails db:migrate

проверка фильтрации по возрасту:
http://localhost:3000/api/v1/patients?start_age=10&end_age=33

поиск по полноному имени:
http://localhost:3000/api/v1/patients?full_name=Петр Петрович Петров

добавляем пациента:
http://127.0.0.1:3000/api/v1/doctors/2/add_patients
  {
       "patient_ids": [2]
     }

rails generate controller Api::V1::BmiCalculator --api
app/controllers/api/v1/bmi_calculator_controller.rb
    
   class Api::V1::BmiCalculatorController < ApplicationController
     include ActionController::MimeResponds

     def calculate_bmi
       patient = Patient.find(params[:patient_id])

       if patient
         weight = patient.weight
         height = patient.height

         response = HTTParty.get("https://bmicalculatorapi.vercel.app/api/bmi/#{weight}/#{height}")
         bmi_result = JSON.parse(response.body)

         render json: { bmi: bmi_result['bmi'] }, status: :ok
       else
         render json: { error: "Patient not found" }, status: :not_found
       end
     end
   end

http://localhost:3000/api/v1/bmi_calculator/calculate_bmi?patient_id=1

# Добавляем новый маршрут
  get 'bmi_calculator/calculate_bmi', to: 'bmi_calculator#calculate_bmi'

_________________________________________________
rails generate model BmrRecord patient:references value:float formula:string
rails generate controller Api::V1::BmrCalculator --api

rails db:migrate

rails generate controller Api::V1::BmrHistory --api

 Тестирование с разными формулами

Теперь протестируйте API с использованием разных формул для проверки корректности расчетов:

- Для мужчины:
  ```json
  http://localhost:3000/api/v1/bmr_calculator/calculate
  {
    "patient_id": 1,
    "formula": "mifflin"
  }
  ```
- Для женщины:
  ```json
  http://localhost:3000/api/v1/bmr_calculator/calculate
  {
    "patient_id": 2,
    "formula": "harris-benedict"
  }
  ```

### Проверка ошибок

Также проверьте, как API ведёт себя при передаче некорректных данных или отсутствующих параметров. Например:

- Отправьте запрос без `patient_id`:
  ```json
  {
    "formula": "mifflin"
  }
  ```
  
- Отправьте запрос с неверным `formula`:
  ```json
  {
    "patient_id": 1,
    "formula": "invalid"
  }
  ```


тесты
bin/rails db:environment:set RAILS_ENV=test
RAILS_ENV=test bin/rails db:migrate
RAILS_ENV=test bin/rails db:schema:load
RAILS_ENV=test bin/rails db:test:purge

если захотели пеерйти в девелопмент среду
RAILS_ENV=development bin/rails db:environment:set
закомментировать фикстуры, автоматически созданные, они мешают.

**Заполните тестовую базу данными с помощью стандартной команды `db:seed`:**

   ```bash
   bundle exec rails db:seed:test


some usefull docker cmnds


docker ps -a
docker start -a -i <your_container_id_ifitsnotatartedalready>


cmnd to reload migrations
##    rails db:migrate


cmnd to fill base:
##    rails db:seed

##    bundle install

http://127.0.0.1:3000/patients выводит список пациентов

rails generate rspec:install
cmnd to run tests 
##    rspec spec/api/patients_spec.rb

rails generate rspec:install

Разработать backend-приложение на Ruby on Rails для управления пациентами с возможностью расчета BMR и BMI, а также фильтрации и пагинации списка пациентов. Приложение должно быть контейнеризировано с использованием Docker Compose с PostgreSQL.

Функциональные требования
1. Управление пациентами и врачами
1.1. CRUD для пациента

Описание необходимых полей:

Поле
	

Описание

id
	

Уникальный идентификатор

first_name
	

Имя

last_name
	

Фамилия

middle_name
	

Отчество (опционально)

birthday
	

Дата рождения

gender
	

Пол

height
	

Рост (см)

weight
	

Вес (кг)

created_at
	

Дата создания записи

updated_at
	

Дата последнего обновления


Ограничение уникальности

Необходимо добавить ограничение уникальности на группу полей: имя, фамилия, отчетство и дата рождения.
1.2 CRUD для врача

Описание необходимых полей:

Поле
	

Описание

id
	

Уникальный идентификатор

first_name
	

Имя

last_name
	

Фамилия

middle_name
	

Отчество (опционально)
1.3 Связь пациента и врача

При создании или изменении пациента должна быть реализована возможность указать лечащего врача. У одного пациента может быть несколько врачей, и у одного врача может быть несколько пациентов.
2. Получение списков пациентов и врачей
2.1 Получение списка пациентов с фильтрацией и пагинацией

Минимальный перечень необходимых фильтров:

    full_name (поиск по first_name, last_name, middle_name)

    gender (точное совпадение)

    start_age, end_age (диапазон возраста)

Другие фильтры, на ваше усмотрение.

Параметры пагинации: limit, offset.
2.2 Получение списка врачей с пагинацией

Параметры пагинации: limit, offset.
3. Расчет базового уровня метаболизма (BMR)

Нужен роут, который расчитывает BMR по выбранной формуле для указанного пациента (по его ID). Формула, по которой нужно выполнять расчет должна передаваться внутри запроса.

Поддерживаемые формулы (необходимо реализовать оба варианта):

    Миффлина – Сан Жеора,

    Харриса–Бенедикта.

Результат расчета должен быть возвращен клиенту и сохранен в БД с привязкой к указанному пользователю.
4. Получение истории BMR

Нужен роут, который по id пациента сможет вернуть историю расчетов BMR. Роут не должен иметь фильтров, но должен иметь пагинацию.
5. Расчет индекса массы тела (BMI)

Нужен роут для расчета индекса массы тела, который будет обращаться к внешнему API:

https://www.freepublicapis.com/bmi-calculator-api и возвращать результат пользователю.

Нефункциональные требования

    Docker и Docker Compose 

        Контейнер Rails + PostgreSQL,

        Настройка через .env.

    База данных 

        PostgreSQL.

    Архитектура 

        При провереке работы, будет обращаться внимание на выбранные вами подходы к организации кода (соблюдение SOLID и других принципов разработки).

    Swagger (опционально) 

        Документация всех эндпоинтов,

        Доступ через /api-docs.

    Тесты (опционально) 

        Минимальные RSpec тесты для CRUD, фильтров и расчетов.

Результат работы

Результат должен быть представлен в виде исходного кода на GitHub.

Обязательным условием для проверки вашего решения является:

    наличие docker-compose,

     файла и возможность развернуть ваш сервис (вместе с БД) одной командой - docker-compose -f docker-compose.yml up -d, на основе дефолтных настроек и конфигураций.


________________________________________

... При создании или изменении пациента должна быть реализована возможность указать лечащего врача. У одного пациента может быть несколько врачей, и у одного врача может быть несколько пациентов.
Для разработки backend-приложения на Ruby on Rails с поддержкой управления пациентами и врачами, контейнеризированного с использованием Docker Compose и PostgreSQL, следуйте приведенным ниже шагам.

### 1. Создание структуры проекта

Создайте новую директорию для вашего проекта:

```bash
mkdir patient_management_app
cd patient_management_app
```

Инициализируйте новый Rails-проект:

```bash
rails new app --database=postgresql
```

### 2. Миграции базы данных

#### Создание моделей и миграций

1. **Пациент**

   ```ruby
   rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:float doctor_id:integer
   ```

   Добавьте ограничение уникальности:

   ```ruby
   class AddUniqueConstraintToPatients < ActiveRecord::Migration[6.1]
     def change
       execute "ALTER TABLE patients ADD CONSTRAINT unique_patient_fields UNIQUE (first_name, last_name, middle_name, birthday);"
     end
   end
   ```

2. **Врач**

   ```ruby
   rails generate model Doctor first_name:string last_name:string middle_name:text
   ```

3. **Связь между пациентом и врачом** (с использованием `has_many :through`)

   Создайте модель для связи:

   ```ruby
   rails generate model PatientDoctor patient:references doctor:references
   ```

#### Применение миграций

```bash
rails db:migrate
```

### 3. Конфигурация приложения

1. **Конфигурация базы данных**

   Откройте `config/database.yml` и убедитесь, что настроена подключение к PostgreSQL:

   ```yaml
   default: &default
     adapter: postgresql
     encoding: unicode
     pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
     username: your_username
     password: your_password

   development:
     <<: *default
     database: app_development

   test:
     <<: *default
     database: app_test

   production:
     <<: *default
     database: app_production
     encoding: utf8
     pool: 50
     username: your_username
     password: <%= ENV['DATABASE_PASSWORD'] %>
   ```

2. **Создание Dockerfile**

   Создайте файл `Dockerfile` в корне вашего проекта:

   ```dockerfile
   FROM ruby:3.1

   RUN apt-get update -qq && apt-get install -y build-essential libpq-dev nodejs

   WORKDIR /app

   COPY Gemfile /app/Gemfile
   COPY Gemfile.lock /app/Gemfile.lock

   RUN bundle install

   COPY . /app

   EXPOSE 3000

   CMD ["rails", "server", "-b", "0.0.0.0"]
   ```

### 4. Создание Docker Compose

Создайте файл `docker-compose.yml` в корне вашего проекта:

```yaml
version: '3.8'

services:
  db:
    image: postgres:13
    environment:
      POSTGRES_DB: medrails
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: 123456

  web:
    build: .
    command: bash -c "rails db:create && rails db:migrate && rails server -b 0.0.0.0"
    volumes:
      - .:/app
    ports:
      - "3000:3000"
    depends_on:
      - db
    # environment:
    #   DATABASE_URL: postgres://postgres:123456@db/medrails_development

```

### 5. Запуск приложения

```bash
docker-compose up --build
```

### 6. CRUD операции

#### Пациенты

- **Создание пациента**:

  ```ruby
  Patient.create(first_name: 'Иван', last_name: 'Петров', middle_name: 'Алексеевич', birthday: Date.new(1980, 5, 23), gender: 'Мужской', height: 175, weight: 75, doctor_id: 1)
  ```

- **Обновление пациента**:

  ```ruby
  patient = Patient.find(id)
  patient.update(first_name: 'Иван', last_name: 'Иванов')
  ```

- **Удаление пациента**:

  ```ruby
  patient = Patient.find(id)
  patient.destroy
  ```

- **Получение всех пациентов**:

  ```ruby
  patients = Patient.all
  ```

#### Врачи

- **Создание врача**:

  ```ruby
  Doctor.create(first_name: 'Анна', last_name: 'Смирнова', middle_name: 'Ивановна')
  ```

- **Обновление врача**:

  ```ruby
  doctor = Doctor.find(id)
  doctor.update(first_name: 'Ольга')
  ```

- **Удаление врача**:

  ```ruby
  doctor = Doctor.find(id)
  doctor.destroy
  ```

#### Связь между пациентом и врачом

```ruby
# Создание связи
patient = Patient.find(patient_id)
doctor = Doctor.find(doctor_id)
PatientDoctor.create(patient: patient, doctor: doctor)

# Получение всех врачей для пациента
patient.doctors

# Получение всех пациентов для врача
doctor.patients
```

### 7. Тестирование и деплой

После разработки приложения не забудьте провести тесты и рассмотреть возможность использования CI/CD инструментов, таких как GitHub Actions или Jenkins, для автоматизации процесса сборки и 
развертывания.

Теперь у вас есть базовая структура проекта с поддержкой CRUD операций для пациентов и врачей, контейнеризированного приложения на Rails и PostgreSQL.
___________________________________

>>> это #### Создание моделей и миграций
... 
... 1. **Пациент**
... 
...    ```ruby
...    rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:float doctor_id:integer
...    ```
... 
... где пишется?
Для создания модели пациента в Ruby on Rails, вы должны использовать команду `rails generate` (или более современную версию `rails g`) в терминале. Эта команда генерирует необходимые файлы для новой 
модели, включая модель саму по себе и соответствующие миграции.

Вот как это сделать:

1. **Откройте терминал** и перейдите в директорию вашего проекта Ruby on Rails.

2. **Выполните команду:**

   ```bash
   rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:float doctor_id:integer
   ```
rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:float unique_name_index:unique[first_name, last_name, middle_name, birthday] doctor_id:integer
3. **Объяснение параметров:**
   - `model`: указывает, что вы хотите создать модель.
   - `Patient`: имя модели, которое будет использоваться для создания файлов и таблицы в базе данных.

4. **После выполнения команды** Rails автоматически сгенерирует следующее:
   - Файл модели в директории `app/models/patient.rb`.
   - Миграцию в директории `db/migrate`, которая будет создавать соответствующую таблицу в базе данных.

5. **Пример вывода:**

   После выполнения команды, вы увидите сообщение о том, что миграция была успешно создана, например:

   ```
   invoke  active_record
   create    db/migrate/20231010143000_create_patients.rb
   create    app/models/patient.rb
   ```

6. **Примечание:** 
   - Убедитесь, что у вас установлены необходимые зависимости для работы с Rails, включая PostgreSQL.
   - Выполните `rails db:migrate` после создания миграции, чтобы применить изменения к базе данных.

Также вы можете добавить ограничение уникальности на группы полей через отдельную миграцию:

```ruby
class AddUniqueConstraintToPatients < ActiveRecord::Migration[6.1]
  def change
    execute "ALTER TABLE patients ADD CONSTRAINT unique_patient_fields UNIQUE (first_name, last_name, middle_name, birthday);"
  end
end
```

Сохраните этот код в отдельный файл миграции и выполните `rails db:migrate`, чтобы применить изменения.

______________________________


docker run --name containerpostgres -e POSTGRES_PASSWORD=123456 -d -p 5433:5432 postgres
docker run --name containerpostgres -e POSTGRES_PASSWORD=123456 -d -p 5432:5432 -v db_data:/var/lib/postgresql/data postgres

docker exec -it containerpostgres psql -U postgres
SELECT 
    id,
    birthday,
    EXTRACT(YEAR FROM AGE(birthday::DATE, NOW())) AS age
FROM patients
WHERE CURRENT_DATE >= birthday OR (CURRENT_DATE < birthday AND DATE_TRUNC('year', NOW()) = DATE_TRUNC('year', birthday));

medrails=# SELECT 
    id,
    birthday,
    EXTRACT(YEAR FROM AGE(birthday::DATE, NOW())) AS age
FROM patients
WHERE CURRENT_DATE >= birthday OR (CURRENT_DATE < birthday AND DATE_TRUNC('year', NOW()) = DATE_TRUNC('year', birthday));
 id |  birthday  | age 
----+------------+-----
  1 | 1990-01-01 | -35
  2 | 1992-03-15 | -33
  3 | 1988-07-23 | -37
  4 | 1995-10-30 | -29
  6 | 2000-01-01 | -25
(5 rows)

SELECT 
    id,
    birthday,
    EXTRACT(YEAR FROM AGE(birthday::DATE, NOW())) AS age
FROM patients
WHERE CURRENT_DATE >= birthday OR (CURRENT_DATE < birthday AND DATE_TRUNC('year', NOW()) = DATE_TRUNC('year', birthday));

create database medrails; \c medrails
\q
rails db:migrate
docker compose up --build
docker volume ls

docker build -t medrails .
docker run -p 3000:3000 -d medrails
docker exec -it $(docker ps -q --filter name=medrails) rails console

___________
Сначала остановить контейнеры и потом можно все удалить.
docker container prune -f
docker system prune -a


sudo usermod -aG docker $USER
newgrp docker
при создании пациента открываем постмэн, находим цсрф токен по http://127.0.0.1:3000/csrf_token и вставляем в качестве хидера X-CSRF-Token Валуе - его значение
Боди: и проверяем. - открываем Дбивер (присоединение хост - локалхост, порт 5343 если сделать 5342 при запуске контейнера, то не присоединиться, надо при запуске сделать порт 5343:5342), рефрешь.  
{
  "patient": {
    "first_name": "John",
    "last_name": "Doe",
    "birthday": "2000-01-01"
  }
}



___________________

>>>  docker network ls
... NETWORK ID     NAME      DRIVER    SCOPE
... caca50262076   bridge    bridge    local
... 68385c467395   host      host      local
... bf8fae5c3ea2   none      null      local
Из вывода команды `docker network ls` видно, что сеть `myapp_network`, которую вы создавали ранее, не существует. Вместо этого у вас есть стандартные сети Docker: `bridge`, `host`, и `none`. Давайте 
создадим новую сеть для вашего приложения.

### Шаг 1: Создание новой сети

Создайте сеть `myapp_network`:

```bash
docker network create myapp_network
```

Эта команда создаст новую сеть, которую вы сможете использовать для подключения контейнеров.

### Шаг 2: Подключение контейнера PostgreSQL к сети

Убедитесь, что ваш контейнер `some-postgres` подключен к новой сети:

```bash
docker network connect myapp_network some-postgres
```

### Шаг 3: Обновление конфигурации Rails для использования новой сети

Обновите файл `config/database.yml`, чтобы использовать имя хоста, соответствующее вашей сети Docker. Если вы используете стандартное имя контейнера, то оно будет равно имени самого контейнера 
(например, `some-postgres`).

### Шаг 4: Подключение вашего Rails-приложения к сети

Если у вас есть контейнер для приложения Rails, подключите его к той же сети:

```bash
docker network connect myapp_network <id_вашего_приложения>
```

Замените `<id_вашего_приложения>` на фактический ID вашего Rails-контейнера.

### Шаг 5: Проверка подключения

После выполнения вышеуказанных шагов, попробуйте снова запустить миграции:

```bash
docker exec -it some-postgres psql -U postgres -c "SELECT datname FROM pg_database;"
```

Если всё настроено правильно, вы должны увидеть список баз данных в вашей PostgreSQL-базе.

### Пример конфигурации `database.yml` для Docker

Обновите ваш файл `config/database.yml`, чтобы использовать имя хоста из сети Docker:

```yaml
default: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  username: postgres
  password: mysecretpassword

development:
  <<: *default
  host: some-postgres
  database: your_app_development

test:
  <<: *default
  host: some-postgres
  database: your_app_test

production:
  <<: *default
  host: some-postgres
  database: your_app_production
```

Убедитесь, что вы заменили `some-postgres` на правильное имя хоста или ID контейнера в зависимости от того, как вы его подключили к сети.


___________________
docker network create myapp_network
docker network connect myapp_network some-postgres


docker compose run web rails db:migrate

docker compose down --rmi all -v
docker compose up --build
________________________________________

rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:float doctor_id:references
(теперь предложил без связи на доктора, связь потом через таблмцу, многие-ко-многим)
rails generate model Patient first_name:string last_name:string middle_name:text birthday:date gender:string height:integer weight:decimal created_at:datetime updated_at:datetime

rails generate model Doctor first_name:string last_name:string middle_name:string
rails generate model PatientDoctor patient:references doctor:references

rails generate controller Patients index show new create edit update destroy
rails generate controller Api::V1::Patients --api 
 rails generate controller Api::V1::Doctors --api

rails generate controller Doctors index show new create edit update destroy


rails generate migration AddUniqueIndexAndPrecisionToWeightToPatients first_name:string:last_name:string:middle_name:string:birthday:date:index:unique weight:decimal:precision:5:scale:2

rails generate controller Patients index show
____________________________________________________

rails generate model Patient first_name:string last_name:string middle_name:string birthday:date gender:string height:integer weight:float created_at:datetime updated_at:datetime

rails generate migration AddUniqueIndexToPatients unique_name_index
    class AddUniqueIndexToPatients < ActiveRecord::Migration[7.1]
      def change
        add_index :patients, [:first_name, :last_name, :middle_name, :birthday], unique: true

        #add_column :patients, :unique_name_index, :string
      end
    end


docker build -t medrails .
docker run -p 3000:3000 -d medrails
docker exec -it $(docker ps -q --filter name=medrails) rails console


rails generate model Doctor first_name:string last_name:string middle_name:string 
rails db:migrate
rails generate migration CreateJoinTablePatientsDoctors patient doctor
  class CreateJoinTablePatientsDoctors < ActiveRecord::Migration[7.1]
  def change
    create_join_table :patients, :doctors do |t|
      t.index [:patient_id, :doctor_id], unique: true
      end
    end
  end

rails generate model PatientDoctor patient:references doctor:references



### 1. Создание Контроллера

Для создания нового контроллера в Rails используйте команду:

```bash
rails generate controller Patients index show edit update destroy
```

Эта команда создаст файл `PatientsController` в директории `app/controllers`, а также шаблоны представлений (views) для каждого из перечисленных действий.

### 2. Файл Контроллера

Файл контроллера, который обрабатывает действия для пациентов, называется `patients_controller.rb` и находится в директории `app/controllers`.

### Пример Структуры Контроллера

Вот пример того, как может выглядеть файл `PatientsController`:

```ruby
# app/controllers/patients_controller.rb

class PatientsController < ApplicationController
  before_action :set_patient, only: [:show, :edit, :update, :destroy]

  # GET /patients
  def index
    @patients = Patient.ransack(params[:q]).result.paginate(page: params[:page], per_page: 10)
  end

  # GET /patients/1
  def show
  end

  # GET /patients/new
  def new
    @patient = Patient.new
  end

  # GET /patients/1/edit
  def edit
  end

  # POST /patients
  def create
    @patient = Patient.new(patient_params)

    if @patient.save
      redirect_to @patient, notice: 'Patient was successfully created.'
    else
      render :new
    end
  end

  # PATCH/PUT /patients/1
  def update
    if @patient.update(patient_params)
      redirect_to @patient, notice: 'Patient was successfully updated.'
    else
      render :edit
    end
  end

  # DELETE /patients/1
  def destroy
    @patient.destroy
    redirect_to patients_url, notice: 'Patient was successfully destroyed.'
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_patient
      @patient = Patient.find(params[:id])
    end

    # Only allow a trusted parameter "white list" through.
    def patient_params
      params.require(:patient).permit(:first_name, :last_name, :middle_name, :gender, :height, :weight, :birthday)
    end
end
```

### Обработка Фильтрации и Пагинации

В методе `index` мы используем Ransack для фильтрации пациентов на основе переданных параметров:

```ruby
@patients = Patient.ransack(params[:q]).result.paginate(page: params[:page], per_page: 10)
```

Здесь `params[:q]` содержит все пользовательские запросы, которые затем обрабатываются Ransack для создания SQL-запроса. Мы также используем метод `paginate`, предоставленный Rails, для добавления 
пагинации к результатам.

### Заключение

В Rails контроллеры обычно создаются как классы, наследующие от `ApplicationController` или других специализированных контроллеров. В этом примере мы создали базовый контроллер для работы с 
пациентами и добавили методы для обработки различных HTTP-запросов (GET, POST, PUT, DELETE). Помните о том, что Rails предоставляет много инструментов для автоматизации рутинных задач, таких как 
пагинация и фильтрация.

>>> повторим нашу маленькую задачу в нашем проекте Пациенто в и Врачей. 2. Получение списков пациентов и врачей
... 2.1 Получение списка пациентов с фильтрацией и пагинацией
... 
... Минимальный перечень необходимых фильтров:
... 
...     full_name (поиск по first_name, last_name, middle_name)
... 
...     gender (точное совпадение)
... 
...     start_age, end_age (диапазон возраста)
... 
... Другие фильтры, на ваше усмотрение.
... 
... Параметры пагинации: limit, offset.
... 2.2 Получение списка врачей с пагинацией
... 
... Параметры пагинации: limit, offset. ты предлагаешь такую команду rails generate controller Patients index show edit update destroy
... но зачем нам edit update destroy
... когда мы просто хотим вывести Пациента?
Вы правы в том, что если вам нужно только отображение списка пациентов и врачей без возможности редактирования или удаления записей, то генерировать все действия (edit, update, destroy) изначально 
не требуется. В таком случае мы можем создать контроллер с минимальным набором действий.

### Создание Контроллера для Пациентов

Для начала создадим контроллер `PatientsController` только с необходимыми действиями:

```bash
rails generate controller Patients index show
```

Эта команда создаст файл `patients_controller.rb` в директории `app/controllers`, а также шаблоны представлений для действий `index` и `show`.

### Пример Контроллера для Пациентов

Вот пример того, как может выглядеть контроллер `PatientsController`:

```ruby
# app/controllers/patients_controller.rb

class PatientsController < ApplicationController
  def index
    # Используем Ransack для фильтрации и пагинации
    @patients = Patient.ransack(params[:q]).result.paginate(page: params[:page], per_page: 10)
  end

  def show
    @patient = Patient.find(params[:id])
  end

  private

  # Используем Ransack для фильтрации на основе пользовательского ввода
  def patient_params
    params.require(:patient).permit(:first_name, :last_name, :middle_name, :gender, :height, :weight, :birthday)
  end
end
```

### Файл Пагинации и Фильтрации

В методе `index` мы используем Ransack для фильтрации пациентов на основе переданных параметров:

```ruby
@patients = Patient.ransack(params[:q]).result.paginate(page: params[:page], per_page: 10)
```

### Шаблон Представления

Создадим представление `index.html.erb` для отображения списка пациентов. Это может выглядеть так:

```erb
<!-- app/views/patients/index.html.erb -->

<h1>Пациенты</h1>

<%= form_tag patients_path, method: :get do %>
  <div class="field">
    <%= text_field_tag :q, params[:q], placeholder: "Поиск по имени или фамилии" %>
  </div>
  <div class="actions">
    <%= submit_tag "Поиск", name: nil %>
  </div>
<% end %>

<table>
  <thead>
    <tr>
      <th>Имя</th>
      <th>Фамилия</th>
      <th>Пол</th>
      <th>Дата рождения</th>
      <th></th>
    </tr>
  </thead>

  <tbody>
    <% @patients.each do |patient| %>
      <tr>
        <td><%= patient.first_name %></td>
        <td><%= patient.last_name %></td>
        <td><%= patient.gender %></td>
        <td><%= patient.birthday.strftime("%Y-%m-%d") %></td>
        <td><%= link_to "Показать", patient_path(patient) %></td>
      </tr>
    <% end %>
  </tbody>
</table>

<%= will_paginate @patients %>
```

### Аналогичный Контроллер для Врачей

Для врачей мы можем создать аналогичный контроллер:

```bash
rails generate controller Doctors index show
```

И соответствующий файл `doctors_controller.rb` будет выглядеть так:

```ruby
# app/controllers/doctors_controller.rb

class DoctorsController < ApplicationController
  def index
    @doctors = Doctor.all.paginate(page: params[:page], per_page: 10)
  end

  def show
    @doctor = Doctor.find(params[:id])
  end
end
```

### Шаблон Представления для Врачей

```erb
<!-- app/views/doctors/index.html.erb -->

<h1>Врачи</h1>

<table>
  <thead>
    <tr>
      <th>Имя</th>
      <th>Фамилия</th>
      <th>Специальность</th>
      <th></th>
    </tr>
  </thead>

  <tbody>
    <% @doctors.each do |doctor| %>
      <tr>
        <td><%= doctor.first_name %></td>
        <td><%= doctor.last_name %></td>
        <td><%= doctor.specialty %></td>
        <td><%= link_to "Показать", doctor_path(doctor) %></td>
      </tr>
    <% end %>
  </tbody>
</table>

<%= will_paginate @doctors %>
```

Таким образом, вы получаете контроллеры и представления только для отображения списка пациентов и врачей с возможностью фильтрации и пагинации.

>>> как теперь проверить, чтго все работает и показывает пациентов и врачей?
Чтобы убедиться, что ваше приложение корректно отображает список пациентов и врачей с фильтрацией и пагинацией, следуйте этим шагам:

1. **Запустите сервер Rails:**

   Откройте терминал в директории вашего проекта и выполните команду:

   ```bash
   rails server
   ```

   Затем перейдите по адресу `http://localhost:3000` в вашем браузере. Вы должны увидеть стартовую страницу Rails (если вы не изменяли конфигурацию).

2. **Создайте или импортируйте данные:**

   Убедитесь, что у вас есть данные для пациентов и врачей в базе данных. Если их нет, вы можете создать их вручную через интерактивный терминал Rails:

   ```bash
   rails console
   ```

   Затем выполните следующие команды для создания нескольких записей:

   ```ruby
   Patient.create(first_name: "Иван", last_name: "Иванов", middle_name: "Иванович", gender: "Мужской", height: 180, weight: 75, birthday: Date.new(1990, 1, 1))
   Patient.create(first_name: "Петр", last_name: "Петров", middle_name: "Петрович", gender: "Мужской", height: 185, weight: 80, birthday: Date.new(1992, 3, 15))

   Doctor.create(first_name: "Анна", last_name: "Смирнова", specialty: "Хирургия")
   Doctor.create(first_name: "Мария", last_name: "Кузнецова", specialty: "Педиатрия")
   ```

3. **Откройте страницы пациентов и врачей в браузере:**

   - Перейдите по адресу `http://localhost:3000/patients` для просмотра списка пациентов.
   - Перейдите по адресу `http://localhost:3000/doctors` для просмотра списка врачей.

4. **Проверьте фильтрацию и пагинацию:**

   На странице пациентов, используйте форму поиска (если она была добавлена в шаблон), чтобы проверить функциональность фильтрации. Попробуйте изменять параметры `start_age` и `end_age`, если вы их 
реализовали.

   - Убедитесь, что пагинация работает корректно: нажмите на ссылки "Следующая страница" или используйте кнопки пагинации для перемещения между страницами.

5. **Используйте инструменты разработчика браузера:**

   - Откройте инструменты разработчика в вашем браузере (обычно это F12 или правая кнопка мыши -> "Просмотреть код" -> "Инструменты разработчика").
   - Перейдите на вкладку "Сеть" и обновите страницу, чтобы увидеть HTTP-запросы к серверу. Это поможет вам проверить, что данные передаются корректно.


_________________________________________________________________



тестовые записи:
Patient.create(first_name: "Иван", last_name: "Иванов", middle_name: "Иванович", gender: "Мужской", height: 180, weight: 75, birthday: Date.new(1990, 1, 1))
Patient.create(first_name: "Петр", last_name: "Петров", middle_name: "Петрович", gender: "Мужской", height: 185, weight: 80, birthday: Date.new(1992, 3, 15))

Doctor.create(first_name: "Анна", last_name: "Смирнова", specialty: "Хирургия")
Doctor.create(first_name: "Мария", last_name: "Кузнецова", specialty: "Педиатрия")

.env
bundle install

rbenv uninstall 3.3.9

gem uninstall rails -v 7.2.2.2
gem install rails -v 7.1.4

bundle show --paths | grep stringio

bundle update sprockets-rails

gem 'sprockets-rails', '~> 3.5.2'
bundle --full-index
bundle cleanup stringio

gem update --system

docker build -t medrails .
docker run -d --name happy_meitner -p 3000:3000 medrails

docker run -p 3000:3000 -d medrails
docker exec -it $(docker ps -q --filter name=medrails) rails console

   - Остановка:
     ```bash
     docker stop 7641206d2d58
     docker rm 7641206d2d58
     docker exec -it happy_meitner rails server -b 0.0.0.0 -p 3000
     ```

   - Запуск:
     ```bash
     docker-compose down && docker-compose up -d
     ```
     Или если вы используете `docker run`:
     ```bash
     docker stop <container_id>
     docker rm <container_id>
     docker run ... (ваша команда для запуска контейнера)
     ```

   - Если у вас есть отдельный процесс для Rails, вы можете использовать команду `reload` или перезапустить его:
     ```bash
     docker exec -it your_container_name bundle exec rails server -s --binding=0.0.0.0 --port 3000
1. **Найдите PID текущего процесса:**

docker exec -it happy_meitner cat /app/tmp/pids/server.pid
2. **Остановите сервер с использованием найденного PID:**

docker exec -it happy_meitner kill <PID>

docker exec -it happy_meitner bin/rails server -d -b 0.0.0.0 -p 3000
docker exec -it happy_meitner ps aux | grep rails

Проверка доступных образов и удаление невостребованных (не используемых):**
   ```bash

docker image prune -a

docker-compose down

bin/rails db:migrate

bin/rails db:migrate
== 20250926122104 CreatePatients: migrating ===================================
-- create_table(:patients)
bin/rails aborted!
StandardError: An error has occurred, this and all later migrations canceled: (StandardError)

PG::DuplicateTable: ERROR:  relation "patients" already exists
/home/andreymazo/Projects/medrails/db/migrate/20250926122104_create_patients.rb:3:in `change'

Caused by:
ActiveRecord::StatementInvalid: PG::DuplicateTable: ERROR:  relation "patients" already exists (ActiveRecord::StatementInvalid)
/home/andreymazo/Projects/medrails/db/migrate/20250926122104_create_patients.rb:3:in `change'

Caused by:
PG::DuplicateTable: ERROR:  relation "patients" already exists (PG::DuplicateTable)
/home/andreymazo/Projects/medrails/db/migrate/20250926122104_create_patients.rb:3:in `change'
Tasks: TOP => db:migrate
(See full trace by running task with --trace)

### Пример полной последовательности действий

```bash
# Найти ID контейнера
docker ps

# Войти в контейнер Postgres и удалить таблицу
docker exec -it <CONTAINER_ID> psql -U postgres

-- Внутри psql выполните:
DROP TABLE patients;

-- Выход из psql
\q

# Применение миграций
bin/rails db:migrate

типа командного файла в джанго
rails db:seed

rails console

Patient.all

    <%= form_with url: patients_path, method: :get do |f| %>
  <div class="form-group">
    <%= f.label :full_name %><br>
    <%= f.text_field :first_name_cont_or_last_name_cont_or_middle_name_cont, value: params[:q][:first_name_cont_or_last_name_cont_or_middle_name_cont], class: 'form-control' %>
  </div>

  <div class="form-group">
    <%= f.label :gender %><br>
    <%= f.select :gender_eq, Patient.pluck(:gender).uniq.sort, { include_blank: true }, { class: 'form-control' } %>
  </div>

  <div class="form-group">
    <%= f.label :start_age %><br>
    <%= f.number_field :start_age, value: params[:start_age], class: 'form-control' %>
  </div>

  <div class="form-group">
    <%= f.label :end_age %><br>
    <%= f.number_field :end_age, value: params[:end_age], class: 'form-control' %>
  </div>

  <%= f.submit "Search", class: 'btn btn-primary' %>
<% end %>
   
   <table>
     <thead>
       <tr>
         <th>Full Name</th>
         <th>Gender</th>
         <th>Age</th>
       </tr>
     </thead>
     <tbody>
       <% @patients.each do |patient| %>
         <tr>
           <td><%= patient.full_name %></td>
           <td><%= patient.gender %></td>
           <td><%= patient.age %></td>
         </tr>
       <% end %>
     </tbody>
   </table>

   <%= will_paginate @patients %>


2. **Тестирование сериализации:**
   - Создайте экземпляр модели `Patient` и протестируйте сериализацию вручную:
     ```ruby
     patient = Patient.find(1)
     serialized_patient = PatientSerializer.new(patient).to_json
     puts serialized_patient
====================================

В Ruby, когда вы парсите JSON с помощью метода `JSON.parse`, результатом является хеш (словарь), а не массив. В вашем случае обе строки выводят один и тот же объект в разных форматах.

### Первый случай:
```ruby
puts "Response Body: #{response.body}"
```
Здесь вы напрямую выводите строку `response.body`, которая уже была парсена как JSON, но не хранится как переменная. Это означает, что вы работаете с непарсеной строкой и пытаетесь использовать её 
как если бы она была хешем. Чтобы обратиться к элементу в этом случае, вам нужно сначала распарсить её снова:

```ruby
parsed_response = JSON.parse(response.body)
puts "Response Body: #{parsed_response['first_name']}"
```

### Второй случай:
```ruby
puts "first_name: #{json_response}"
```
Здесь `json_response` уже является хешем (словарём) после парсинга JSON. Вы можете напрямую обращаться к элементу по ключу:

```ruby
puts "first_name: #{json_response['first_name']}"
```

### Пример использования

Вот как вы можете использовать обе строки для получения значения `first_name`:

1. **Для первого случая**:
   ```ruby
   response_body = response.body
   parsed_response = JSON.parse(response_body)
   puts "First_name: #{parsed_response['first_name']}"
   ```

2. **Для второго случая**, где `json_response` уже является хешем:
   ```ruby
   # Предполагая, что json_response уже содержит парсенный JSON
   puts "First_name: #{json_response['first_name']}"
   ```

### Пример полной корректировки теста

```ruby
require 'rails_helper'

RSpec.describe PatientsController, type: :controller do
  let!(:patient) { FactoryBot.create(:patient) }

  describe "GET #show" do
    it "returns the patient's first name as John" do
      get :show, params: { id: patient.id }
      
      response_body = response.body
      parsed_response = JSON.parse(response_body)
      expect(parsed_response['attributes']['first_name']).to eq("John")
    end
  end

  describe "GET #index" do
    it "lists all patients and includes the correct first name" do
      other_patient = FactoryBot.create(:patient, first_name: "Jane")

      get :index
      
      response_body = response.body
      parsed_response = JSON.parse(response_body)
      
      expect(parsed_response['data'].map { |p| p['attributes']['first_name'] }).to include("John", "Jane")
    end
  end
end
```

### Объяснение

- В обоих случаях, прежде чем обращаться к ключам в хеше, нужно убедиться, что JSON был правильно парсен в хеш.
- Для первого случая, мы сначала сохраняем `response.body`, а затем парсим его как JSON. 
- Во втором случае, поскольку `json_response` уже является хешем, вы можете напрямую обращаться к ключам.

 Запустите команду `bin/rails db:environment:set RAILS_ENV=test` чтобы установить текущее окружение в `test`
 Затем выполните `rake db:test:prepare`, чтобы загрузить схему базы данных из вашего файла `database.yml` в тестовое окружение.
bin/rails db:environment:set RAILS_ENV=test
 **Загрузите схему базы данных:**

   ```sh
   rake db:test:prepare

    puts "Params: #{params.inspect}"

Params: #<ActionController::Parameters {"start_age"=>"10", "end_age"=>"30", "controller"=>"patients", "action"=>"index"} permitted: false>

rail мой индекс в контроллере модели Пациент:   def index 
...     @q = Patient.ransack(params[:q])
...     puts "Params: #{params.inspect}"
...     # Получите диапазон возраста из запроса, если он есть
...     start_age = params[:start_age]&.to_i
...     end_age   = params[:end_age]&.to_i
...     puts "start_age: #{start_age}"
...     puts "end_age: #{end_age}"
... 
...     if start_age && end_age
...         # Используйте Ransack для фильтрации по возрасту
...         @patients = Patient.ransack(age_gteq: start_age, age_lteq: end_age).result(distinct: true)
...       else
...         @patients = @q.result(distinct: true)
...       end
... 
...     render json: @patients, each_serializer: PatientSerializer, start_age: start_age, end_age: end_age
...   end надо отфильтровать список пациентов по start_age и end_age. Проблема в том, что в модели есть только поле датарождения. вотвсе поля модели class CreatePatients < ActiveRecord::Migration[7.1]
...   def change
...     create_table :patients do |t|
...       t.string :first_name
...       t.string :last_name
...       t.string :middle_name
...       t.date :birthday
...       t.string :gender
...       t.integer :height
...       t.float :weight
...       t.index [:first_name, :last_name, :middle_name, :birthday], unique: true
...       t.timestamps
...     end
...   end
... end поэтому мы должны сначала вывести упорядоченный список пациентов по датерождения. потом получить индекс нахождения первого - у которого возраст больше минимального и полчить второй индекс пациента
... , у которого возраст меньше end_age и дальше найти часть списка между этими индексами. задача ясна?
