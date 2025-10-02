class Api::V1::DoctorsController < ApplicationController
  before_action :set_doctor, only: [:show, :update, :destroy]
    # GET /doctors/:id
  def show
    render json: @doctor, serializer: DoctorSerializer, status: :ok
    
  end

  # GET /doctors
  def index
    @doctors = Doctor.all
    render json: @doctors, each_serializer: DoctorSerializer
  end

  # POST /doctors
  def create
    @doctor = Doctor.new(doctor_params)

    if @doctor.save
      render json: @doctor, status: :created, location: @doctor
    else
      render json: { errors: @doctor.errors }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /doctors/:id
  def update
    if @doctor.update(doctor_params)
      render json: @doctor
    else
      render json: { errors: @doctor.errors }, status: :unprocessable_entity
    end
  end

  # DELETE /doctors/:id
  def destroy
    @doctor.destroy
    head :no_content
  end

  # POST /doctors/:id/add_patients
  def add_patients
    doctor_id = params[:id]
    if doctor_id.blank?
      render json: { error: 'Doctor ID is missing' }, status: :unprocessable_entity
      return
    end

    begin
      doctor = Doctor.find(doctor_id)
      puts "Found doctor with id #{doctor.id}"
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Doctor not found' }, status: :not_found
      return
    end

    patient_ids = params[:patient_ids]

    unless patient_ids.is_a?(Array)
      render json: { error: 'Patient IDs must be an array' }, status: :unprocessable_entity
      return
    end

    patient_ids.each do |patient_id|
      begin
        patient = Patient.find(patient_id)
        doctor.patients << patient
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Patient with id #{patient_id} not found" }, status: :not_found
        return
      end
    end

    render json: { message: 'Patients added successfully' }, status: :ok
  end

  private

  def set_doctor
    @doctor = Doctor.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Doctor not found' }, status: :not_found
  end

  def doctor_params
    params.require(:doctor).permit(:first_name, :last_name, :middle_name)
  end
end
