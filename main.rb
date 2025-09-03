require "weighted_randomizer"
require "./Attributes.rb"
require "./Individuals.rb"

individuals = []
numGenerations = 100
knapsackCapacity = 2000
mutationRate = 5
generation = 1

attr1 = Attributes.new(1, 400, 200)
attr2 = Attributes.new(2, 500, 200)
attr3 = Attributes.new(3, 700, 300)
attr4 = Attributes.new(4, 900, 400)
attr5 = Attributes.new(5, 600, 400)

attributes = [attr1, attr2, attr3, attr4, attr5]

def appoint(ind_number, gen_number)
  "X#{ind_number}#{gen_number}"
end

def showAllIndividuals(individuals)
  individuals.compact.each do |ind|
    ind.showIndividual
  end
  puts "\ntotal de indivíduos: #{individuals.compact.length}"
end

def fillGenes(attributes)
  gene = []
  attributes.length.times do
    gene << [true, false].sample
  end
  return gene
end

def generateFirstGeneration(attributes, generation)
  individuals = []
  6.times do |i|
    name = appoint(i+1, generation)
    individuals << Individuals.new(name, attributes, fillGenes(attributes))
  end
  individuals
end

def fitness_function(individuals)
  individuals = individuals.compact
  maxFitness = 0.00
  for ind in individuals
    maxFitness += ind.maxValue
  end
  maxFitness = 1 if maxFitness == 0
  for ind in individuals
    ind.probability = ind.maxValue / maxFitness
  end
end

def selection(individuals)
  selectedInd = []
  pool = individuals.compact.dup
  n = pool.length

  n.times do
    weights = {}
    pool.each { |ind| weights[ind] = ind.probability }
    randomizer = WeightedRandomizer.new(weights)
    chosen = randomizer.sample
    selectedInd << chosen
    pool.delete(chosen)
  end
  return selectedInd
end

def cross_over(individuals, gen_number)
  individuals = individuals.compact
  new_individuals = []
  i = 0
  while i < individuals.length - 1
    parent1 = individuals[i]
    parent2 = individuals[i + 1]

    roulette = rand(parent1.genes.length)

    child1_genes = parent1.genes.dup
    child2_genes = parent2.genes.dup

    child1_genes = parent1.genes[0..roulette] + parent2.genes[(roulette+1)..-1]
    child2_genes = parent2.genes[0..roulette] + parent1.genes[(roulette+1)..-1]


    child1_name = appoint(i + 1, gen_number)
    child2_name = appoint(i + 2, gen_number)

    child1 = Individuals.new(child1_name, parent1.attributes, child1_genes)
    child2 = Individuals.new(child2_name, parent2.attributes, child2_genes)

    new_individuals << child1
    new_individuals << child2

    i += 2
  end
  return new_individuals
end

def mutation(mutationRate, individuals)
  roulette = rand(1..100)
  if roulette <= mutationRate
    changedIndividual = rand(0...individuals.compact.length)
    ind = individuals.compact[changedIndividual]
    changedGene = rand(0...ind.genes.length)
    ind.genes[changedGene] = !ind.genes[changedGene]
    ind.calculateWeightValue

    puts ""
    puts "---------------------------------"
    puts "Ouve Mutação: "
    puts "---------------------------------"
    puts "Indivíduo #{ind.id} teve alteração em seu #{changedGene}° gene"
    print "Genes: ", ind.genes.inspect
    puts ""
  end
  
  fitness_function(individuals)
end

def killIndividuals(individuals, knapsackCapacity)
  aliveIndividuals = individuals.compact.select { |ind| ind.maxWeight <= knapsackCapacity }
  totalSize = individuals.length / 2
  totalSize = [totalSize, aliveIndividuals.length].min
  aliveIndividuals[0...totalSize]
end


while generation <= numGenerations
  if generation == 1
    individuals = generateFirstGeneration(attributes, generation)
    puts "---------------------------------"
    puts "Primeira Geração de indivíduos: "
    puts "---------------------------------"
    showAllIndividuals(individuals)
  else
    puts "\n-------------------------------------------------------"
    puts "Avalia População: "
    puts "-------------------------------------------------------\n"
    fitness_function(individuals)
    individuals = selection(individuals)
    showAllIndividuals(individuals)

    puts "\n-------inicia a #{generation}° geração:----------------\n"
    puts "-------------------------------------------------------"
    puts "Cruza Selecionados: "
    puts "-------------------------------------------------------\n"
    childrens = cross_over(individuals, generation)
    individuals += childrens
    fitness_function(individuals)
    showAllIndividuals(individuals)

    mutation(mutationRate, individuals)

    puts "\n-------------------------------------------------------"
    puts "Avalia Resultantes: "
    puts "-------------------------------------------------------\n"
    individuals = selection(individuals)
    showAllIndividuals(individuals)

    puts "\n-------------------------------------------------------"
    puts "Atualiza população: "
    puts "-------------------------------------------------------\n"
    individuals = killIndividuals(individuals, knapsackCapacity)
    showAllIndividuals(individuals)
  end

  generation += 1
end


bestIndividual = individuals.compact[0]
for ind in individuals.compact
  if bestIndividual.maxValue < ind.maxValue 
    bestIndividual = ind
  end
end

puts "\n-------------------------------------------------------"
puts "O melhor individuo encontrado é: #{bestIndividual.id}"
puts "-------------------------------------------------------\n\n"

bestIndividual.showIndividual
