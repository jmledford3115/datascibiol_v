from pathlib import Path


INPUT_FASTA = Path("bears_sequences.fasta")
OUTPUT_DIR = Path("split_markers")


def marker_from_header(header: str) -> str:
    lowered = header.lower()
    if "complete genome" in lowered:
        return "mitochondrial_genome"
    if "cytochrome b" in lowered or "cyt b" in lowered:
        return "cytochrome_b"
    if "12s ribosomal rna" in lowered or "12s rrna" in lowered:
        return "12s_rrna"
    if "transthyretin" in lowered:
        return "transthyretin_intron1"
    if "interphotoreceptor retinoid binding protein" in lowered or "irbp" in lowered:
        return "irbp"
    if "trna-thr and trna-pro" in lowered or "thr-trna and pro-trna" in lowered:
        return "trna_thr_pro"
    return "unclassified"


def parse_fasta(text: str) -> list[tuple[str, str]]:
    records: list[tuple[str, str]] = []
    header = None
    seq_lines: list[str] = []

    for line in text.splitlines():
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


def wrap_sequence(sequence: str, width: int = 80) -> str:
    return "\n".join(sequence[i : i + width] for i in range(0, len(sequence), width))


def main() -> None:
    records = parse_fasta(INPUT_FASTA.read_text())
    grouped: dict[str, list[tuple[str, str]]] = {}

    for header, sequence in records:
        grouped.setdefault(marker_from_header(header), []).append((header, sequence))

    OUTPUT_DIR.mkdir(exist_ok=True)

    for marker, marker_records in sorted(grouped.items()):
        output_path = OUTPUT_DIR / f"{marker}.fasta"
        with output_path.open("w", encoding="ascii") as handle:
            for header, sequence in marker_records:
                handle.write(f">{header}\n")
                handle.write(f"{wrap_sequence(sequence)}\n")


if __name__ == "__main__":
    main()
