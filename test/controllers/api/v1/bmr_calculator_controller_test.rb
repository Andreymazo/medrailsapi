require 'test_helper'

class Api::V1::BmrCalculatorControllerTest < ActionDispatch::IntegrationTest
  def setup
    @patient = FactoryBot.create(:patient)
  end

  test "should calculate BMR using Mifflin formula" do
    post api_v1_bmr_calculator_calculate_url, params: { patient_id: @patient.id, formula: 'mifflin' }

    assert_response :success
    json = JSON.parse(response.body)
    expected_bmr = calculate_mifflin_st_jeor(@patient)
    assert_equal(expected_bmr.round(2), json['bmr'])
  end

  test "should calculate BMR using Harris-Benedict formula" do
    patient = FactoryBot.create(:patient, gender: 'female', weight: 60.0, height: 165.0)

    post api_v1_bmr_calculator_calculate_url, params: { patient_id: patient.id, formula: 'harris-benedict' }

    assert_response :success
    json = JSON.parse(response.body)
    expected_bmr = calculate_harris_benedict(patient)
    assert_equal(expected_bmr.round(2), json['bmr'])
  end

  private

  def calculate_mifflin_st_jeor(patient)
    weight = patient.weight 
    height = patient.height / 100.0 # конвертируем в см
    age = patient.age
    
    if patient.gender == 'male'
      (10 * weight + 6.25 * height - 5 * age + 5).round(2)
    else
      (10 * weight + 6.25 * height - 5 * age - 161).round(2)
    end
  end

  def calculate_harris_benedict(patient)
    weight = patient.weight
    height = patient.height / 100.0 # конвертируем в см
    age = patient.age
    
    if patient.gender == 'male'
      puts "weight ============== #{weight}"
      (8.7 * weight + 13.4 * height - 5.2 * age + 66).round(2)
    else
       puts "weight =======333======= #{weight}"
      (4.7 * weight + 9.6 * height - 4.7 * age + 655).round(2)
    end
  end

  def FactoryBot
    @factory_bot ||= begin
      FactoryBot::Configuration.new(self)
    end
  end

  def create_patient(attributes = {})
    FactoryBot.create(:patient, attributes)
  end
end

# require 'test_helper'

# class Api::V1::BmrCalculatorControllerTest < ActionDispatch::IntegrationTest
#   test "should calculate BMR using Mifflin formula" do
#     patient = create(:patient, gender: 'male', weight: 70.0, height: 180.0, age: 30)
    
#     post api_v1_bmr_calculator_calculate_url, params: { patient_id: patient.id, formula: 'mifflin' }
    
#     assert_response :success
#     json = JSON.parse(response.body)
#     expected_bmr = calculate_mifflin_st_jeor(patient)
#     assert_equal(expected_bmr.round(2), json['bmr'])
#   end

#   test "should calculate BMR using Harris-Benedict formula" do
#     patient = create(:patient, gender: 'female', weight: 60.0, height: 165.0, age: 25)
    
#     post api_v1_bmr_calculator_calculate_url, params: { patient_id: patient.id, formula: 'harris-benedict' }
    
#     assert_response :success
#     json = JSON.parse(response.body)
#     expected_bmr = calculate_harris_benedict(patient)
#     assert_equal(expected_bmr.round(2), json['bmr'])
#   end

#   private

#   def calculate_mifflin_st_jeor(patient)
#     if patient.gender == 'male'
#       (10 * patient.weight + 6.25 * patient.height - 5 * patient.age + 5).round(2)
#     else
#       (10 * patient.weight + 6.25 * patient.height - 5 * patient.age - 161).round(2)
#     end
#   end

#   def calculate_harris_benedict(patient)
#     if patient.gender == 'male'
#       (13.75 * patient.weight + 5 * patient.height - 6.75 * patient.age + 88.4).round(2)
#     else
#       (9.563 * patient.weight + 1.85 * patient.height - 4.676 * patient.age + 447.593).round(2)
#     end
#   end

#   def create(:patient, attributes = {})
#     Patient.create!(attributes)
#   end
# end