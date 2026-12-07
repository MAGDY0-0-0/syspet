# Our design choices

## A. Log format
`data/history.csv`, CSV with a header line, one line every 5 seconds:
`time,epoch,cpu,mem,disk_free_mb,load1,procs,mood`

## B. Thresholds
Filled in from our stress tests (step 11). First guesses: tired at CPU 70 %, hungry under 5 GB free.

## C. Personality
BIMO: a handheld game console with a round screen, a joystick, two buttons and a red tarboosh.
It talks short and cheerful. Habit: its buttons blink when the network is busy.

## D. Extra metric
Number of processes (WSL has no temperature sensor): too many processes = feverish.

## E. Report style
A table of min / average / max for the last hour and one CPU + memory chart.
