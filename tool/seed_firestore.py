#!/usr/bin/env python3
"""Remplit Firestore avec les donnees de demonstration de MIAGED.

  - les deux utilisateurs de test (user1 / user2) ;
  - un catalogue de vetements illustre par de vraies photos de vetements.

Les images ne sont pas referencees par une URL externe : elles sont
normalisees (carre, fond blanc, JPEG) puis encodees en data URI base64 et
stockees dans le document, exactement comme le fait l'application pour les
vetements ajoutes via US#6. Le catalogue reste donc affichable hors ligne et
ne depend d'aucun hebergeur tiers.

Les regles de securite du projet etant ouvertes (voir firestore.rules),
l'API REST suffit : aucune authentification n'est necessaire.

Usage : python tool/seed_firestore.py
"""

from __future__ import annotations

import base64
import io
import json
import os
import sys
import urllib.error
import urllib.request

from PIL import Image

PROJECT_ID = "miaged-tp2-emsi"
API_KEY = "AIzaSyCP3efMY1GNezwYDYdC1EWsGUWkmjspxjk"
BASE = (
    f"https://firestore.googleapis.com/v1/projects/{PROJECT_ID}"
    "/databases/(default)/documents"
)

UA = {"User-Agent": "Mozilla/5.0 (compatible; miaged-seed)"}

# Taille et qualite du rendu stocke en base.
CANVAS = 600
QUALITY = 82

DUMMY = "https://cdn.dummyjson.com/product-images"
FAKE = "https://fakestoreapi.com/img"
WIKI = "https://thumb.wikimedia.org/wikipedia/commons/thumb"

# id, titre, categorie, taille, marque, prix, url de la photo source
CATALOGUE = [
    ("chemise-carreaux", "Chemise a carreaux", "Haut", "M", "Uniqlo", 35,
     f"{DUMMY}/mens-shirts/blue-&-black-check-shirt/1.webp"),
    ("chemise-hawaienne", "Chemise hawaienne", "Haut", "L", "Zara", 29,
     f"{DUMMY}/mens-shirts/man-short-sleeve-shirt/1.webp"),
    ("tee-shirt-graphique", "Tee-shirt graphique", "Haut", "M", "H&M", 19,
     f"{DUMMY}/mens-shirts/gigabyte-aorus-men-tshirt/1.webp"),

    ("chino-beige", "Chino beige", "Pantalon", "L", "Dockers", 39,
     f"{WIKI}/3/3e/Chino_pants.jpg/500px-Chino_pants.jpg"),
    ("pantalon-cargo", "Pantalon cargo kaki", "Pantalon", "XL", "Carhartt", 45,
     f"{WIKI}/c/cd/Cargo_pants_001.jpg/500px-Cargo_pants_001.jpg"),

    ("short-cargo", "Short cargo sable", "Short", "L", "Dickies", 25,
     f"{WIKI}/4/45/Cargo_shorts.jpg/500px-Cargo_shorts.jpg"),

    ("robe-fleurie", "Robe longue fleurie", "Robe", "S", "Mango", 69,
     f"{DUMMY}/womens-dresses/black-women's-gown/1.webp"),
    ("robe-pois", "Robe a pois", "Robe", "M", "Naf Naf", 49,
     f"{DUMMY}/womens-dresses/dress-pea/1.webp"),

    ("veste-coton", "Veste en coton beige", "Veste", "L", "Celio", 59,
     f"{FAKE}/71li-ujtlUL._AC_UX679_t.png"),
    ("perfecto", "Perfecto simili cuir", "Veste", "S", "Bershka", 65,
     f"{FAKE}/81XH0e8fefL._AC_UY879_t.png"),
    ("veste-ski", "Veste de ski", "Veste", "M", "Columbia", 89,
     f"{FAKE}/51Y5NI-I5jL._AC_UX679_t.png"),

    ("sneakers-montantes", "Sneakers montantes", "Chaussures", "L", "Nike", 110,
     f"{DUMMY}/mens-shoes/nike-air-jordan-1-red-and-black/1.webp"),
    ("baskets-running", "Baskets running", "Chaussures", "M", "Puma", 75,
     f"{DUMMY}/mens-shoes/puma-future-rider-trainers/1.webp"),

    ("sac-main", "Sac a main structure", "Accessoire", "M", "Prada", 120,
     f"{DUMMY}/womens-bags/prada-women-bag/1.webp"),
    ("sac-a-dos", "Sac a dos blanc", "Accessoire", "M", "Eastpak", 45,
     f"{DUMMY}/womens-bags/white-faux-leather-backpack/1.webp"),
]

# Anciens documents de demonstration a supprimer (images aleatoires).
LEGACY = ["demo-jean", "demo-tshirt", "demo-short", "demo-veste", "demo-robe"]


def fetch(url: str) -> bytes:
    with urllib.request.urlopen(
        urllib.request.Request(url, headers=UA), timeout=60
    ) as response:
        return response.read()


def to_data_uri(raw: bytes) -> str:
    """Normalise une photo : carre, fond blanc, JPEG, puis data URI base64.

    Les photos produit sont des detourages a fond transparent : elles sont
    aplaties sur du blanc pour que toutes les vignettes se ressemblent.
    """
    source = Image.open(io.BytesIO(raw))
    source = source.convert("RGBA")
    source.thumbnail((CANVAS, CANVAS), Image.LANCZOS)

    canvas = Image.new("RGBA", (CANVAS, CANVAS), (255, 255, 255, 255))
    canvas.paste(
        source,
        ((CANVAS - source.width) // 2, (CANVAS - source.height) // 2),
        source,
    )

    buffer = io.BytesIO()
    canvas.convert("RGB").save(buffer, "JPEG", quality=QUALITY, optimize=True)
    encoded = base64.b64encode(buffer.getvalue()).decode("ascii")
    return f"data:image/jpeg;base64,{encoded}"


def write_doc(collection: str, doc_id: str, fields: dict) -> bool:
    url = f"{BASE}/{collection}/{doc_id}?key={API_KEY}"
    body = json.dumps({"fields": fields}).encode("utf-8")
    request = urllib.request.Request(
        url, data=body, method="PATCH",
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=90) as response:
            ok = response.status == 200
    except urllib.error.HTTPError as error:
        print(f"  FAIL {collection}/{doc_id} (HTTP {error.code})")
        print(f"       {error.read().decode('utf-8', 'replace')[:300]}")
        return False
    except OSError as error:
        print(f"  FAIL {collection}/{doc_id} ({error})")
        return False

    print(f"  OK   {collection}/{doc_id}")
    return ok


def delete_doc(collection: str, doc_id: str) -> None:
    url = f"{BASE}/{collection}/{doc_id}?key={API_KEY}"
    request = urllib.request.Request(url, method="DELETE")
    try:
        urllib.request.urlopen(request, timeout=60)
        print(f"  SUPPR {collection}/{doc_id}")
    except Exception:
        pass  # Le document n'existait pas : rien a faire.


def s(value: str) -> dict:
    return {"stringValue": value}


def n(value) -> dict:
    return {"doubleValue": float(value)}


def main() -> int:
    failures = 0

    print("Utilisateurs de test")
    failures += not write_doc("users", "user1", {
        "login": s("user1"), "password": s("password1"),
        "birthday": s("12/12/1993"), "address": s("Promenade des anglais"),
        "postalCode": s("06000"), "city": s("Nice"),
    })
    failures += not write_doc("users", "user2", {
        "login": s("user2"), "password": s("password2"),
        "birthday": s("05/08/1999"), "address": s("Boulevard Zerktouni"),
        "postalCode": s("20250"), "city": s("Casablanca"),
    })

    print("Nettoyage de l ancien catalogue")
    for doc_id in LEGACY:
        delete_doc("clothes", doc_id)

    print("Catalogue de vetements")
    for doc_id, title, category, size, brand, price, url in CATALOGUE:
        try:
            image = to_data_uri(fetch(url))
        except Exception as error:
            print(f"  FAIL {doc_id} : image indisponible ({error})")
            failures += 1
            continue

        weight = len(image) / 1024
        if weight > 900:
            print(f"  FAIL {doc_id} : image trop lourde ({weight:.0f} Ko)")
            failures += 1
            continue

        ok = write_doc("clothes", doc_id, {
            "title": s(title), "category": s(category), "size": s(size),
            "brand": s(brand), "price": n(price), "imageUrl": s(image),
        })
        if ok:
            print(f"       {weight:.0f} Ko d image")
        failures += not ok

    print("Termine." if not failures else f"Termine avec {failures} echec(s).")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
