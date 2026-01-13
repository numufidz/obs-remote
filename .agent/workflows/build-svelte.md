---
description: Build Svelte production dan jalankan secara lokal lewat HTTP
---

Workflow ini digunakan untuk membangun aplikasi Svelte untuk produksi dan menjalankannya secara lokal menggunakan `serve`.

// turbo-all
1. Bangun aplikasi Svelte:
```bash
npm run build
```

2. Jalankan server lokal pada direktori `public`:

**Opsi A: Menggunakan Python (Hemat RAM - Disarankan)**
```bash
cd public
python -m http.server 3000
```

**Opsi B: Menggunakan Node.js/Serve**
```bash
npx serve public
```

