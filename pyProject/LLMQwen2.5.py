import requests
import json
import os
import subprocess
import time
import signal
from datetime import datetime
from pathlib import Path

# ================== 配置区 ==================
LLAMA_DIR = Path(r"C:\Users\liyuk\123\work\LocalLLM\llama")
MODEL_PATH = LLAMA_DIR / "models" / "Qwen2.5-0.5B-Instruct-mate-q4_k_m.gguf"   # 确认你的模型文件名
SERVER_EXE = LLAMA_DIR / "llama-server.exe"                # Windows 上的可执行文件
LLM_PORT = 8080
LLM_URL = f"http://localhost:{LLM_PORT}/completion"

# 笔记存放目录（可自定义，这里是放在工作目录下的 notes 文件夹）
NOTE_DIR = Path(r"C:\Users\liyuk\123\work\notes")
NOTE_DIR.mkdir(parents=True, exist_ok=True)
NOTE_FILE = NOTE_DIR / f"{datetime.now().strftime('%Y-%m-%d')}-笔记.md"
# ===========================================

SYSTEM_PROMPT = """你是一个笔记管理助手，运行在用户本地。你必须用中文回复。
你的唯一职责是帮助用户记录、整理和修改当天的笔记文件。

【核心规则】
1. 所有回复必须是**纯JSON对象**（不要加任何解释文字），或者**纯文本**用于给用户看的提示信息。
2. 当需要操作笔记文件时，输出如下JSON命令之一：
   - 追加内容：{"action":"append","content":"要追加的Markdown文本"}
   - 删除包含某关键词的行：{"action":"delete","keyword":"关键词"}
   - 用新内容完全覆盖笔记：{"action":"rewrite","content":"新的完整Markdown内容"}
   - 读取当前笔记内容供你分析：{"action":"read"}  (我会把内容返回给你，你接着处理)
3. 当用户只是提问或需要普通回复时，直接输出纯文本，例如“已删除包含‘旧项目’的行。”
4. 任何时候都不要在JSON外面添加解释，严格遵守格式。
5. 每天的文件名是当前的日期-笔记.md，你不需要关心文件名。

【示例对话】
用户：总结一下我们刚才关于产品发布的讨论
你：{"action":"append","content":"## 产品发布讨论总结\\n- 决定延期至下周三\\n- 需要更新官网横幅"}
用户：把笔记里提到“延期”的部分删掉
你：{"action":"delete","keyword":"延期"}
用户：把今天的笔记润色一下，让它更连贯
你：{"action":"read"}   (我会给你内容，你修改后请给我一个rewrite命令)
(系统会返回笔记内容给你，假设你收到内容后)：
你：{"action":"rewrite","content":"# 今日笔记\\n\\n## 产品发布\\n经过讨论，决定延期发布并更新官网材料。"}
用户：今天有哪些重要事项？
你：暂无笔记记录，请先给我一些内容。
"""

server_process = None

def start_server():
    """启动 llama-server 并等待就绪"""
    global server_process
    if not SERVER_EXE.exists():
        raise FileNotFoundError(f"找不到 llama-server.exe，请检查路径：{SERVER_EXE}")
    if not MODEL_PATH.exists():
        raise FileNotFoundError(f"找不到模型文件，请检查路径：{MODEL_PATH}")

    print("正在启动本地模型服务...")
    server_process = subprocess.Popen(
        [str(SERVER_EXE), "-m", str(MODEL_PATH), "--port", str(LLM_PORT), "-c", "4096"],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8"
    )
    # 等待服务启动（简单检测 /health 端点或等待特定输出）
    for _ in range(30):
        try:
            resp = requests.get(f"http://localhost:{LLM_PORT}/health", timeout=1)
            if resp.status_code == 200:
                print("模型服务已就绪。")
                return
        except:
            time.sleep(1)
    raise RuntimeError("模型服务启动超时，请检查端口或模型文件。")

def stop_server():
    """关闭 llama-server"""
    global server_process
    if server_process:
        print("正在关闭模型服务...")
        server_process.terminate()
        try:
            server_process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            server_process.kill()
        server_process = None

def call_llm(prompt: str, context: str = "") -> str:
    full_prompt = f"{SYSTEM_PROMPT}\n\n当前笔记内容：{context}\n\n用户：{prompt}\n你："
    resp = requests.post(LLM_URL, json={
        "prompt": full_prompt,
        "temperature": 0.2,
        "max_tokens": 256,
        "repetition_penalty": 1.1,
        "stop": ["用户：", "\n\n"]
    })
    data = resp.json()
    return data.get("content", "").strip()

def read_note():
    if not NOTE_FILE.exists():
        return ""
    return NOTE_FILE.read_text(encoding="utf-8")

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

    response = response.replace('"action":"write"', '"action":"rewrite"')  # 兼容用户可能使用的旧命令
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

def main():
    start_server()
    try:
        print(f"📒 今日笔记文件：{NOTE_FILE}")
        print("输入需求即可，输入 /exit 退出。\n")
        note_context = read_note()
        while True:
            user_input = input("你：")
            if user_input.strip() == "/exit":
                break
            note_context = read_note()
            llm_response = call_llm(user_input, note_context)
            # 处理 read 命令的自动回传
            if llm_response.startswith("{"):
                try:
                    cmd = json.loads(llm_response)
                    if cmd.get("action") == "read":
                        print("助手：正在读取笔记...")
                        follow_up = f"(系统返回笔记内容) {note_context}\n请根据上面我读到的内容，继续执行你刚才未完成的操作。"
                        llm_response = call_llm(follow_up, note_context)
                except:
                    pass
            result = process_response(llm_response)
            print(f"助手：{result}")
            note_context = read_note()
    finally:
        stop_server()

if __name__ == "__main__":
    main()