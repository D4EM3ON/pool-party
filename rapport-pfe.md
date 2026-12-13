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

Le deuxième objectif est atteint en partie. La linéarité de monotone::monotone, la fonction de Busing (2022) [4], est établie empiriquement plutôt que par une preuve formelle. L’extension aux poids et aux bornes s’est avérée inutile : la fonction accepte déjà les poids, et les bornes s’obtiennent en tronquant la solution, sans modifier l’algorithme (voir l’implémentation des bornes dans la régression isotone de scikit-learn [6]). Par contre, le tableau a montré que monotone::monotone n’est pas la seule fonction linéaire : parmi les fonctions publiées dans des paquets sur R, 11 sont linéaires en temps et en espace sur toutes les données. L’effort prévu pour l’extension a donc été réorienté vers la comparaison de toutes ces fonctions entre elles. Cette analyse supplémentaire porte sur la plus grande taille de vecteur de points traitée en 0,01 seconde, sur le temps pour de petits nombres d’étiquettes (pour simuler un cas d’usage plus réel) et sur une analyse théorique de la mémoire auxiliaire. Pour cette dernière, trois fonctions ont été ajoutées à monotone.iterations [7], un fork du paquet de Busing (2022) [4], ce qui n’était pas prévu au départ.

Le troisième objectif est atteint. Le rapport des résultats est un article rédigé avec le professeur Hocking, qui résume les graphiques en tableaux et se concentre sur l’analyse des fonctions linéaires. Les autres résultats et l’ensemble des graphiques restent disponibles dans le dépôt du projet.

## Revue de littérature

*Cette section fait une revue des documents que vous avez consulté qui traitent du même sujet ou qui ont servi de base à votre sujet.  Tous ces documents doivent être cités dans le texte et se retrouver dans la bibliographie.*

*Si pertinent, elle fait aussi une revue des systèmes existants similaires à celui que vous avez conçu.  Vous devez justifier l'utilisation ou la non-utilisation de ces systèmes pour concevoir le vôtre.*

Notre projet s’appuie sur deux articles du Journal of Statistical Software, le premier pour sa liste des implémentations de PAVA en R, le second pour sa comparaison détaillée de plusieurs d’entre elles.

### de Leeuw, Hornik et Mair (2009)

L’article de de Leeuw, Hornik et Mair (2009) [3] présente le paquet isotone et sa fonction gpava(), une version généralisée de PAVA. Nous n’avons pas utilisé cet article pour sa méthode, mais uniquement pour son tableau 1, qui recense les implémentations de PAVA alors disponibles en R : onze paquets, avec pour chacun le nom de la fonction, le langage du calcul (R, C ou Fortran), le support des poids et si la fonction est exportée ou interne au paquet.

Ce tableau est le point de départ du nôtre : il nous a donné la première liste de fonctions à évaluer. Par contre, il ne fait que les recenser. Aucune n’est mesurée, et la seule remarque sur leur performance qui l’accompagne est que celles écrites en C ou en Fortran devraient être plus rapides sur de grands vecteurs. Leur complexité en temps et en espace restait donc à établir.

### Busing (2022)

Busing (2022) [4] part du constat qu’un algorithme linéaire ne garantit pas une implémentation linéaire, ni une implémentation rapide. Il identifie deux décisions d’implémentation qui déterminent la complexité. La première est la façon de gérer les blocs fusionnés : soit le vecteur résultat est mis à jour à chaque fusion (mises à jour directes), soit les valeurs des blocs sont gardées dans un vecteur séparé et étendues à la fin. La deuxième est la direction et la portée de la vérification des violations : vers l’avant ou vers l’arrière, sur un seul voisin ou sur autant de voisins que nécessaire. Sa fonction monotone() fait les vérifications sur plusieurs voisins dans les deux directions, en commençant par l’avant, ce qui évite de refaire des opérations.

L’article caractérise ensuite quinze implémentations selon ces critères (son tableau 2), incluant la mémoire auxiliaire en nombres réels et en entiers que chacune alloue, puis les compare en deux étapes. La première sépare les implémentations linéaires des quadratiques à l’aide d’un seul vecteur, croissant puis décroissant, pour quatre tailles allant de 100 à 100 000 : sept implémentations sont quadratiques, dont toutes celles qui font des mises à jour directes, et huit sont linéaires. La deuxième compare les huit linéaires sur cinq types de vecteurs aléatoires, et monotone() arrive au premier rang du classement. Pour que la comparaison ne dépende pas du langage, toutes les implémentations ont été traduites en C et sont distribuées dans la fonction legacy() du paquet monotone.

Cet article est la base de notre méthodologie : nous reprenons son vecteur croissant puis décroissant comme un de nos six jeux de données, sa séparation entre fonctions linéaires et quadratiques, et les colonnes de son tableau 2 pour décrire les fonctions linéaires que nous ajoutons. Il laisse cependant quatre questions ouvertes, auxquelles notre projet répond.

1.	Les fonctions couvertes. Seulement trois des fonctions recensées en 2009 sont reprises (stats::isoreg(), fdrtool::monoreg() et Iso::pava()). Les autres ne sont pas mesurées, gpava() et SAGx::pava() sont explicitement écartées parce qu’elles se traduisaient mal en C, et les fonctions parues depuis 2022 sont forcément absentes.

2.	Le code mesuré. Ce sont les traductions en C qui sont chronométrées, pas les fonctions telles qu’un utilisateur les appelle à partir de leur paquet d’origine.

3.	La mémoire. Elle est décrite théoriquement dans le tableau 2, mais seul le temps est mesuré.

4.	Le meilleur et le pire cas. Le classement linéaire ou quadratique repose sur un seul vecteur. L’article mentionne que certaines implémentations sont rapides sur des données déjà en ordre et lentes sur des données en désordre, ou l’inverse, sans le mesurer.

À notre connaissance, il n’existe pas d’autre comparaison de ces fonctions que celles de ces deux articles. Le seul point de comparaison supplémentaire est la solution que le projet cherche à remplacer : directlabels [1] formule le placement d’étiquettes comme un programme quadratique, résolu par la fonction solve.QP() du paquet quadprog [8], qui implémente la méthode duale de Goldfarb et Idnani (1983) [9]. C’est un solveur général, qui n’exploite pas la structure en chaîne des contraintes, d’où son temps et son espace plus élevé que la moyenne. Nous ne l’avons pas retenu comme solution, mais l’avons gardé comme référence : le résultat de chaque fonction évaluée est validé contre le sien.

## Chapitres suivants
*Les sections suivantes contiennent le corps du projet. Celui-ci est divisé en sections qui elles-mêmes sont divisées en sous-sections.*

*Ces sections présentent :*
- *une introduction au sujet traité si cela est nécessaire;*
- *les technologies utilisées avec justification;*
- *la documentation technique (spécifications, architecture, conception);*
- *la documentation pour l'utilisation (compilation, installation, interface, API, utilisation);*
- *les tests effectuées et les résultats obtenus;*
- *Une analyse des résultats si cela est pertinent.*

Important :
- Dire R vs C vs Fortran aura forcément des différences de temps
- Dire mémoire en C pas forcément mesurée en dehors des fonctions analysées dans notre extension du tableau 2 de Busing


## Conclusion
*La conclusion effectue un retour sur ce travail. Expliquez les problèmes rencontrés lors de la réalisation de votre projet. Il est souhaitable de mentionner les perspectives de développements futurs.*


## Annexes
*Ces sections sont optionnelles.  On met ici tout ce qui est trop lourd pour être intégré dans le texte.  On peut y mettre par exemple, des bouts de code ou d'algorithme qui sont trop long pour le texte. On peut y mettre le mandat original ainsi que les documents produits en cours de projets.*


## Références

[1] Hocking, T. D. (2026). *directlabels: Direct Labels for Multicolor Plots* (version 2026.8.27) [Paquet R]. https://doi.org/10.32614/CRAN.package.directlabels

[2] Hocking, T. D., Wickham, H., Chang, W., et al. (2026). *animint2: Animated Interactive Grammar of Graphics* (version 2026.4.28) [Paquet R]. https://animint.github.io/animint2

[3] de Leeuw, J., Hornik, K., & Mair, P. (2009). Isotone Optimization in R: Pool-Adjacent-Violators Algorithm (PAVA) and Active Set Methods. *Journal of Statistical Software, 32*(5), 1–24. https://doi.org/10.18637/jss.v032.i05

[4] Busing, F. M. T. A. (2022). Monotone Regression: A Simple and Fast O(n) PAVA Implementation. *Journal of Statistical Software, Code Snippets, 102*(1), 1–25. https://doi.org/10.18637/jss.v102.c01

[5] R Core Team (2026). *R: A Language and Environment for Statistical Computing*. R Foundation for Statistical Computing, Vienna, Austria. https://doi.org/10.32614/R.manuals. https://www.R-project.org/

[6] Pedregosa, F., et al. (2011). Scikit-learn: Machine Learning in Python. *Journal of Machine Learning Research, 12*, 2825–2830. https://scikit-learn.org/stable/modules/generated/sklearn.isotonic.isotonic_regression.html

[7] Hocking, T. D., Busing, F. M. T. A., & Claramunt Gonzalez, J. (2026). *monotone.iterations: Iterations Analysis for Monotone Regression* (version 2026.10.2) [Paquet R]. GitHub. https://github.com/tdhock/monotone.iterations

[8] Turlach, B. A., Weingessel, A., & Moler, C. (2019). *quadprog: Functions to Solve Quadratic Programming Problems* (version 1.5-8) [Paquet R]. https://doi.org/10.32614/CRAN.package.quadprog

[9] Goldfarb, D., & Idnani, A. (1983). A numerically stable dual method for solving strictly convex quadratic programs. *Mathematical Programming, 27*(1), 1–33. https://doi.org/10.1007/BF02591962
