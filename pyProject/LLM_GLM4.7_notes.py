import requests
import json
import time
from datetime import datetime
from pathlib import Path

# ================== 配置区 ==================
ZHIPU_API_KEY = "a6a03105016f42bea8b2a02e0248c924.s26wGu7F3xxogwbi"  # 替换为你的真实 Key
ZHIPU_URL = "https://open.bigmodel.cn/api/paas/v4/chat/completions"
ZHIPU_MODEL = "GLM-4.7-Flash"

NOTE_DIR = Path(r"C:\Users\liyuk\123\work\notes")
NOTE_DIR.mkdir(parents=True, exist_ok=True)
NOTE_FILE = NOTE_DIR / f"{datetime.now().strftime('%Y-%m-%d')}-笔记.md"

# ================== 提示词 ==================
NOTE_SYSTEM_PROMPT = """你是一个笔记管理助手。你必须用中文回复。
你的唯一职责是帮助用户记录、整理和修改当天的笔记文件。

【核心规则】
1. 所有回复必须是**纯JSON对象**，或者**纯文本**用于给用户看的提示信息。
2. 操作笔记时输出如下JSON命令之一：
   - 追加：{"action":"append","content":"Markdown文本"}
   - 删除包含某关键词的行：{"action":"delete","keyword":"关键词"}
   - 完全覆盖：{"action":"rewrite","content":"完整Markdown内容"}
   - 读取笔记：{"action":"read"}
3. 普通提问直接回复纯文本。
4. 任何时候不要给JSON外添加解释。
"""

# ================== API 调用 ==================
def call_zhipu(messages: list, retries: int = 2) -> str:
    # 清洗 API Key：只保留 ASCII 可见字符
    clean_key = ''.join(c for c in ZHIPU_API_KEY if 32 <= ord(c) <= 126)
    headers = {
        "Authorization": f"Bearer {clean_key}",
        "Content-Type": "application/json"
    }
    payload = {
        "model": ZHIPU_MODEL,
        "messages": messages,
        "temperature": 0.3,
        "max_tokens": 2048,
    }

    for attempt in range(retries + 1):
        try:
            resp = requests.post(ZHIPU_URL, headers=headers, json=payload, timeout=30)
        except requests.exceptions.RequestException as e:
            print(f"❌ 网络请求失败: {e}")
            if attempt < retries:
                time.sleep(4)
                continue
            else:
                raise RuntimeError("多次重试后网络依然异常。")

        try:
            data = resp.json()
        except json.JSONDecodeError:
            print(f"❌ API 返回非 JSON 内容:\n{resp.text}")
            raise RuntimeError("API 返回格式异常，不是 JSON。")

        if resp.status_code == 200 and "choices" in data:
            return data["choices"][0]["message"]["content"]

        if resp.status_code == 429 or "rate_limit" in str(data).lower():
            wait = 4 if attempt < retries else 0
            if wait:
                print(f"⏳ 并发限制，等待 {wait} 秒后重试（第 {attempt+1} 次）...")
                time.sleep(wait)
                continue
            else:
                raise RuntimeError(f"API 调用频率过高，请稍后重试。完整返回: {data}")

        error_msg = f"API 调用失败。状态码：{resp.status_code}，完整返回：{data}"
        print(f"❌ {error_msg}")
        raise RuntimeError(error_msg)

    raise RuntimeError("达到最大重试次数，调用失败。")


def call_llm(prompt: str, context: str) -> str:
    messages = [
        {"role": "system", "content": NOTE_SYSTEM_PROMPT},
        {"role": "user", "content": f"当前笔记内容：{context}\n\n用户：{prompt}"}
    ]
    return call_zhipu(messages)


# ================== 文件操作 ==================
def read_note():
    return NOTE_FILE.read_text(encoding="utf-8") if NOTE_FILE.exists() else ""

def write_note(content: str):
    NOTE_FILE.write_text(content, encoding="utf-8")

def append_note(content: str):
    with NOTE_FILE.open("a", encoding="utf-8") as f:
        f.write("\n" + content)

def delete_lines(keyword: str):
    lines = read_note().split("\n")
    new_lines = [line for line in lines if keyword not in line]
    write_note("\n".join(new_lines))

def process_response(response: str):
    response = response.replace('"action":"write"', '"action":"rewrite"')
    try:
        cmd = json.loads(response)
        action = cmd.get("action")
        if action == "append":
            append_note(cmd["content"])
            return "内容已追加。"
        elif action == "delete":
            delete_lines(cmd["keyword"])
            return f"已删除包含“{cmd['keyword']}”的行。"
        elif action == "rewrite":
            write_note(cmd["content"])
            return "笔记已更新。"
        elif action == "read":
            content = read_note()
            return content if content else "笔记暂无内容。"
        else:
            return "未知命令。"
    except json.JSONDecodeError:
        return response


# ================== 主循环 ==================
def main():
    print("📒 使用智谱 GLM-4.7-Flash API（免费）")
    print(f"今日笔记文件：{NOTE_FILE}")
    print("直接输入内容即可记录笔记，支持追加、删除、润色、读取。")
    print("输入 /exit 退出。\n")

    note_context = read_note()
    while True:
        user_input = input("你：")
        if user_input.strip() == "/exit":
            break

        note_context = read_note()
        try:
            llm_response = call_llm(user_input, note_context)
            # 处理 read 命令自动回传
            if llm_response.startswith("{"):
                try:
                    cmd = json.loads(llm_response)
                    if cmd.get("action") == "read":
                        print("助手：正在读取笔记...")
                        follow_up = f"(系统返回笔记内容) {note_context}\n请继续你刚才的操作。"
                        llm_response = call_llm(follow_up, note_context)
                except:
                    pass
            result = process_response(llm_response)
            print(f"助手：{result}")
        except RuntimeError as e:
            print(f"操作失败: {e}")
            continue

        note_context = read_note()

if __name__ == "__main__":
    main()