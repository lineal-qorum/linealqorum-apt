# Lineal Qorum APT Repository

Repositorio oficial APT (Debian / Ubuntu) para **Lineal Qorum**.

---

## Instalación para usuarios finales (Debian / Ubuntu)

### 1. Descargar e instalar la clave pública GPG
```bash
curl -fsSL https://lineal-qorum.github.io/linealqorum-apt/public.key \
  | sudo gpg --dearmor -o /usr/share/keyrings/linealqorum.gpg
```

### 2. Agregar el repositorio a las fuentes de APT
```bash
echo "deb [signed-by=/usr/share/keyrings/linealqorum.gpg] https://lineal-qorum.github.io/linealqorum-apt stable main" \
  | sudo tee /etc/apt/sources.list.d/linealqorum.list
```

### 3. Actualizar e instalar
```bash
sudo apt update
sudo apt install linealqorum
```

### 4. Uso
```bash
linealqorum install genesis
linealqorum start genesis
linealqorum status genesis
linealqorum logs genesis
linealqorum stop genesis
```

---

## Mantenimiento del Repositorio (Para el desarrollador)

Si agregas o actualizas un paquete `.deb`:
1. Coloca el nuevo `.deb` en `pool/main/` (o compílalo en `../lineal-qorum-cli`).
2. Ejecuta:
   ```bash
   bash update-repo.sh
   ```
3. Haz commit y push a GitHub:
   ```bash
   git add .
   git commit -m "Update repository"
   git push origin main
   ```
