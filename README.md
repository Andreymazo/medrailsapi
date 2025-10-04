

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

# Заходим, создаем, подключаемся и выходим:

docker exec -it containerpostgres psql -U postgres
create database medrails; \c medrails
\q
___________________________________________


# Запуск тестов

test base clean
RAILS_ENV=test bundle exec rake db:reset
запуск сида после миграции базы данных для тестов
RAILS_ENV=test bundle exec rake db:migrate


# Команды создания моделей, миграции, контроллеров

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


# Запускаем постмэн и тестируем ендпоинты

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


http://127.0.0.1:3000/patients выводит список пациентов

rails generate rspec:install
cmnd to run tests 
##    rspec spec/api/patients_spec.rb

rails generate rspec:install


rails db:migrate
docker compose up --build
docker volume ls

docker build -t medrails .
docker run -p 3000:3000 -d medrails
docker exec -it $(docker ps -q --filter name=medrails) rails console

___________________
docker network create myapp_network
docker network connect myapp_network some-postgres

docker compose run web rails db:migrate

docker compose down --rmi all -v
docker compose up --build
________________________________________

docker build -t medrails .
docker run -p 3000:3000 -d medrails
docker exec -it $(docker ps -q --filter name=medrails) rails console
