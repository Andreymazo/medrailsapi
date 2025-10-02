# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Patient.create(first_name: "Иван", last_name: "Иванов", middle_name: "Иванович", gender: "Мужской", height: 180, weight: 75, birthday: Date.new(1990, 1, 1))
Patient.create(first_name: "Петр", last_name: "Петров", middle_name: "Петрович", gender: "Мужской", height: 185, weight: 80, birthday: Date.new(1992, 3, 15))
Patient.create(first_name: "Анна",last_name: "Смирнова", middle_name: "Ивановна",gender: "Женский", height: 165, weight: 60, birthday: Date.new(1988, 7, 23))
Patient.create(first_name: "Михаил",last_name: "Кузнецов",middle_name: "Сергеевич",gender: "Мужской",height: 175,weight: 70,birthday: Date.new(1995, 11, 30))
Doctor.create(first_name: "Иван ", last_name: 'Иванов')
Doctor.create(first_name: "Елена ", last_name:'Сидорова')
Doctor.create(first_name: "Алексей ", last_name:'Петров')
Doctor.create(first_name: "Ольга ", last_name: 'Михайлова')

#Для проверки уникальности раскомментировать и попробовать rails db:seed
#Patient.create(first_name: "Петр", last_name: "Петров", middle_name: "Петрович", gender: "Женски", height: 189, weight: 85, birthday: Date.new(1992, 3, 15))
