#!/usr/bin/env bash
set -euo pipefail

# Prevent interactive prompts during apt operations
export DEBIAN_FRONTEND=noninteractive

# --- Configuration ---
TARGET_USER="${SUDO_USER:-$(id -un)}"
if ! USER_ENTRY=$(getent passwd "${TARGET_USER}"); then
  echo "Error: could not find account for ${TARGET_USER}." >&2
  exit 1
fi
IFS=: read -r _ _ _ _ _ USER_HOME _ <<< "${USER_ENTRY}"
if [[ -z "${USER_HOME}" || "${USER_HOME}" != /* ]]; then
  echo "Error: invalid home directory for ${TARGET_USER}." >&2
  exit 1
fi

HOST_HOME="${USER_HOME%%/Distrobox/*}"
if [[ "${HOST_HOME}" == "${USER_HOME}" ]]; then
  HOST_HOME="${USER_HOME}"
fi

HOST_SSH_DIR="${HOST_HOME}/.ssh"
SSH_KEY_PATH="${HOST_SSH_DIR}/id_ed25519"
WORKSPACE_DIR="${HOST_HOME}/Distrobox/jazzy/ros_ora26"
REPO_URL="git@github.com:oaklandrobotics/ros_ora26.git"
ROS_DISTRO="jazzy"

echo "==> [1/6] Updating system and installing base packages..."
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y \
  neovim \
  git \
  tree \
  software-properties-common \
  openssh-client

echo "==> [2/6] Enabling Ubuntu Universe and configuring ROS 2 (${ROS_DISTRO}) apt source..."

# Setup Ros2 jazzy
sudo apt install software-properties-common
sudo add-apt-repository universe

sudo apt update && sudo apt install curl -y
export ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest | grep -F "tag_name" | awk -F'"' '{print $4}')
ROS_APT_SOURCE_DEB=$(mktemp --tmpdir ros2-apt-source.XXXXXX)
trap 'rm -f -- "${ROS_APT_SOURCE_DEB}"' EXIT
curl -L -o "${ROS_APT_SOURCE_DEB}" "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo ${UBUNTU_CODENAME:-${VERSION_CODENAME}})_all.deb"
sudo dpkg -i "${ROS_APT_SOURCE_DEB}"

sudo apt update && sudo apt install ros-dev-tools -y

sudo apt install ros-jazzy-desktop -y

echo "==> [4/6] Configuring ~/.bashrc..."
BASHRC_FILE="${USER_HOME}/.bashrc"
MARKER_START="# >>> DISTROBOX USER ADDITIONS >>>"
MARKER_END="# <<< DISTROBOX USER ADDITIONS <<<"

sudo -u "${TARGET_USER}" -- touch "${BASHRC_FILE}"

# Remove existing block if re-running the script
if grep -qF "${MARKER_START}" "${BASHRC_FILE}"; then
  sed -i "/${MARKER_START}/,/${MARKER_END}/d" "${BASHRC_FILE}"
fi

printf '\n%s\nexport ROS_DISTRO=%q\n' "${MARKER_START}" "${ROS_DISTRO}" >> "${BASHRC_FILE}"

cat << 'EOF' >> "${BASHRC_FILE}"
cd ~
if [[ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]]; then
  source "/opt/ros/${ROS_DISTRO}/setup.bash"
else
  echo "Warning: /opt/ros/${ROS_DISTRO}/setup.bash not found." >&2
fi
export EDITOR=nvim

# Prepend ($CONTAINER_ID) to PS1 if running inside a container
if [[ -n "${CONTAINER_ID:-}" ]]; then
  PS1="(${CONTAINER_ID})${PS1}"
fi
# <<< DISTROBOX USER ADDITIONS <<<
EOF

echo "==> [5/6] Configuring SSH access..."
if [[ ! -d "${HOST_SSH_DIR}" ]]; then
  echo "Warning: SSH directory not found at ${HOST_SSH_DIR}." >&2
fi

# Ensure ssh-agent is running (if not forwarded from host) and load key
if [[ -z "${SSH_AUTH_SOCK:-}" ]] || ! sudo -u "${TARGET_USER}" -- env SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-}" ssh-add -l >/dev/null 2>&1; then
  eval "$(sudo -u "${TARGET_USER}" -- ssh-agent -s)"
fi

if [[ -f "${SSH_KEY_PATH}" ]]; then
  sudo -u "${TARGET_USER}" -- env SSH_AUTH_SOCK="${SSH_AUTH_SOCK}" ssh-add "${SSH_KEY_PATH}"
else
  echo "Warning: SSH key not found at ${SSH_KEY_PATH}. Git clone over SSH may fail." >&2
fi

# Pre-populate GitHub host key to avoid interactive authenticity prompt
if [[ -d "${HOST_SSH_DIR}" ]]; then
  sudo -u "${TARGET_USER}" -- touch "${HOST_SSH_DIR}/known_hosts"
  ssh-keyscan -H github.com >> "${HOST_SSH_DIR}/known_hosts" 2>/dev/null
fi

echo "==> [6/6] Cloning workspace repository and initializing submodules..."
sudo -u "${TARGET_USER}" -- mkdir -p "${WORKSPACE_DIR}"
if [[ ! -d "${WORKSPACE_DIR}/src/.git" ]]; then
  sudo -u "${TARGET_USER}" -- env SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-}" git clone "${REPO_URL}" "${WORKSPACE_DIR}/src"
else
  echo "Repository already exists at ${WORKSPACE_DIR}/src, pulling latest..."
  sudo -u "${TARGET_USER}" -- env SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-}" git -C "${WORKSPACE_DIR}/src" pull
fi

sudo -u "${TARGET_USER}" -- env SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-}" git -C "${WORKSPACE_DIR}/src" submodule update --init --recursive

echo ""
echo "Setup complete! Run 'source ~/.bashrc' or restart your container shell to apply changes."
