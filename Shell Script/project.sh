#!/bin/bash

USER_FILE="users.csv"


if [ ! -f "$USER_FILE" ]; then
    echo "username,email,password" > "$USER_FILE"
fi

USER_P1_DATA="users_p1_data.csv"


if [ ! -f "$USER_P1_DATA" ]; then
    echo "dailyMadeBlocks,dailyMachineUse,RCC_Cost" > "$USER_P1_DATA"
fi
USER_P2_DATA="users_p2_data.csv"


if [ ! -f "$USER_P2_DATA" ]; then
    echo "dailyMadeBlocks,dailyMachineUse,RCC_Cost" > "$USER_P2_DATA"
fi


TARGET_VALUE="target_value.csv"

if [ ! -f "$TARGET_VALUE" ]; then
echo "Package_1,Package_2" > "$TARGET_VALUE"
fi


is_valid_password() {
    [[ ${#1} -ge 8 ]] && [[ "$1" =~ [^a-zA-Z0-9] ]]
}


is_valid_email() {
    [[ "$1" =~ ^[a-zA-Z0-9][a-zA-Z0-9._%+-]*@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}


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
    echo "Sign up successful!"
}



add_package1() {
    echo "Add Package 1"
    read -p "Enter number of daily made blocks: " blocks
    read -p "Enter daily machine usage (hours): " machine
    read -p "Enter RCC Cost (in $): " rcc

    echo "$blocks,$machine,$rcc" >> "$USER_P1_DATA"
    echo "Package 1 added successfully."
}

add_package2() {
    echo "Add Package 2"
    read -p "Enter number of daily made blocks: " blocks
    read -p "Enter daily machine usage (hours): " machine
    read -p "Enter RCC Cost (in $): " rcc

    echo "$blocks,$machine,$rcc" >> "$USER_P2_DATA"
    echo " Package 2 added successfully."
}

view_package1() {
    echo "Viewing Package 1 Data (First Entry)"
    head -n 2 "$USER_P1_DATA" | tail -n 1
}


view_package2() {
    echo "Viewing Package 2 Data (Last Entry)"
    tail -n 1 "$USER_P2_DATA"
}

Target_value() {
 echo "Add Target Value"
 read -p "Enter Package 1 Target Value: " P1target_value
 read -p "Enter Package 2 Target Value: " P2target_value
 echo "$P1target_value,$P2target_value" >> "$TARGET_VALUE"
 echo "Target Value added successfully."
}

work_progress() {
    echo "====== Work Progress ======"

    # Check if data exists
    if [ "$(wc -l < "$USER_P1_DATA")" -le 1 ]; then
        echo "Not enough data in $USER_P1_DATA to calculate Package 1 progress."
        return
    fi

    if [ "$(wc -l < "$USER_P2_DATA")" -le 1 ]; then
        echo "Not enough data in $USER_P2_DATA to calculate Package 2 progress."
        return
    fi

    if [ "$(wc -l < "$TARGET_VALUE")" -le 1 ]; then
        echo "Target values not set. Please add them first."
        return
    fi

    # Sum all block values from P1 (skip header)
    package1_blocks=$(tail -n +2 "$USER_P1_DATA" | awk -F',' '{sum += $1} END {print sum + 0}')

    # Sum all block values from P2 (skip header)
    package2_blocks=$(tail -n +2 "$USER_P2_DATA" | awk -F',' '{sum += $1} END {print sum + 0}')

    # Get latest target values
    target1=$(tail -n 1 "$TARGET_VALUE" | cut -d',' -f1)
    target2=$(tail -n 1 "$TARGET_VALUE" | cut -d',' -f2)

    # Calculate Package 1 progress
    if [ "$target1" -eq 0 ]; then
        echo "Package 1 target is 0. Cannot calculate progress."
    else
        p1_percentage=$(( package1_blocks * 100 / target1 ))
        echo "Package 1 Progress: $p1_percentage% ($package1_blocks of $target1 blocks)"
    fi

    # Calculate Package 2 progress
    if [ "$target2" -eq 0 ]; then
        echo "Package 2 target is 0. Cannot calculate progress."
    else
        p2_percentage=$(( package2_blocks * 100 / target2 ))
        echo "Package 2 Progress: $p2_percentage% ($package2_blocks of $target2 blocks)"
    fi
}



sign_in() {
    read -p "Enter username: " username
    read -s -p "Enter password: " password
    echo

    if grep -q "^$username,.*,$password$" "$USER_FILE"; then
        echo "Login successful! Welcome, $username."
        clear
 while true; do
    echo
    echo "========= User Dashboard ========="
    echo "1. Add Package 1"
    echo "2. Add Package 2 "
    echo "3. View Package 1"
    echo "4. View Package 2"
    echo "5. Target Value"
    echo "6. Work Progress"
    echo "7. Log Out"
    echo "==============================="
    read -p "Choose an option [1-6]: " choice

    case $choice in
        1) add_package1 ;;
        2) add_package2 ;;
        3) view_package1 ;;
        4) view_package2 ;;
        5) Target_value ;;
        6) work_progress;;
        7) echo "Log Out Successful" ; exit 0 ;;
        *) echo "Invalid option." ;;
    esac
done

        
        
        
        
        
        
        
        
    else
        echo "Invalid username or password."
    fi
}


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

    echo " Password updated successfully!"
}

while true; 
do
clear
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

