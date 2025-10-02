
#  class PatientSerializer < ActiveModel::Serializer
#      attributes :id, :first_name, :last_name, :middle_name, :gender, :age, :full_name

#     def full_name
#        object.ransacker_value(:full_name)
#     end


#     #  def full_name
#     # "#{object.first_name} #{object.last_name}"
#     #   end
#      def age
#        (Date.current - object.birthday.to_date).to_i / 365
#      end
#    end

class PatientSerializer < ActiveModel::Serializer
  attributes :id, :first_name, :last_name, :middle_name, :gender, :age, :full_name

  def full_name
    object.full_name
  end

  # def age
  #   (Date.current - object.birthday.to_date).to_i / 365
  # end
  def age
    object.age
  end

  # Если вам нужно передать start_age и end_age в сериалайзер:
  # добавьте параметр в конструктор сериализатора
  def initialize(patient, options = {})
    super
    @start_age = options[:start_age]
    @end_age   = options[:end_age]
  end

  # Используйте start_age и end_age для фильтрации пациентов, если это необходимо
  def patients_within_age_range
    Patient.within_age_range(start_age: @start_age, end_age: @end_age)
  end

end
