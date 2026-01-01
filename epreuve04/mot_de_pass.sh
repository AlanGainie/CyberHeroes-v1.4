(return 0 2>/dev/null) || {
  echo "⚠️  Ce script doit être SOURCÉ (source mot_de_pass.sh)"
  echo "❌ Ne l'exécute pas avec 'bash mot_de_pass.sh'"
  exit 1
}

if ! alias toto >/dev/null 2>&1; then
  alias securite='echo "error: commande interdite !"'
  echo "✅ Alias 'toto' défini avec succès."
else
  echo "ℹ️  Alias 'toto' existe déjà."
  unalias securite
  echo "❌ Alias 'toto' suprimer avec succès."
fi
