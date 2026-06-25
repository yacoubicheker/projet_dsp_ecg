# ================================================
# MODULE : Génération du rapport final
# Fonction : generer_rapport(...)
# Output   : terminal + results/rapport_final.txt
# ================================================

using Dates
using Statistics

function generer_rapport(
    temps        :: Vector{Float64},
    signal       :: Vector{Float64},
    fs           :: Float64,
    freqs_dsp    :: Vector{Float64},
    Sxx          :: Vector{Float64},
    db_dsp       :: Vector{Float64},
    pics_dsp,
    pics_R       :: Vector{Int},
    bpm          :: Float64,
    intervalles  :: Vector{Float64},
    idx_anomalies:: Vector{Int},
    anomalies    :: Vector{String}
)

    timestamp = Dates.format(now(), "yyyy-mm-dd HH:MM:SS")
    lignes    = String[]

    push!(lignes, "╔══════════════════════════════════════════════╗")
    push!(lignes, "║       RAPPORT ANALYSE DSP — ECG             ║")
    push!(lignes, "║       $timestamp              ║")
    push!(lignes, "╚══════════════════════════════════════════════╝")
    push!(lignes, "")

    push!(lignes, "━━━ SIGNAL ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    push!(lignes, "  Fichier           : data/ecg_signal.csv")
    push!(lignes, "  Points total      : $(length(signal))")
    push!(lignes, "  Durée totale      : $(round(temps[end], digits=4)) s")
    push!(lignes, "  Fréquence éch.    : $(round(fs, digits=1)) Hz")
    push!(lignes, "  Valeur min        : $(round(minimum(signal), digits=4))")
    push!(lignes, "  Valeur max        : $(round(maximum(signal), digits=4))")
    push!(lignes, "  Moyenne           : $(round(mean(signal),    digits=4))")
    push!(lignes, "  Écart-type        : $(round(std(signal),     digits=4))")
    push!(lignes, "")

    push!(lignes, "━━━ ANALYSE CARDIAQUE ━━━━━━━━━━━━━━━━━━━━━━━━")
    push!(lignes, "  Battements (pics R)   : $(length(pics_R))")
    push!(lignes, "  BPM moyen             : $bpm")
    if length(intervalles) >= 2
        push!(lignes, "  Intervalle R-R moy.   : $(round(mean(intervalles)*1000, digits=1)) ms")
        push!(lignes, "  Variabilité R-R       : $(round(std(intervalles)*1000,  digits=1)) ms")
    end
    push!(lignes, "")

    push!(lignes, "━━━ DSP Sxx(f) — MÉTHODE WELCH ━━━━━━━━━━━━━━━")
    push!(lignes, "  Formule : Sxx(f) = lim(T→∞) 1/T · E[|X(f)|²]")
    if isempty(pics_dsp)
        push!(lignes, "  Aucun pic fréquentiel dominant détecté")
    else
        for p in pics_dsp
            push!(lignes, "  → $(p.freq) Hz  |  Puissance = $(p.puissance) dB/Hz")
        end
    end
    push!(lignes, "")

    push!(lignes, "━━━ ANOMALIES ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    push!(lignes, "  Points hors seuil 3-sigma : $(length(idx_anomalies))")
    push!(lignes, "")

    if isempty(anomalies)
        push!(lignes, "  STATUT : NORMAL — aucune anomalie detectee")
    else
        push!(lignes, "  STATUT : ANOMALIE DETECTEE !")
        for a in anomalies
            push!(lignes, "  >> $a")
        end
    end

    push!(lignes, "")
    push!(lignes, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    push!(lignes, "  Visualisation : results/dsp_ecg_analyse.png")
    push!(lignes, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

    # Afficher dans le terminal
    println("\n")
    for l in lignes
        println(l)
    end

    # Sauvegarder dans fichier texte
    mkpath("results")
    open("results/rapport_final.txt", "w") do f
        for l in lignes
            println(f, l)
        end
    end

    println("\n Rapport sauvegardé : results/rapport_final.txt")
end
