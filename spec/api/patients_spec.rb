require 'rails_helper'

RSpec.describe "Patients API", type: :request do
  let!(:patient) { FactoryBot.create(:patient, first_name: "John") }

  describe "GET /patients" do
    it "returns all patients and the first patient's name is John" do
      get '/patients'
      
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)

      # Проверяем, что в ответе есть хотя бы один пациент
      expect(body.length).to be >= 1

      # Получаем первого пациента из списка
      first_patient = body.first

      # Проверяем, что имя пациента соответствует ожидаемому значению
      expect(first_patient['first_name']).to eq(patient.first_name)

      # Убедимся, что имя совпадает с "John"
      expect(first_patient['first_name']).to eq("John")
    end
  end
end
