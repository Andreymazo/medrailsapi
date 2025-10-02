class Patient < ApplicationRecord
  has_many :patient_doctors
  has_many :doctors, through: :patient_doctors

  def self.ransackable_attributes(auth_object = nil)
    [
      "birthday",
      "created_at",
      "first_name",
      "gender",
      "height",
      "id",
      "last_name",
      "middle_name",
      "updated_at",
      "weight",
      "full_name", # Добавьте это, если хотите индексировать полное имя
      "age"
    ]
  end

  def full_name
    [first_name, middle_name, last_name, ].compact.join(' ')
  end

  scope :by_full_name_cont, ->(query) {
    ransack(full_name_cont: query).result(distinct: true)
  }


  def self.ransackable_aggregations(auth_object = nil)
      super.merge({
        age: Arel::Nodes::SqlLiteral.new('EXTRACT(YEAR FROM CURRENT_DATE - birthday)')
      })
  end

  ransacker :full_name do |parent|
    Arel::Nodes::Concat.new(
      parent.table[:first_name],
      ' ',
      parent.table[:last_name],
      ' ',
      Arel::Nodes::Coalesce.new(parent.table[:middle_name], '')
    )
  end

  def age
    return unless birthday.present?

    today = Date.today
    birthday_date = birthday.to_date

    if (today - birthday_date).to_i >= 0
      today.year - birthday_date.year
    else
      (today.next_year - birthday_date).to_i - 1
    end
  end

  # Добавьте метод для получения диапазона возраста, если он передан в params[:q]
  def self.within_age_range(start_age:, end_age:)
    ransack(age_gteq: start_age, age_lteq: end_age).result(distinct: true)
  end

end
