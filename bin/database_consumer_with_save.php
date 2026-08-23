#!/usr/bin/env php
<?php

require __DIR__.'/../vendor/autoload.php';

use Doctrine\ORM\EntityManagerInterface;
use RdKafka\Conf;
use RdKafka\Consumer;
use RdKafka\TopicConf;
use App\Entity\KafkaEventLog;

// Загружаем Symfony Kernel
use Symfony\Component\Dotenv\Dotenv;

$dotenv = new Dotenv();
$dotenv->load(__DIR__.'/../.env');

$kernel = new \App\Kernel($_SERVER['APP_ENV'] ?? 'dev', true);
$kernel->boot();

/** @var EntityManagerInterface $em */
$em = $kernel->getContainer()->get('doctrine.orm.entity_manager');

// Настройка Kafka
$conf = new Conf();
$conf->set('metadata.broker.list', '192.168.0.112:9092');
$conf->set('group.id', 'database_consumer_with_save');
$conf->set('auto.offset.reset', 'earliest');

$consumer = new Consumer($conf);

$topicConf = new TopicConf();
$topicConf->set('auto.offset.reset', 'earliest');

$topic = $consumer->newTopic('database_changes', $topicConf);
$topic->consumeStart(0, RD_KAFKA_OFFSET_STORED);

echo "🔄 Слушаю изменения и сохраняю в базу...\n";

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

    // ✅ СОХРАНЯЕМ В БАЗУ ДАННЫХ
    try {
        $log = new KafkaEventLog();
        $log->setEventType($data['event'] ?? 'unknown');
        $log->setEntityClass($data['entity'] ?? 'unknown');
        $log->setData($data['data'] ?? []);
        $log->setCreatedAt(new \DateTime());

        $em->persist($log);
        $em->flush();

        echo sprintf(
            "✅ Сохранено в БД: [%s] %s (ID: %d)\n",
            $log->getEventType(),
            $log->getEntityClass(),
            $log->getId()
        );
    } catch (\Exception $e) {
        echo "❌ Ошибка сохранения: " . $e->getMessage() . "\n";
    }
}