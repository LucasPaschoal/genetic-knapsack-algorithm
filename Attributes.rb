class Attributes
  attr_reader :id, :weight, :value

  def initialize(id, weight, value)
    @id = id
    @weight = weight
    @value = value
  end

  def showAttributes
    puts "id: #{@id}, weight: #{@weight}, value: #{@value}."
  end
end