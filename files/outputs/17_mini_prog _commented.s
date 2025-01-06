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
  # réserve 28 octets sur la pile
  addi $sp, $sp, -28
  # sauvegarder $ra avec le décalage des variables locales et de $fp
  sw $ra, 24($sp)
  # sauvegarder $fp à 20($sp) juste après les variables locales
  sw $fp, 20($sp)
  # faire pointer $fp à l'emplacement où $ra est sauvegardé
  addi $fp, $sp, 24

  # assigner 2 dans a
  li $v0, 2
  sw $v0, -8($fp)

  # assigner 3 dans b
  li $v0, 3
  sw $v0, -12($fp)
  
  # charge b en tant qu'argument de _add
  lw $v0, -12($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)

  # charge a en tant qu'argument de _add
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  
  jal _add

  # dépile les 2 arguments
  addi $sp, $sp, 8

  # stocke le résultat de l'addition dans c
  sw $v0, -16($fp)
  
  # assigne \'coucou !\' dans s
  la $v0, str0
  sw $v0, -20($fp)

  # charge a en tant qu'argument de _sub
  lw $v0, -8($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)
  
  # charge c en tant qu'argument de _sub
  lw $v0, -16($fp)
  addi $sp, $sp, -4
  sw $v0, 0($sp)

  jal _sub

  # dépile les 2 arguments
  addi $sp, $sp, 8
  sw $v0, -24($fp)
ret:
  # libère la mémoire de la pile
  addi $sp, $sp, 28
  # restaure l'ancien $ra
  lw $ra, 0($fp)
  #  restaurer l'ancien $fp
  lw $fp, -4($fp)
  jr $ra
.data
str0: .asciiz "\'coucou !\'"
