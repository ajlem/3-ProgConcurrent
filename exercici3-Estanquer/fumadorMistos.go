package main

import (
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

	// Declaració de cues
	cuaEntrega, _ := ch.QueueDeclare("donar_mistos", false, false, false, false, nil)
	cuaPeticio, _ := ch.QueueDeclare("demanar_mistos", false, false, false, false, nil)

	// Declaració de l'intercanvi de tipus FANOUT pel delator
	err = ch.ExchangeDeclare("delator", "fanout", false, false, false, false, nil)
	failOnError(err, "Error al declarar l'intercanvi pel delator")

	// Cua pel delator
	cuaAnonima, _ := ch.QueueDeclare("", false, false, true, false, nil)
	ch.QueueBind(cuaAnonima.Name, "", "delator", false, nil)

	// Canals per consumir missatges
	msgs, _ := ch.Consume(cuaEntrega.Name, "", true, false, false, false, nil)
	senyalAturada := make(chan bool)

	// Escolta el delator
	go func() {
		msgs, _ := ch.Consume(cuaAnonima.Name, "", true, false, false, false, nil)
		for d := range msgs {
			if string(d.Body) == "ALERTA! Que ve la policia" {
				fmt.Println("Anem que ve la policia!")
				senyalAturada <- true
				break
			}
		}
	}()

	// Bucle de demanar
	fmt.Println("Sóm fumador. Tinc tabac però em falten mistos.")
	for {
		select {
		case <-senyalAturada:
			//fmt.Println("[Debug] senyalAturada :)")
			return
		default:
			fmt.Println("Me dones un altre misto?")
			ch.Publish("", cuaPeticio.Name, false, false, amqp.Publishing{
				ContentType: "text/plain",
				Body:        []byte("Demano Mistos"),
			})
			//fmt.Println("[Debug] Esperant tabac...")

			entregaRebuda := false
			for !entregaRebuda {
				select {
				case d := <-msgs:
					fmt.Printf("He agafat el %s. Gràcies!\n", d.Body)
					entregaRebuda = true
				case <-time.After(1 * time.Second):
					// Continuar esperant fins que arribi el estanquer
				}
			}

			// Espera abans de la pròxima petició
			fmt.Println(". . .")
			time.Sleep(3 * time.Second)
		}
	}
}
