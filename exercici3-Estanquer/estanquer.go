package main

import (
	"context"
	"fmt"
	"log"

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

	// Declaració de cues
	cuaDemanarTabac, _ := ch.QueueDeclare("demanar_tabac", false, false, false, false, nil)
	cuaDemanarMistos, _ := ch.QueueDeclare("demanar_mistos", false, false, false, false, nil)
	cuaDonarTabac, _ := ch.QueueDeclare("donar_tabac", false, false, false, false, nil)
	cuaDonarMistos, _ := ch.QueueDeclare("donar_mistos", false, false, false, false, nil)

	// Declaració de l'intercanvi de tipus FANOUT pel delator
	err = ch.ExchangeDeclare("delator", "fanout", false, false, false, false, nil)
	failOnError(err, "Error al declarar l'intercanvi del delator")

	// Cua pel delator
	cuaAnonima, _ := ch.QueueDeclare("", false, false, true, false, nil)
	ch.QueueBind(cuaAnonima.Name, "", "delator", false, nil)

	// Configuració de comptadors
	comptadorTabac := 1
	comptadorMistos := 1

	// Canals per les peticions de tabac/mistos
	msgsTabac, _ := ch.Consume(cuaDemanarTabac.Name, "", true, false, false, false, nil)
	msgsMistos, _ := ch.Consume(cuaDemanarMistos.Name, "", true, false, false, false, nil)

	// Escolta del delator
	senyalAturada := make(chan bool)
	go func() {
		msgs, _ := ch.Consume(cuaAnonima.Name, "", true, false, false, false, nil)
		for d := range msgs {
			if string(d.Body) == "ALERTA! Que ve la policia" {
				fmt.Println("Uyuyuy la policia! Men vaig")
				senyalAturada <- true
				break
			}
		}
	}()

	// Bucle de treball de l'estanquer
	fmt.Println("Hola, som l'estanquer il·legal")
	for {
		select {
		case <-senyalAturada:
			// Neteja de totes les cues i sortida
			ch.QueuePurge(cuaDemanarTabac.Name, false)
			ch.QueuePurge(cuaDemanarMistos.Name, false)
			ch.QueuePurge(cuaDonarTabac.Name, false)
			ch.QueuePurge(cuaDonarMistos.Name, false)
			fmt.Println(". . . Men duc la taula!!!!")
			return

		case msg := <-msgsTabac:
			if msg.Body != nil {
				cos := fmt.Sprintf("tabac %d", comptadorTabac)
				ch.PublishWithContext(context.Background(), "", cuaDonarTabac.Name, false, false, amqp.Publishing{
					ContentType: "text/plain",
					Body:        []byte(cos),
				})
				fmt.Printf("He posat el tabac %d damunt la taula\n", comptadorTabac)
				comptadorTabac++
			}

		case msg := <-msgsMistos:
			if msg.Body != nil {
				cos := fmt.Sprintf("misto %d", comptadorMistos)
				ch.PublishWithContext(context.Background(), "", cuaDonarMistos.Name, false, false, amqp.Publishing{
					ContentType: "text/plain",
					Body:        []byte(cos),
				})
				fmt.Printf("He posat el misto %d damunt la taula\n", comptadorMistos)
				comptadorMistos++
			}
		}
	}
}
