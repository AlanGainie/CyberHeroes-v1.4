#!/bin/bash
(return 0 2>/dev/null) || {
  echo "⚠️  Ce script doit être SOURCÉ (source mot_de_pass.sh)"
  echo "❌ Ne l'exécute pas avec 'bash mot_de_pass.sh'"
  exit 1
}

if ! alias securite >/dev/null 2>&1; then
  alias securite='echo "error: commande interdite !" | touch .securite_active && echo "Sécuriter de niv 1" >> .securite_active'
  echo "✅ Alias 'securite' défini avec succès."
else
  echo "ℹ️  Alias 'securite' existe déjà."
  unalias securite
  echo "❌ Alias 'securite' suprimer avec succès."
  if [[ -f .securite_active ]]; then
    rm .securite_active
  fi
fi
