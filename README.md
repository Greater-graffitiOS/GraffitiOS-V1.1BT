# Graffiti BIOS & Graffiti OS v1.1

Минималистичная графическая операционная система с собственным загрузочным экраном **Graffiti BIOS**, написанная с нуля на ассемблере (x86 16-bit Real Mode).

## Возможности
- **Graffiti BIOS v1.0 & Setup Utility:** POST-тест памяти, звуковой сигнал старта и интерактивное меню настроек.
- **Графика без мерцания:** режим VGA 320x200 (256 цветов) с двойной буферизацией.
- **Управление курсором:** встроенный драйвер PS/2 мыши с поддержкой кликов по иконкам.
- **Приложения:** звуковой синтезатор, смена обоев рабочего стола и вход в Graffiti BIOS Setup.

## Как собрать и запустить
nasm -f bin boot.asm -o boot.bin
nasm -f bin kernel.asm -o kernel.bin
cat boot.bin kernel.bin > graffiti.img
qemu-system-x86_64 -drive format=raw,file=graffiti.img
