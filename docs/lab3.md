# Lab 3: Network Boot Configuration

## Overview
In this lab, I configured my Windows PC to host a minimal Linux file system from an NFS server inside of WSL and configured the DE10 Nano's boot process. 

![Lab_3_Boot_Config](assets/lab03_boot_config.png)

The DE10 will look to the inserted SD Card for instructions on where to continue booting from. We modified the U-Boot environment variables on the SD card to tell the DE10 to boot over Ethernet and where to retrieve our U-Boot script, which is in a TFTP server also hosted within WSL. The U-Boot script instructs the DE10 to load the FPGA with our led-patterns component, retreive the Linux kernel and the Device Tree Blob, enable the bridge between the ARM CPU and the FPGA, and finally to boot the Linux kernel. I debugged some issues that arose during the boot process (mainly typos in the U-Boot script...WHITE SPACE MATTERS) and then verified that I could access the NFS-served file system via a PuTTY terminal. Last, I cross-compiled a "Hello, World" program on my PC for the ARM CPU on the SOC and moved it to the NFS-served Linux file system. From my PuTTY terminal, I could now access the ARM-targeted object file and was able to run it as seen below...

## Deliverables
![Lab_3_HPS_Hello_World](assets/lab03_hello_world_hps.png)
