# ================================================
# MODULE : Calcul DSP — Sxx(f)
# Méthode : Welch (segments + moyenne)
# Formule  : Sxx(f) = lim 1/T · E[|X(f)|²]
#
# Fonctions :
#   calculer_dsp(signal, fs)   → freqs, Sxx, db
#   calculer_fft(signal, fs)   → freqs, mag_db
#   trouver_pics(freqs, db)    → liste pics
# ================================================

using FFTW
using Statistics

# ────────────────────────────────────────────────
# DSP via méthode Welch
# Correspond exactement à : Sxx(f) = lim 1/T E[|X(f)|²]
# ────────────────────────────────────────────────
function calculer_dsp(signal::Vector{Float64}, fs::Float64)

    println("\n Calcul DSP Sxx(f) — Méthode Welch...")

    N     = length(signal)
    n_seg = min(32, N ÷ 2)     # taille segment
    overlap = n_seg ÷ 2         # 50% chevauchement

    # Fenêtre de Hanning
    fenetre = 0.5 .* (1 .- cos.(2π .* (0:n_seg-1) ./ (n_seg - 1)))

    Sxx_total   = zeros(n_seg ÷ 2 + 1)
    nb_segments = 0
    i = 1

    while i + n_seg - 1 <= N
        seg     = signal[i : i+n_seg-1]
        seg_fen = seg .* fenetre                      # appliquer fenêtre

        X_k     = fft(seg_fen)                        # FFT du segment

        # Sxx_k(f) = (1/T) * |X_k(f)|²
        puissance       = (abs.(X_k[1:n_seg÷2+1]).^2) ./ (fs * sum(fenetre.^2))
        puissance[2:end-1] .*= 2                      # correction symétrie

        Sxx_total   .+= puissance                     # accumulation E[...]
        nb_segments  += 1
        i            += overlap
    end

    # Moyenne → approxime lim T→∞
    Sxx   = Sxx_total ./ nb_segments
    freqs = Vector{Float64}((0:n_seg÷2) .* fs / n_seg)
    db    = 10 .* log10.(max.(Sxx, 1e-12))

    println("  DSP calculée")
    println("   Segments utilisés  : $nb_segments")
    println("   Résolution fréq.   : $(round(fs/n_seg, digits=2)) Hz/bin")

    return freqs, Sxx, db
end

# ────────────────────────────────────────────────
# FFT simple
# ────────────────────────────────────────────────
function calculer_fft(signal::Vector{Float64}, fs::Float64)

    println("\n Calcul FFT...")

    N     = length(signal)
    X     = fft(signal)
    half  = 1:N÷2
    freqs = Vector{Float64}((0:N÷2-1) .* fs / N)
    mag   = abs.(X[half])
    db    = 20 .* log10.(max.(mag, 1e-12))

    println("  FFT calculée ($(N÷2) bins)")

    return freqs, db
end

# ────────────────────────────────────────────────
# Détecter les pics dans le spectre DSP
# ────────────────────────────────────────────────
function trouver_pics(freqs::Vector{Float64}, db::Vector{Float64})

    seuil = mean(db) + 1 * std(db)
    pics  = NamedTuple{(:freq, :puissance), Tuple{Float64, Float64}}[]

    for i in 2:length(db)-1
        if db[i] > seuil && db[i] > db[i-1] && db[i] > db[i+1]
            push!(pics, (
                freq      = round(freqs[i], digits=2),
                puissance = round(db[i],    digits=2)
            ))
        end
    end

    println("   Pics DSP détectés  : $(length(pics))")
    return pics
end
