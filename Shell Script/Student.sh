#!/bin/bash

USER_FILE="students.csv"
COURSES_FILE="courses.csv"
ENROLLMENTS_FILE="enrollments.csv"

# Initialize files
[ ! -f "$USER_FILE" ] && echo "username,email,password" > "$USER_FILE"
[ ! -f "$COURSES_FILE" ] && echo "course_id,course_name" > "$COURSES_FILE"
[ ! -f "$ENROLLMENTS_FILE" ] && echo "username,course_id" > "$ENROLLMENTS_FILE"

# Preload some courses (optional)
if [ "$(wc -l < "$COURSES_FILE")" -eq 1 ]; then
    echo "SE231,Capstone" >> "$COURSES_FILE"
    echo "C102,Physics" >> "$COURSES_FILE"
    echo "C103,Chemistry" >> "$COURSES_FILE"
    echo "C104,English" >> "$COURSES_FILE"
    echo "C105,Computer Science" >> "$COURSES_FILE"
fi

is_valid_password() {
    [[ ${#1} -ge 8 ]] && [[ "$1" =~ [^a-zA-Z0-9] ]]
}

is_valid_email() {
    [[ "$1" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-z]{2,}$ ]]
}

sign_up() {
    read -p "Enter username: " username

    if grep -q "^$username," "$USER_FILE"; then
        echo "Username already exists."
        return
    fi

    read -p "Enter email: " email
    if ! is_valid_email "$email"; then
        echo "Invalid email."
        return
    fi

    while true; do
        read -s -p "Password: " pass1; echo
        read -s -p "Confirm Password: " pass2; echo
        if [[ "$pass1" != "$pass2" ]]; then
            echo "Passwords do not match."
        elif ! is_valid_password "$pass1" ; then
            echo "Password must be 8+ characters with a special character."
        else
            break
        fi
    done

    echo "$username,$email,$pass1" >> "$USER_FILE"
    echo "Sign up successful!"
}

forgot_password() {
    read -p "Enter your username: " username
    read -p "Enter your registered email: " email

    if ! grep -q "^$username,$email," "$USER_FILE"; then
        echo "No matching user."
        return
    fi

    while true; do
        read -s -p "New Password: " new_pass; echo
        read -s -p "Confirm: " confirm_pass; echo
        if [[ "$new_pass" != "$confirm_pass" ]]; then
            echo "Mismatch!"
        elif ! is_valid_password "$new_pass"; then
            echo "Weak password."
        else
            break
        fi
    done

    esc_pass=$(printf '%s\n' "$new_pass" | sed 's/[&/\]/\\&/g')
    sed -i "s|^$username,$email,.*|$username,$email,$esc_pass|" "$USER_FILE"
    echo "Password updated!"
}

enroll_course() {
    echo "Available Courses:"
    tail -n +2 "$COURSES_FILE"

    read -p "Enter course ID to enroll: " course_id

    if ! grep -q "^$course_id," "$COURSES_FILE"; then
        echo "Invalid course ID."
        return
    fi

    if grep -q "^$1,$course_id$" "$ENROLLMENTS_FILE"; then
        echo "Already enrolled in this course."
        return
    fi

    echo "$1,$course_id" >> "$ENROLLMENTS_FILE"
    echo "Enrolled in $course_id."
}

view_enrolled() {
    echo "Your Enrolled Courses:"
    grep "^$1," "$ENROLLMENTS_FILE" | while IFS=',' read -r user cid; do
        cname=$(grep "^$cid," "$COURSES_FILE" | cut -d',' -f2)
        echo "$cid - $cname"
    done
}

view_all_courses() {
    echo "All Courses:"
    tail -n +2 "$COURSES_FILE"
}

drop_course() {
    echo "Your Enrollments:"
    grep "^$1," "$ENROLLMENTS_FILE" | while IFS=',' read -r user cid; do
        cname=$(grep "^$cid," "$COURSES_FILE" | cut -d',' -f2)
        echo "$cid - $cname"
    done

    read -p "Enter course ID to drop: " cid
    sed -i "/^$1,$cid$/d" "$ENROLLMENTS_FILE"
    echo "Dropped course $cid."
}

update_profile() {
    username="$1"
    current_email=$(grep "^$username," "$USER_FILE" | cut -d',' -f2)
    current_pass=$(grep "^$username," "$USER_FILE" | cut -d',' -f3)

    echo "Current email: $current_email"
    read -p "Enter new email (or press Enter to keep): " new_email
    [ -z "$new_email" ] && new_email="$current_email"

    if ! is_valid_email "$new_email"; then
        echo "Invalid email format."
        return
    fi

    read -s -p "Enter new password (or press Enter to keep): " new_pass; echo
    if [ -z "$new_pass" ]; then
        new_pass="$current_pass"
    else
        if ! is_valid_password "$new_pass"; then
            echo "Password must be 8+ chars with a special character."
            return
        fi
    fi

    esc_email=$(printf '%s\n' "$new_email" | sed 's/[&/\]/\\&/g')
    esc_pass=$(printf '%s\n' "$new_pass" | sed 's/[&/\]/\\&/g')
    sed -i "s|^$username,.*|$username,$esc_email,$esc_pass|" "$USER_FILE"
    echo "Profile updated."
}

view_profile() {
    username="$1"
    grep "^$username," "$USER_FILE" | while IFS=',' read -r user email pass; do
        echo "Username: $user"
        echo "Email: $email"
        echo "Password: $pass"
    done
}

sign_in() {
    read -p "Username: " username
    read -s -p "Password: " password; echo

    if grep -q "^$username,.*,$password$" "$USER_FILE"; then
        echo "Login successful!"

        while true; do
            echo
            echo "===== Student Dashboard ====="
            echo "1. Enroll in a Course"
            echo "2. View Enrolled Courses"
            echo "3. View All Courses"
            echo "4. Drop Course"
            echo "5. Update Profile"
            echo "6. View Profile"
            echo "7. Logout"
            echo "============================="
            read -p "Choose [1-7]: " choice

            case $choice in
                1) enroll_course "$username" ;;
                2) view_enrolled "$username" ;;
                3) view_all_courses ;;
                4) drop_course "$username" ;;
                5) update_profile "$username" ;;
                6) view_profile "$username" ;;
                7) break ;;
                *) echo "Invalid option." ;;
            esac
        done
    else
        echo "Incorrect credentials."
    fi
}

# Main loop
while true; do
    echo
    echo "=== Student Course Management ==="
    echo "1. Sign Up"
    echo "2. Sign In"
    echo "3. Forgot Password"
    echo "4. Exit"
    echo "=================================="
    read -p "Choose an option [1-4]: " main_choice

    case $main_choice in
        1) sign_up ;;
        2) sign_in ;;
        3) forgot_password ;;
        4) echo "Goodbye!" ; exit ;;
        *) echo "Invalid option." ;;
    esac
done
