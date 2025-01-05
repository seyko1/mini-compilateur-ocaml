.text
.globl main
_add:
  lw $t0, 8($sp)
  lw $t1, 4($sp)
  add $v0, $t0, $t1
  jr $ra
main:
  addi $sp, $sp, -4
  sw $ra, 0($sp)
  li $v0, 1024
  lw $ra, 0($sp)
  addi $sp, $sp, 4
  jr $ra
.data
