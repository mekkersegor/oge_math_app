#!/usr/bin/env python3
"""
Скачивает все задания из репозитория jppinker/oge_math (папки 1/ и 2/ — по 25 задач,
всего 50), парсит problem_text и answer, формирует assets/oge_tasks.json.
"""

import json
import re
import ssl
from pathlib import Path
from urllib.request import urlopen, Request

OUTPUT_PATH = Path(__file__).resolve().parent.parent / "assets" / "oge_tasks.json"
BASE_URL = "https://raw.githubusercontent.com/jppinker/oge_math/main"

# Номер задания 1–25 -> тема (по кодам ФИПИ из problem_data)
PROBLEM_NUM_TO_TOPIC = {
    1: "real_math", 2: "real_math", 3: "real_math", 4: "real_math", 5: "real_math",
    6: "algebra_numbers", 7: "algebra_numbers", 8: "algebra_equations", 9: "algebra_equations",
    10: "real_math", 11: "algebra_functions", 12: "algebra_equations", 13: "algebra_equations",
    14: "real_math", 15: "geometry", 16: "geometry", 17: "geometry", 18: "geometry", 19: "geometry",
    20: "algebra_equations", 21: "real_math", 22: "algebra_functions", 23: "geometry",
    24: "geometry", 25: "geometry",
}
PROBLEM_NUM_TO_DIFFICULTY = {
    n: 1 for n in range(1, 20)
}
PROBLEM_NUM_TO_DIFFICULTY.update({20: 2, 21: 2, 22: 3, 23: 2, 24: 2, 25: 3})


def clean_latex(text):
    """Упрощаем LaTeX до читаемого текста."""
    if not text:
        return ""
    t = text.strip()
    t = re.sub(r"\\includegraphics\[.*?\]\{[^}]*\}", "[рисунок]", t)
    t = re.sub(r"\\begin\{[^}]+\}.*?\\end\{[^}]+\}", " ", t, flags=re.DOTALL)
    t = re.sub(r"\\[a-zA-Z]+\*?(\{[^}]*\})?", " ", t)
    t = re.sub(r"[\\{}]", " ", t)
    t = re.sub(r"\s+", " ", t).strip()
    return t[:2000]  # лимит под отображение


def fetch_url(url):
    req = Request(url, headers={"User-Agent": "OGE-Math-App"})
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    with urlopen(req, timeout=15, context=ctx) as r:
        return r.read().decode("utf-8", errors="replace")


def parse_problem_file(content):
    """Извлекает problem_text и answer из содержимого problem_N.txt."""
    text = ""
    answer = ""
    if "answer:" in content:
        parts = content.split("answer:", 1)
        text = parts[0].replace("problem_text:", "", 1).strip()
        answer = parts[1].strip().split("\n")[0].strip()
    return text, answer


def main():
    tasks = []
    task_id = 1
    for variant in [1, 2]:
        for problem_num in range(1, 26):
            url = f"{BASE_URL}/{variant}/problem_{problem_num}.txt"
            try:
                content = fetch_url(url)
                problem_text, correct_answer = parse_problem_file(content)
                question_text = clean_latex(problem_text) or f"Задание {variant}-{problem_num}"
                topic = PROBLEM_NUM_TO_TOPIC.get(problem_num, "real_math")
                difficulty = PROBLEM_NUM_TO_DIFFICULTY.get(problem_num, 1)
                tasks.append({
                    "id": task_id,
                    "topic": topic,
                    "taskNumber": problem_num,
                    "questionText": question_text,
                    "correctAnswer": correct_answer,
                    "explanationUrl": "",
                    "difficulty": difficulty,
                })
                task_id += 1
                print(f"  {variant}/problem_{problem_num}.txt")
            except Exception as e:
                print(f"  Ошибка {url}: {e}")
    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT_PATH.write_text(json.dumps(tasks, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"Сохранено {len(tasks)} заданий в {OUTPUT_PATH}")


if __name__ == "__main__":
    print("Скачивание заданий с GitHub (jppinker/oge_math)...")
    main()
