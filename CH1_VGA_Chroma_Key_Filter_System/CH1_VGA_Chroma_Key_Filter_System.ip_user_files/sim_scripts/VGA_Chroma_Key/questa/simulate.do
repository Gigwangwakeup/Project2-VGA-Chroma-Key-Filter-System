onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib VGA_Chroma_Key_opt

do {wave.do}

view wave
view structure
view signals

do {VGA_Chroma_Key.udo}

run -all

quit -force
