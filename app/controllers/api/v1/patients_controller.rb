class Api::V1::PatientsController < ApplicationController
  def index
      @q = Patient.ransack(params[:q])

      start_age = params[:start_age]&.to_i
      end_age   = params[:end_age]&.to_i
      full_name = params[:full_name]&.strip
      gender    = params[:gender]&.downcase

      puts "start_age: #{start_age}"
      puts "end_age: #{end_age}"
      puts "full_name: #{full_name}"
      puts "gender: #{gender}"

      # Инициализируем @patients перед использованием where
      if @patients.nil?
        @patients = Patient.all
      end

      # Применяем фильтрацию по полу, если параметр присутствует
      if gender.present?
        @patients = @patients.where(gender: gender.downcase.capitalize)
        puts "Filtered by gender: #{@patients.count} records found"
      end

      # Применяем фильтрацию по имени, если параметр присутствует
      if full_name.present?
        parsed_parts = parse_full_name(full_name)

        first_name, middle_name, last_name = parsed_parts.map(&:strip)
        @patients = @patients.where(first_name: first_name).where(middle_name: middle_name).where(last_name: last_name)
        
        puts "Filtered by full name: #{@patients.count} records found"
      end

      # Применяем фильтрацию по возрасту, если параметры присутствуют
      if start_age && end_age
        today = Date.today
        min_birth_date = Date.new(today.year - end_age, today.month, today.day)
        max_birth_date = Date.new(today.year - start_age, today.month, today.day)

        @patients = @patients.where(birthday: min_birth_date..max_birth_date)
      end

      # Применяем результата запроса к Ransack
      if params[:q].present?
        @patients = @q.result(distinct: true)
      end

      render json: @patients, each_serializer: PatientSerializer,
            status: :ok,
            start_age: start_age,
            end_age: end_age
    end

    def show
      @patient = Patient.find(params[:id])
      render json: @patient, serializer: PatientSerializer
    end
    
    def new
      @patient = Patient.new
      @patient.patient_doctors.build # Инициируем связь с доктором
    end


    def create
      @patient = Patient.new(patient_params)

      if @patient.save
        doctor_ids = patient_params[:doctor_ids]
        doctor_ids.each do |doctor_id|
          next unless doctor_id.present?

          # Убедитесь, что доктор существует перед добавлением связи
          doctor = Doctor.find_by(id: doctor_id)
          if doctor
            @patient.doctors << doctor
          else
            render json: { errors: ["Doctor not found for ID: #{doctor_id}"] }, status: :unprocessable_entity
          end
      end

        render json: @patient, status: :created
      else
        render json: { errors: @patient.errors }, status: :unprocessable_entity
      end
    end

    def edit
      @patient = Patient.find(params[:id])
    end

    def update
      @patient = Patient.find(params[:id])

      if @patient.update(patient_params)
        redirect_to patient_path(@patient), notice: 'Patient was successfully updated.'
      else
        render :edit, status: :unprocessable_entity
      end
    end
    
    def destroy
      @patient = Patient.find(params[:id])

      # Разорвать связи с врачами
      @patient.patient_doctors.destroy_all

      if @patient.destroy
        render json: { message: 'Patient was successfully deleted.' }, status: :ok
      else
        render json: { errors: @patient.errors }, status: :unprocessable_entity
      end
    end

    private

    def patient_params
      # params.require(:patient).permit(:first_name, :last_name, :gender, :middle_name, :birthday)
      params.require(:patient).permit(:first_name, :last_name, :gender, :middle_name, :birthday, doctor_ids: [])

    end

    def calculate_age(birthday)
      today = Date.today
      (today.year - birthday.year) -
        ((today.month < birthday.month) ||
        (today.month == birthday.month && today.day < birthday.day)) ? 1 : 0
    end

    def parse_full_name(full_name)
      names = full_name.split(' ')
      first_name = names.first&.strip
      last_name = names.last&.strip
      middle_name = names[1..-2].map(&:strip).join(' ').presence

      [first_name, middle_name, last_name]
    end
  end


