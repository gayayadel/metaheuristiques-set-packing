function construct_heuristic(C, A)
    n = length(C)  # Nombre de colonnes
    m = size(A, 1)  # Nombre de lignes (contraintes)
    x0 = zeros(Int, n)  # Solution initiale x0 avec des zéros
    row_sums = zeros(Int, m)  # Suivi de la somme des lignes
    
    # Calcul des occurrences pour chaque colonne
    occurrences = zeros(Int, n)
    for j in 1:n
        occurrences[j] = sum(A[:, j])  
    end
    
    # Calcul des ratios
    ratios = [(C[j] / occurrences[j], j) for j in 1:n if occurrences[j] > 0]
    
    # Trier les ratios par ordre décroissant
    sort!(ratios, by=x -> -x[1])  
    
    # Construire la solution réalisable
    for (ratio, j) in ratios
        can_add = true
        for i in 1:m
            if row_sums[i] + A[i, j] > 1  # Vérifie si contrainte est violée
                can_add = false
                break
            end
        end
        
        # Si on peut ajouter la colonne, on la prend
        if can_add
            x0[j] = 1
            for i in 1:m
                row_sums[i] += A[i, j]  # Mettre à jour la somme des lignes
            end
        end
    end
    
    return x0
end
