# Success Story Refiner

A FastAPI web application that uses OpenAI's GPT models to refine and format project success stories into professional, well-structured HTML documents.

## 📋 Features

- **Three Professional Templates**:
  - **Style 1**: Situation-Task-Action-Result (STAR) format
  - **Style 2**: Before-After-Impact format
  - **Style 3**: Situation + Links format
- **AI-Powered Content Refinement**: Grammar improvement and professional tone
- **URL Preservation**: Automatically extracts and preserves all URLs as clickable links
- **Content Moderation**: Built-in safety checks using OpenAI's moderation API
- **Input Validation**: Length checks and error handling
- **Modern Web Interface**: Clean, user-friendly HTML templates

## 🔧 Prerequisites

- **Python 3.8+** (Tested on Python 3.13.7)
- **OpenAI API Key** (Get one from [OpenAI Platform](https://platform.openai.com/api-keys))
- **Internet Connection** (for API calls)

## 📦 Installation

### Step 1: Clone or Download the Project

```bash
cd UseCase1_Updated
```

### Step 2: Create a Virtual Environment (Recommended)

```bash
# Create virtual environment
python -m venv .venv

# Activate virtual environment
# On Windows:
.venv\Scripts\activate

# On macOS/Linux:
source .venv/bin/activate
```

### Step 3: Install Dependencies

```bash
pip install -r requirements.txt
```

## ⚙️ Configuration

### Create `.env` File

Create a `.env` file in the project root directory with the following variables:

```env
# Required: Your OpenAI API Key
OPENAI_API_KEY=your-api-key-here

# Optional: Model configuration (defaults shown)
LLM_MODEL=gpt-4o-mini
LLM_TEMPERATURE=0.2

# Optional: Server configuration
PORT=5000
DEBUG=1
```

### Environment Variables Explained

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `OPENAI_API_KEY` | ✅ Yes | None | Your OpenAI API key for GPT access |
| `LLM_MODEL` | No | `gpt-4o-mini` | OpenAI model to use (e.g., `gpt-4`, `gpt-4o-mini`) |
| `LLM_TEMPERATURE` | No | `0.2` | Model temperature (0.0-2.0, lower = more focused) |
| `PORT` | No | `5000` | Port number for the web server |
| `DEBUG` | No | `1` | Enable debug mode (1=on, 0=off) |

## 🚀 Running the Application

### Method 1: Using Python Directly

```bash
python app.py
```

The server will start on `http://localhost:5000`

### Method 2: Using the Batch File (Windows)

```bash
.\start_app.bat
```

### Method 3: Using Uvicorn with Auto-Reload

```bash
uvicorn app:create_app --factory --host 0.0.0.0 --port 5000 --reload
```

### Method 4: Using the Helper Script

```bash
python run_fastapi.py
```

## 📡 API Endpoints

### Web Interface

- **`GET /`** - Home page with form to submit stories
- **`GET /style1`** - Style 1 (STAR) template page
- **`GET /style2`** - Style 2 (Before-After-Impact) template page
- **`GET /style3`** - Style 3 (Situation-Links) template page

### API Endpoints

- **`POST /refine`** - Refine story with chosen template
  - Form Parameters:
    - `story` (required): The success story text
    - `template_choice` (required): One of `style1`, `style2`, or `style3`

- **`POST /style1`** - Refine using Style 1 (STAR)
- **`POST /style2`** - Refine using Style 2 (Before-After-Impact)
- **`POST /style3`** - Refine using Style 3 (Situation-Links)

### Health Check

- **`GET /health`** - Check API key configuration and server status
  ```json
  {
    "env_key_set": true,
    "dotenv_path": "/path/to/.env",
    "model": "gpt-4o-mini"
  }
  ```

## 📖 Usage

### Using the Web Interface

1. **Start the server** (see Running the Application above)
2. **Open your browser** and navigate to `http://localhost:5000`
3. **Enter your success story** in the text area
4. **Select a template style** (Style 1, 2, or 3)
5. **Click Submit** to refine your story
6. **View and download** the generated HTML

### Story Requirements

- **Minimum length**: 50 characters
- **Maximum length**: 20,000 characters
- **Content**: Should describe a project success story
- **URLs**: Any URLs in your story will be preserved as clickable links

## 🎨 Template Styles

### Style 1: Situation-Task-Action-Result (STAR)
Best for: Detailed project narratives

**Structure**:
- Story Title
- Situation (2 bullet points)
- Task (2 bullet points)
- Action (2 bullet points)
- Result (2 bullet points, includes URLs)

### Style 2: Before-After-Impact
Best for: Transformation stories

**Structure**:
- Story Title
- Before (2 bullet points)
- After (2 bullet points)
- Impact (2 bullet points, includes URLs)

### Style 3: Situation + Links
Best for: Brief summaries with references

**Structure**:
- Story Title
- Situation (2 bullet points)
- Links (optional, only if URLs present)

## 🐛 Troubleshooting

### Error: Port Already in Use

```
ERROR: [Errno 10048] error while attempting to bind on address ('0.0.0.0', 5000)
```

**Solutions**:

**Option 1: Kill the process using the port**
```bash
# Windows
netstat -ano | findstr :5000
taskkill /PID <process_id> /F

# Linux/macOS
lsof -ti:5000 | xargs kill -9
```

**Option 2: Use a different port**
```bash
# Set PORT environment variable
set PORT=8000  # Windows
export PORT=8000  # Linux/macOS

python app.py
```

### Error: OPENAI_API_KEY not set

**Solution**: Make sure you've created a `.env` file with your API key:
```bash
echo OPENAI_API_KEY=your-api-key-here > .env
```

### Error: Module not found

**Solution**: Install dependencies:
```bash
pip install -r requirements.txt
```

### Story Fails Moderation Check

If you see: "Story failed safety checks (moderation flagged)"

**Solution**: Review your content to ensure it doesn't contain:
- Offensive language
- Inappropriate content
- Spam or malicious text

## 📁 Project Structure

```
UseCase1_Updated/
├── app.py                      # Main FastAPI application
├── requirements.txt            # Python dependencies
├── .env                        # Environment variables (create this)
├── README.md                   # This file
├── start_app.bat              # Windows batch file to start app
├── start_uvicorn.bat          # Alternative start script
├── run_fastapi.py             # Python runner script
├── postman_collection.json    # API testing collection
├── templates/                  # HTML templates
│   ├── index.html             # Home page
│   ├── result.html            # Results display page
│   ├── style1.html            # Style 1 template page
│   ├── style2.html            # Style 2 template page
│   └── style3.html            # Style 3 template page
└── Templates_Images/          # Template preview images
    ├── template_1.png
    ├── template_2.png
    └── template_3.png
```

## 🔐 Security Notes

- **Never commit your `.env` file** to version control
- **Keep your OpenAI API key secret**
- **Use environment variables** for sensitive configuration
- **Monitor API usage** to avoid unexpected costs
- The app includes **content moderation** to filter inappropriate content

## 💰 API Costs

This application uses OpenAI's API, which is a paid service:
- **GPT-4o-mini**: ~$0.15 per 1M input tokens, ~$0.60 per 1M output tokens
- **GPT-4**: Higher cost but better quality
- Check [OpenAI Pricing](https://openai.com/api/pricing/) for current rates

**Cost-saving tips**:
- Use `gpt-4o-mini` for lower costs
- Set appropriate character limits
- Monitor usage in OpenAI dashboard

## 🛠️ Development

### Running with Auto-Reload

For development, use auto-reload to see changes without restarting:

```bash
uvicorn app:create_app --factory --host 0.0.0.0 --port 5000 --reload
```

### Testing the API

You can use the included `postman_collection.json` to test API endpoints with Postman.

### Checking Health Status

```bash
curl http://localhost:5000/health
```

## 📝 Example Input/Output

### Input Story
```
Our team migrated 500 applications to the cloud. 
The project took 6 months and saved $2M annually.
Read more at https://example.com/case-study
```

### Output (Style 1 - Simplified)
```html
<h1>Cloud Migration Success Story</h1>
<h2>Situation</h2>
<ul>
  <li>Our organization operated 500 legacy applications on-premises...</li>
  <li>The infrastructure costs were substantial and scalability limited...</li>
</ul>
<h2>Result</h2>
<ul>
  <li>Successfully migrated all applications with 99.9% uptime...</li>
  <li>Achieved $2M in annual cost savings. <a href="https://example.com/case-study">Read more</a></li>
</ul>
```

## 🤝 Support

For issues or questions:
1. Check the **Troubleshooting** section above
2. Verify your `.env` configuration
3. Check OpenAI API status at [status.openai.com](https://status.openai.com)
4. Review application logs for error details

## 📄 License

This project is provided as-is for internal use.

## 🙏 Acknowledgments

- Built with [FastAPI](https://fastapi.tiangolo.com/)
- Powered by [OpenAI GPT](https://openai.com/)
- Uses [httpx](https://www.python-httpx.org/) for async HTTP requests

---

**Happy Story Refining! 🚀**

