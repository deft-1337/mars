.data
    menu:           .asciiz "\n===== BIBLIOTECA =====\n1 Cadastrar Livro\n2 Emprestar Livro\n3 Devolver Livro\n4 Listar Livros\n5 Sair\nOpcao: "
    msg_titulo:     .asciiz "Digite o titulo do livro: "
    msg_cad_suc:    .asciiz "Livro cadastrado com sucesso!\nCodigo "
    msg_emp:        .asciiz "Digite o codigo do livro a ser emprestado: "
    msg_emp_suc:    .asciiz "Livro emprestado com sucesso!\n"
    msg_dev:        .asciiz "Digite o codigo do livro a ser devolvido: "
    msg_dev_suc:    .asciiz "Livro devolvido com sucesso!\n"
    msg_err:        .asciiz "Erro: Codigo invalido ou operacao nao permitida!\n"
    msg_list_cod:   .asciiz "Codigo: "
    msg_disp:       .asciiz " | Disponivel\n"
    msg_indisp:     .asciiz " | Emprestado\n"
    msg_fim:        .asciiz "Encerrando o sistema...\n"
    nova_linha:     .asciiz "\n"
    
    buffer_titulo:  .space 100

    # Força o alinhamento de memória para evitar o erro 0x1001022d
    .align 2        
    
    codigos:        .space 200  
    status:         .space 200  
    qtd_livros:     .word 0     

.text
.globl main

main:
    li $v0, 4
    la $a0, menu
    syscall
    
    li $v0, 5
    syscall
    move $t0, $v0
    
    beq $t0, 1, cadastrar
    beq $t0, 2, emprestar
    beq $t0, 3, devolver
    beq $t0, 4, listar
    beq $t0, 5, sair
    
    j main

cadastrar:
    li $v0, 4
    la $a0, msg_titulo
    syscall
    
    li $v0, 8
    la $a0, buffer_titulo
    li $a1, 100
    syscall
    
    li $v0, 4
    la $a0, buffer_titulo
    syscall
    
    # Carrega quantidade de livros
    la $t0, qtd_livros
    lw $t1, 0($t0)
    
    # Grava nos vetores
    sll $t2, $t1, 2          
    la $t3, codigos
    add $t3, $t3, $t2        
    sw $t1, 0($t3)           
    
    la $t4, status
    add $t4, $t4, $t2        
    sw $zero, 0($t4)         
    
    # Atualiza contador
    addi $t5, $t1, 1
    sw $t5, 0($t0)           
    
    # Mensagens
    li $v0, 4
    la $a0, msg_cad_suc
    syscall
    
    li $v0, 1
    move $a0, $t1
    syscall
    
    li $v0, 4
    la $a0, nova_linha
    syscall
    
    j main

emprestar:
    li $v0, 4
    la $a0, msg_emp
    syscall
    
    li $v0, 5
    syscall
    move $t1, $v0            
    
    la $t0, qtd_livros
    lw $t2, 0($t0)
    bge $t1, $t2, erro_op
    bltz $t1, erro_op
    
    sll $t3, $t1, 2          
    la $t4, status
    add $t4, $t4, $t3
    lw $t5, 0($t4)           
    
    beq $t5, 1, erro_op
    
    li $t6, 1
    sw $t6, 0($t4)
    
    li $v0, 4
    la $a0, msg_emp_suc
    syscall
    j main

devolver:
    li $v0, 4
    la $a0, msg_dev
    syscall
    
    li $v0, 5
    syscall
    move $t1, $v0            
    
    la $t0, qtd_livros
    lw $t2, 0($t0)
    bge $t1, $t2, erro_op
    bltz $t1, erro_op
    
    sll $t3, $t1, 2          
    la $t4, status
    add $t4, $t4, $t3
    lw $t5, 0($t4)           
    
    beq $t5, 0, erro_op
    
    sw $zero, 0($t4)
    
    li $v0, 4
    la $a0, msg_dev_suc
    syscall
    j main

erro_op:
    li $v0, 4
    la $a0, msg_err
    syscall
    j main

listar:
    la $t0, qtd_livros
    lw $t1, 0($t0)
    li $t2, 0                

loop_lista:
    bge $t2, $t1, main       
    
    li $v0, 4
    la $a0, msg_list_cod
    syscall
    
    li $v0, 1
    move $a0, $t2
    syscall
    
    sll $t3, $t2, 2
    la $t4, status
    add $t4, $t4, $t3
    lw $t5, 0($t4)
    
    beq $t5, 1, print_indisp
    
print_disp:
    li $v0, 4
    la $a0, msg_disp
    syscall
    j continua_loop

print_indisp:
    li $v0, 4
    la $a0, msg_indisp
    syscall

continua_loop:
    addi $t2, $t2, 1         
    j loop_lista

sair:
    li $v0, 4
    la $a0, msg_fim
    syscall
    
    li $v0, 10               
    syscall