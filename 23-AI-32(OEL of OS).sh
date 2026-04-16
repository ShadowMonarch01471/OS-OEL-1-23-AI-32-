BASE_DIR="$(pwd)/lab_users"
ARCHIVE_DIR="$(pwd)/archives"

mkdir -p "$BASE_DIR"
mkdir -p "$ARCHIVE_DIR"

chmod 755 "$BASE_DIR"

show_menu() {
    echo "========================================"
    echo "   OS LAB: WORKSPACE MANAGER (v1.0)"
    echo "========================================"
    echo "1. Create new user workspace"
    echo "2. Set disk quota for workspace"
    echo "3. Search for file by name/extension"
    echo "4. Archive inactive workspaces"
    echo "5. Exit"
    echo "========================================"
}

while true; do
    show_menu
    read -p "Select Option: " choice

    case $choice in
        1)
            read -p "Enter new username: " username
            U_PATH="$BASE_DIR/$username"
            
            if [ -d "$U_PATH" ]; then
                echo "[-] Error: Workspace for '$username' already exists."
            else
                mkdir -p "$U_PATH/docs" "$U_PATH/code" "$U_PATH/shared"
                

                chmod -R 770 "$U_PATH"
                echo "[+] Success: Workspace created at $U_PATH"
            fi
            ;;

        2)
            read -p "Check quota for username: " username
            U_PATH="$BASE_DIR/$username"
            
            if [ ! -d "$U_PATH" ]; then
                echo "[-] Error: User workspace not found."
            else
                size=$(du -sm "$U_PATH" | cut -f1)
                echo "[i] Current Workspace Usage: ${size}MB"
                
                if [ "$size" -gt 100 ]; then
                    echo "!!! QUOTA WARNING: Workspace exceeds 100MB limit !!!"
                else
                    echo "[+] Quota Status: OK (Under 100MB)"
                fi
            fi
            ;;

        3)
            read -p "Enter filename or extension to find: " term
            echo "[...] Searching in $BASE_DIR..."
            
                       results=$(find "$BASE_DIR" -name "*$term*" -printf "Path: %p | Size: %s bytes | Modified: %t\n" 2>/dev/null)
            
            if [ -z "$results" ]; then
                echo "[-] No files found matching '$term'."
            else
                echo "$results"
            fi
            ;;

        4)
            echo "[...] Scanning for workspaces older than 60 days..."
            found_inactive=false
            
            for d in "$BASE_DIR"/*/; do
                [ -e "$d" ] || continue
                
                if [ -n "$(find "$d" -mtime +60 -type d)" ]; then
                    found_inactive=true
                    user=$(basename "$d")
                    arc_file="$ARCHIVE_DIR/${user}_archive.tar.gz"
                    
                    echo "[!] Inactive: $user"
                    tar -czf "$arc_file" -C "$BASE_DIR" "$user"
                    echo "[+] Archived to $arc_file"
                    
                    read -p "Delete original directory for $user? (y/n): " del
                    if [[ "$del" == "y" || "$del" == "Y" ]]; then
                        rm -rf "$d"
                        echo "[+] Original removed."
                    fi
                fi
            done
            
            if [ "$found_inactive" = false ]; then
                echo "[i] No inactive workspaces (60+ days) found."
            fi
            ;;

        5)
            echo "Exiting System Manager."
            break
            ;;

        *)
            echo "[-] Invalid choice."
            ;;
    esac
    echo ""
done