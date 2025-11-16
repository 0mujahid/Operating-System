#!/bin/bash

USER_FILE="user.csv"

if [ ! -f "$USER_FILE" ]; then
    echo "username,email,password" > "$USER_FILE"
fi

# Email and password validators
is_valid_password() {
    [[ ${#1} -ge 8 ]] && [[ "$1" =~ [^a-zA-Z0-9] ]]
}

is_valid_email() {
    [[ "$1" =~ ^[a-zA-Z0-9][a-zA-Z0-9._%+-]*@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}

# Sign-up function
sign_up() {
    read -p "Choose a username: " username
    if grep -q "^$username," "$USER_FILE"; then
        echo "Username already exists. Try a different one."
        return
    fi

    read -p "Enter your email: " email
    if ! is_valid_email "$email"; then
        echo "Invalid email format."
        return
    fi

    if grep -q ",$email," "$USER_FILE"; then
        echo "This email is already registered."
        return
    fi

    while true; do
        read -s -p "Choose a password: " password
        echo
        read -s -p "Confirm password: " confirm_password
        echo

        if [ "$password" != "$confirm_password" ]; then
            echo "Passwords do not match."
        elif ! is_valid_password "$password"; then
            echo "Password must be at least 8 characters and include at least one special character."
        else
            break
        fi
    done

    echo "$username,$email,$password" >> "$USER_FILE"
    echo "✅ Sign up successful!"
}

# Forgot password
forgot_password() {
    read -p "Enter your username: " username
    read -p "Enter your registered email: " email

    user_record=$(grep "^$username,$email," "$USER_FILE")

    if [ -z "$user_record" ]; then
        echo "Username and email do not match our records."
        return
    fi

    while true; do
        read -s -p "Enter your new password: " new_password
        echo
        read -s -p "Confirm new password: " confirm_password
        echo

        if [ "$new_password" != "$confirm_password" ]; then
            echo "Passwords do not match."
        elif ! is_valid_password "$new_password"; then
            echo "Password must be at least 8 characters and include at least one special character."
        else
            break
        fi
    done

    escaped_password=$(printf '%s\n' "$new_password" | sed 's/[&/\]/\\&/g')
    sed -i "s|^$username,$email,.*|$username,$email,$escaped_password|" "$USER_FILE"
    echo "✅ Password updated successfully!"
}

# Log analysis and monitor
analyze_logs() {
    read -p "Enter The Log File Path: " logfile
    if [ ! -f "$logfile" ]; then
        echo "❌ Log File Not Found"
        return
    fi

    echo "Analyzing Log File: $logfile"

    echo ""
    echo "📊 Keyword Count"
    echo "================="
    echo -n "ERROR: " && grep -c "ERROR" "$logfile"
    echo -n "WARNING: " && grep -c "WARNING" "$logfile"
    echo -n "Failed: " && grep -c "Failed" "$logfile"
    echo -n "Accepted: " && grep -c "Accepted" "$logfile"

    echo ""
    echo "🌐 Top 10 IP Addresses:"
    echo "======================="
    grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' "$logfile" | sort | uniq -c | sort -nr | head -10

    RED=$(tput setaf 1)
    YELLOW=$(tput setaf 3)
    GREEN=$(tput setaf 2)
    CYAN=$(tput setaf 6)
    RESET=$(tput sgr0)

    read -p "Do you want to enable watch mode? (y/n): " watch
    if [ "$watch" = "y" ]; then
        echo "${CYAN}🔁 Real-time monitoring started. Press Ctrl+C to stop.${RESET}"
        tail -Fn0 "$logfile" | while read line; do
            if echo "$line" | grep -iq "error"; then
                echo "${RED}[ERROR] $line${RESET}"
            elif echo "$line" | grep -iq "warning"; then
                echo "${YELLOW}[WARNING] $line${RESET}"
            elif echo "$line" | grep -iq "failed"; then
                echo "${RED}[FAILED] $line${RESET}"
            elif echo "$line" | grep -iq "accepted"; then
                echo "${GREEN}[ACCEPTED] $line${RESET}"
            fi
        done
    fi
}

# Sign-in function
sign_in() {
    read -p "Enter username: " username
    read -s -p "Enter password: " password
    echo

    if grep -q "^$username,.*,$password$" "$USER_FILE"; then
        echo "✅ Login successful! Welcome, $username."
        analyze_logs
    else
        echo "❌ Invalid username or password."
    fi
}

# Main menu
while true; do
    echo
    echo "========= Auth System ========="
    echo "1. Sign Up"
    echo "2. Sign In"
    echo "3. Forgot Password"
    echo "4. Exit"
    echo "==============================="
    read -p "Choose an option [1-4]: " choice

    case $choice in
        1) sign_up ;;
        2) sign_in ;;
        3) forgot_password ;;
        4) echo "👋 Bye!" ; exit 0 ;;
        *) echo "Invalid option." ;;
    esac
done

