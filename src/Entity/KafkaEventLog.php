<?php

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'kafka_event_log')]
class KafkaEventLog
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 50)]
    private ?string $eventType = null;

    #[ORM\Column(length: 100)]
    private ?string $entityClass = null;

    #[ORM\Column(type: 'json')]
    private ?array $data = null;

    #[ORM\Column(type: 'datetime')]
    private ?\DateTimeInterface $createdAt = null;

    // Getters and Setters
    public function getId(): ?int { return $this->id; }

    public function getEventType(): ?string { return $this->eventType; }
    public function setEventType(string $eventType): self { $this->eventType = $eventType; return $this; }

    public function getEntityClass(): ?string { return $this->entityClass; }
    public function setEntityClass(string $entityClass): self { $this->entityClass = $entityClass; return $this; }

    public function getData(): ?array { return $this->data; }
    public function setData(array $data): self { $this->data = $data; return $this; }

    public function getCreatedAt(): ?\DateTimeInterface { return $this->createdAt; }
    public function setCreatedAt(\DateTimeInterface $createdAt): self { $this->createdAt = $createdAt; return $this; }
}