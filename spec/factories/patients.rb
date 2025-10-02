# FactoryBot.define do
#   factory :patient do
#     first_name { "John" }
#     last_name { "Doe" }
#     birthday { Date.new(1990, 1, 1) }
#     gender { 'male' }
#     height { 180.0 }
#     weight { 70.0 }

#     trait :with_age do
#       after(:build) do |patient|
#         patient.age = (Date.today - patient.birthday.to_date).to_i / 365.25 # Приблизительный расчет возраста в годах
#       end
#     end

#     factory :patient_with_age, traits: [:with_age]
    
    
#   end
# end

# FactoryBot.define do
#   factory :patient_with_age, class: 'Patient' do
#     first_name { "John" }
#     last_name { "Doe" }
#     birthday { Date.new(1990, 1, 1) } # добавляем возраст в фабрике
#     gender { 'male' }
#     height { 180.0 }
#     weight { 70.0 }

#     # after(:create) do |patient|
#     #   patient.age = (Date.today - patient.birthday).to_i / 365
#     # end
#   end
# end


FactoryBot.define do
  factory :patient do
    first_name { "John" }
    last_name { "Doe" }
    birthday { Date.new(1990, 1, 1) }
    gender { 'male' }
    height { 180.0 }
    weight { 70.0 }
  


    # To generate different names for each patient using a sequence
    transient do
      additional_first_name_suffix { "" }
    end

    after(:create) do |patient, evaluator|
      if evaluator.additional_first_name_suffix.present?
        patient.update!(first_name: "John#{evaluator.additional_first_name_suffix}")
      end
    end

    factory :another_patient do
      first_name { "Jane" }
      last_name { "Smith" }
      birthday { Date.new(1985, 6, 15) }
     
      gender { 'male' }
     
      height { 180.0 }
      weight { 70.0 }
    end
  

  end
end  

# FactoryBot.define do
#   factory :patient do
#     first_name { "John" }
#     last_name { "Doe" }
#     birthday { Date.new(1990, 1, 1) }
#     gender { 'male' }
#     height { 180.0 }
#     weight { 70.0 }

#     after(:create) do |patient|
#       patient.age = (Date.today - patient.birthday.to_date).to_i / 365.25 # Приблизительный расчет возраста в годах
#     end

#     factory :patient_with_age do
#       age { nil } # Инициализация возраста как nil, чтобы он рассчитывался при создании
#     end
#   end
# end



# # trait :with_gender do
#     #     gender { 'male' }
#     #   end

#     #   trait :with_height_and_weight do
#     #     height { 180.0 }
#     #     weight { 70.0 }
#     #   end

#  # trait :with_gender do
#       #   gender { 'male' }
#       # end
#  # trait :with_height_and_weight do
#       #   height { 180.0 }
#       #   weight { 70.0 }
#       # end

#   #  # Добавьте атрибуты по умолчанию для тестов
#     #    after(:build) do |patient, evaluator|
#     #      patient.gender ||= 'male' if evaluator.with_gender
#     #      patient.height ||= 180.0 if evaluator.with_height_and_weight
#     #      patient.weight ||= 70.0 if evaluator.with_height_and_weight
#     #    end