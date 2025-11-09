#!/bin/bash

# This script configures qBittorrent to bypass authentication for localhost
# It runs on container startup before qBittorrent starts

CONFIG_FILE="/config/qBittorrent/qBittorrent.conf"

# Wait for the config directory to be created
mkdir -p "$(dirname "$CONFIG_FILE")"

# Function to set or update a config value
set_config_value() {
    local section="$1"
    local key="$2"
    local value="$3"
    local file="$4"
    
    # Check if section exists
    if grep -q "^\[$section\]" "$file" 2>/dev/null; then
        # Section exists, check if key exists
        if grep -q "^$key=" "$file"; then
            # Key exists, update it
            sed -i "s|^$key=.*|$key=$value|" "$file"
        else
            # Key doesn't exist, add it after the section
            sed -i "/^\[$section\]/a $key=$value" "$file"
        fi
    else
        # Section doesn't exist, create it with the key
        echo -e "\n[$section]\n$key=$value" >> "$file"
    fi
}

# If config file doesn't exist yet, create a minimal one
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Creating initial qBittorrent.conf..."
    cat > "$CONFIG_FILE" << EOF
[Preferences]
WebUI\LocalHostAuth=false
WebUI\AuthSubnetWhitelistEnabled=true
WebUI\AuthSubnetWhitelist=127.0.0.1

[LegalNotice]
Accepted=true
EOF
else
    echo "Configuring existing qBittorrent.conf..."
    # Update existing config
    set_config_value "Preferences" "WebUI\\\\LocalHostAuth" "false" "$CONFIG_FILE"
    set_config_value "Preferences" "WebUI\\\\AuthSubnetWhitelistEnabled" "true" "$CONFIG_FILE"
    set_config_value "Preferences" "WebUI\\\\AuthSubnetWhitelist" "127.0.0.1" "$CONFIG_FILE"
fi

echo "qBittorrent localhost bypass configured successfully!"
