<?php

namespace App\MessageHandler;

use App\Message\MyEvent;
use Symfony\Component\Messenger\Attribute\AsMessageHandler;

#[AsMessageHandler]
class MyEventHandler
{
    public function __invoke(MyEvent $message): void
    {
        file_put_contents('php://stdout', 'Получено сообщение: ' . $message->getContent() . PHP_EOL);
    }
}