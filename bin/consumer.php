#!/usr/bin/env php
<?php

require __DIR__.'/../vendor/autoload.php';

use RdKafka\Conf;
use RdKafka\Consumer;
use RdKafka\TopicConf;

$conf = new Conf();
$conf->set('metadata.broker.list', '192.168.0.112:9092');
$conf->set('group.id', 'my_app_consumer');
$conf->set('enable.auto.offset.store', 'false');

$consumer = new Consumer($conf);

$topicConf = new TopicConf();
$topicConf->set('auto.offset.reset', 'earliest');

$topic = $consumer->newTopic('my_topic', $topicConf);
$topic->consumeStart(0, RD_KAFKA_OFFSET_STORED);

echo "Консьюмер запущен, жду сообщений...\n";

while (true) {
    $message = $topic->consume(0, 10000);
    if ($message->err) {
        continue;
    }
    echo 'Получено сообщение: ' . $message->payload . PHP_EOL;
}