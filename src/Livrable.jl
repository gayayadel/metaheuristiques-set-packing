using JuMP, GLPK
using LinearAlgebra
using StatsBase

include("loadSPP.jl")
include("setSPP.jl")
include("getfname.jl")
include("constructheuristic.jl")
include("localSearch.jl")
include("GRASP.jl")
include("variante.jl")
include("Tabu.jl")

# =========================================================================== #

# Loading a SPP instance
println("\nLoading...")
fname = "data/pb_100rnd0100.dat"
C, A = loadSPP(fname)
@show C
@show A

# Appeler la fonction heuristique pour générer une solution réalisable x0
println("Construire une solution realisable...")
x0 = construct_heuristic(C, A)
println(" solution initiale x0 = ", x0)
# Calculer la valeur de l'objectif pour x0
z0 = dot(C, x0)  # z0 = 
println(" valeur de la fonction objectif pour la solution initiale z0 = ", z0)


# Appliquer la recherche locale pour améliorer la solution
# Mesurer le temps d'exécution de la recherche locale
elapsed_time = @elapsed begin
    x_opt, z_opt = local_search(x0, C, A)
end

# Afficher les résultats
println("Optimized solution x_opt = ", x_opt)
println("Optimized value z_opt = ", z_opt)
println("Temps d'exécution : $elapsed_time secondes")


# Paramètres pour GRASP

alpha= 0.9

# Exécution de GRASP
println("\nRunning GRASP...")
x, z = GRASP(C, A, alpha)
println("meilleure sol = ", x)
println("meilleure val = ", z)




println("\nRunning ReactiveGRASP...")
# Appeler la fonction Reactive GRASP
max_iterations = 30
alpha_values = [0.1, 0.5, 0.9]
Nalpha = 3
best_solution, best_value, zWorst, mean_value = ReactiveGRASP(C, A, max_iterations, alpha_values, Nalpha)

# Afficher les résultats
println("Meilleure solution trouvée : ", best_solution)
println("Valeur de la meilleure solution : ", best_value)
println("Valeur de la pire solution (zWorst) : $zWorst")
println("Moyenne entre meilleure et pire valeur : $mean_value")

println("\nRunning Tabusearch...")
tabu_size = 7
max_iter = 100
max_local_iter = 100
x_best, z_best = tabu_search(x0, C, A, max_iter, tabu_size, max_local_iter)
println("Meilleur solution trouvée avec la recherche tabou : ", x_best)
println("Meilleur valeur trouvée avec la recherche tabou est : ", z_best)



# Solving a SPP instance with GLPK
println("\nSolving...")
solverSelected = GLPK.Optimizer
spp = setSPP(C, A)
set_optimizer(spp, solverSelected)
MOI.set(spp, MOI.TimeLimitSec(), 60.0)  # Limite de temps en secondes

optimize!(spp)

# Vérifier si une solution a été trouvée dans le temps imparti
if termination_status(spp) == MOI.TIME_LIMIT
    println("Le temps imparti de 60 secondes est dépassé. La solution n'a pas été trouvée dans le délai.")
else
    println("z = ", objective_value(spp))
    print("x = "); println(value.(spp[:x]))
end

# =========================================================================== #

# Collecting the names of instances to solve
println("\nCollecting...")
target = "data"
fnames = getfname(target)

println("\nThat's all folks !")
