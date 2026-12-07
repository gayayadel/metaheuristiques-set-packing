function ReactiveGRASP(C::Vector{Int}, A::Matrix{Int}, max_iterations::Int, alpha_values::Vector{Float64}, Nalpha::Int)
    m = length(alpha_values)  # Nombre de valeurs discrètes pour alpha
    pk = ones(Float64, m) / m  # Probabilités initiales : uniformes
    zAvg = zeros(Float64, m)  # Moyennes des solutions obtenues avec chaque alpha
    count_alpha = zeros(Int, m)  # Nombre de fois où chaque alpha a été utilisé

    best_solution = nothing
    best_value = -Inf
    zBest = -Inf
    zWorst = Inf

    for iter in 1:max_iterations
        println("Itération $iter")
        # Sélection d'une valeur de alpha selon les probabilités pk
        selected_alpha_index = sample(1:m, Weights(pk))  # Tirage pondéré
        alphaa = alpha_values[selected_alpha_index]
        
        # Exécution de GRASP avec le alpha sélectionné
        x, value = GRASP(C, A, alphaa)

        # Mise à jour des statistiques
        zAvg[selected_alpha_index] += value
        count_alpha[selected_alpha_index] += 1

        # Mise à jour des solutions extrêmes
        if value > best_value
            best_solution = copy(x)
            best_value = value
        end
        zBest = max(zBest, value)
        zWorst = min(zWorst, value)

        # Mise à jour des probabilités tous les Nalpha itérations
        if iter % Nalpha == 0 && zBest != zWorst
            println("Mise à jour des probabilités après $iter itérations")
            for k in 1:m
                if count_alpha[k] > 0
                    zAvg[k] /= count_alpha[k]  # Moyenne des solutions obtenues pour alphak
                else
                    zAvg[k] = zWorst  # Cas où alphak n'a pas été utilisé
                end
            end

            # Calcul des nouvelles probabilités pk
            if zBest != zWorst
                qk = (zAvg .- zWorst) ./ (zBest - zWorst)
                if sum(qk) > 0
                    pk = qk / sum(qk)
                else
                    pk .= 1.0 / m  # Probabilités uniformes si sum(qk) est nul
                end
            else
                pk .= 1.0 / m  # Probabilités uniformes si zBest == zWorst
            end

            # Réinitialisation des moyennes et des compteurs
            zAvg .= 0
            count_alpha .= 0
        end
    end
    # Calcul final de la moyenne entre la meilleure et la pire solution
    mean_value = (zBest + zWorst) / 2

    return best_solution, best_value, zWorst, mean_value
end
