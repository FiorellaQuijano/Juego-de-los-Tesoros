.data
	#Mensajes para imprimir por pantalla
	msg_bienvenida: .asciiz "\n=======================================\n       JUEGO DE LOS TESOROS MIPS\n=======================================\n"
	msg_pedir: 	.asciiz "¡Hola! Ingrese el tamaño del tablero (20-120): "
	msg_error: 	.asciiz "\nError: El numero debe estar entre 20 y 120.\n"
	msg_exito: 	.asciiz "\nExcelente, tablero creado de tamaño: "
	msg_linea:	.asciiz "\n------------------------------------------------\n"
	msg_separador:	.asciiz " | "

	# Visualizar el tablero
	msg_mapa_titulo:.asciiz "\n\n=== PISTA DE CARRERAS (J=Tu | C=CPU) ===\n"
	str_jugador:	.asciiz "J"
	str_cpu:	.asciiz "C"
	str_ambos:	.asciiz "X"    
	str_vacio:	.asciiz "."
	str_borde:	.asciiz "|"

	# Jugador
	msg_turno: 	.asciiz "\n\nTurno del jugador. ¿Cuántas casillas quieres avanzar (1-6)?: "
	msg_moviste:   	.asciiz " Te moviste a la casilla: "
	msg_dinero:	.asciiz " ¡SUERTE! Encontraste Dinero: $"
	msg_tesoro:	.asciiz " ¡WOW! ¡Has encontrado un tesoro!"
	msg_stats:	.asciiz "\n Dinero: $"
	msg_stats2:	.asciiz "  | Tesoros: "

	# CPU
	msg_cpu_turno:	.asciiz "\n\nTurno de la computadora. La máquina está lanzando el dado..."
	msg_cpu_dado:	.asciiz "\n CPU sacó un: "
	msg_cpu_mov:	.asciiz " y se movio a la casilla: "
	msg_cpu_din:	.asciiz "\n CPU encontro Dinero: $"
	msg_cpu_tes:	.asciiz "\n ¡Mala suerte! CPU ha enconntrado un tesoro"
	msg_stats_cpu:	.asciiz "\n CPU dinero: $"
	
	# Final del juego (MODIFICADO)
	msg_esperando:	      .asciiz "\n(Ya llegaste al final. Esperando al otro jugador...)\n"
	msg_ganaste_tesoros:  .asciiz "\n\n!!! FELICIDADES !!! Encontraste 3 tesoros. ¡GANASTE EL JUEGO!\n"
	msg_perdiste_tesoros: .asciiz "\n\n:( LA CPU ENCONTRO 3 TESOROS. PERDISTE.\n"
	msg_fin_tablero:      .asciiz "\n\n=== FIN DEL JUEGO (AMBOS LLEGARON AL FINAL) ===\nCOMPARANDO DINERO...\n"
	msg_gana_jug_dinero:  .asciiz "\n>>> GANADOR: JUGADOR (Mas dinero acumulado)\n"
	msg_gana_cpu_dinero:  .asciiz "\n>>> GANADOR: CPU (Mas dinero acumulado)\n"
	msg_empate: 	      .asciiz "\n>>> EMPATE EN DINERO.\n"
	
	# NUEVOS MENSAJES PARA ESTADÍSTICAS FINALES
	msg_transferencia:    .asciiz "\n--- TRANSFERENCIA DE DINERO ---\n"
	msg_dinero_final_jug: .asciiz "DINERO FINAL JUGADOR: $"
	msg_dinero_final_cpu: .asciiz "DINERO FINAL CPU: $"

	# Reserva de 120 enteros
	.align 2
	tablero: .space 480   
	
	# Variable para guardar tesoros calculamos
	cant_tesoros: .word 0 

	# Jugador
	pos_jug:     .word 0    
	dinero_jug:  .word 0    
	tesoros_jug: .word 0 

	# CPU
	pos_cpu:     .word 0
	dinero_cpu:  .word 0
	tesoros_cpu: .word 0

.text
	.globl main

main:
	li $v0, 4
	la $a0, msg_bienvenida
	syscall

	jal pedir_tamaño_tablero
	# Guardamos el valor validado en $s0
	move $s0, $v0
	
	# Mostramos confirmacion
	li $v0, 4
	la $a0, msg_exito
	syscall
	li $v0, 1
	move $a0, $s0		
	syscall

	# Función de tablero
	move $a0, $s0       # Le pasamos el tamaño a la funcion
	jal configurar_tablero

bucle_juego:

	# Mostrar el mapa
	jal mostrar_progreso

	# Verificamos si el juego acabó
	jal verificar_fin_juego

	# Gestionamos turno Jugador
	jal gestionar_turno_jugador

	# Gestionamos Turno CPU
	jal gestionar_turno_cpu

	j bucle_juego
	
	# Con esto evitamos que el programa siga con lo que tenemos abajo
	li $v0, 10
	syscall

# ==============================================================
# FUNCIONES DE GESTIÓN
# ==============================================================

verificar_fin_juego:
	addi $t9, $s0, -1
	
	lw $t0, pos_jug
	lw $t1, pos_cpu
	
	# Si alguno no ha llegado, retornamos al juego
	bne $t0, $t9, retornar_check
	bne $t1, $t9, retornar_check
	
	# Si ambos llegaron, saltamos a comparar dinero
	j final_por_dinero

retornar_check:
	jr $ra

gestionar_turno_jugador:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Verificar si ya llego al final
	lw $t0, pos_jug
	addi $t9, $s0, -1
	bge $t0, $t9, jug_espera
	
	# Sino sigue jugando
	move $a0, $s0
	jal turno_jugador
	
	# Verificar victoria por tesoros
	lw $t0, tesoros_jug
	bge $t0, 3, fin_gana_tesoro
	
	j fin_gest_jug

jug_espera:
	li $v0, 4
	la $a0, msg_esperando
	syscall

fin_gest_jug:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra

gestionar_turno_cpu:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Verificar si ya llego al final
	lw $t1, pos_cpu
	addi $t9, $s0, -1
	bge $t1, $t9, fin_gest_cpu 
	
	# Sino sigue jugando
	move $a0, $s0
	jal turno_cpu
	
	# Verificar victoria por tesoros
	lw $t1, tesoros_cpu
	bge $t1, 3, fin_pierde_tesoro

fin_gest_cpu:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra

# ==============================================================
# ETIQUETAS DE FIN DE JUEGO (MODIFICADA PARA DINERO Y RESUMEN)
# ==============================================================

fin_gana_tesoro:
	li $v0, 4
	la $a0, msg_ganaste_tesoros
	syscall
	j salir

fin_pierde_tesoro:
	li $v0, 4
	la $a0, msg_perdiste_tesoros
	syscall
	j salir

final_por_dinero:
	li $v0, 4
	la $a0, msg_fin_tablero
	syscall
	
	lw $t0, dinero_jug
	lw $t1, dinero_cpu
	
	bgt $t0, $t1, gana_j_din
	bgt $t1, $t0, gana_c_din
	
	# Empate (9. Si hay empate, solo muestra "EMPATE")
	li $v0, 4
	la $a0, msg_empate
	syscall
	j mostrar_resumen_final

gana_j_din:
	li $v0, 4
	la $a0, msg_gana_jug_dinero
	syscall
	
	# 10. Transferencia de Dinero (CPU -> Jugador)
	add $t0, $t0, $t1      # Dinero Jugador = Dinero Jugador + Dinero CPU
	sw $t0, dinero_jug
	li $t1, 0              # Dinero CPU = 0
	sw $t1, dinero_cpu
	j mostrar_resumen_final

gana_c_din:
	li $v0, 4
	la $a0, msg_gana_cpu_dinero
	syscall
	
	# 10. Transferencia de Dinero (Jugador -> CPU)
	add $t1, $t1, $t0      # Dinero CPU = Dinero CPU + Dinero Jugador
	sw $t1, dinero_cpu
	li $t0, 0              # Dinero Jugador = 0
	sw $t0, dinero_jug
	j mostrar_resumen_final

mostrar_resumen_final:
	# 11. Mostrar Estadísticas Finales (resumen)
	li $v0, 4
	la $a0, msg_transferencia
	syscall

	# Imprimir Dinero Jugador Final
	li $v0, 4
	la $a0, msg_dinero_final_jug
	syscall
	lw $a0, dinero_jug
	li $v0, 1
	syscall
	
	# Salto de línea
	li $v0, 11
	li $a0, 10
	syscall

	# Imprimir Dinero CPU Final
	li $v0, 4
	la $a0, msg_dinero_final_cpu
	syscall
	lw $a0, dinero_cpu
	li $v0, 1
	syscall
	
	# Fin de la impresión
	j salir

salir:
	li $v0, 10
	syscall

# ==============================================================
# FUNCIONES
# ==============================================================

mostrar_progreso:
	# Guardamos los registros
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Imprimir Título
	li $v0, 4
	la $a0, msg_mapa_titulo
	syscall

	# Preparar bucle
	li $t0, 0
	lw $t1, pos_jug
	lw $t2, pos_cpu
	
loop_pintar:
	bge $t0, $s0, fin_pintar # Si llegamos al final del tablero, sale
	
	# Imprimir borde "|"
	li $v0, 4
	la $a0, str_borde
	syscall
	
	li $t3, 0
	
	beq $t0, $t1, hay_jug
	j check_cpu
hay_jug:
	addi $t3, $t3, 1

check_cpu:
	beq $t0, $t2, hay_cpu
	j imprimir_simbolo
hay_cpu:
	addi $t3, $t3, 2

imprimir_simbolo:
	beq $t3, 0, print_vacio
	beq $t3, 1, print_jug
	beq $t3, 2, print_cpu
	beq $t3, 3, print_ambos
	
print_vacio:
	li $v0, 4
	la $a0, str_vacio
	syscall
	j sig_casilla
print_jug:
	li $v0, 4
	la $a0, str_jugador
	syscall
	j sig_casilla
print_cpu:
	li $v0, 4
	la $a0, str_cpu
	syscall
	j sig_casilla
print_ambos:
	li $v0, 4
	la $a0, str_ambos
	syscall

sig_casilla:
	addi $t0, $t0, 1
	j loop_pintar

fin_pintar:
	li $v0, 4
	la $a0, str_borde
	syscall
	li $v0, 11
	li $a0, 10
	syscall
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


pedir_tamaño_tablero:
	loop_validacion:
		# Imprimimos mensaje
		li $v0, 4
		la $a0, msg_pedir
		syscall
	
		# Lee el entero y el valor ingresado queda en v0
		li $v0, 5
		syscall
		
		# Validamos
		blt $v0, 20, error_rango
		bgt $v0, 120, error_rango

		jr $ra				

	error_rango:
		li $v0, 4
		la $a0, msg_error
		syscall
		j loop_validacion

configurar_tablero:
	addi $sp, $sp, -16
	sw $s0, 0($sp)
	sw $s1, 4($sp)
	sw $s2, 8($sp)
	sw $ra, 12($sp)

	move $s0, $a0       # s0 = Tamaño del tablero
	
	# Calculamos la cantidad de tesoros
	mul $t0, $s0, 30
	div $t0, $t0, 100
	sw $t0, cant_tesoros  
	move $s2, $t0

	li $t0, 0         # i = 0
	la $s1, tablero   # Base del array

bucle_llenar:
	bge $t0, $s0, inicio_colocar_tesoros

	# Random 10-100
	li $v0, 42         # 42 es el código de random int
	li $a0, 0
	li $a1, 91
	syscall
	addi $t2, $a0, 10

	# Guardamos en array
	mul $t3, $t0, 4
	add $t3, $s1, $t3
	sw $t2, 0($t3)
	
	addi $t0, $t0, 1
	j bucle_llenar

inicio_colocar_tesoros:
	blez $s2, fin_config    # Si es menor o igual a 0

	li $v0, 42
	li $a0, 0
	move $a1, $s0
	syscall
	move $t0, $a0

	# Revisamos
	mul $t1, $t0, 4   
	add $t1, $s1, $t1
	
	lw $t2, 0($t1)   
	li $t3, -1
	
	# Si ya hay un -1, repetimos el tiro
	beq $t2, $t3, inicio_colocar_tesoros 
	
	# Si no, ponemos el -1
	sw $t3, 0($t1)
	
	# Restamos 1 al contador de tesoros pendientes
	addi $s2, $s2, -1
	j inicio_colocar_tesoros

fin_config:
	lw $s0, 0($sp)
	lw $s1, 4($sp)
	lw $s2, 8($sp)
	lw $ra, 12($sp)
	addi $sp, $sp, 16
	jr $ra

imprimir_trampa:
	move $t0, $a0
	li $t1, 0
	la $t2, tablero
	li $v0, 4
	la $a0, msg_linea
	syscall
loop_ver:
	bge $t1, $t0, fin_ver
	mul $t3, $t1, 4
	add $t3, $t2, $t3
	lw $a0, 0($t3)      
	li $v0, 1
	syscall
	li $v0, 4
	la $a0, msg_separador
	syscall
	addi $t1, $t1, 1
	j loop_ver
fin_ver:
	li $v0, 4
	la $a0, msg_linea
	syscall
	jr $ra

# === TURNO JUGADOR ===
turno_jugador:
	addi $sp, $sp, -8
	sw $s0, 0($sp)
	sw $ra, 4($sp)
	move $s0, $a0

pedir_mov:
	li $v0, 4
	la $a0, msg_turno
	syscall
	li $v0, 5
	syscall
	
	blt $v0, 1, pedir_mov
	bgt $v0, 6, pedir_mov
	move $t1, $v0       

	# Para mover el jugador
	lw $t2, pos_jug
	add $t2, $t2, $t1
	blt $t2, $s0, guarda_pos
	addi $t2, $s0, -1
guarda_pos:
	sw $t2, pos_jug
	
	li $v0, 4
	la $a0, msg_moviste
	syscall
	li $v0, 1
	move $a0, $t2
	syscall
	
	# Revisamos casilla
	la $t5, tablero
	mul $t6, $t2, 4
	add $t6, $t5, $t6
	lw $t7, 0($t6)      

	li $t8, -1
	beq $t7, $t8, es_tesoro_jug

	# Dinero
	lw $t9, dinero_jug
	add $t9, $t9, $t7
	sw $t9, dinero_jug
	
	li $v0, 4
	la $a0, msg_dinero
	syscall
	li $v0, 1
	move $a0, $t7
	syscall
	j mostrar_stats_jug

es_tesoro_jug:
	lw $t9, tesoros_jug
	addi $t9, $t9, 1
	sw $t9, tesoros_jug
	li $v0, 4
	la $a0, msg_tesoro
	syscall

mostrar_stats_jug:
	li $v0, 4
	la $a0, msg_stats
	syscall
	lw $a0, dinero_jug
	li $v0, 1
	syscall
	li $v0, 4
	la $a0, msg_stats2
	syscall
	lw $a0, tesoros_jug
	li $v0, 1
	syscall

	lw $s0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	jr $ra

# === TURNO CPU ===
turno_cpu:
	addi $sp, $sp, -8
	sw $s0, 0($sp)
	sw $ra, 4($sp)
	move $s0, $a0

	li $v0, 4
	la $a0, msg_cpu_turno
	syscall

	# Generamos el dado
	li $v0, 42
	li $a0, 0
	li $a1, 6
	syscall
	addi $t1, $a0, 1

	# Mostramos dado
	li $v0, 4
	la $a0, msg_cpu_dado
	syscall
	li $v0, 1
	move $a0, $t1
	syscall

	# Para mover el CPU
	lw $t2, pos_cpu
	add $t2, $t2, $t1
	
	blt $t2, $s0, guarda_pos_cpu
	addi $t2, $s0, -1
	
guarda_pos_cpu:
	sw $t2, pos_cpu

	li $v0, 4
	la $a0, msg_cpu_mov
	syscall
	li $v0, 1
	move $a0, $t2
	syscall

	# Revisar casilla
	la $t5, tablero
	mul $t6, $t2, 4
	add $t6, $t5, $t6
	lw $t7, 0($t6)

	li $t8, -1
	beq $t7, $t8, es_tesoro_cpu

	# Dinero CPU
	lw $t9, dinero_cpu
	add $t9, $t9, $t7
	sw $t9, dinero_cpu
	
	li $v0, 4
	la $a0, msg_cpu_din
	syscall
	li $v0, 1
	move $a0, $t7
	syscall
	j mostrar_stats_cpu

es_tesoro_cpu:
	lw $t9, tesoros_cpu
	addi $t9, $t9, 1
	sw $t9, tesoros_cpu
	
	li $v0, 4
	la $a0, msg_cpu_tes
	syscall

mostrar_stats_cpu:
	li $v0, 4
	la $a0, msg_stats_cpu
	syscall
	lw $a0, dinero_cpu
	li $v0, 1
	syscall
	li $v0, 4
	la $a0, msg_stats2
	syscall
	lw $a0, tesoros_cpu
	li $v0, 1
	syscall

	lw $s0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
	jr $ra