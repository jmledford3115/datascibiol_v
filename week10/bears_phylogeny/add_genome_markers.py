from pathlib import Path


GENOME_FASTA = Path("split_markers/mitochondrial_genome.fasta")
CYTB_FASTA = Path("split_markers/cytochrome_b.fasta")
TRNA_FASTA = Path("split_markers/trna_thr_pro.fasta")
RRNA12S_FASTA = Path("split_markers/12s_rrna.fasta")

TRNA_START = "GTCTTTGTAGTAT"
TRNA_END = "TATTCCCTG"
CYTB_LENGTH = 1140
RRNA12S_SEARCH_LIMIT = 2600
WRAP = 80


def read_fasta(path: Path) -> list[tuple[str, str]]:
    records: list[tuple[str, str]] = []
    header = None
    seq_lines: list[str] = []

    for line in path.read_text().splitlines():
        if not line:
            continue
        if line.startswith(">"):
            if header is not None:
                records.append((header, "".join(seq_lines)))
            header = line[1:]
            seq_lines = []
        else:
            seq_lines.append(line.strip())

    if header is not None:
        records.append((header, "".join(seq_lines)))

    return records


def write_fasta(path: Path, records: list[tuple[str, str]]) -> None:
    with path.open("w", encoding="ascii") as handle:
        for header, sequence in records:
            handle.write(f">{header}\n")
            for index in range(0, len(sequence), WRAP):
                handle.write(f"{sequence[index:index + WRAP]}\n")


def best_12s_window(genome: str, queries: list[str]) -> str:
    region = genome[:RRNA12S_SEARCH_LIMIT]
    best_score = -1
    best_window = ""

    for query in queries:
        qlen = len(query)
        for start in range(len(region) - qlen + 1):
            window = region[start : start + qlen]
            score = sum(base_a == base_b for base_a, base_b in zip(window, query))
            if score > best_score:
                best_score = score
                best_window = window

    if not best_window:
        raise ValueError("Could not locate 12S rRNA region in genome.")

    return best_window


def extract_trna_region(genome: str) -> tuple[int, str]:
    start = genome.find(TRNA_START)
    if start == -1:
        raise ValueError("Could not locate tRNA-Thr/Pro region in genome.")

    end = genome.find(TRNA_END, start)
    if end == -1:
        raise ValueError("Could not locate tRNA-Thr/Pro region end in genome.")

    end += len(TRNA_END)
    return start, genome[start:end]


def append_unique_records(
    fasta_path: Path, new_records: list[tuple[str, str]], suffix: str
) -> None:
    existing_records = read_fasta(fasta_path)
    existing_accessions = {header.split()[0] for header, _ in existing_records}

    for header, sequence in new_records:
        accession = header.split()[0]
        if accession in existing_accessions:
            continue
        existing_records.append((f"{header} [{suffix}]", sequence))

    write_fasta(fasta_path, existing_records)


def main() -> None:
    genome_records = read_fasta(GENOME_FASTA)
    rrna12s_queries = [sequence for _, sequence in read_fasta(RRNA12S_FASTA)]

    cytb_records: list[tuple[str, str]] = []
    trna_records: list[tuple[str, str]] = []
    rrna12s_records: list[tuple[str, str]] = []

    for header, genome in genome_records:
        trna_start, trna_sequence = extract_trna_region(genome)
        cytb_start = trna_start - CYTB_LENGTH
        if cytb_start < 0:
            raise ValueError(f"Computed cytochrome b start is invalid for {header}.")

        cytb_records.append((header, genome[cytb_start:trna_start]))
        trna_records.append((header, trna_sequence))
        rrna12s_records.append((header, best_12s_window(genome, rrna12s_queries)))

    append_unique_records(
        CYTB_FASTA, cytb_records, "cytochrome b extracted from complete genome"
    )
    append_unique_records(
        TRNA_FASTA, trna_records, "tRNA-Thr/Pro extracted from complete genome"
    )
    append_unique_records(
        RRNA12S_FASTA, rrna12s_records, "12S rRNA extracted from complete genome"
    )


if __name__ == "__main__":
    main()
