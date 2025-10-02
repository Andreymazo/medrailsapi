class DoctorSerializer < ActiveModel::Serializer
  attributes :id, :first_name, :last_name, :middle_name


  def age
    (Date.current - object.birthday.to_date).to_i / 365
  end
end