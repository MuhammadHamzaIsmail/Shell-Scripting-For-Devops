#!/bin/bash
# Deploy a Django app and handle errors

code_clone() {
    echo "Cloning the Django app..."
    if [ -d "django-notes-app" ]; then
        echo "The code directory already exists. Skipping clone."
    else
        git clone https://github.com/LondheShubham153/django-notes-app.git || {
            echo "Failed to clone the code."
            return 1
        }
    fi
}

install_requirements() {
    echo "Installing dependencies..."
    sudo apt-get update && sudo apt-get install -y docker.io nginx docker-compose || {
        echo "Failed to install dependencies."
        return 1
    }
}

required_restarts() {
    echo "Performing required restarts..."
    sudo chown "$USER" /var/run/docker.sock || {
        echo "Failed to change ownership of docker.sock."
        return 1
    }
}

deploy() {
    echo "Building and deploying the Django app..."
    docker build -t notes-app . && docker compose up -d || {
        echo "Failed to build and deploy the app."
        return 1
    }
}

echo "********** DEPLOYMENT STARTED *********"

# Clone the code and cd into it
if code_clone; then
    cd django-notes-app || exit 1
else
    echo "Cloning failed. Exiting."
    exit 1
fi

if ! install_requirements; then
    exit 1
fi

if ! required_restarts; then
    exit 1
fi

if ! deploy; then
    echo "Deployment failed. Mailing the admin..."
    exit 1
fi

echo "********** DEPLOYMENT DONE *********"
