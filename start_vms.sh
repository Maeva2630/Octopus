#!/usr/bin/env bash

VM_DIR="$HOME/octopus_vms"

VMS=(
    "redis-1:2221:01:,hostfwd=tcp::6379-:6379"
    "postgresql-1:2222:02:,hostfwd=tcp::5432-:5432"
    "poll-1:2223:03:,hostfwd=tcp::5000-:5000"
    "worker-1:2224:04:"
    "result-1:2225:05:,hostfwd=tcp::4000-:80"
)

echo "🐳 Vérification et lancement de la flotte Octopus..."

for vm in "${VMS[@]}"; do
    IFS=":" read -r NAME PORT MAC_SUFFIX WEB_FWD <<< "$vm"
    DISK="$VM_DIR/$NAME.qcow2"

    if [ ! -f "$DISK" ]; then
        echo "❌ Erreur: Le disque $DISK n'existe pas."
        continue
    fi

    if ps aux | grep -v grep | grep -q "$NAME.qcow2"; then
        echo "✅ $NAME est déjà en cours d'exécution."
    else
        echo "🚀 Lancement de $NAME (Port SSH: $PORT)..."
        qemu-system-x86_64 \
            -enable-kvm \
            -m 1024 \
            -smp 1 \
            -hda "$DISK" \
            -net nic,macaddr=52:54:00:12:34:$MAC_SUFFIX \
            -net user,hostfwd=tcp::$PORT-:22$WEB_FWD \
            -display none \
            -daemonize
    fi
done

echo "-------------------------------------------------------"
echo "📊 État actuel des processus QEMU :"
ps aux | grep qemu-system | grep -v grep