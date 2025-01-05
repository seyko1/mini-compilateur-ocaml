.text
.globl main
_add:
  lw $t0, 8($sp)
  lw $t1, 4($sp)
  add $v0, $t0, $t1
  jr $ra
_sub:
  lw $t0, 8($sp)
  lw $t1, 4($sp)
  sub $v0, $t0, $t1
  jr $ra
main:
  addi $sp, $sp, -4
  sw $ra, 0($sp)
  li $v0, 2
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  li $v0, 1
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  addi $sp, $sp, -4
  sw $ra, 0($sp)
  jal _sub
  lw $ra, 0($sp)
  addi $sp, $sp, 4
  addi $sp, $sp, 8
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  li $v0, 4
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  addi $sp, $sp, -4
  sw $ra, 0($sp)
  jal _add
  lw $ra, 0($sp)
  addi $sp, $sp, 4
  addi $sp, $sp, 8
  lw $ra, 0($sp)
  addi $sp, $sp, 4
  jr $ra
.data
