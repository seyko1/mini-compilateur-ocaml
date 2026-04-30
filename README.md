# Projet interprétation et compilation

## Pré-requis

**1. OCaml**

```
sudo apt update
sudo apt install ocaml opam
```
Opam est le gestionnaire de paquets pour OCaml. Configurez-le après installation :

```
opam init
eval $(opam env)
```

**2. Dune**

Une fois Opam configuré, utilisez-le pour installer Dune :

```
opam install dune
```

**3. Menhir**

Menhir sera utilisé pour traiter le module Parser :

```
opam install menhir
```

**4. Spim**

Pour executer plus tard les fichiers contenant du code assembleur MIPS, installer spim :

```
sudo apt install spim
```

## Installation

**1. Cloner le repo**

```
git clone https://code.up8.edu/fgodin/p8-mini-compilateur.git
cd p8-mini-compilateur
```

**2. Construire le projet avec Dune**

```
cd files
dune build
```

**3. Interpréter et compiler un des fichiers de test**

```
./main.exe tests/<filename>.test
```

**4. Produire un fichier de code assembleur puis l'exécuter avec Spim**

```
./main.exe tests/<filename>.test > <filename>.s
spim -file <filename>.s
```

## Description des fichiers et répertoires du projet

| **Fichier/Répertoire** | **Description**                                                                 |
|-------------------------|---------------------------------------------------------------------------------|
| `parser.mly`           | Analyseur syntaxique via **menhir**, construisant l'AST à partir des tokens.        |
| `lexer.mll`            | Analyseur lexical via `ocamllex` pour découper le code source en tokens.             |
| `ast.ml`               | Définition des structures de données représentant l'arbre syntaxique abstrait (AST). |
| `semantics.ml`         | Vérification des types et des règles sémantiques dans l'AST.         |
| `simplifier.ml`        | Simplification de la représentation intermédiaire en collectant les chaînes pour simplifier la compilation en assembleur MIPS |
| `compiler.ml`          | Implémente la compilation du langage intermédiaire simplifié en assembleur MIPS |
| `mips.ml`              | Permet de générer le programme en assembleur MIPS.         |
| `main.ml`              | Point d'entrée principal du programme, lis un fichier en entrée, lance les phases d'interprétation / compilation et génère de l'assembleur MIPS dans la sortie standard.        |
| `baselib.ml`           | Bibliothèque de fonctions utilitaires et primitives nécessaires au compilateur. |
| `outputs/`             | Répertoire pour les fichiers de sortie du compilateur (fichiers `.s`).          |
| `tests/`               | Répertoire contenant les fichiers de code à tester. |



## Fonctionnalitées du langage testées de bout en bout

**Types**

- ✅ Entiers (`int`)
- ✅ Booléens (`bool`)
- ✅ Chaîne de caractères (`string`)

**Expressions**

- ✅ Constantes  (ex. `1`, `"pwet"`, `true`)
- ✅ Variables
- ✅ Appel de fonctions natives (uniquement `_add`, `_sub` pour l'instant)

**Instructions**

- ✅ Déclaration de variable typées (ex. `int a;`)
- ✅ Assignation d'une expression à une variable (ex. `a = 1;`)
- ✅ Retour d'expression (ex. `return 1;`, `return a`, `return 1 + 2`)

Structures de programme
- ✅ Définitions de fonctions sans arguments (ex. `main() { ... }`)
- ✅ Blocs d'instructions (liste d'instructions exécutées séquentiellement)

## Fonctionnalités à venir

**Appels de fonctions**

- 🚧 Appels de fonctions définies dans le programme : non pris en charge (ex. `pwet();` → Erreur de syntaxe)

**Opérateurs**

- 🔜 Opérateurs logiques sur les booléens (&&, ||, !) : pas encore pris en charge
- 🔜 Opérateurs supplémentaires : multiplication (*), division (/), modulo (%) en attente d'implémentation.

**Structures de contrôle**

- 🔜 Branchements conditionnels (ex. if (x > 0) { ... } else { ... })
- 🔜 Boucles (ex. while, for)

**Support des fonctions**

- 🔜 Gestion des appels de fonctions dans un bloc d'instructions.

**Appels système**

- 🔜 Ajout de fonctions natives supplémentaires pour supporter les appels système en MIPS.


## Liens repositories

### Projet

https://code.up8.edu/fgodin/p8-mini-compilateur

### TPs et cours

https://code.up8.edu/fgodin/p8-ic