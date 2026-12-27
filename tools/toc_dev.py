#!/usr/bin/env python3
r"""Genera VeinAndBloomDev.toc en la raíz del repo a partir de VeinAndBloom.toc.

La carpeta del juego `AddOns\VeinAndBloomDev` es un junction a la raíz del repo; este
TOC carga los mismos archivos para convivir con la copia publicada
(`AddOns\VeinAndBloom`). Solo una de las dos debe estar activa a la vez porque
comparten SavedVariables. Vuelve a ejecutarlo si cambia la lista de archivos del TOC.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    out = []
    with open(os.path.join(ROOT, "VeinAndBloom.toc"), encoding="utf-8") as f:
        for line in f.read().splitlines():
            if line.startswith("## Title:"):
                line = "## Title: VeinAndBloom (dev)"
            elif line.startswith("## Version:"):
                line = "## Version: dev"
            elif line.startswith("## IconTexture:"):
                line = line.replace("AddOns\\VeinAndBloom\\", "AddOns\\VeinAndBloomDev\\")
            out.append(line)
    with open(os.path.join(ROOT, "VeinAndBloomDev.toc"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out) + "\n")
    print("Generado VeinAndBloomDev.toc")


if __name__ == "__main__":
    main()
