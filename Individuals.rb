require_relative 'Attributes'

class Individuals
  attr_accessor :id, :attributes, :genes, :maxWeight, :maxValue, :probability

  def initialize(id, attributes = [], genes = [])
    @id = id
    @attributes = attributes
    @genes = genes
    calculateWeightValue
    @probability = 0.00
  end

  def calculateWeightValue
    sum_weight = 0
    sum_value = 0
    @attributes.each_with_index do |attribute, i|
      if @genes[i]
        sum_weight += attribute.weight
        sum_value += attribute.value
      end
    end
    @maxWeight = sum_weight
    @maxValue = sum_value
  end

  def showIndividual
    puts "\nIndividual: #{@id}"
    print 'Genes: ', @genes.inspect 
    puts "\nTotal weight: #{@maxWeight}"
    puts "Total fitness: #{@maxValue}"
    puts "Probabilidade: #{@probability}\n"
  end
end