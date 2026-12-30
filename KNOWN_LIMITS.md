# Veera Fit v1.0 — Known Limits
- Offline food database contains **1,190 verified Indian/Tamil foods** (zero fabricated entries). Use the built-in **Open Food Facts (ODbL 1.0)** or **USDA FoodData Central (CC0)** live search to reach 4,000+ real foods online.
- Local Flutter SDK is not run inside the packaging VM; builds run on GitHub Actions (`.github/workflows/build.yml`).
- Distance and pace are stride-based estimates (not GPS).
- Uses `shared_preferences` for offline storage; migrate to `sqflite`/`drift` if logs grow very large.
- For Play Store publishing, configure your own private release keystore in GitHub Secrets.
