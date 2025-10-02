class Api::V1::BmrHistoryController < ApplicationController
  include ActionController::MimeResponds

  def index
    patient_id = params[:patient_id]
    
    if patient_id.blank?
      render json: { error: "Patient ID is required" }, status: :bad_request
      return
    end

    patient = Patient.find(patient_id)

    if patient.nil?
      render json: { error: "Patient not found" }, status: :not_found
      return
    end

    bmr_records = patient.bmr_records.order(id: :desc).paginate(page: params[:page], per_page: 10)

    render json: {
      bmr_history: bmr_records.map do |record|
        { formula: record.formula, value: record.value, created_at: record.created_at }
      end
    }, status: :ok
  end
end
