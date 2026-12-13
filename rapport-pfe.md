## Introduction

*L'introduction présente d’abord clairement le thème du projet et fait une mise en contexte. En particulier, elle énonce la pertinence du sujet en rapport avec votre formation et situe ce projet par rapport à ce qui existe (si pertinent).*

*Puis, les objectifs généraux et spécifiques du projet fixés au début du projet sont exprimés clairement. Parler de l'atteinte ou non des objectifs. En plus des objectifs, parler des livrables qui avaient été fixés au début du projet. S’il y a des écarts entre vos livrables et ceux attendus, expliquez les écarts.*

Dans un graphique statistique où plusieurs courbes sont tracées, la façon la plus lisible d’identifier chacune est d’écrire son nom au bout de la courbe. Sans traitement, ces étiquettes se retrouvent souvent les unes sur les autres. Il faut donc les déplacer pour qu’elles ne se chevauchent plus et restent dans la zone du graphique, tout en les gardant le plus près possible de leur courbe. Les paquets R directlabels [1] et animint2 [2], maintenus par le professeur Toby Dylan Hocking, calculent ces positions par programmation quadratique, cubique en temps et quadratique en espace selon le nombre d’étiquettes. Cependant, ce problème se ramène à une régression isotone : trouver la suite non décroissante qui s’ajuste le mieux à une suite de valeurs. Elle se résout en temps linéaire avec l’algorithme PAVA (Pool Adjacent Violators Algorithm), qui parcourt les données et fusionne à leur moyenne les blocs voisins qui sont dans le mauvais ordre.

Cet algorithme est assez simple pour que des dizaines de paquets en aient leur propre implémentation, et elles ne se valent pas toutes : leur complexité spatiale et temporelle va de linéaire à cubique, et une même fonction peut être linéaire sur des données et quadratiques sur d’autres. Deux travaux servent de point de départ. de Leeuw, Hornik et Mair (2009) [3] dressent la liste des implémentations de PAVA alors disponibles en R, mais sans les comparer : leur article ne mesure ni leur complexité spatiale ni temporelle. Busing (2022) [4] propose une implémentation linéaire et la compare en détail à d’autres, mais sa comparaison laisse de côté plusieurs fonctions de la liste de 2009 et, forcément, celles parues depuis. Notre projet se dédie donc à répondre à la question : quelle fonction en R, disponible sur CRAN [5], est la plus rapide et prend le moins de mémoire?

Le sujet est directement lié à ma formation en informatique. Il mobilise l’analyse d’algorithmes (complexité en temps et en espace, meilleur et pire cas), la lecture de code dans plusieurs langages (R, C, C++, Python) et la mesure empirique reproductible de performances.

L’objectif général était d’identifier l’implémentation de la régression isotone la plus efficace pour le positionnement d’étiquettes. Trois objectifs spécifiques, qui correspondent aux trois livrables du plan de projet, en découlaient :

1.	Remplir un tableau des implémentations existantes

Documenter le langage, les années de maintenance, s’ils supportent les poids et les bornes, la complexité en temps et en espace, ainsi que la documentation de cette complexité.

2.	Évaluer l’algorithme linéaire de Busing (2022) [4]

Montrer qu’il est linéaire et pourquoi, puis l’étendre pour supporter les poids et les bornes.

3.	Rédiger un rapport

Présenter les résultats du tableau et les graphiques de l’analyse empirique.

Le premier objectif est dépassé. Le tableau couvre 31 fonctions (29 en R, 2 en Python), versus le 16 estimé initialement, qui a ainsi pris beaucoup plus de temps que prévu. Toutes les fonctions ont été mesurées en temps et en espace sur six jeux de données choisis pour révéler leur meilleur et leur pire cas. Leurs résultats ont aussi été validés contre ceux de la programmation quadratique (qui était l’algorithme de base qui était utilisé dans notre problème de placement d’étiquettes), ce qui a validé la plupart des fonctions et aussi montré quelques-unes qui renvoyaient un mauvais résultat.

Le deuxième objectif est atteint en partie. La linéarité de monotone::monotone [6], la fonction de Busing (2022) [4], est établie empiriquement plutôt que par une preuve formelle. L’extension aux poids et aux bornes s’est avérée inutile : la fonction accepte déjà les poids, et les bornes s’obtiennent en tronquant la solution, sans modifier l’algorithme (voir l’implémentation des bornes dans la régression isotone de scikit-learn [7]). Par contre, le tableau a montré que monotone::monotone n’est pas la seule fonction linéaire : parmi les fonctions publiées dans des paquets sur R, 11 sont linéaires en temps et en espace sur toutes les données. L’effort prévu pour l’extension a donc été réorienté vers la comparaison de toutes ces fonctions entre elles. Cette analyse supplémentaire porte sur la plus grande taille de vecteur de points traitée en 0,01 seconde, sur le temps pour de petits nombres d’étiquettes (pour simuler un cas d’usage plus réel) et sur une analyse théorique de la mémoire auxiliaire. Pour cette dernière, trois fonctions ont été ajoutées à monotone.iterations [8], un fork du paquet de Busing (2022) [4], ce qui n’était pas prévu au départ.

Le troisième objectif est atteint. Le rapport des résultats est un article rédigé avec le professeur Hocking, qui résume les graphiques en tableaux et se concentre sur l’analyse des fonctions linéaires. Les autres résultats et l’ensemble des graphiques restent disponibles dans le dépôt du projet.

## Revue de littérature

*Cette section fait une revue des documents que vous avez consulté qui traitent du même sujet ou qui ont servi de base à votre sujet.  Tous ces documents doivent être cités dans le texte et se retrouver dans la bibliographie.*

*Si pertinent, elle fait aussi une revue des systèmes existants similaires à celui que vous avez conçu.  Vous devez justifier l'utilisation ou la non-utilisation de ces systèmes pour concevoir le vôtre.*

Notre projet s’appuie sur deux articles du Journal of Statistical Software, le premier pour sa liste des implémentations de PAVA en R, le second pour sa comparaison détaillée de plusieurs d’entre elles.

### de Leeuw, Hornik et Mair (2009)

L’article de de Leeuw, Hornik et Mair (2009) [3] présente le paquet isotone [9] et sa fonction gpava(), une version généralisée de PAVA. Nous n’avons pas utilisé cet article pour sa méthode, mais uniquement pour son tableau 1, qui recense les implémentations de PAVA alors disponibles en R : onze paquets, avec pour chacun le nom de la fonction, le langage du calcul (R, C ou Fortran), le support des poids et si la fonction est exportée ou interne au paquet.

Ce tableau est le point de départ du nôtre : il nous a donné la première liste de fonctions à évaluer. Par contre, il ne fait que les recenser. Aucune n’est mesurée, et la seule remarque sur leur performance qui l’accompagne est que celles écrites en C ou en Fortran devraient être plus rapides sur de grands vecteurs. Leur complexité en temps et en espace restait donc à établir.

### Busing (2022)

Busing (2022) [4] part du constat qu’un algorithme linéaire ne garantit pas une implémentation linéaire, ni une implémentation rapide. Il identifie deux décisions d’implémentation qui déterminent la complexité. La première est la façon de gérer les blocs fusionnés : soit le vecteur résultat est mis à jour à chaque fusion (mises à jour directes), soit les valeurs des blocs sont gardées dans un vecteur séparé et étendues à la fin. La deuxième est la direction et la portée de la vérification des violations : vers l’avant ou vers l’arrière, sur un seul voisin ou sur autant de voisins que nécessaire. Sa fonction monotone() fait les vérifications sur plusieurs voisins dans les deux directions, en commençant par l’avant, ce qui évite de refaire des opérations.

L’article caractérise ensuite quinze implémentations selon ces critères (son tableau 2), incluant la mémoire auxiliaire en nombres réels et en entiers que chacune alloue, puis les compare en deux étapes. La première sépare les implémentations linéaires des quadratiques à l’aide d’un seul vecteur, croissant puis décroissant, pour quatre tailles allant de 100 à 100 000 : sept implémentations sont quadratiques, dont toutes celles qui font des mises à jour directes, et huit sont linéaires. La deuxième compare les huit linéaires sur cinq types de vecteurs aléatoires, et monotone() arrive au premier rang du classement. Pour que la comparaison ne dépende pas du langage, toutes les implémentations ont été traduites en C et sont distribuées dans la fonction legacy() du paquet monotone.

Cet article est la base de notre méthodologie : nous reprenons son vecteur croissant puis décroissant comme un de nos six jeux de données, sa séparation entre fonctions linéaires et quadratiques, et les colonnes de son tableau 2 pour décrire les fonctions linéaires que nous ajoutons. Il laisse cependant quatre questions ouvertes, auxquelles notre projet répond.

1.	Les fonctions couvertes. Seulement trois des fonctions recensées en 2009 sont reprises (stats::isoreg(), fdrtool::monoreg() [10] et Iso::pava() [11]). Les autres ne sont pas mesurées, gpava() et SAGx::pava() [12] sont explicitement écartées parce qu’elles se traduisaient mal en C, et les fonctions parues depuis 2022 sont forcément absentes.

2.	Le code mesuré. Ce sont les traductions en C qui sont chronométrées, pas les fonctions telles qu’un utilisateur les appelle à partir de leur paquet d’origine.

3.	La mémoire. Elle est décrite théoriquement dans le tableau 2, mais seul le temps est mesuré.

4.	Le meilleur et le pire cas. Le classement linéaire ou quadratique repose sur un seul vecteur. L’article mentionne que certaines implémentations sont rapides sur des données déjà en ordre et lentes sur des données en désordre, ou l’inverse, sans le mesurer.

À notre connaissance, il n’existe pas d’autre comparaison de ces fonctions que celles de ces deux articles. Le seul point de comparaison supplémentaire est la solution que le projet cherche à remplacer : directlabels [1] formule le placement d’étiquettes comme un programme quadratique, résolu par la fonction solve.QP() du paquet quadprog [13], qui implémente la méthode duale de Goldfarb et Idnani (1983) [14]. C’est un solveur général, qui n’exploite pas la structure en chaîne des contraintes, d’où son temps et son espace plus élevé que la moyenne. Nous ne l’avons pas retenu comme solution, mais l’avons gardé comme référence : le résultat de chaque fonction évaluée est validé contre le sien.

## Chapitres suivants
*Les sections suivantes contiennent le corps du projet. Celui-ci est divisé en sections qui elles-mêmes sont divisées en sous-sections.*

*Ces sections présentent :*
- *une introduction au sujet traité si cela est nécessaire;*
- *les technologies utilisées avec justification;*
- *la documentation technique (spécifications, architecture, conception);*
- *la documentation pour l'utilisation (compilation, installation, interface, API, utilisation);*
- *les tests effectuées et les résultats obtenus;*
- *Une analyse des résultats si cela est pertinent.*

### Introduction au sujet

La régression isotone consiste à trouver la suite non décroissante qui s’ajuste le mieux à une suite de valeurs. L’algorithme PAVA (Pool Adjacent Violators Algorithm) la calcule en ajoutant les points un à un, chacun comme un bloc : tant que le dernier bloc a une moyenne plus petite que celle du bloc précédent, les deux sont fusionnés à leur moyenne pondérée.

Le placement d’étiquettes s’y ramène par des opérations linéaires triviales. On soustrait des positions cibles l’espace minimal cumulé entre les étiquettes, on applique la régression isotone, on tronque le résultat aux bornes du graphique, puis on rajoute l’espace soustrait. Le choix de la fonction de régression isotone détermine donc l’efficacité du placement au complet.

## Méthodologie

### Technologies utilisées

Le projet est écrit en R [5], puisque les fonctions à évaluer sont des fonctions de paquets R et que le résultat doit servir à directlabels [1]. Les graphiques sont faits avec ggplot2 [15] et les données manipulées avec data.table [16].

Pour les mesures, Busing (2022) [4] utilise le paquet microbenchmark [17], qui chronomètre une expression pour une taille fixée d’avance. Nous avons plutôt utilisé le paquet atime [18], qui mesure à la fois le temps et la mémoire pour des tailles croissantes jusqu’à une limite de temps, et qui permet de comparer les courbes obtenues à des complexités de référence (N, N² et N³). C’est ce qui rend possible la mesure de l’espace et l’estimation empirique des complexités, deux éléments absents des deux articles. Chaque fonction est mesurée pour des tailles allant de 1 à 10⁷, par pas de 10^0,2, et n’est plus mesurée aux tailles suivantes une fois qu’elle dépasse 1 seconde.

Trois autres choix techniques sont à noter :

- Les implémentations décrites par Busing (2022) [4] qui n’existent dans aucun paquet R sont appelées par monotone::legacy(), plutôt que de télécharger et compiler leur code d’origine.
- Les deux fonctions Python sont appelées à partir de R avec reticulate [19], pour passer par le même code de mesure. Leur mémoire est mesurée séparément avec le module tracemalloc de Python.
- Les fonctions sont mesurées telles qu’un utilisateur les appelle, à travers l’interface de leur paquet, et non après traduction dans un langage commun.

### Jeux de données

Chaque fonction est mesurée sur six jeux de données, choisis pour révéler son meilleur et son pire cas.

| Nom | Code R | Rôle |
| --- | --- | --- |
| Monte-descend | `c(1:(n/2), (n/2):1)` | Vecteur de Busing (2022) [4] : force à revenir dans des blocs déjà acceptés |
| Monte | `1:n` | Déjà en ordre, aucune fusion |
| Descend | `n:1` | Tout est une violation, un seul bloc final |
| Falaise | `c(seq_len(n - 1), -n^2)` | Une seule valeur finale force la fusion de tous les blocs d’un coup |
| Étiquettes | `sort(runif(n, 0, 2 * n)) - L` | Données du problème de placement d’étiquettes |
| Normal | `rnorm(n)` | Données aléatoires, pour le cas moyen |

### Architecture du dépôt

Chaque fonction évaluée a son dossier `src/<fonction>/`, qui contient deux scripts : `data.r`, qui fait les mesures et les sauvegarde, et `plots.r`, qui produit les graphiques. Ces scripts ne font que déclarer la fonction : tout le code de mesure et de graphiques est partagé dans `src/_common/`. Les dossiers qui commencent par un tiret bas regroupent plusieurs fonctions :

- `src/_validation/` vérifie que toutes les fonctions donnent le même résultat;
- `src/_best/` compare entre elles les fonctions linéaires, avec dix répétitions;
- `src/_report/` produit les figures et les tableaux de l’article;
- `src/_template/` sert de point de départ pour ajouter une fonction.

Les résultats sont résumés dans `results/` (complexités, versions des paquets, comparaison avec les deux articles) et le journal de bord est dans `entries/`.

## Utilisation

Les dépendances sont listées dans le fichier `DESCRIPTION`. La plupart s’installent avec `install.packages()`. Les paquets archivés ou absents de CRAN (SAGx [12], intcox [20], spsurvey [21], UniIsoRegression [22], TabICL2 [23], toxstats [24]) demandent des étapes de plus, décrites dans `docs/INSTALLATION.md`.

À partir de la racine du dépôt :

```
make data                         # refait toutes les mesures
make plots                        # refait tous les graphiques
Rscript src/monotone/data.r       # refait les mesures d’une seule fonction
Rscript src/_validation/data.r    # valide les résultats de toutes les fonctions
```

Pour ajouter une fonction, il suffit de copier `src/_template/`, d’y déclarer une fonction qui prend un vecteur et retourne l’ajustement croissant, puis de l’ajouter à la validation. Les étapes complètes sont dans le `README.md`.

## Résultats et analyse

### Validation

Le résultat de chaque fonction est comparé à celui de quadprog::solve.QP() [13] sur le problème de placement d’étiquettes, avec la tolérance par défaut de `all.equal()` (environ 1,5 × 10⁻⁸). Comme solve.QP() est cubique, la comparaison s’arrête vers N = 600. Toutes les fonctions donnent le même résultat, sauf trois, qui ont des erreurs :

- sandwich::pava.blocks() [25] fait déborder la pile sur le jeu Falaise à partir d’environ N = 2500.
- UniIsoRegression::reg_1d() compte le premier élément deux fois quand un bloc fusionné atteint le début du vecteur : pour (3, 1), elle retourne (2,33, 2,33) au lieu de (2, 2).
- monotone::legacy(13), la traduction de cette même fonction par Busing, fusionne des valeurs déjà en ordre : pour (1, 3), elle retourne (2, 2) au lieu de (1, 3).

### Complexités empiriques

Le tableau suivant classe les 29 fonctions appelées à partir de R selon leur pire cas. Le détail par fonction est dans `results/FUNCTIONS.md`.

| Pire temps | Pire espace | Nombre | Fonctions |
| :-: | :-: | :-: | --- |
| N³ | N² | 1 | quadprog::solve.QP() |
| N² | N² | 7 | cir::oldPAVA() [26], clue:::pava() [27], isotone::gpava(), SAGx::pava(), sandwich::pava.blocks(), smacof:::pavasmacof() [28], spsurvey::isotonic() |
| N² | N | 6 | Iso::pava(), stats::isoreg(), smacof:::wmonreg(), amalgm(), linear_pava(), pav() |
| N | N | 15 | monotone::monotone(), directlabels::isoreg_dp(), fdrtool::monoreg(), intcox:::intcox.pavaC(), logcondens::isoMean() [29], orthoMTL::nnmaxheap_C() [30], sffdr::monoSmooth_pava() [31], UniIsoRegression::reg_1d(), fitm(), inplace_pava(), pooled_pava(), jbkpava(), density_friendly_pava(), TabICL2:::.pava_single(), toxstats:::pava() |

Trois constats en ressortent.

Premièrement, le meilleur cas de toutes les fonctions est linéaire en temps et en espace, sauf pour solve.QP(), dont le meilleur cas est identique au pire. Mesurer sur un seul jeu de données peut donc faire paraître linéaire une fonction quadratique. De plus, le pire cas n’est pas le même d’une fonction à l’autre : Iso::pava() est linéaire sur Monte et quadratique sur Descend, alors que stats::isoreg() est l’inverse (figure A.2).

Deuxièmement, nos résultats concordent avec ceux de Busing (2022) [4] : chaque fonction qu’il classe quadratique l’est aussi dans nos mesures, et chaque fonction qu’il classe linéaire l’est aussi.

Troisièmement, monotone::monotone() est loin d’être la seule fonction linéaire. Parmi les quinze, onze sont publiées dans un paquet R, dont deux de la liste de 2009 que Busing n’avait pas mesurées (intcox et logcondens). L’écart avec la solution actuelle est illustré à la figure A.1.

Une limite s’applique aux mesures d’espace : atime mesure la mémoire allouée par R, et la mémoire qu’une fonction alloue directement en C n’y apparaît pas forcément. Pour les fonctions linéaires, nous avons donc complété ces mesures par une analyse théorique de la mémoire auxiliaire, présentée plus bas.

### Comparaison des fonctions linéaires

Pour départager les onze fonctions linéaires publiées dans un paquet R, nous avons calculé la plus grande taille que chacune traite en 0,01 seconde, sur la moyenne des six jeux de données, et le temps qu’elle prend pour 101 étiquettes, un nombre plus proche de l’usage réel. Les temps sont moyennés sur dix répétitions.

| Fonction | Code | Plus grand N en 0,01 s | Temps à N = 101 (µs) |
| --- | :-: | --: | --: |
| monotone::monotone() | C | 1 392 069 | 1,91 |
| directlabels::isoreg_dp() | C | 1 307 752 | 3,65 |
| inplace_pava() | C | 1 106 941 | 2,50 |
| pooled_pava() | C | 967 278 | 2,42 |
| fitm() | C | 889 109 | 2,71 |
| sffdr::monoSmooth_pava() | C++ | 836 717 | 2,72 |
| UniIsoRegression::reg_1d() | C | 713 749 | 2,33 |
| intcox:::intcox.pavaC() | C | 647 289 | 3,89 |
| fdrtool::monoreg() | C | 468 687 | 21,44 |
| orthoMTL::nnmaxheap_C() | R | 56 700 | 23,61 |
| logcondens::isoMean() | R | 23 014 | 46,73 |
| quadprog::solve.QP() | Fortran | – | 884,25 |

monotone::monotone() est la plus rapide dans les deux cas. directlabels::isoreg_dp() la suit de près sur les grandes tailles, et la dépasse même sur les jeux Monte et Falaise, mais prend environ deux fois plus de temps pour 101 étiquettes.

Avoir la même complexité ne veut pas dire avoir la même vitesse. Le temps d’une fonction se décompose en un coût fixe par appel et un coût par élément. fdrtool::monoreg() a un coût fixe élevé : son temps change à peine entre 2 et 101 étiquettes, mais il est dix fois celui de monotone::monotone(). À l’inverse, les deux fonctions écrites en R ont un coût par élément élevé, et sont de 25 à 60 fois plus lentes que monotone::monotone() sur les grandes tailles (figure A.3). Le langage d’implémentation change donc forcément les temps mesurés, mais pas la complexité : c’est une conséquence de notre choix de mesurer les fonctions telles qu’un utilisateur les appelle.

Pour le placement d’étiquettes, ces différences comptent peu en temps absolu : toutes les fonctions linéaires prennent moins de 50 microsecondes pour 101 étiquettes, contre près d’une milliseconde pour solve.QP().

### Mémoire auxiliaire

Pour les fonctions linéaires, nous avons étendu le tableau 2 de Busing (2022) [4], qui décrit la mémoire auxiliaire et la stratégie de vérification des violations de chaque implémentation, en lisant le code source de intcox:::intcox.pavaC(), sffdr::monoSmooth_pava() et directlabels::isoreg_dp(). Ces trois fonctions ont aussi été ajoutées à monotone.iterations [8]. Il en ressort que monotone::monotone(), inplace_pava() et isoreg_dp() sont les plus économes : elles n’utilisent qu’un vecteur auxiliaire de n entiers, alors que les autres allouent en plus de un à quatre vecteurs de n réels. Le tableau complet est dans l’article.

### Recommandation

Nous recommandons monotone::monotone() pour le placement d’étiquettes : elle est linéaire sur tous les jeux de données, la plus rapide autant pour les grandes tailles que pour un petit nombre d’étiquettes, et parmi celles qui utilisent le moins de mémoire auxiliaire. Les bornes de la zone du graphique s’obtiennent en tronquant sa solution, sans modifier l’algorithme.


## Conclusion
*La conclusion effectue un retour sur ce travail. Expliquez les problèmes rencontrés lors de la réalisation de votre projet. Il est souhaitable de mentionner les perspectives de développements futurs.*


## Annexes
*Ces sections sont optionnelles.  On met ici tout ce qui est trop lourd pour être intégré dans le texte.  On peut y mettre par exemple, des bouts de code ou d'algorithme qui sont trop long pour le texte. On peut y mettre le mandat original ainsi que les documents produits en cours de projets.*

### Annexe A : Figures

Les graphiques de toutes les fonctions, sur tous les jeux de données, sont dans le dépôt du projet (`src/<fonction>/figures/`).

![Figure A.1](src/_report/figures/figure-complexity-worst-ref-fr.png)

Figure A.1 : Espace (gauche) et temps (droite) de monotone::monotone(), stats::isoreg() et quadprog::solve.QP() sur le jeu Monte, avec les complexités de référence linéaire (N), quadratique (N²) et cubique (N³).

![Figure A.2](src/_report/figures/figure-up-down-ref-fr.png)

Figure A.2 : Temps de Iso::pava(), stats::isoreg() et monotone::monotone() sur les jeux Descend et Monte. Iso::pava() est linéaire sur Monte et quadratique sur Descend, stats::isoreg() est l’inverse, et monotone::monotone() est linéaire sur les deux.

![Figure A.3](src/_report/figures/figure-linear-ref.png)

Figure A.3 : Temps de logcondens::isoMean(), fdrtool::monoreg() et monotone::monotone() sur le jeu Étiquettes, avec la complexité de référence linéaire (N). La ligne grise est la limite de 0,01 seconde.


## Références

[1] Hocking, T. D. (2026). *directlabels: Direct Labels for Multicolor Plots* (version 2026.8.27) [Paquet R]. https://doi.org/10.32614/CRAN.package.directlabels

[2] Hocking, T. D., Wickham, H., Chang, W., et al. (2026). *animint2: Animated Interactive Grammar of Graphics* (version 2026.4.28) [Paquet R]. https://animint.github.io/animint2

[3] de Leeuw, J., Hornik, K., & Mair, P. (2009). Isotone Optimization in R: Pool-Adjacent-Violators Algorithm (PAVA) and Active Set Methods. *Journal of Statistical Software, 32*(5), 1–24. https://doi.org/10.18637/jss.v032.i05

[4] Busing, F. M. T. A. (2022). Monotone Regression: A Simple and Fast O(n) PAVA Implementation. *Journal of Statistical Software, Code Snippets, 102*(1), 1–25. https://doi.org/10.18637/jss.v102.c01

[5] R Core Team (2026). *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing, Vienna, Austria. https://doi.org/10.32614/R.manuals. https://www.R-project.org/

[6] Busing, F. M. T. A., & Claramunt Gonzalez, J. (2022). *monotone: Performs Monotone Regression* (version 0.1.2) [Paquet R]. https://doi.org/10.32614/CRAN.package.monotone

[7] Pedregosa, F., et al. (2011). Scikit-learn: Machine Learning in Python. *Journal of Machine Learning Research, 12*, 2825–2830. https://scikit-learn.org/stable/modules/generated/sklearn.isotonic.isotonic_regression.html

[8] Hocking, T. D., Busing, F. M. T. A., & Claramunt Gonzalez, J. (2026). *monotone.iterations: Iterations Analysis for Monotone Regression* (version 2026.10.2) [Paquet R]. GitHub. https://github.com/tdhock/monotone.iterations

[9] Mair, P., de Leeuw, J., & Hornik, K. (2025). *isotone: Active Set and Generalized PAVA for Isotone Optimization* (version 1.1-2) [Paquet R]. https://doi.org/10.32614/CRAN.package.isotone

[10] Klaus, B., & Strimmer, K. (2024). *fdrtool: Estimation of (Local) False Discovery Rates and Higher Criticism* (version 1.2.18) [Paquet R]. https://doi.org/10.32614/CRAN.package.fdrtool

[11] Turner, R. (2023). *Iso: Functions to Perform Isotonic Regression* (version 0.0-21) [Paquet R]. https://doi.org/10.32614/CRAN.package.Iso

[12] Broberg, P. (2020). *SAGx: Statistical Analysis of the GeneChip* (version 1.64.0) [Paquet R, Bioconductor]. https://bioconductor.org/about/removed-packages/

[13] Turlach, B. A., Weingessel, A., & Moler, C. (2019). *quadprog: Functions to Solve Quadratic Programming Problems* (version 1.5-8) [Paquet R]. https://doi.org/10.32614/CRAN.package.quadprog

[14] Goldfarb, D., & Idnani, A. (1983). A numerically stable dual method for solving strictly convex quadratic programs. *Mathematical Programming, 27*(1), 1–33. https://doi.org/10.1007/BF02591962

[15] Wickham, H., Chang, W., Henry, L., Pedersen, T. L., Takahashi, K., Wilke, C., Woo, K., Yutani, H., Dunnington, D., & van den Brand, T. (2026). *ggplot2: Create Elegant Data Visualisations Using the Grammar of Graphics* (version 4.0.3) [Paquet R]. https://doi.org/10.32614/CRAN.package.ggplot2

[16] Barrett, T., Dowle, M., Srinivasan, A., Gorecki, J., Chirico, M., Hocking, T., Schwendinger, B., & Krylov, I. (2026). *data.table: Extension of `data.frame`* (version 1.18.6.1) [Paquet R]. https://doi.org/10.32614/CRAN.package.data.table

[17] Mersmann, O. (2021). *microbenchmark: Accurate Timing Functions* [Paquet R]. https://doi.org/10.32614/CRAN.package.microbenchmark

[18] Hocking, T. D. (2026). *atime: Asymptotic Timing* [Paquet R]. https://doi.org/10.32614/CRAN.package.atime

[19] Kalinowski, T., Ushey, K., Allaire, J. J., & Tang, Y. (2026). *reticulate: Interface to 'Python'* (version 1.47.0) [Paquet R]. https://doi.org/10.32614/CRAN.package.reticulate

[20] Henschel, V., & Mansmann, U. (2013). *intcox: Iterated Convex Minorant Algorithm for interval censored event data* (version 0.9.3) [Paquet R]. https://CRAN.R-project.org/package=intcox

[21] Kincaid, T., Olsen, T., & Weber, M. (2020). *spsurvey: Spatial Survey Design and Analysis* (version 4.1.4) [Paquet R]. https://doi.org/10.32614/CRAN.package.spsurvey

[22] Xu, Z., Sun, C., Karunakaran, A., & Stout, Q. (2017). *UniIsoRegression: Unimodal and Isotonic L1, L2 and Linf Regression* (version 0.0-0) [Paquet R]. https://CRAN.R-project.org/package=UniIsoRegression

[23] Regouby, C. (2026). *TabICL2: A TabICL2 tabular foundation model* (version 0.0.0.9000) [Paquet R]. GitHub. https://github.com/cregouby/TabICL2

[24] Fisher, R. (2026). *toxstats: Standard Endpoint Statistics for Toxicity Test Data* (version 0.0.0.9000) [Paquet R]. GitHub. https://github.com/open-AIMS/toxstats

[25] Zeileis, A., & Lumley, T. (2026). *sandwich: Robust Covariance Matrix Estimators* (version 3.1-3) [Paquet R]. https://doi.org/10.32614/CRAN.package.sandwich

[26] Oron, A. P. (2025). *cir: Centered Isotonic Regression and Dose-Response Utilities* (version 2.5.1) [Paquet R]. https://doi.org/10.32614/CRAN.package.cir

[27] Hornik, K. (2026). *clue: Cluster Ensembles* (version 0.3-68) [Paquet R]. https://doi.org/10.32614/CRAN.package.clue

[28] Mair, P., de Leeuw, J., & Groenen, P. J. F. (2024). *smacof: Multidimensional Scaling* (version 2.1-7) [Paquet R]. https://doi.org/10.32614/CRAN.package.smacof

[29] Rufibach, K., & Duembgen, L. (2026). *logcondens: Estimate a Log-Concave Probability Density from Iid Observations* (version 2.1.9) [Paquet R]. https://doi.org/10.32614/CRAN.package.logcondens

[30] Vervier, K. (2026). *orthoMTL: Multi-Task Learning with Orthogonal Constraints* (version 0.1.1) [Paquet R]. https://doi.org/10.32614/CRAN.package.orthoMTL

[31] Bass, A., & Wallace, C. (2026). *sffdr: Surrogate Functional False Discovery Rates for Genome-Wide Association Studies* (version 1.1.2) [Paquet R]. https://doi.org/10.32614/CRAN.package.sffdr

[32] Python Software Foundation (2026). *tracemalloc: Trace memory allocations*. The Python Standard Library, documentation de Python 3. https://docs.python.org/3/library/tracemalloc.html
