#include <stdio.h>
#include <string.h>
#include <stdbool.h>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

#include "driver/uart.h"
#include "driver/gpio.h"

#include "esp_log.h"


// UART CONFIG

// UART0 is normally used for USB serial monitor.
// Use UART2 for ESP32 <-> FPGA.
#define FPGA_UART_PORT      UART_NUM_2

#define FPGA_UART_TX_PIN    GPIO_NUM_17   // ESP32 TX -> FPGA RX
#define FPGA_UART_RX_PIN    GPIO_NUM_16   // ESP32 RX <- FPGA TX

#define FPGA_UART_BAUD      115200
#define USB_CONSOLE_BAUD    115200

#define UART_RX_BUF_SIZE    1024
#define UART_TX_BUF_SIZE    1024

static const char *TAG = "SMART_LOCK_ESP32";

// SEND COMMAND TO FPGA
static void send_to_fpga(const char *cmd)
{
    uart_write_bytes(FPGA_UART_PORT, cmd, strlen(cmd));
    uart_write_bytes(FPGA_UART_PORT, "\n", 1);

    ESP_LOGI(TAG, "[ESP32 -> FPGA] %s", cmd);
}

// HANDLE FPGA RESPONSE
static void handle_fpga_line(const char *line)
{
    ESP_LOGI(TAG, "[FPGA -> ESP32] %s", line);

    if (strcmp(line, "GRANTED") == 0) {
        ESP_LOGI(TAG, "Access granted by FPGA.");
    }
    else if (strcmp(line, "DENIED") == 0) {
        ESP_LOGW(TAG, "Access denied by FPGA.");
    }
    else if (strcmp(line, "LOCKED") == 0) {
        ESP_LOGI(TAG, "Lock status: LOCKED.");
    }
    else if (strcmp(line, "UNLOCKED") == 0) {
        ESP_LOGI(TAG, "Lock status: UNLOCKED.");
    }
    else if (strcmp(line, "ERR") == 0) {
        ESP_LOGW(TAG, "FPGA reported unknown command.");
    }
    else {
        ESP_LOGW(TAG, "Unknown FPGA message: %s", line);
    }
}

// FPGA UART RX TASK
static void fpga_uart_rx_task(void *arg)
{
    uint8_t rx_byte;
    char line_buf[128];
    int line_idx = 0;

    while (true) {
        int len = uart_read_bytes(
            FPGA_UART_PORT,
            &rx_byte,
            1,
            pdMS_TO_TICKS(100)
        );

        if (len > 0) {
            char c = (char)rx_byte;

            if (c == '\n' || c == '\r') {
                if (line_idx > 0) {
                    line_buf[line_idx] = '\0';
                    handle_fpga_line(line_buf);
                    line_idx = 0;
                }
            }
            else {
                if (line_idx < ((int)sizeof(line_buf) - 1)) {
                    line_buf[line_idx++] = c;
                }
                else {
                    line_idx = 0;
                    ESP_LOGW(TAG, "FPGA RX line buffer overflow. Buffer cleared.");
                }
            }
        }
    }
}

// USB CONSOLE TASK
static void print_help(void)
{
    printf("\n");
    printf("===== ESP32 Smart Lock ESP-IDF Console =====\n");
    printf("Type one character and press Enter:\n");
    printf("u = send UNLOCK\n");
    printf("l = send LOCK\n");
    printf("f = send FACE_OK\n");
    printf("b = send FACE_BAD\n");
    printf("s = send STATUS\n");
    printf("? = show help\n");
    printf("===========================================\n");
    printf("\n");
}

static void handle_console_char(char c)
{
    switch (c) {
        case 'u':
        case 'U':
            send_to_fpga("UNLOCK");
            break;

        case 'l':
        case 'L':
            send_to_fpga("LOCK");
            break;

        case 'f':
        case 'F':
            send_to_fpga("FACE_OK");
            break;

        case 'b':
        case 'B':
            send_to_fpga("FACE_BAD");
            break;

        case 's':
        case 'S':
            send_to_fpga("STATUS");
            break;

        case '?':
            print_help();
            break;

        case '\n':
        case '\r':
            break;

        default:
            printf("Unknown console command: %c\n", c);
            print_help();
            break;
    }
}

static void usb_console_task(void *arg)
{
    print_help();

    while (true) {
        int c = getchar();

        if (c != EOF) {
            handle_console_char((char)c);
        }

        vTaskDelay(pdMS_TO_TICKS(10));
    }
}

// UART INIT
static void init_fpga_uart(void)
{
    uart_config_t uart_config = {
        .baud_rate = FPGA_UART_BAUD,
        .data_bits = UART_DATA_8_BITS,
        .parity    = UART_PARITY_DISABLE,
        .stop_bits = UART_STOP_BITS_1,
        .flow_ctrl = UART_HW_FLOWCTRL_DISABLE,
        .source_clk = UART_SCLK_DEFAULT,
    };

    ESP_ERROR_CHECK(uart_param_config(FPGA_UART_PORT, &uart_config));

    ESP_ERROR_CHECK(uart_set_pin(
        FPGA_UART_PORT,
        FPGA_UART_TX_PIN,
        FPGA_UART_RX_PIN,
        UART_PIN_NO_CHANGE,
        UART_PIN_NO_CHANGE
    ));

    ESP_ERROR_CHECK(uart_driver_install(
        FPGA_UART_PORT,
        UART_RX_BUF_SIZE,
        UART_TX_BUF_SIZE,
        0,
        NULL,
        0
    ));

    ESP_LOGI(TAG, "FPGA UART initialized.");
    ESP_LOGI(TAG, "ESP32 TX GPIO%d -> FPGA RX", FPGA_UART_TX_PIN);
    ESP_LOGI(TAG, "ESP32 RX GPIO%d <- FPGA TX", FPGA_UART_RX_PIN);
}


// MAIN
void app_main(void)
{
    ESP_LOGI(TAG, "ESP32 Smart Lock ESP-IDF firmware starting...");

    init_fpga_uart();

    xTaskCreate(
        fpga_uart_rx_task,
        "fpga_uart_rx_task",
        4096,
        NULL,
        10,
        NULL
    );

    xTaskCreate(
        usb_console_task,
        "usb_console_task",
        4096,
        NULL,
        5,
        NULL
    );
}