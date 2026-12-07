# Fonction pour vérifier la faisabilité d'une solution
function is_feasible(A::Matrix{Int}, x::Vector{Int})
    return all(sum(A[i, j] * x[j] for j in 1:size(A, 2)) <= 1 for i in 1:size(A, 1))
end

# Fonction pour évaluer une solution (fonction objectif)
function evaluate_solution(C::Vector{Int64}, x::Vector{Int64})
    return sum(C[i] * x[i] for i in 1:length(x))
end

# Fonction de recherche locale avec critère d'arrêt
function local_search2(x::Vector{Int64}, C::Vector{Int64}, A::Matrix{Int64}, max_local_iter::Int64 = 100)
    current_solution = copy(x)
    current_value = evaluate_solution(C, current_solution)
    
    iteration = 0
    improvement = true
    
    while improvement && iteration < max_local_iter
        best_neighbor = nothing
        best_value = current_value
        
        # Générer tous les voisins possibles (en inversant chaque bit de x)
        for i in 1:length(x)
            neighbor = copy(current_solution)
            neighbor[i] = 1 - neighbor[i]
            
            if is_feasible(A, neighbor)
                neighbor_value = evaluate_solution(C, neighbor)
                
                if neighbor_value > best_value
                    best_value = neighbor_value
                    best_neighbor = neighbor
                end
            end
        end
        
        if best_neighbor != nothing
            current_solution = best_neighbor
            current_value = best_value
            improvement = true  # Amélioration trouvée, continuer
        else
            improvement = false  # Plus d'amélioration trouvée, arrêter
        end
        
        iteration += 1
    end
    
    return current_solution, current_value
end

# Fonction pour générer les voisins d'une solution avec recherche locale (avec critère d'arrêt)
function generate_neighbors_with_local_search(x::Vector{Int64}, C::Vector{Int64}, A::Matrix{Int64}, max_local_iter::Int64)
    neighbors = []
    
    # Générer les voisins en inversant chaque bit de la solution
    for i in 1:length(x)
        neighbor = copy(x)
        neighbor[i] = 1 - neighbor[i]
        
        # Appliquer la recherche locale sur chaque voisin généré avec un critère d'arrêt
        improved_neighbor, _ = local_search2(neighbor, C, A, max_local_iter)
        
        # Ajouter le voisin amélioré à la liste des voisins
        push!(neighbors, improved_neighbor)
    end
    
    return neighbors
end

# Fonction principale de recherche tabou avec critère d'arrêt pour la recherche locale
function tabu_search(x0::Vector{Int64}, C::Vector{Int64}, A::Matrix{Int64}, max_iter::Int64, tabu_size::Int64, max_local_iter::Int64)
    n = length(C)
    
    # Initialisation de la solution
    x_current = copy(x0)  # Solution initiale
    best_solution = copy(x_current)
    best_value = evaluate_solution(C, best_solution)
    
    # Liste tabou
    tabu_list = Vector{Vector{Int64}}()  
    
    for iter in 1:max_iter
        # Générer les voisins avec la recherche locale
        neighbors = generate_neighbors_with_local_search(x_current, C, A, max_local_iter)
        
        best_neighbor = nothing
        best_neighbor_value = -Inf
        for neighbor in neighbors
            if !(neighbor in tabu_list) && is_feasible(A, neighbor)
                neighbor_value = evaluate_solution(C, neighbor)
                if neighbor_value > best_neighbor_value
                    best_neighbor = neighbor
                    best_neighbor_value = neighbor_value
                end
            end
        end
        
        # Mise à jour de la solution courante si un voisin valide a été trouvé
        if best_neighbor != nothing
            x_current = best_neighbor
            if best_neighbor_value > best_value
                best_solution = best_neighbor
                best_value = best_neighbor_value
            end
            
            # Mise à jour de la liste tabou
            push!(tabu_list, best_neighbor)
            if length(tabu_list) > tabu_size
                popfirst!(tabu_list)  # Retirer l'élément le plus ancien
            end
        end
    end
    
    return best_solution, best_value
end
