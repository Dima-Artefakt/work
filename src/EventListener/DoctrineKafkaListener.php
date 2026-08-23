<?php

namespace App\EventListener;

use App\Service\KafkaEventSender;
use Doctrine\Persistence\Event\LifecycleEventArgs;
use Doctrine\ORM\Events;
use Doctrine\ORM\Event\PostPersistEventArgs;
use Doctrine\ORM\Event\PostUpdateEventArgs;
use Doctrine\ORM\Event\PostRemoveEventArgs;

class DoctrineKafkaListener
{
    public function __construct(
        private KafkaEventSender $eventSender
    ) {}

    // После создания записи
    public function postPersist(PostPersistEventArgs $args): void
    {
        $entity = $args->getObject();
        $this->eventSender->sendEntityEvent($entity, 'created');
    }

    // После обновления записи
    public function postUpdate(PostUpdateEventArgs $args): void
    {
        $entity = $args->getObject();
        $this->eventSender->sendEntityEvent($entity, 'updated');
    }

    // После удаления записи
    public function postRemove(PostRemoveEventArgs $args): void
    {
        $entity = $args->getObject();
        $this->eventSender->sendEntityEvent($entity, 'deleted');
    }
}