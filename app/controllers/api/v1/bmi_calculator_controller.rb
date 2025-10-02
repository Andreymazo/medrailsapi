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
