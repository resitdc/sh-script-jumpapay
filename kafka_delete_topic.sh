#!/bin/bash

TOPIC_NAME=$1
KAFKA_DIR="/opt/kafka"
KAFKA_CONFIG="$KAFKA_DIR/config/server.properties"
KAFKA_LOG_DIR="/tmp/kafka-logs" # ganti kalau kamu pakai lokasi lain

if [ -z "$TOPIC_NAME" ]; then
  echo "⚠ Gunakan: $0 nama_topic"
  exit 1
fi

echo "📌 Mengaktifkan delete.topic.enable=true..."
grep -q "^delete.topic.enable=" "$KAFKA_CONFIG" && \
  sed -i "s/^delete.topic.enable=.*/delete.topic.enable=true/" "$KAFKA_CONFIG" || \
  echo "delete.topic.enable=true" >> "$KAFKA_CONFIG"

echo "♻ Restart Kafka broker..."
$KAFKA_DIR/bin/kafka-server-stop.sh
sleep 3
$KAFKA_DIR/bin/kafka-server-start.sh -daemon "$KAFKA_CONFIG"
sleep 5

echo "🗑 Menghapus topic $TOPIC_NAME..."
$KAFKA_DIR/bin/kafka-topics.sh --delete --topic "$TOPIC_NAME" --bootstrap-server localhost:9092

echo "⏳ Tunggu 5 detik..."
sleep 5

# Cek apakah masih ada
EXISTS=$($KAFKA_DIR/bin/kafka-topics.sh --list --bootstrap-server localhost:9092 | grep -w "$TOPIC_NAME")
if [ ! -z "$EXISTS" ]; then
  echo "⚠ Topik masih ada, hapus manual dari log Kafka..."
  find "$KAFKA_LOG_DIR" -type d -name "${TOPIC_NAME}-*" -exec rm -rf {} +
  echo "♻ Restart Kafka broker lagi..."
  $KAFKA_DIR/bin/kafka-server-stop.sh
  sleep 3
  $KAFKA_DIR/bin/kafka-server-start.sh -daemon "$KAFKA_CONFIG"
fi

echo "✅ Selesai."
