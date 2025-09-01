.MODEL SMALL
.STACK 100H

.DATA
notas DB 15 DUP(0)       ;  Tamaño del arreglo de notas
suma  DW 0
promedio_entero DB 0
promedio_decimal DB 0
msg DB "Promedio = $"
punto DB ".$"
msg_ingreso DB "Ingrese 10 notas (0-100):", 13, 10, "$"
msg_nota DB 13, 10, "Nota $"
msg_dospuntos DB ": $"
buffer DB 6, ?, 6 DUP('$') ; buffer para entrada
contador DB 1              ; contador para número de nota


.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; ------------------------------
    ; Solicitar ingreso de 10 notas
    ; ------------------------------
    LEA DX, msg_ingreso
    MOV AH, 09H
    INT 21H

    MOV CX, 15         ; Número de estudiantes en el bucle de ingreso)
    LEA DI, notas      ; apuntador al arreglo
    MOV contador, 1    ; iniciar contador en 1

ingreso_loop:
    PUSH CX           ; Guardar contador principal
    
    ; Mostrar mensaje de ingreso
    CALL nueva_linea
    LEA DX, msg_nota
    MOV AH, 09H
    INT 21H
    
    ; Mostrar número de nota
    MOV AL, contador
    CALL print_number  ; Cambiado para manejar números de 2 dígitos
    
    LEA DX, msg_dospuntos
    MOV AH, 09H
    INT 21H

    ; Leer entrada del usuario
    CALL leer_numero
    MOV [DI], AL       ; guardar nota en el arreglo
    INC DI             ; siguiente posición
    INC contador       ; incrementar contador
    
    POP CX            ; Restaurar contador principal
    LOOP ingreso_loop

    ; ------------------------------
    ; Calcular suma de las 10 notas
    ; ------------------------------
    MOV CX, 15         ; Número de estudiantes en el bucle de suma
    LEA SI, notas      ; apuntador al arreglo
    XOR AX, AX         ; acumulador en 16 bits

sum_loop:
    MOV BL, [SI]       ; cargar nota
    XOR BH, BH         ; limpiar BH para extender BL a 16 bits
    ADD AX, BX         ; sumar a acumulador (16 bits)
    INC SI             ; siguiente nota
    LOOP sum_loop

    MOV suma, AX       ; Guardar suma

    ; ------------------------------
    ; Calcular promedio (suma / 10)
    ; ------------------------------
    MOV BL, 15         ; Divisor para el cálculo del promedio
    DIV BL             ; AL = cociente (parte entera), AH = resto
    
    MOV promedio_entero, AL
    
    ; Calcular parte decimal (resto * 10 / 10)
    MOV AL, AH         ; AL = resto
    XOR AH, AH         ; AH = 0
    MOV BL, 10
    MUL BL             ; AX = resto * 10
    DIV BL             ; AL = parte decimal (0-9)
    MOV promedio_decimal, AL

    ; ------------------------------
    ; Mostrar resultado
    ; ------------------------------
    CALL nueva_linea
    CALL nueva_linea
    LEA DX, msg
    MOV AH, 09H
    INT 21H

    ; Mostrar parte entera
    MOV AL, promedio_entero
    CALL print_number

    ; Mostrar punto decimal
    LEA DX, punto
    MOV AH, 09H
    INT 21H

    ; Mostrar parte decimal
    MOV AL, promedio_decimal
    CALL print_single_digit

    ; Terminar
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; -------------------------------------------------
; Procedimiento para leer número del teclado
; Retorna: AL = número leído (0-100)
; -------------------------------------------------
leer_numero PROC
    PUSH CX           ; Guardar registros que se modificarán
    PUSH BX
    PUSH DX
    PUSH SI
    
    LEA DX, buffer
    MOV AH, 0AH
    INT 21H
    
    ; Convertir ASCII a número
    LEA SI, buffer + 2 ; inicio de la cadena
    XOR AX, AX
    XOR CX, CX
    MOV CL, buffer + 1 ; longitud de la entrada
    CMP CL, 0
    JE error_entrada   ; si no se ingresó nada
    
convert_ascii:
    MOV BL, [SI]
    CMP BL, '0'
    JB error_entrada
    CMP BL, '9'
    JA error_entrada
    
    SUB BL, '0'
    MOV DX, 10
    MUL DX             ; AX = AX * 10
    ADD AL, BL
    ADC AH, 0
    INC SI
    LOOP convert_ascii
    
    ; Validar que esté entre 0-100
    CMP AX, 100
    JBE numero_valido
    
error_entrada:
    CALL nueva_linea
    MOV DL, 'E'
    MOV AH, 02H
    INT 21H
    MOV DL, 'r'
    INT 21H
    MOV DL, 'r'
    INT 21H
    MOV DL, 'o'
    INT 21H
    MOV DL, 'r'
    INT 21H
    MOV DL, '!'
    INT 21H
    MOV AH, 4CH
    INT 21H
    
numero_valido:
    POP SI            ; Restaurar registros
    POP DX
    POP BX
    POP CX
    RET
leer_numero ENDP

; -------------------------------------------------
; Procedimiento para imprimir número en decimal
; Entrada: AL = número (0-255)
; -------------------------------------------------
print_number PROC
    PUSH BX
    PUSH CX
    PUSH DX
    
    MOV BL, 10
    XOR CX, CX        ; contador de dígitos
    
    ; Convertir el número a 16 bits para manejar valores hasta 255
    XOR AH, AH        ; Limpiar AH, ahora AX = 0000 00XX (número)
    
convert_loop:
    XOR DX, DX        ; Limpiar DX para la división
    DIV BX            ; AX / 10 ? AX=cociente, DX=residuo
    PUSH DX           ; guardar dígito (residuo)
    INC CX
    CMP AX, 0
    JNE convert_loop

print_digits:
    POP DX
    ADD DL, '0'       ; convertir dígito a ASCII
    MOV AH, 02H
    INT 21H
    LOOP print_digits

    POP DX
    POP CX
    POP BX
    RET
print_number ENDP

; -------------------------------------------------
; Procedimiento para imprimir un solo dígito
; Entrada: AL = dígito (0-9)
; -------------------------------------------------
print_single_digit PROC
    PUSH DX
    PUSH AX
    
    ADD AL, '0'       ; convertir dígito a ASCII
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    
    POP AX
    POP DX
    RET
print_single_digit ENDP

; -------------------------------------------------
; Procedimiento para nueva línea
; -------------------------------------------------
nueva_linea PROC
    PUSH DX
    PUSH AX
    
    MOV DL, 13
    MOV AH, 02H
    INT 21H
    MOV DL, 10
    INT 21H
    
    POP AX
    POP DX
    RET
nueva_linea ENDP

END MAIN