# Fonction pour évaluer la valeur objective
function calculate_objective_value(x::Vector{Int}, C::Vector{Int})
    return sum(x[i] * C[i] for i in 1:length(x))
end

# Fonction pour vérifier la faisabilité d'une solution
function is_feasible(A::Matrix{Int}, x::Vector{Int})
    return all(sum(A[i, j] * x[j] for j in 1:size(A, 2)) <= 1 for i in 1:size(A, 1))
end

# Fonction de recherche locale avec 1-2 exchange
function local_search(x0::Vector{Int}, C::Vector{Int}, A::Matrix{Int}; max_iter::Int=100)
    x_opt = copy(x0)
    z_opt = calculate_objective_value(x_opt, C)  # Calculer la valeur objective initiale

    println("Début de la recherche locale (1-2 exchange)...")

    for iter in 1:max_iter
        improved = false

        # Parcourir les indices pour les échanges 1-2
        for i in 1:length(x_opt)
            if x_opt[i] == 1  # L'élément i est dans la solution
                for j in 1:length(x_opt)
                    if j != i && x_opt[j] == 0  # L'élément j est hors solution
                        for k in j+1:length(x_opt)
                            if k != i && x_opt[k] == 0  # L'élément k est également hors solution
                                # Créer une nouvelle solution en appliquant le 1-2 exchange
                                x_new = copy(x_opt)
                                x_new[i] = 0  # Retirer l'élément i
                                x_new[j] = 1  # Ajouter l'élément j
                                x_new[k] = 1  # Ajouter l'élément k

                                # Vérifier la faisabilité de la solution générée
                                if is_feasible(A, x_new)
                                    z_new = calculate_objective_value(x_new, C)  # Nouvelle valeur objective

                                    # Mise à jour si la solution est meilleure
                                    if z_new > z_opt
                                        x_opt = x_new
                                        z_opt = z_new
                                        improved = true
                                        println("Amélioration trouvée avec 1-2 exchange : z_new = ", z_new, " à l'itération ", iter)
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end

        # Sortir si aucune amélioration n'a été trouvée
        if !improved
            println("Recherche locale terminée, aucune amélioration supplémentaire.")
            break
        end
    end
    
    return x_opt, z_opt
end