<?php

namespace App\Controller;

use App\Service\KafkaProducer;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\Routing\Annotation\Route;

class KafkaController extends AbstractController
{
    #[Route('/kafka/send', name: 'kafka_send')]
    public function send(KafkaProducer $producer): JsonResponse
    {
        $producer->send('my_topic', 'Привет, Kafka!');

        return $this->json(['status' => 'Сообщение отправлено!']);
    }
}