#!/usr/bin/env php
<?php

require __DIR__.'/../vendor/autoload.php';

use RdKafka\Conf;
use RdKafka\Consumer;
use RdKafka\TopicConf;

$conf = new Conf();
$conf->set('metadata.broker.list', '192.168.0.112:9092');
$conf->set('group.id', 'database_consumer_group');
$conf->set('auto.offset.reset', 'earliest');

$consumer = new Consumer($conf);

$topicConf = new TopicConf();
$topicConf->set('auto.offset.reset', 'earliest');

$topic = $consumer->newTopic('database_changes', $topicConf);
$topic->consumeStart(0, RD_KAFKA_OFFSET_STORED);

echo "🔄 Слушаю изменения в базе данных...\n";

while (true) {
    $message = $topic->consume(0, 1000);
    
    if (!$message || $message->err) {
        continue;
    }

    if (empty($message->payload)) {
        continue;
    }

    $data = json_decode($message->payload, true);
    
    if ($data === null) {
        echo "⚠️ Невалидный JSON: " . $message->payload . "\n";
        continue;
    }

    echo sprintf(
        "📦 [%s] %s: %s\n",
        $data['event'] ?? 'unknown',
        $data['entity'] ?? 'unknown',
        json_encode($data['data'] ?? [], JSON_UNESCAPED_UNICODE)
    );
}
