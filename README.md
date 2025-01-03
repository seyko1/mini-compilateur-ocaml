# Projet interprétation et compilation

## Pré-requis

### OCaml

```
sudo apt update
sudo apt install ocaml opam
```
Opam est le gestionnaire de paquets pour OCaml. Configurez-le après installation :

```
opam init
eval $(opam env)
```

### Dune

Une fois Opam configuré, utilisez-le pour installer Dune :

```
opam install dune
```

### Menhir

Menhir sera utilisé pour traiter le module Parser :

```
opam install menhir
```

## Installation

### 1. Cloner le repo

```
git clone https://code.up8.edu/fgodin/p8-mini-compilateur.git
cd p8-mini-compilateur
```

### 2. Construire le projet avec Dune

```
cd files
dune build
```

### 3. Tester un fichier de test

```
./main.exe tests/<filename>.test
```