package main

import (
    "log"
    "net/http"

    "github.com/gorilla/websocket"
)

var upgrader = websocket.Upgrader{
    CheckOrigin: func(r *http.Request) bool { return true },
}

func main() {
    http.HandleFunc("/echo", func(w http.ResponseWriter, r *http.Request) {
        conn, err := upgrader.Upgrade(w, r, nil)
        if err != nil {
            log.Println("Upgrade error:", err)
            return
        }
        defer conn.Close()
        log.Println("Client connected")
        for {
            mt, msg, err := conn.ReadMessage()
            if err != nil {
                log.Println("Client disconnected:", err)
                return
            }
            log.Printf("Received: %s\n", msg)
            conn.WriteMessage(mt, msg)
        }
    })
    log.Println("Echo server listening on :8080")
    log.Fatal(http.ListenAndServe(":8080", nil))
}
