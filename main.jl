# ================================================
# MAIN — Projet DSP ECG
# Analyse Densité Spectrale de Puissance
# Détection d'Anomalie Cardiaque
#
# Structure :
#   main.jl
#   src/
#     lecture_signal.jl
#     filtrage.jl
#     calcul_dsp.jl
#     detection_anomalie.jl
#     rapport.jl
#     visualisation.jl
#   data/
#     ecg_signal.csv
#   results/
#     rapport_final.txt
#     dsp_ecg_analyse.png
#
# Lancer : julia main.jl
# ================================================

println("╔══════════════════════════════════════════════╗")
println("║      ANALYSE DSP — SIGNAL ECG               ║")
println("║      Densité Spectrale de Puissance         ║")
println("║      Sxx(f) = lim 1/T · E[|X(f)|²]        ║")
println("╚══════════════════════════════════════════════╝\n")

# ── Charger tous les modules ──────────────────
include("src/lecture_signal.jl")
include("src/filtrage.jl")
include("src/calcul_dsp.jl")
include("src/detection_anomalie.jl")
include("src/rapport.jl")
include("src/visualisation.jl")

# ── 1. Lire le fichier CSV ────────────────────
temps, signal = lire_csv("data/ecg_signal.csv")

# Calculer la fréquence d'échantillonnage
fs = 1.0 / (temps[2] - temps[1])
println("\n   Fréquence échantillonnage : $(round(fs, digits=1)) Hz")

# ── 2. Filtrer le signal ──────────────────────
signal_filtre = filtrer_signal(signal, 2)

# ── 3. Calculer la DSP Sxx(f) — Welch ────────
freqs_dsp, Sxx, db_dsp = calculer_dsp(signal_filtre, fs)

# ── 4. Calculer la FFT ────────────────────────
freqs_fft, db_fft = calculer_fft(signal_filtre, fs)

# ── 5. Trouver les pics DSP ───────────────────
pics_dsp = trouver_pics(freqs_dsp, db_dsp)

# ── 6. Détection statistique (3-sigma) ────────
idx_anomalies, moy, sigma, seuil_haut, seuil_bas =
    detecter_anomalies_stat(signal)

# ── 7. Détecter les pics R ────────────────────
pics_R = detecter_pics_R(signal_filtre, fs)

# ── 8. Calculer BPM ──────────────────────────
bpm, intervalles = calculer_bpm(pics_R, fs)

# ── 9. Classifier les anomalies ──────────────
anomalies = classifier_anomalie(bpm, intervalles, idx_anomalies)

# ── 10. Générer le rapport ────────────────────
generer_rapport(
    temps, signal, fs,
    freqs_dsp, Sxx, db_dsp,
    pics_dsp,
    pics_R, bpm, intervalles,
    idx_anomalies, anomalies
)

# ── 11. Générer l'image PNG ───────────────────
generer_image(
    temps, signal, signal_filtre, fs,
    freqs_dsp, db_dsp,
    freqs_fft, db_fft,
    pics_R, intervalles,
    idx_anomalies, anomalies,
    bpm, moy, sigma, seuil_haut, seuil_bas
)

println("\n╔══════════════════════════════════════════════╗")
println("║   ANALYSE TERMINÉE                          ║")
println("║   >> results/rapport_final.txt             ║")
println("║   >> results/dsp_ecg_analyse.png           ║")
println("╚══════════════════════════════════════════════╝")
