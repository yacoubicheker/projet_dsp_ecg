# ================================================
# MODULE : Détection d'anomalie ECG
#
# Fonctions :
#   detecter_anomalies_stat(signal)     → indices anomalies
#   detecter_pics_R(signal, fs)         → indices pics R
#   calculer_bpm(pics_R, fs)            → bpm, intervalles
#   classifier_anomalie(bpm, interv)    → liste anomalies
# ================================================

using Statistics

# ────────────────────────────────────────────────
# Détection statistique — règle 3-sigma
# ────────────────────────────────────────────────
function detecter_anomalies_stat(signal::Vector{Float64})

    println("\n🔍 Détection statistique (règle 3-sigma)...")

    moy         = mean(signal)
    sigma       = std(signal)
    seuil_haut  = moy + 3 * sigma
    seuil_bas   = moy - 3 * sigma

    idx = findall(x -> x > seuil_haut || x < seuil_bas, signal)

    println("   Moyenne    : $(round(moy,        digits=4))")
    println("   Écart-type : $(round(sigma,       digits=4))")
    println("   Seuil haut : $(round(seuil_haut, digits=4))")
    println("   Seuil bas  : $(round(seuil_bas,  digits=4))")
    println("   Points anormaux : $(length(idx))")

    return idx, moy, sigma, seuil_haut, seuil_bas
end

# ────────────────────────────────────────────────
# Détection des pics R (battements cardiaques)
# ────────────────────────────────────────────────
function detecter_pics_R(signal::Vector{Float64}, fs::Float64)

    println("\n Détection des pics R...")

    moy    = mean(signal)
    sigma  = std(signal)
    seuil  = moy + 2 * sigma

    pics_R = Int[]
    dist_min = max(1, Int(floor(fs * 0.05)))  # distance min entre pics

    i = 2
    while i < length(signal)
        if signal[i] > seuil && signal[i] > signal[i-1] && signal[i] > signal[i+1]
            push!(pics_R, i)
            i += dist_min
        else
            i += 1
        end
    end

    println(" $(length(pics_R)) battements détectés")
    return pics_R
end

# ────────────────────────────────────────────────
# Calculer BPM depuis intervalles R-R
# ────────────────────────────────────────────────
function calculer_bpm(pics_R::Vector{Int}, fs::Float64)

    if length(pics_R) < 2
        println("   ⚠️  Pas assez de battements pour calculer BPM")
        return 0.0, Float64[]
    end

    intervalles = diff(pics_R) ./ fs        # secondes
    bpm_moyen   = 60.0 / mean(intervalles)

    println("   BPM moyen          : $(round(bpm_moyen, digits=1))")
    println("   Intervalle R-R moy : $(round(mean(intervalles)*1000, digits=1)) ms")
    println("   Variabilité R-R    : $(round(std(intervalles)*1000,  digits=1)) ms")

    return round(bpm_moyen, digits=1), intervalles
end

# ────────────────────────────────────────────────
# Classifier le type d'anomalie
# ────────────────────────────────────────────────
function classifier_anomalie(bpm::Float64, intervalles::Vector{Float64},
                              idx_anomalies::Vector{Int})

    println("\n Classification des anomalies...")

    anomalies = String[]

    # BPM
    if bpm > 0
        if bpm < 60.0
            push!(anomalies, "BRADYCARDIE — BPM trop bas : $(bpm) bpm (< 60)")
        elseif bpm > 100.0
            push!(anomalies, "TACHYCARDIE — BPM trop élevé : $(bpm) bpm (> 100)")
        end
    end

    # Variabilité R-R → arythmie
    if length(intervalles) >= 2
        variabilite = std(intervalles)
        if variabilite > 0.05
            push!(anomalies, "ARYTHMIE — variabilité R-R élevée : $(round(variabilite*1000, digits=1)) ms")
        end
    end

    # Points hors seuil
    if length(idx_anomalies) > 0
        push!(anomalies, "SIGNAL ANORMAL — $(length(idx_anomalies)) point(s) hors seuil 3-sigma")
    end

    if isempty(anomalies)
        println("    Aucune anomalie détectée")
    else
        println("    $(length(anomalies)) anomalie(s) classifiée(s)")
    end

    return anomalies
end
