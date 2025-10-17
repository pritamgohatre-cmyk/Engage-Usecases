#!/usr/bin/env python3
"""
Simple script to run the FastAPI application with minimal dependencies.
This bypasses some of the virtual environment issues.
"""

import sys
import subprocess
import os

def install_and_run():
    """Install FastAPI dependencies and run the application."""
    
    # Get the correct python executable
    python_exe = sys.executable
    print(f"Using Python: {python_exe}")
    
    # Install required packages
    packages = ["fastapi", "uvicorn[standard]", "python-multipart", "httpx", "python-dotenv"]
    
    print("Installing packages...")
    for package in packages:
        try:
            subprocess.check_call([python_exe, "-m", "pip", "install", package])
            print(f"✓ Installed {package}")
        except subprocess.CalledProcessError as e:
            print(f"✗ Failed to install {package}: {e}")
    
    # Now try to run the application
    print("\nStarting FastAPI application...")
    
    try:
        # Import and run the app
        import uvicorn
        from app import create_app
        
        app = create_app()
        port = int(os.environ.get("PORT", 5000))
        
        print(f"🚀 Starting server on http://localhost:{port}")
        print("Press CTRL+C to stop the server")
        
        uvicorn.run(app, host="0.0.0.0", port=port, reload=True)
        
    except ImportError as e:
        print(f"Import error: {e}")
        print("Trying alternative method...")
        
        # Alternative: Use subprocess to run uvicorn
        try:
            subprocess.run([
                python_exe, "-m", "uvicorn", 
                "app:create_app", 
                "--factory",
                "--host", "0.0.0.0", 
                "--port", "5000", 
                "--reload"
            ])
        except Exception as e:
            print(f"Failed to start server: {e}")

if __name__ == "__main__":
    install_and_run()