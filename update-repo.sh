#!/bin/bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GPG_NAME="Lineal Qorum"
GPG_EMAIL="dev@linealqorum.com"

echo "=== 1. Verificando clave GPG ==="
if ! gpg --list-secret-keys "$GPG_NAME" > /dev/null 2>&1; then
    echo "Generando clave GPG para $GPG_NAME ($GPG_EMAIL)..."
    gpg --batch --passphrase '' --quick-generate-key "$GPG_NAME <$GPG_EMAIL>" default default 2y
fi

echo "Exportando clave pública GPG a public.key..."
gpg --armor --export "$GPG_NAME" > "$REPO_DIR/public.key"

echo "=== 2. Creando directorios del repositorio APT ==="
mkdir -p "$REPO_DIR/pool/main"
mkdir -p "$REPO_DIR/dists/stable/main/binary-all"
mkdir -p "$REPO_DIR/dists/stable/main/binary-amd64"

# Copiar el paquete compilado si viene de lineal-qorum-cli
if compgen -G "$REPO_DIR/../lineal-qorum-cli/linealqorum_*.deb" > /dev/null; then
    cp "$REPO_DIR/../lineal-qorum-cli"/linealqorum_*.deb "$REPO_DIR/pool/main/"
fi

echo "=== 3. Escaneando paquetes y generando índices Packages ==="
cd "$REPO_DIR"

# Generar Packages y Packages.gz para binary-all (usando -m para soporte multiversión)
dpkg-scanpackages -m --arch all pool/main /dev/null > dists/stable/main/binary-all/Packages
gzip -9c dists/stable/main/binary-all/Packages > dists/stable/main/binary-all/Packages.gz

# Duplicar índice para binary-amd64
cp dists/stable/main/binary-all/Packages dists/stable/main/binary-amd64/Packages
cp dists/stable/main/binary-all/Packages.gz dists/stable/main/binary-amd64/Packages.gz

echo "=== 4. Generando archivo Release ==="
# Configuración temporal para apt-ftparchive
cat <<EOF > /tmp/apt-release.conf
APT::FTPArchive::Release::Origin "Lineal Qorum";
APT::FTPArchive::Release::Label "Lineal Qorum APT Repository";
APT::FTPArchive::Release::Suite "stable";
APT::FTPArchive::Release::Codename "stable";
APT::FTPArchive::Release::Architectures "all amd64";
APT::FTPArchive::Release::Components "main";
APT::FTPArchive::Release::Description "Repositorio oficial de paquetes Debian/Ubuntu para Lineal Qorum";
EOF

apt-ftparchive -c /tmp/apt-release.conf release dists/stable > dists/stable/Release
rm -f /tmp/apt-release.conf

echo "=== 5. Firmando metadatos con GPG (Release.gpg e InRelease) ==="
rm -f dists/stable/Release.gpg dists/stable/InRelease
gpg --batch --yes --pinentry-mode loopback -abs -u "$GPG_NAME" -o dists/stable/Release.gpg dists/stable/Release
gpg --batch --yes --pinentry-mode loopback --clearsign -u "$GPG_NAME" -o dists/stable/InRelease dists/stable/Release

echo
echo "=========================================================="
echo " Repositorio APT generado y firmado exitosamente!"
echo "=========================================================="
