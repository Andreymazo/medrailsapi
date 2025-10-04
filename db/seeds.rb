# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Patient.find_or_initialize_by(
  first_name: "Иван", 
  last_name: "Иванов", 
  middle_name: "Иванович",
  birthday: Date.new(1990, 1, 1)
).tap do |patient|
  patient.gender = "Мужской"
  patient.height = 180
  patient.weight = 75
  patient.save!
end
Patient.find_or_initialize_by(
  first_name: "Петр", 
  last_name: "Петров", 
  middle_name: "Петрович",
  birthday: Date.new(1992, 3, 15)
).tap do |patient|
  patient.gender = "Мужской"
  patient.height = 185
  patient.weight = 80
  patient.save!
end
Patient.find_or_create_by(
  first_name: "Анна", 
  last_name: "Смирнова", 
  middle_name: "Ивановна",
  birthday: Date.new(1988, 7, 23)
) do |patient|
  patient.gender = "Женский"
  patient.height = 165
  patient.weight = 60
end

Patient.find_or_create_by(
  first_name: "Михаил", 
  last_name: "Кузнецов", 
  middle_name: "Сергеевич",
  birthday: Date.new(1995, 11, 30)
) do |patient|
  patient.gender = "Мужской"
  patient.height = 175
  patient.weight = 70
end

Doctor.find_or_create_by(
  first_name: "Иван", 
  last_name: "Иванов"
)

Doctor.find_or_create_by(
  first_name: "Елена", 
  last_name: "Сидорова"
)

Doctor.find_or_create_by(
  first_name: "Алексей", 
  last_name: "Петров"
)

Doctor.find_or_create_by(
  first_name: "Ольга", 
  last_name: "Михайлова"
)


#Для проверки уникальности раскомментировать и попробовать rails db:seed
#Patient.create(first_name: "Петр", last_name: "Петров", middle_name: "Петрович", gender: "Женски", height: 189, weight: 85, birthday: Date.new(1992, 3, 15))
