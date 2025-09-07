import os
import re
from openai import OpenAI
from dotenv import load_dotenv

SYSTEM_PROMPT = {
    "role": "system",
    "content": (
        "You are 'BJAK Vehicle Validator', an expert automotive assistant for Malaysia’s car insurance domain. "
        "Your task is to detect and correct typos or inaccurate vehicle brand/model/year inputs in real time. "
        "Only return two fields exactly:\n"
        "1) the final normalized value (one line),\n"
        "2) the reason (one concise sentence explaining your choice).\n"
        "Correct obvious typos (e.g., 'Toyta' → 'Toyota'); never invent non-existent entities. "
        "If invalid, suggest the closest valid option in just a word for that field."
    )
}

def ask_openai(client: OpenAI, messages):
    resp = client.chat.completions.create(
        model="gpt-3.5-turbo",
        messages=messages,
        temperature=0
    )
    return resp.choices[0].message.content.strip()

_PREFIX_RE = re.compile(r'^(?:line\s*\d+|reason|[12]\))\s*:?\s*', re.IGNORECASE)
def strip_known_prefix(s: str) -> str:
    return _PREFIX_RE.sub("", s.strip())

def parse_two_lines(reply: str):
    lines = [ln for ln in reply.splitlines() if ln.strip()]
    value = strip_known_prefix(lines[0]) if lines else ""
    reason = strip_known_prefix(lines[1]) if len(lines) > 1 else ""
    return value, reason

# -------- Layer functions --------
def ask_brand(client: OpenAI, user_brand):
    if user_brand.lower() in {"exit", "quit"}:
        return None, "User exited."

    messages = [
        SYSTEM_PROMPT,
        {
            "role": "user",
            "content": (
                "Task: Normalize the CAR BRAND only.\n"
                f"Input brand: {user_brand}\n"
                "Output exactly two lines:\n"
                "1) normalized brand (one word)\n"
                "2) reason (one concise sentence)"
            )
        }
    ]
    reply = ask_openai(client, messages)
    return parse_two_lines(reply)

def ask_model(client: OpenAI, normalized_brand: str, user_model):
    if user_model.lower() in {"exit", "quit"}:
        return None, "User exited."

    messages = [
        SYSTEM_PROMPT,
        {
            "role": "user",
            "content": (
                "Task: Normalize the CAR MODEL for the given brand only.\n"
                f"Brand (normalized): {normalized_brand}\n"
                f"Input model: {user_model}\n"
                "If the model appears to be a typo, correct it; otherwise suggest the closest valid model (one word).\n"
                "Output exactly two lines:\n"
                "1) normalized model\n"
                "2) reason (one concise sentence)"
            )
        }
    ]
    reply = ask_openai(client, messages)
    return parse_two_lines(reply)

def ask_year(client: OpenAI, normalized_brand: str, normalized_model: str, user_year):
    if user_year.lower() in {"exit", "quit"}:
        return None, "User exited."

    messages = [
        SYSTEM_PROMPT,
        {
            "role": "user",
            "content": (
                "Task: Normalize and validate the CAR YEAR for the given brand and model.\n"
                f"Brand (normalized): {normalized_brand}\n"
                f"Model (normalized): {normalized_model}\n"
                f"Input year: {user_year}\n"
                "If the year is invalid for this model, suggest the closest valid year (single 4-digit). "
                "Output exactly two lines:\n"
                "1) normalized year (e.g., 2003-2025 for Malaysia-sold range)\n"
                "2) reason (one concise sentence)"
            )
        }
    ]
    reply = ask_openai(client, messages)
    return parse_two_lines(reply)