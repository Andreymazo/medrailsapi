class Api::V1::BmrCalculatorController < ApplicationController
  include ActionController::MimeResponds

  def calculate_bmr
    patient_id = params[:patient_id]
    formula = params[:formula]

    if patient_id.blank? || !['mifflin', 'harris-benedict'].include?(formula)
      render json: { error: "Invalid parameters" }, status: :bad_request
      return
    end

    patient = Patient.find(patient_id)

    if patient.nil?
      render json: { error: "Patient not found" }, status: :not_found
      return
    end

    case formula
    when 'mifflin'
      bmr = calculate_mifflin_st_Jeor(patient)
    when 'harris-benedict'
      bmr = calculate_harris_benedict(patient)
    else
      render json: { error: "Unsupported formula" }, status: :bad_request
      return
    end

    BmrRecord.create(patient: patient, value: bmr, formula: formula)

    render json: { bmr: bmr.round(2) }, status: :ok
  end

  private

  def calculate_mifflin_st_Jeor(patient)
    puts " patient.inspect : #{patient.inspect}"
    puts " patient.weight : #{patient.weight}"
    if patient.gender == 'male'
      (10 * patient.weight + 6.25 * patient.height - 5 * patient.age + 5).round(2)
    else
      (10 * patient.weight + 6.25 * patient.height - 5 * patient.age - 161).round(2)
    end
  end

  def calculate_harris_benedict(patient)
    if patient.gender == 'male'
      (13.75 * patient.weight + 5 * patient.height - 6.75 * patient.age + 88.4).round(2)
    else
      (9.563 * patient.weight + 1.85 * patient.height - 4.676 * patient.age + 447.593).round(2)
    end
  end
end
  

