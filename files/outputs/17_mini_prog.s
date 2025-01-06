.text
.globl main
_add:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  add $v0, $t0, $t1
  jr $ra
_sub:
  lw $t0, 0($sp)
  lw $t1, 4($sp)
  sub $v0, $t0, $t1
  jr $ra
main:
  addi $sp, $sp, -28
  sw $ra, 24($sp)
  sw $fp, 20($sp)
  addi $fp, $sp, 24
  li $v0, 2
  sw $v0, -8($fp)
  li $v0, 3
  sw $v0, -12($fp)
  lw $v0, -12($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  jal _add
  addi $sp, $sp, 8
  sw $v0, -16($fp)
  la $v0, str0
  sw $v0, -20($fp)
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  lw $v0, -16($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  jal _sub
  addi $sp, $sp, 8
  sw $v0, -24($fp)
ret:
  addi $sp, $sp, 28
  lw $ra, 0($fp)
  lw $fp, -4($fp)
  jr $ra
.data
str0: .asciiz "\'coucou !\'"
