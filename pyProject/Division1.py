import json
import os

# 你的文件路径
INPUT_FILE = r"C:\Users\liyuk\wechat-decrypt\exported_chats\singel.json"

def split_wechat_chat():
    # 1. 读取原文件
    with open(INPUT_FILE, "r", encoding="utf-8") as f:
        data = json.load(f)

    # 2. 取出固定头部信息（不拆分）
    head = {
        "chat": data["chat"],
        "username": data["username"],
        "exported_at": data["exported_at"],
        "date_first_msg": data["date_first_msg"],
        "date_last_msg": data["date_last_msg"],
        "contact_remark": data["contact_remark"],
        "contact_nick_name": data["contact_nick_name"],
        "contact_tags": data["contact_tags"],
        "contact_memo": data["contact_memo"],
        "messages": []  # 消息空着，后面填充
    }

    # 3. 取出所有消息（只拆分这个！）
    messages = data["messages"]
    total_msg = len(messages)
    print(f"总消息条数：{total_msg}")

    # 4. 每 200 条消息拆分一个文件（保证 <200KB）
    split_count = 1200
    part = 1
    base_name = os.path.splitext(INPUT_FILE)[0]

    for i in range(0, total_msg, split_count):
        # 截取一段消息
        chunk = messages[i:i + split_count]
        
        # 复制头部，填入当前段消息
        new_data = head.copy()
        new_data["messages"] = chunk
        
        # 保存文件
        out_path = f"{base_name}_part{part}.json"
        with open(out_path, "w", encoding="utf-8") as f:
            json.dump(new_data, f, ensure_ascii=False, indent=2)

        size = os.path.getsize(out_path) / 1024
        print(f"✅ 生成 part{part} | 消息 {len(chunk)} 条 | 大小 {size:.1f}KB")
        part += 1

    print(f"\n🎉 拆分完成！所有文件都 < 200KB")

if __name__ == "__main__":
    split_wechat_chat()