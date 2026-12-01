import csv
import math
import os
import glob
import matplotlib.pyplot as plt


def load_and_compute_stats(csv_path):
    data = {}

    with open(csv_path, mode="r", encoding="utf-8") as f:
        reader = csv.DictReader(f)

        for row in reader:
            threads = int(row["threads"])
            time_sec = float(row["time_seconds"])
            data.setdefault(threads, []).append(time_sec)

    sorted_threads = sorted(data.keys())
    means = []
    stds = []

    for t in sorted_threads:
        times = data[t]
        n = len(times)

        mean_val = sum(times) / n

        if n > 1:
            variance = sum((x - mean_val) ** 2 for x in times) / (n - 1)
            std_val = math.sqrt(variance)
        else:
            std_val = 0.0

        means.append(mean_val)
        stds.append(std_val)

    return sorted_threads, means, stds


def get_plot_info(csv_file):
    filename = os.path.basename(csv_file).replace(".csv", "")

    titles = {
        "philosophes": "Philosophes (POSIX)",
        "producer_consumer": "Producteurs-Consommateurs (POSIX)",
        "reader_writer": "Lecteurs-Écrivains (POSIX)",
        "compare_lock_tas": "Comparaison des performances du verrou TAS",
        "compare_lock_tatas": "Comparaison des performances du verrou TATAS"
    }

    title = titles.get(filename, filename.replace("_", " ").capitalize())

    if "tatas" in filename:
        label = "TATAS"
    elif "tas" in filename:
        label = "TAS"
    elif "btatas" in filename:
        label = "BTATAS"
    else:
        label = "POSIX"

    output_pdf = f"results/{filename}.pdf"
    output_png = f"results/{filename}.png"

    return title, label, output_pdf, output_png


def plot_benchmark(csv_file):
    try:
        threads, means, stds = load_and_compute_stats(csv_file)
    except (ValueError, KeyError, OSError) as error:
        print(f"Erreur lors de la lecture de {csv_file}: {error}")
        return

    if not threads:
        return

    title, label, output_pdf, output_png = get_plot_info(csv_file)

    plt.figure(figsize=(8, 5))

    plt.errorbar(
        threads,
        means,
        yerr=stds,
        fmt="-o",
        capsize=8,
        capthick=1.5,
        elinewidth=1.5,
        markersize=4,
        markerfacecolor="#d62728",
        markeredgecolor="#d62728",
        linewidth=1.5,
        label=label
    )

    plt.xlabel("Nombre total de threads", fontsize=12)
    plt.ylabel("Temps d'exécution (s)", fontsize=12)
    plt.title(title, fontsize=13, fontweight="bold")

    plt.ylim(bottom=0)
    plt.xticks(threads)
    plt.grid(True, linestyle="--", alpha=0.6)
    plt.legend(fontsize=11)
    plt.tight_layout()

    plt.savefig(output_pdf, format="pdf")
    plt.savefig(output_png, format="png", dpi=150)
    plt.close()


def plot_compare_tas_tatas():
    tas_file = "results/compare_lock_tas.csv"
    tatas_file = "results/compare_lock_tatas.csv"

    if not os.path.exists(tas_file) or not os.path.exists(tatas_file):
        print("Impossible de trouver les fichiers CSV TAS et TATAS.")
        return

    threads_tas, means_tas, stds_tas = load_and_compute_stats(tas_file)
    threads_tatas, means_tatas, stds_tatas = load_and_compute_stats(tatas_file)

    plt.figure(figsize=(10, 6))
    offset = 0.12

    plt.errorbar(
        [t - offset for t in threads_tas],
        means_tas,
        yerr=stds_tas,
        fmt="-o",
        capsize=6,
        markersize=6,
        label="TAS"
    )

    plt.errorbar(
        [t + offset for t in threads_tatas],
        means_tatas,
        yerr=stds_tatas,
        fmt="-s",
        capsize=6,
        markersize=6,
        label="TATAS"
    )

    plt.xlabel("Nombre total de threads", fontsize=12)
    plt.ylabel("Temps d'exécution (s)", fontsize=12)
    plt.title("Comparaison des performances TAS et TATAS", fontsize=13, fontweight="bold")

    plt.ylim(bottom=0)
    plt.xticks(sorted(set(threads_tas + threads_tatas)))
    plt.grid(True, linestyle="--", alpha=0.6)
    plt.legend(fontsize=11)
    plt.tight_layout()

    plt.savefig("results/compare_lock_tas_tatas.pdf", format="pdf")
    plt.savefig("results/compare_lock_tas_tatas.png", format="png", dpi=150)
    plt.close()
    print("Graphique comparatif TAS / TATAS généré.")


def plot_problem_comparison(problem_prefix, problem_title):
    variants = [
        ("POSIX", f"results/{problem_prefix}.csv", "-o", -0.2),
        ("TAS", f"results/{problem_prefix}_tas.csv", "-s", 0.0),
        ("TATAS", f"results/{problem_prefix}_tatas.csv", "-^", 0.2),
    ]

    plt.figure(figsize=(10, 6))
    all_threads = set()
    plotted = 0

    for label, csv_path, fmt, offset in variants:
        if not os.path.exists(csv_path):
            print(f"Fichier manquant ignoré : {csv_path}")
            continue

        threads, means, stds = load_and_compute_stats(csv_path)
        if not threads:
            continue

        all_threads.update(threads)
        plt.errorbar(
            [t + offset for t in threads],
            means,
            yerr=stds,
            fmt=fmt,
            capsize=5,
            markersize=6,
            linewidth=1.5,
            label=label
        )
        plotted += 1

    if plotted == 0:
        plt.close()
        return

    plt.xlabel("Nombre total de threads", fontsize=12)
    plt.ylabel("Temps d'exécution (s)", fontsize=12)
    plt.title(f"Comparaison POSIX vs TAS vs TATAS — {problem_title}", fontsize=13, fontweight="bold")

    plt.ylim(bottom=0)
    plt.xticks(sorted(all_threads))
    plt.grid(True, linestyle="--", alpha=0.6)
    plt.legend(fontsize=11)
    plt.tight_layout()

    out_pdf = f"results/{problem_prefix}_comparison.pdf"
    out_png = f"results/{problem_prefix}_comparison.png"
    plt.savefig(out_pdf, format="pdf")
    plt.savefig(out_png, format="png", dpi=150)
    plt.close()
    print(f"Graphique comparatif généré : {out_pdf}")


if __name__ == "__main__":
    os.makedirs("results", exist_ok=True)

    csv_files = sorted(glob.glob("results/*.csv"))
    if not csv_files:
        print("Aucun fichier CSV trouvé dans results/.")
    else:
        for csv_file in csv_files:
            plot_benchmark(csv_file)

    plot_compare_tas_tatas()

    # Génération des 3 graphiques comparatifs (POSIX vs TAS vs TATAS)
    problems = [
        ("philosophes", "Philosophes"),
        ("producer_consumer", "Producteurs-Consommateurs"),
        ("reader_writer", "Lecteurs-Écrivains"),
    ]
    for prefix, title in problems:
        plot_problem_comparison(prefix, title)

    print("Génération de tous les graphiques terminée.")