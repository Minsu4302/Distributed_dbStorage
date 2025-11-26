#!/usr/bin/env python3
from pymongo import MongoClient, ReadPreference
from pymongo.errors import ServerSelectionTimeoutError, PyMongoError
import random
import time

# mongos가 떠 있는 rs1의 내부 IP로 바꿔줘
MONGOS_HOST = "192.168.0.42"
MONGOS_PORT = 27020

URI = f"mongodb://{MONGOS_HOST}:{MONGOS_PORT}/?directConnection=false"

def main():
    print(f"[+] Connecting to mongos at {URI}")
    client = MongoClient(
        URI,
        serverSelectionTimeoutMS=5000,
    )

    try:
        print("[+] server_info:", client.server_info())
    except ServerSelectionTimeoutError as e:
        print("[!] Server selection error:", e)
        return

    db = client["labdb"]
    col = db["orders"]

    # 간단 쓰기 테스트
    print("[+] Inserting 10 test documents...")
    docs = []
    for i in range(10):
        user_id = random.randint(10000, 20000)
        docs.append({
            "user_id": user_id,
            "item": f"test-item-{i}",
            "price": random.randint(1000, 5000),
            "created_at": time.time(),
        })

    try:
        result = col.insert_many(docs)
        print(f"[+] Inserted {len(result.inserted_ids)} docs")
    except PyMongoError as e:
        print("[!] Insert error:", e)
        return

    # 읽기 테스트
    try:
        count = col.count_documents({})
        print(f"[+] Total documents in labdb.orders: {count}")
    except PyMongoError as e:
        print("[!] Count error:", e)

    # 특정 user_id 하나 조회
    sample_user_id = docs[0]["user_id"]
    try:
        doc = col.find_one({"user_id": sample_user_id})
        print(f"[+] Example find_one(user_id={sample_user_id}): {doc}")
    except PyMongoError as e:
        print("[!] Find error:", e)

    client.close()
    print("[+] Done")

if __name__ == "__main__":
    main()
