# Analyse DSP du signal ECG — Détection d’Arythmie Cardiaque

Projet Julia pour l’analyse d’un signal ECG et la détection d’anomalies cardiaques par traitement du signal.

## Description

Ce projet lit un signal ECG depuis un fichier CSV, le filtre, calcule la densité spectrale de puissance (DSP) par la méthode de Welch, détecte les pics R pour calculer la fréquence cardiaque (BPM), et identifie les anomalies statistiques.

## Fonctionnalités

- Lecture du signal ECG depuis `data/ecg_signal.csv`
- Filtrage par moyenne mobile pour réduire le bruit
- Calcul de la DSP `Sxx(f)` et spectre FFT
- Détection des pics fréquentiels dominants
- Détection des points hors seuil avec la règle des 3 sigma
- Détection des pics R pour le calcul des intervalles R-R et du BPM
- Classification simple des anomalies : bradycardie, tachycardie, arythmie, signal anormal
- Génération d’un rapport texte dans `results/rapport_final.txt`
- Génération d’une image de visualisation `results/dsp_ecg_analyse.png`

## Structure du projet

- `main.jl` : script principal qui orchestre l’analyse
- `src/lecture_signal.jl` : lecture du CSV
- `src/filtrage.jl` : filtrage du signal ECG
- `src/calcul_dsp.jl` : calcul DSP et FFT
- `src/detection_anomalie.jl` : détection des anomalies et des pics R
- `src/rapport.jl` : génération du rapport texte
- `src/visualisation.jl` : création d’une image PNG récapitulative
- `data/ecg_signal.csv` : données ECG d’entrée
- `results/` : résultats générés par l’analyse


## Licence

Ce projet est libre d’utilisation pour apprentissage et démonstration.