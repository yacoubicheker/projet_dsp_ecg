# ================================================
# MODULE : Filtrage du signal
# Fonction : filtrer_signal(signal, k)
# Retourne : signal filtré par moyenne glissante
# ================================================

using Statistics

function filtrer_signal(signal::Vector{Float64}, k::Int=2)

    println("\n Filtrage du signal (fenêtre = $(2k+1) points)...")

    N             = length(signal)
    signal_filtre = copy(signal)

    for i in (k+1):(N-k)
        signal_filtre[i] = mean(signal[i-k : i+k])
    end

    println("   Signal filtré")
    println("   Nouvelle moyenne   : $(round(mean(signal_filtre), digits=4))")
    println("   Nouvel écart-type  : $(round(std(signal_filtre),  digits=4))")

    return signal_filtre
end
