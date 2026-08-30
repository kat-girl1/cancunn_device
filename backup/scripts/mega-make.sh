#!/bin/bash

STOCK="$HOME/android/stock-tree-cancunn"

run_standard() {
    echo
    echo "========== STANDARD =========="
    echo "Extracting proprietary files..."
    ./extract-files.sh "$STOCK" || return 1

    echo
    echo "Setting up makefiles..."
    ./setup-makefiles.sh || return 1

    echo
    echo "========== STANDARD DONE =========="
}

run_ims() {
    echo
    echo "========== IMS =========="
    echo "Extracting IMS files..."
    ./extract-files-ims.sh "$STOCK" || return 1

    echo
    echo "Setting up IMS makefiles..."
    ./setup-makefiles-ims.sh || return 1

    echo
    echo "========== IMS DONE =========="
}

run_camera() {
    echo
    echo "========== CAMERA =========="
    echo "Extracting Motorola camera files..."
    ./extract-files-motcamera.sh "$STOCK" || return 1

    echo
    echo "Setting up Motorola camera makefiles..."
    ./setup-makefiles-motcamera.sh || return 1

    echo
    echo "========== CAMERA DONE =========="
}

run_all() {
    run_standard || return 1
    run_ims || return 1
    run_camera || return 1

    echo
    echo "========================================"
    echo " ALL EXTRACTION/MAKEFILE SETUP COMPLETE"
    echo "========================================"
}

while true; do
    clear

    echo "========================================"
    echo "       CANCUNN PROPRIETARY BUILDER"
    echo "========================================"
    echo
    echo "  1) Standard"
    echo "     extract-files.sh"
    echo "     setup-makefiles.sh"
    echo
    echo "  2) IMS"
    echo "     extract-files-ims.sh"
    echo "     setup-makefiles-ims.sh"
    echo
    echo "  3) Motorola Camera"
    echo "     extract-files-motcamera.sh"
    echo "     setup-makefiles-motcamera.sh"
    echo
    echo "  4) ALL"
    echo "     Standard + IMS + Camera"
    echo
    echo "  q) Quit"
    echo
    printf "Select an option: "
    read -r choice

    case "$choice" in
        1)
            run_standard
            status=$?
            ;;
        2)
            run_ims
            status=$?
            ;;
        3)
            run_camera
            status=$?
            ;;
        4)
            run_all
            status=$?
            ;;
        q|Q)
            echo "Bye."
            exit 0
            ;;
        *)
            echo
            echo "Invalid option."
            status=1
            ;;
    esac

    echo
    if [ "$status" -eq 0 ]; then
        echo ">>> Operation completed successfully."
    else
        echo ">>> Operation FAILED."
        echo ">>> The failing script stopped the operation."
    fi

    echo
    read -r -p "Press Enter to return to the menu..."
done

