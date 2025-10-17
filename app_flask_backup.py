import os
from typing import Optional
from dotenv import load_dotenv, find_dotenv
from fastapi import FastAPI, Request, Form, HTTPException, status
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from fastapi.staticfiles import StaticFiles
import httpx

"""
FastAPI app that refines a success story using OpenAI SDK directly
and makes the LLM return HTML instead of plain text.
"""

def create_app() -> FastAPI:
    # Load .env if present
    dotenv_path = find_dotenv(usecwd=True)
    if dotenv_path:
        load_dotenv(dotenv_path=dotenv_path, override=True)
        os.environ["_DOTENV_PATH"] = dotenv_path
    else:
        os.environ["_DOTENV_PATH"] = ""

    app = FastAPI(title="Success Story Refiner")
    
    # Set up Jinja2 templates
    templates = Jinja2Templates(directory="templates")

    openai_api_key = os.environ.get("OPENAI_API_KEY")
    if not openai_api_key:
        print("Warning: OPENAI_API_KEY not set. Refinement will not work until it's configured.")

    model_name = os.environ.get("LLM_MODEL", "gpt-4o-mini")
    temperature = float(os.environ.get("LLM_TEMPERATURE", "0.2"))

    # 🔹 System instruction: now we ask the LLM to produce HTML
    template_instructions = {
    "style1": (
        "Strictly follow this structure for the HTML output:\n"
        "- Story Title\n"
        "- Situation (2 bullet-point sentences, each >15 words)\n"
        "- Task (2 bullet-point sentences, each >15 words)\n"
        "- Action (2 bullet-point sentences, each >15 words)\n"
        "- Result (2 bullet-point sentences, each >15 words)\n"
        "Rules for bullet points:\n"
        "1. Each bullet must be concise but preserve the full meaning of the user's story.\n"
        "2. If the user story contains any URLs, whether in HTML (<a href=...>) or raw text (starting with http:// or https://), "
        "you MUST include each URL as a clickable link **directly inside one of the Result section bullets**.\n"
        "3. Do NOT create a separate 'Links' section.\n"
        "4. Do not invent URLs, shorten them, or remove any part of the original URL.\n"
        "5. Ensure that every URL in the user's input text is included in the Result section."
    ),
    "style2": (
        "Strictly follow this structure for the HTML output:\n"
        "- Story Title\n"
        "- Before (2 bullet-point sentences, each >15 words)\n"
        "- After (2 bullet-point sentences, each >15 words)\n"
        "- Impact (2 bullet-point sentences, each >15 words)\n"
        "Rules for bullet points:\n"
        "1. Each bullet must be concise but preserve the full meaning of the user's story.\n"
        "2. If the user story contains any URLs, you must include each URL as a clickable link **directly inside one of the Impact section bullets**.\n"
        "3. Do NOT create a separate 'Links' section.\n"
        "4. Do not invent URLs, shorten them, or remove any part of the original URL.\n"
        "5. Ensure that every URL in the user's input text is included in the Impact section."
    ),
    "style3": (
        "CRITICAL: This is STYLE3 template. Do NOT use Style1 or Style2 format.\n"
        "STRICT INSTRUCTION: Your output MUST use ONLY the following structure for the HTML:\n"
        "1. Story Title as a heading (e.g., <h1> or <h2>).\n"
        "2. Situation section: Use a heading (e.g., <h2>Situation</h2>) followed by a <ul> list of 2 bullet-point sentences (>15 words) describing the situation.\n"
        "3. Links section (OPTIONAL): Only include if actual URLs are present in the story. "
        "Use a heading (e.g., <h2>Links</h2>) followed by a <ul> list of links as bullet points. "
        "If no URLs are found in the input, OMIT this section entirely.\n"
        "FORBIDDEN: Do NOT use Task, Action, Result, Before, After, or Impact sections.\n"
        "IMPORTANT: If the input is HTML, extract the text content and URLs from it. Ignore the input HTML structure completely.\n"
        "Do NOT add, remove, or rename sections. Output must be valid full HTML with proper <html>, <head>, and <body> structure.\n"
        "Extract any URLs from the input (whether plain text URLs or HTML <a> tags) and include them in the Links section as clickable links.\n"
        "REMINDER: This is Style3 - only Story Title, Situation, and optional Links sections allowed."
    ),
}

    base_instruction = (
    "You are an expert editor and HTML formatter. "
    "The user will provide a project success story as plain text or HTML. "
    "If input is HTML, extract the text content and any URLs, then ignore the HTML structure. "
    "Improve grammar and clarity while keeping facts intact. "
    "Write in a professional, friendly, and readable tone, as if a manager is writing it for an internal newsletter. "
    "Return valid full HTML (<html>, <head>, <body>). "
    "Strictly follow the selected template structure. "
    "Always use <ul>/<li> for content sections. "
    "For each content section, generate **exactly 2 bullet points**. "
    "Each bullet-point sentence MUST be clear, concise, and more than fifteen words, while sounding natural and professional. "
    "Maintain all important details of the user's story without losing context. "
    "If any URLs are detected in the input, include them as clickable links according to template rules. "
    "Do not invent links or extra content."
)

    @app.get("/", response_class=HTMLResponse)
    async def index(request: Request):
        return templates.TemplateResponse("index.html", {"request": request})

    @app.get("/health")
    async def health():
        return {
            "env_key_set": bool(os.environ.get("OPENAI_API_KEY")),
            "dotenv_path": os.environ.get("_DOTENV_PATH", ""),
            "model": os.environ.get("LLM_MODEL", "gpt-4o-mini"),
        }

    async def _process_story(request: Request, story: str, template_choice: str):
        """Helper function to process story with given template choice"""
        if not story:
            return templates.TemplateResponse("index.html", {
                "request": request, 
                "error": "Please enter your Project Success Story."
            })

        if not os.environ.get("OPENAI_API_KEY"):
            return templates.TemplateResponse("index.html", {
                "request": request,
                "error": "OPENAI_API_KEY is not set. See README to configure your API key."
            })

        # Guardrails: basic length checks
        if len(story) < 50:
            return templates.TemplateResponse("index.html", {
                "request": request,
                "error": "Story is too short. Please provide at least 50 characters."
            })
        if len(story) > 20000:
            return templates.TemplateResponse("index.html", {
                "request": request,
                "error": "Story is too long. Please limit to 20,000 characters."
            })

        # 🔹 Optional: Moderation check
        try:
            api_key = os.environ.get("OPENAI_API_KEY")
            mod_headers = {
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json",
            }
            mod_payload = {"model": "omni-moderation-latest", "input": story}
            async with httpx.AsyncClient(timeout=30.0, trust_env=False) as client:
                mod_resp = await client.post(
                    "https://api.openai.com/v1/moderations",
                    headers=mod_headers,
                    json=mod_payload,
                )
                mod_resp.raise_for_status()
                mod = mod_resp.json()
                if mod.get("results") and mod["results"][0].get("flagged"):
                    return templates.TemplateResponse("index.html", {
                        "request": request,
                        "error": "Story failed safety checks (moderation flagged). Please revise the content."
                    })
        except Exception as e:
            print(f"Warning: Moderation check skipped due to error: {e}")

        try:
            # 🔹 Call OpenAI REST API to refine + generate HTML
            api_key = os.environ.get("OPENAI_API_KEY")
            headers = {
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json",
            }
            # Compose the system instruction based on template choice
            system_instruction = base_instruction + "\n" + template_instructions.get(template_choice, template_instructions["style1"])
            payload = {
                "model": model_name,
                "temperature": temperature,
                "messages": [
                    {"role": "system", "content": system_instruction},
                    {"role": "user", "content": story},
                ],
            }
            async with httpx.AsyncClient(timeout=60.0, trust_env=False) as client:
                resp = await client.post(
                    "https://api.openai.com/v1/chat/completions",
                    headers=headers,
                    json=payload,
                )
                resp.raise_for_status()
                data = resp.json()
                refined_html = data["choices"][0]["message"]["content"]
        except Exception as e2:
            print(f"Error: OpenAI REST call failed: {e2}")
            return templates.TemplateResponse("index.html", {
                "request": request,
                "error": f"Refinement failed: {e2}"
            })

        # 🔹 Since LLM already generates HTML, just use it directly
        return templates.TemplateResponse(
            "result.html",
            {
                "request": request,
                "preview_html": refined_html,
                "html_source": refined_html,
                "template_name": f"Generated by LLM - {template_choice.title()}"
            }
        )

    @app.post("/refine", response_class=HTMLResponse)
    async def refine(request: Request, story: str = Form(...), template_choice: str = Form("style1")):
        story = story.strip()
        return await _process_story(request, story, template_choice)

    @app.get("/style1", response_class=HTMLResponse)
    async def style1_get(request: Request):
        """GET endpoint for Style 1: Situation-Task-Action-Result template"""
        return templates.TemplateResponse("style1.html", {"request": request})
    
    @app.post("/style1", response_class=HTMLResponse)
    async def style1_post(request: Request, story: str = Form(...)):
        """POST endpoint for Style 1: Situation-Task-Action-Result template"""
        story = story.strip()
        return await _process_story(request, story, "style1")

    @app.get("/style2", response_class=HTMLResponse)
    async def style2_get(request: Request):
        """GET endpoint for Style 2: Before-After-Impact template"""
        return templates.TemplateResponse("style2.html", {"request": request})
    
    @app.post("/style2", response_class=HTMLResponse)
    async def style2_post(request: Request, story: str = Form(...)):
        """POST endpoint for Style 2: Before-After-Impact template"""
        story = story.strip()
        return await _process_story(request, story, "style2")

    @app.get("/style3", response_class=HTMLResponse)
    async def style3_get(request: Request):
        """GET endpoint for Style 3: Situation + Links template"""
        return templates.TemplateResponse("style3.html", {"request": request})
    
    @app.post("/style3", response_class=HTMLResponse)
    async def style3_post(request: Request, story: str = Form(...)):
        """POST endpoint for Style 3: Situation + Links template"""
        story = story.strip()
        return await _process_story(request, story, "style3")

    return app

if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("PORT", 5000))
    debug = os.environ.get("DEBUG", "1") == "1"
    app = create_app()
    print(f"Starting FastAPI server on http://localhost:{port}")
    print("Press CTRL+C to stop the server")
    # Disable reload when running directly to avoid import string warning
    uvicorn.run(app, host="0.0.0.0", port=port, reload=False)