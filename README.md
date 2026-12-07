# Métaheuristiques pour le Set Packing Problem (SPP)

Implémentation en **Julia** de plusieurs méthodes de résolution approchée du **Set Packing Problem** :

$$\max \sum_{j} c_j x_j \quad \text{s.c.} \quad \sum_{j : i \in S_j} x_j \le 1 \;\; \forall i, \qquad x_j \in \{0,1\}$$

## Méthodes implémentées

| Méthode | Fichier |
|---------|---------|
| Heuristique de construction gloutonne | `src/constructheuristic.jl` |
| Recherche locale (amélioration) | `src/localSearch.jl` |
| GRASP | `src/GRASP.jl` |
| Variante de GRASP | `src/variante.jl` |
| Recherche tabou | `src/Tabu.jl` |
| Campagne d'expérimentations | `src/experiment.jl` |

Les résultats sont comparés à la solution exacte obtenue avec **JuMP + GLPK**.

## Structure

```
src/        # code Julia (point d'entrée : Livrable.jl)
data/       # instances (didactic + pb_100rnd0100 … pb_100rnd1000)
res/        # résultats sur les instances
rapport/    # rapport détaillé
```

## Utilisation

```julia
# Depuis la racine du dépôt, dans le REPL Julia
using Pkg; Pkg.add(["JuMP", "GLPK", "StatsBase"])
include("src/Livrable.jl")
```

L'instance traitée se change dans `src/Livrable.jl` (variable `fname`).

## Auteurs

- Gaya Yadel
- Melyssa Ben Hamoudi

*Master Informatique — Nantes Université, 2024-2025.*
