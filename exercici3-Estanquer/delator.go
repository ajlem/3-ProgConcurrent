package main

import (
	"context"
	"fmt"
	"log"
	"time"

	amqp "github.com/rabbitmq/amqp091-go"
)

func failOnError(err error, msg string) {
	if err != nil {
		log.Panicf("%s: %s", msg, err)
	}
}

func main() {
	conn, err := amqp.Dial("amqp://guest:guest@localhost:5672/")
	failOnError(err, "Failed to connect to RabbitMQ")
	defer conn.Close()

	ch, err := conn.Channel()
	failOnError(err, "Failed to open a channel")
	defer ch.Close()

	err = ch.ExchangeDeclare("delator", "fanout", false, false, false, false, nil)
	failOnError(err, "Error al declarar l'intercanvi")

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	fmt.Println("No sóm fumador. ALERTA! Que ve la policia")
	//time.Sleep(3 * time.Second) //OPCIONAL: Temps d'espera entre que comença el delator i avisa realment

	cos := "ALERTA! Que ve la policia"
	err = ch.PublishWithContext(ctx, "delator", "", false, false, amqp.Publishing{
		ContentType: "text/plain",
		Body:        []byte(cos),
	})
	failOnError(err, "Error al publicar el missatge")
	//fmt.Println("[Debug] EN TEORIA se ha enviado el mensaje de delator")
}
