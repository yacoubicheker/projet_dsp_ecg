# ================================================
# MODULE : Visualisation — génération image PNG
# Fonction : generer_image(...)
# Output   : results/dsp_ecg_analyse.png
# 100% Julia — backend GR (headless PNG)
# ================================================

using Plots
using Statistics

gr()

function generer_image(
    temps         :: Vector{Float64},
    signal        :: Vector{Float64},
    signal_filtre :: Vector{Float64},
    fs            :: Float64,
    freqs_dsp     :: Vector{Float64},
    db_dsp        :: Vector{Float64},
    freqs_fft     :: Vector{Float64},
    db_fft        :: Vector{Float64},
    pics_R        :: Vector{Int},
    intervalles   :: Vector{Float64},
    idx_anomalies :: Vector{Int},
    anomalies     :: Vector{String},
    bpm           :: Float64,
    moy           :: Float64,
    sigma         :: Float64,
    seuil_haut    :: Float64,
    seuil_bas     :: Float64
)

    println("\n Génération de l'image PNG...")
    mkpath("results")

    BG   = :black
    FG   = :white
    CYAN = :cyan
    LIME = :lime
    RED  = :red
    YELL = :yellow
    MAG  = :magenta
    TEAL = :teal
    ORAN = :orange
    BLUE = :steelblue

    # ─────────────────────────────────────────────
    # GRAPHE 1 — Signal temporel x(t)
    # ─────────────────────────────────────────────
    p1 = plot(temps, signal,
        label    = "Signal ECG brut",
        color    = CYAN, lw = 1.2,
        title    = "Signal ECG temporel — x(t)",
        xlabel   = "Temps (s)", ylabel = "Amplitude",
        legend   = :topright,
        titlefontsize    = 10,
        background_color = BG,
        foreground_color = FG
    )
    plot!(p1, temps, signal_filtre,
        label = "Signal filtré",
        color = LIME, lw = 1.5, alpha = 0.85
    )
    hline!(p1, [seuil_haut],
        label     = "Seuil +3σ = $(round(seuil_haut, digits=2))",
        color     = RED, lw = 1, linestyle = :dash
    )
    hline!(p1, [seuil_bas],
        label     = "Seuil -3σ = $(round(seuil_bas, digits=2))",
        color     = RED, lw = 1, linestyle = :dash
    )
    if !isempty(idx_anomalies)
        scatter!(p1, temps[idx_anomalies], signal[idx_anomalies],
            label  = "Anomalies ($(length(idx_anomalies)))",
            color  = RED, ms = 6, marker = :circle
        )
    end
    if !isempty(pics_R)
        scatter!(p1, temps[pics_R], signal_filtre[pics_R],
            label  = "Pics R ($(length(pics_R)))",
            color  = YELL, ms = 6, marker = :utriangle
        )
    end

    # ─────────────────────────────────────────────
    # GRAPHE 2 — DSP Welch Sxx(f)
    # ─────────────────────────────────────────────
    seuil_db = mean(db_dsp) + 2 * std(db_dsp)

    p2 = plot(freqs_dsp, db_dsp,
        label    = "Sxx(f) Welch",
        color    = MAG, lw = 1.8,
        title    = "DSP Sxx(f) — Méthode Welch\nSxx = lim(1/T)*E[|X(f)|^2]",
        xlabel   = "Fréquence (Hz)", ylabel = "Puissance (dB/Hz)",
        legend   = :topright,
        titlefontsize    = 9,
        background_color = BG,
        foreground_color = FG
    )
    hline!(p2, [seuil_db],
        label     = "Seuil = $(round(seuil_db, digits=1)) dB",
        color     = ORAN, lw = 1, linestyle = :dash
    )

    # ─────────────────────────────────────────────
    # GRAPHE 3 — Spectre FFT |X(f)|
    # ─────────────────────────────────────────────
    p3 = plot(freqs_fft, db_fft,
        label    = "|X(f)| FFT",
        color    = TEAL, lw = 1.2,
        title    = "Spectre FFT — |X(f)|",
        xlabel   = "Fréquence (Hz)", ylabel = "Magnitude (dB)",
        legend   = :topright,
        titlefontsize    = 10,
        background_color = BG,
        foreground_color = FG
    )

    # ─────────────────────────────────────────────
    # GRAPHE 4 — Intervalles R-R
    # ─────────────────────────────────────────────
    p4 = if length(intervalles) >= 2
        rr_ms    = intervalles .* 1000
        moy_rr   = mean(rr_ms)
        sigma_rr = std(rr_ms)

        pb = bar(1:length(rr_ms), rr_ms,
            label    = "Intervalle R-R",
            color    = BLUE, alpha = 0.8,
            title    = "Intervalles R-R (variabilité cardiaque)",
            xlabel   = "Battement #", ylabel = "Intervalle (ms)",
            legend   = :topright,
            titlefontsize    = 9,
            background_color = BG,
            foreground_color = FG
        )
        hline!(pb, [moy_rr],
            label     = "Moy = $(round(moy_rr, digits=1)) ms",
            color     = LIME, lw = 1.5, linestyle = :dash
        )
        hline!(pb, [moy_rr + 2*sigma_rr],
            label     = "Seuil +/-2sigma",
            color     = ORAN, lw = 1, linestyle = :dot
        )
        hline!(pb, [max(0.0, moy_rr - 2*sigma_rr)],
            label     = "",
            color     = ORAN, lw = 1, linestyle = :dot
        )
        pb
    else
        plot(
            title  = "Intervalles R-R\n(pas assez de donnees)",
            background_color = BG, foreground_color = FG,
            legend = false
        )
    end

    # ─────────────────────────────────────────────
    # GRAPHE 5 — Rapport texte / Dashboard
    # ─────────────────────────────────────────────
    statut     = isempty(anomalies) ? "STATUT : NORMAL" : "STATUT : ANOMALIE DETECTEE"
    col_statut = isempty(anomalies) ? LIME : RED

    lignes = [
        ("RAPPORT DSP - ECG",                              :lightblue, 9,  :bold),
        ("",                                               FG,         8,  :normal),
        ("Signal",                                         :lightblue, 8,  :bold),
        ("  Points  : $(length(signal))",                  FG,         8,  :normal),
        ("  Duree   : $(round(temps[end], digits=3)) s",   FG,         8,  :normal),
        ("  Freq ech: $(round(fs, digits=1)) Hz",          FG,         8,  :normal),
        ("",                                               FG,         8,  :normal),
        ("Statistiques",                                   :lightblue, 8,  :bold),
        ("  Moyenne   : $(round(moy, digits=3))",          FG,         8,  :normal),
        ("  Sigma     : $(round(sigma, digits=3))",        FG,         8,  :normal),
        ("  Seuil+3s  : $(round(seuil_haut, digits=3))",  RED,        8,  :normal),
        ("",                                               FG,         8,  :normal),
        ("Cardiaque",                                      :lightblue, 8,  :bold),
        ("  Pics R  : $(length(pics_R))",                  FG,         8,  :normal),
        ("  BPM     : $(bpm)",                             YELL,       8,  :normal),
        ("",                                               FG,         8,  :normal),
        ("Anomalies",                                      :lightblue, 8,  :bold),
        ("  Hors seuil : $(length(idx_anomalies))",        col_statut, 8,  :normal),
        ("",                                               FG,         8,  :normal),
        (statut,                                           col_statut, 9,  :bold),
    ]

    p5 = plot(
        xlims  = (0, 1), ylims = (0, 1),
        title  = "Rapport Final",
        titlefontsize    = 10,
        background_color = BG,
        foreground_color = FG,
        axis   = false, grid = false, legend = false
    )
    for (k, (txt, col, sz, wt)) in enumerate(lignes)
        annotate!(p5, 0.05, 1.0 - k * 0.048,
            text(txt, col, :left, sz))
    end

    # ─────────────────────────────────────────────
    # ASSEMBLAGE FINAL
    # ─────────────────────────────────────────────
    fig = plot(
        p1, p2, p3, p4, p5,
        layout     = @layout([A{0.35h}; B C; D E]),
        size       = (1200, 900),
        plot_title = "Analyse DSP - Signal ECG | Detection Anomalie Cardiaque",
        plot_titlefontsize = 12,
        background_color   = BG,
        foreground_color   = FG
    )

    savefig(fig, "results/dsp_ecg_analyse.png")
    println(" Image PNG sauvegardée : results/dsp_ecg_analyse.png")
end
