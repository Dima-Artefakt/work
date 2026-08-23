<?php

namespace App\Service;

use App\Service\KafkaProducer;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\Serializer\SerializerInterface;

class KafkaEventSender
{
    public function __construct(
        private KafkaProducer $producer,
        private SerializerInterface $serializer
    ) {}

    public function sendEntityEvent(object $entity, string $eventType): void
    {
        // Сериализация сущности в JSON
        $data = $this->serializer->serialize($entity, 'json', [
            'groups' => ['kafka_event'],
            'circular_reference_handler' => function ($object) {
                return $object->getId();
            }
        ]);

        // Формирование сообщения
        $message = json_encode([
            'event' => $eventType, // 'created', 'updated', 'deleted'
            'entity' => get_class($entity),
            'data' => json_decode($data, true),
            'timestamp' => (new \DateTime())->format('c')
        ]);

        // Отправка в Kafka
        $this->producer->send('database_changes', $message);
    }
}