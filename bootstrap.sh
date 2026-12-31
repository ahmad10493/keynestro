
#!/bin/bash

set -e

# ==================================
# VARIABLES
# ==================================

GITHUB_REPO="https://github.com/ahmad10493/keynestro.git"
BRANCH="main"

APP_NAME="keynestro"
APP_DIR="/opt/${APP_NAME}"
WEB_ROOT="/var/www/html"

HTTPD_PACKAGE="httpd"
WEB_USER="apache"
WEB_GROUP="apache"

# ==================================
# INSTALL PACKAGES
# ==================================

echo "Installing required packages..."

dnf install -y \
    httpd \
    wget \
    unzip \
    git \
    rsync

# ==================================
# CLONE OR UPDATE GITHUB REPOSITORY
# ==================================

echo "Deploying ${APP_NAME} from GitHub..."

if [ ! -d "${APP_DIR}/.git" ]; then

    git clone -b "${BRANCH}" "${GITHUB_REPO}" "${APP_DIR}"

else

    cd "${APP_DIR}"
    git fetch origin
    git reset --hard "origin/${BRANCH}"

fi

# ==================================
# DEPLOY WEBSITE FILES
# ==================================

echo "Copying website files to Apache..."

mkdir -p "${WEB_ROOT}"

rsync -av --delete \
    --exclude=".git" \
    --exclude=".DS_Store" \
    "${APP_DIR}/" "${WEB_ROOT}/"

# ==================================
# PERMISSIONS
# ==================================

chown -R "${WEB_USER}:${WEB_GROUP}" "${WEB_ROOT}"

restorecon -R "${WEB_ROOT}"

# ==================================
# FIREWALL CONFIGURATION
# ==================================

echo "Configuring firewall..."

dnf install -y firewalld

systemctl enable --now firewalld

firewall-cmd --permanent --add-service=http
firewall-cmd --reload

# ==================================
# START APACHE
# ==================================

systemctl enable --now "${HTTPD_PACKAGE}"

echo "=================================="
echo "${APP_NAME} deployment completed!"
echo "=================================="

