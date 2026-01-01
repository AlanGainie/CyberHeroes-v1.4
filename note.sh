#!/bin/bash

#TODO: Fix time
#TODO: Fix seuriter note .21

NOTE_FILE="note_data/note_value.txt"
JOURNAL_FILE="note_data/journal.log"
CURRENT_INDEX_FILE="note_data/current_index.txt"

PASSWORDS=(
  "HK49Zilu12iapZJ"
  "11KHZioZU125GEj"
  "UHZKozKLJkZ2585"
  "HGER44zhejIH45U"
  "kzjhjj45dddezGH"
  "GZH56HhjajzTThd"
  "gzkhjkzJKLJBZz5"
  "jhzKJBSKjz45475"
  "HLZlz60ZKL455z,"
  "JHZOIALke?k487:"
  "!HHEjzj56!!uiTY"
  "GZhzhzjh547eh()"
  "ZOkzo4jz~pl67rt"
  "HZgjzj75675655^"
  "(jsjjk5650)5ziU"
  "-ehUZ475Jejhej9"
  "__zhjkhe#jihziz"
  "+=zjnjkeHEj789H"
  "&jehH85eHEj8978"
  "198151535668515"
  "Goodgame:^^END."
)

# Fonction d'initialisation
init_files() {
  [[ ! -f "$NOTE_FILE" ]] && echo "0" > "$NOTE_FILE"
  [[ ! -f "$CURRENT_INDEX_FILE" ]] && echo "0" > "$CURRENT_INDEX_FILE"
}

# Réinitialisation
if [[ "$1" == "reset" ]]; then
  echo "0" > "$NOTE_FILE"
  echo "0" > "$CURRENT_INDEX_FILE"
  > "$JOURNAL_FILE"
  echo "Note, index et journal réinitialisés."
  exit 0
fi

init_files

# Fonction de vérification ordonnée
check_all_passwords() {
  echo "[INFO] Vérification des mots de passe. Tapez un mot de passe à la fois."
  echo "[INFO] Entrez un mot vide pour arrêter."

  # Créer une copie des mots de passe à valider
  remaining_passwords=("${PASSWORDS[@]}")
  validated=()

  attempts=0
  max_attempts=21  # optionnel

  while (( ${#remaining_passwords[@]} > 0 )); do
    read -p "Mot de passe : " input
    ((attempts++))

    [[ -z "$input" ]] && break  # sortie si vide

    # Vérifie si déjà validé
    if [[ " ${validated[@]} " =~ " $input " ]]; then
      echo "Déjà validé, passe au suivant."
      continue
    fi

    match_found=false
    for i in "${!remaining_passwords[@]}"; do
      if [[ "${remaining_passwords[$i]}" == "$input" ]]; then
        echo "Bonne réponse +1 !"
        current_note=$(cat "$NOTE_FILE")
        new_note=$(echo "$current_note + 1" | bc)
        echo "$new_note" > "$NOTE_FILE"
        # Test de la note maximale ici
        if [[ $(echo "$new_note == 20" | bc -l) -eq 1 ]]; then
          new_note=$(echo "$new_note - 0.1" | bc)
          echo "$new_note" > "$NOTE_FILE"
          echo "Vous avez presque la note maximale."
          exit 0
        fi
        # Ajouter à la liste des validés et retirer du tableau
        validated+=("$input")
        unset 'remaining_passwords[i]'
        remaining_passwords=("${remaining_passwords[@]}")
        match_found=true
        break
      fi
    done

    if [[ "$match_found" == false ]]; then
      echo "Mauvais mot de passe."
      break
    fi

    if (( $(echo "$current_note == 20" | bc -l) )); then
      new_note=$(echo "$current_note - 0.1" | bc)
      echo "$new_note" > "$NOTE_FILE"
      echo "Vous avez presque la note maximale. Votre note est : $current_note"
      exit 0
    fi

    [[ $attempts -ge $max_attempts ]] && echo "Trop d'essais. Arrêt." && break
  done
}

# Gestion interruption (Ctrl+C)
trap 'check_all_passwords; echo -e "\nExécution stoppée. Note finale : $(cat "$NOTE_FILE")"; exit 0' INT

opened_folders=()

# Fonctions de variation de notation
change_point() {
  local name="$1"
  local src_path="$2"
  local variateur="$3"
  echo "[INFO] Surveillance des $name lancée..."
  inotifywait -m -e open $src_path | while read path action file; do
    dir_num=$(echo "$path" | grep -oP 'epreuve\K[0-9]+')
    if [[ ! " ${opened_folders[@]} " =~ " ${dir_num} " ]]; then
      echo "Le fichier $file dans $path a été ouvert pour la première fois !" | tee -a "$JOURNAL_FILE"
      current_note=$(cat "$NOTE_FILE")
      new_note=$(echo "$current_note + $variateur" | bc)
      echo "$new_note" > "$NOTE_FILE"
      echo "Variation de note : $variateur. Nouvelle note : $new_note"
      opened_folders+=("$dir_num")
    fi
  done
}

# watch_epreuve03() {
#   cho "[INFO] Surveillance des epreuve03_.setalias.sh lancée..."
#   inotifywait -m -e open epreuve{03}/* 
# }

# Dois contenir des chaines de caractère éxpenser pour accepter le path complexe
change_point "indices" "$(echo epreuve{01..20}/indice.txt)" -0.5 &
change_point "solutions" "$(echo epreuve{01..20}/solution/solution.txt)" -0.5 &
change_point "setalias" "epreuve03/.setalias.sh" -0.1 &

wait
