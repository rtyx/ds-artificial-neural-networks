.PHONY: help setup install install-deps install-silicon install-intel check-graphviz check-hdf5 unzip-data clean venv

# Default Python version
PYTHON_VERSION := 3.11.3
VENV := .venv
PYTHON := $(VENV)/bin/python
PIP := $(VENV)/bin/pip

# Detect OS
UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

help: ## Show this help message
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'

setup: check-python check-graphviz check-hdf5 venv install unzip-data ## Complete setup: create venv, install dependencies, and unzip data

check-python: ## Check if Python 3.11.3 is available
	@echo "Checking Python version..."
	@if ! command -v python3 &> /dev/null; then \
		echo "Error: Python 3 is not installed. Please install Python 3.11.3 using pyenv."; \
		exit 1; \
	fi
	@python3 --version

check-graphviz: ## Check if graphviz is installed
	@echo "Checking graphviz installation..."
	@if command -v dot &> /dev/null; then \
		dot -V; \
	else \
		echo "Warning: graphviz is not installed. Run 'make install-deps' to install it."; \
	fi

check-hdf5: ## Check if hdf5 is installed (macOS/Linux)
	@if [ "$(UNAME_S)" = "Darwin" ] || [ "$(UNAME_S)" = "Linux" ]; then \
		echo "Checking hdf5 installation..."; \
		if command -v h5dump &> /dev/null || brew list hdf5 &> /dev/null 2>&1; then \
			echo "hdf5 is installed."; \
		else \
			echo "Warning: hdf5 is not installed. Run 'make install-deps' to install it."; \
		fi \
	fi

install-deps: ## Install system dependencies (graphviz, hdf5)
	@echo "Installing system dependencies..."
	@if [ "$(UNAME_S)" = "Darwin" ]; then \
		echo "Detected macOS. Installing via Homebrew..."; \
		brew update; \
		brew install graphviz; \
		brew install hdf5; \
		echo "Please restart your terminal after installation."; \
	elif [ "$(UNAME_S)" = "Linux" ]; then \
		echo "Detected Linux. Please install graphviz and hdf5 using your package manager:"; \
		echo "  sudo apt-get install graphviz libhdf5-dev  # Debian/Ubuntu"; \
		echo "  sudo yum install graphviz hdf5-devel       # CentOS/RHEL"; \
	else \
		echo "Windows detected. Please install graphviz and hdf5 manually:"; \
		echo "  choco install graphviz"; \
		echo "  Visit https://www.hdfgroup.org/download-hdf5/ for hdf5"; \
	fi

venv: ## Create Python virtual environment
	@echo "Creating virtual environment..."
	@if [ ! -d "$(VENV)" ]; then \
		python3 -m venv $(VENV); \
		echo "Virtual environment created."; \
	else \
		echo "Virtual environment already exists."; \
	fi

install: venv ## Install Python dependencies
	@echo "Installing Python dependencies..."
	@if [ "$(UNAME_S)" = "Darwin" ] && [ "$(UNAME_M)" = "arm64" ]; then \
		echo "Detected macOS Silicon (Apple Silicon). Using requirements_silicon.txt..."; \
		$(PIP) install --upgrade pip; \
		$(PIP) install -r requirements_silicon.txt; \
	else \
		echo "Using requirements.txt..."; \
		$(PIP) install --upgrade pip; \
		$(PIP) install -r requirements.txt; \
	fi
	@echo "Python dependencies installed successfully!"

install-silicon: venv ## Install Python dependencies for macOS Silicon
	@echo "Installing Python dependencies for macOS Silicon..."
	$(PIP) install --upgrade pip
	$(PIP) install -r requirements_silicon.txt
	@echo "Python dependencies installed successfully!"

install-intel: venv ## Install Python dependencies for macOS Intel
	@echo "Installing Python dependencies for macOS Intel..."
	$(PIP) install --upgrade pip
	$(PIP) install -r requirements.txt
	@echo "Python dependencies installed successfully!"

unzip-data: ## Unzip data files
	@echo "Unzipping data files..."
	@if [ -f "data.zip" ] && [ ! -d "data" ]; then \
		unzip -q data.zip; \
		echo "data.zip extracted successfully."; \
	elif [ -d "data" ]; then \
		echo "data/ directory already exists."; \
	else \
		echo "Warning: data.zip not found."; \
	fi
	@if [ -f "day_3/pretrained_transfer_learning/data.zip" ] && [ ! -d "day_3/pretrained_transfer_learning/data" ]; then \
		cd day_3/pretrained_transfer_learning && unzip -q data.zip && cd ../..; \
		echo "day_3/pretrained_transfer_learning/data.zip extracted successfully."; \
	elif [ -d "day_3/pretrained_transfer_learning/data" ]; then \
		echo "day_3/pretrained_transfer_learning/data/ directory already exists."; \
	fi

clean: ## Remove virtual environment and extracted data
	@echo "Cleaning up..."
	@if [ -d "$(VENV)" ]; then \
		rm -rf $(VENV); \
		echo "Virtual environment removed."; \
	fi
	@if [ -d "data" ]; then \
		rm -rf data; \
		echo "data/ directory removed."; \
	fi
	@if [ -d "day_3/pretrained_transfer_learning/data" ]; then \
		rm -rf day_3/pretrained_transfer_learning/data; \
		echo "day_3/pretrained_transfer_learning/data/ directory removed."; \
	fi
	@echo "Cleanup complete."

activate: ## Show activation command for virtual environment
	@echo "To activate the virtual environment, run:"
	@if [ "$(UNAME_S)" = "MINGW" ] || [ "$(UNAME_S)" = "MSYS" ]; then \
		echo "  source $(VENV)/Scripts/activate"; \
	elif [ "$(UNAME_S)" = "Windows" ]; then \
		echo "  $(VENV)\\Scripts\\Activate.ps1"; \
	else \
		echo "  source $(VENV)/bin/activate"; \
	fi
