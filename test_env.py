import os
from dotenv import load_dotenv
from pathlib import Path

dotenv_path = Path(__file__).parent / ".env"
print("DEBUG dotenv_path =", dotenv_path)

success = load_dotenv(dotenv_path=dotenv_path, override=True)
print("DEBUG loaded =", success)

print("DEBUG OPENAI_API_KEY =", os.environ.get("OPENAI_API_KEY"))
