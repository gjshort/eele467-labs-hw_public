#!/bin/bash
HPS_LED_CONTROL="/sys/devices/platform/ff200020.led_patterns/hps_led_control"
BASE_PERIOD="/sys/devices/platform/ff200020.led_patterns/base_period"
LED_REG="/sys/devices/platform/ff200020.led_patterns/led_reg"

# Enable software control
echo 1 > $HPS_LED_CONTROL

for i in {1..5}; do
	echo 0xBB > $LED_REG
	sleep 0.25
	echo 0xDD > $LED_REG
	sleep 0.25
done

echo 0x20 > $BASE_PERIOD

echo 0 > $HPS_LED_CONTROL
