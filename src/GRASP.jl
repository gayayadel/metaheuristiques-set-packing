function calculate_utilities(C::Vector{Int}, num_elements::Vector, e::Vector{Int})
    n = length(C)
    utilities = zeros(Float64, n)

    for j in 1:n
        if e[j] == 0
            utilities[j] = C[j] / num_elements[j]
        else
            utilities[j] = 0
        end
    end

    return utilities
end

function greedyrandom(C, A, alpha)
    m, n = size(A)
    e = zeros(Int, n)
    x0 = zeros(Int, n)
    num_elements = sum(A .!= 0, dims=1)[:]  # Nombre d'éléments dans chaque colonne

    while any(e .== 0)
        utilities = calculate_utilities(C, num_elements, e)
        if all(utilities .== 0)  # Pas d'éléments utilisables
            break
        end

        utilities2 = [x for x in utilities if x > 0]
        RCLlimit = minimum(utilities2) + alpha * (maximum(utilities2) - minimum(utilities2))
        Rcl = findall(x -> x > RCLlimit || x ≈ RCLlimit, utilities)

        # Sélection pondérée par les utilités dans la RCL
        weights = [utilities[j] for j in Rcl]
        weights /= sum(weights)  
        index = rand(Rcl)
        x0[index] = 1
        e[index] = 1

        # Marquer les conflits
        l = findall(isequal(1), A[:, index])
        for i in l
            elims = findall(isequal(1), A[i, :])
            for j in elims
                if j != index
                    e[j] = 1
                end
            end
        end
    end

    return x0
end

function GRASP(C::Vector{Int}, A::Matrix{Int}, alpha::Float64)
    # Phase constructive : génère une solution initiale
    x0 = greedyrandom(C, A, alpha)
    # Phase de recherche locale : améliore la solution initiale
    x, z = local_search(x0, C, A)  
    # Retourne la meilleure solution et sa valeur
    return x, z
end
