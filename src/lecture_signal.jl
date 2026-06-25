# ================================================
# MODULE : Lecture du fichier CSV
# Fonction : lire_csv(chemin)
# Retourne : temps::Vector, signal::Vector
# ================================================

using DelimitedFiles

function lire_csv(chemin::String)

    println(" Lecture du fichier : $chemin")

    if !isfile(chemin)
        println(" Fichier introuvable : $chemin")
        exit(1)
    end

    data   = readdlm(chemin, ',', Float64, skipstart=1)
    temps  = data[:, 1]
    signal = data[:, 2]

    println(" Fichier chargé")
    println("   Nombre de points : $(length(signal))")
    println("   Durée totale     : $(round(temps[end], digits=4)) s")
    println("   Valeur min       : $(round(minimum(signal), digits=4))")
    println("   Valeur max       : $(round(maximum(signal), digits=4))")

    return Vector{Float64}(temps), Vector{Float64}(signal)
end
