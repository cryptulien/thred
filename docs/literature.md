# Suivi de la santé mentale et des symptômes psychiatriques : état de l'art et pistes de différenciation

*Note de cadrage : document pensé pour un psychiatre qui code. Privilégie densité, sourcing et actionnabilité par rapport à l'exhaustivité. Les références sont numérotées et listées à la fin.*

---

## 1. Les quatre grandes familles méthodologiques

Le suivi psychiatrique digital s'organise aujourd'hui autour de quatre paradigmes, qui ne sont **pas** exclusifs et se combinent de plus en plus.

### 1.1 Le rétrospectif auto-rapporté (échelles périodiques)

C'est le paradigme historique : le patient remplit une échelle validée (PHQ-9, GAD-7, EPDS, YMRS, PANSS…) à intervalles fixes (généralement hebdomadaire ou bi-hebdomadaire, parfois toutes les 2-4 semaines).

**Problème structurel** : le rappel rétrospectif est biaisé par l'état émotionnel au moment de la passation (biais de congruence d'humeur), par l'effet "peak-end" (on retient les moments intenses et la fin), et par la reconstruction narrative. Une étude sur l'OPTIMA trial a montré que les EMA et les questionnaires hebdomadaires ne capturent **pas la même chose** : les questionnaires reflètent la perception subjective du changement, les EMA le changement momentané — la divergence étant elle-même un indicateur de biais mnésique [1].

### 1.2 L'Ecological Momentary Assessment (EMA) / Experience Sampling Method (ESM)

Principe : plusieurs évaluations courtes par jour (typiquement 3 à 10), en contexte écologique, via smartphone. Initié par Shiffman et Stone dans les années 90, devenu dominant en recherche psychiatrique dans les années 2010 [2].

**Avantages démontrés** :
- Validité écologique supérieure aux questionnaires cliniques classiques
- Détection de patterns temporels invisibles à une échelle hebdomadaire (ex. variabilité de l'humeur = marqueur pronostique indépendant)
- Utile transversalement : troubles psychotiques [3], dépression, bipolarité, TCA, PTSD, idéation suicidaire [4]

**Limites documentées** :
- Compliance moyenne ~70-80% en recherche, chute en vie réelle
- Fatigue d'échantillonnage ("prompt fatigue")
- Questions sur la validité des mesures entre sujets vs. intra-sujet
- Risque iatrogène modéré (surtout sur l'idéation suicidaire) — mais les études récentes montrent que l'effet négatif est faible et transitoire [4]
- La qualité des données varie selon compliance individuelle, événements de vie, careless responding — un sujet d'étude à part entière [5]

### 1.3 Le digital phenotyping (passive sensing)

Concept introduit par Torous et Onnela en 2016 : *"the moment-by-moment quantification of the individual-level human phenotype in situ using data from personal digital devices"* [6].

Données collectées passivement :
- **Géolocalisation / GPS** (entropie de localisation, temps au domicile, rayon de déplacement)
- **Accéléromètre** (activité physique, patterns de mouvement, marche)
- **Usage écran** (durée, déverrouillages, patterns circadiens)
- **Microphone** (prosodie, biomarqueurs vocaux — souvent sur échantillons opt-in)
- **Logs d'appels / SMS** (sociabilité, réseaux)
- **Frappe clavier** (dynamique, vitesse, corrections)
- **Wearables** (HRV, sommeil, pas, fréquence cardiaque au repos)

**Résultats empiriques clés** :
- Dans le trouble bipolaire et la schizophrénie, les rythmes sociaux et circadiens (routine du weekend, régularité) extraits passivement corrèlent avec les symptômes auto-rapportés activement [7]
- Détection de la dépression avec une précision ~86% dans certaines études [8]
- Un modèle sur 265 patients avec TAG a atteint 84% de sensibilité pour prédire l'aggravation symptomatique, mais seulement 53% de spécificité [9]
- Pour la schizophrénie, prédiction de rechute avec 88% de spécificité mais 25% de sensibilité — bien pour éviter les fausses alertes, insuffisant pour le filet de sécurité [9]

**Limites importantes** (souvent omises dans le discours commercial) :
- Hétérogénéité énorme des résultats entre études (notamment sur le sommeil et la dépression) [10]
- Manque de standardisation des pipelines de feature extraction → une revue de 112 études a montré qu'on ne peut pas comparer les résultats entre études [10]
- Performance dégradée chez les sous-populations sous-représentées
- Différences iOS / Android non triviales dans la qualité des données [10]
- Problème éthique et juridique : surveillance continue vs. consentement éclairé

### 1.4 Les Just-in-Time Adaptive Interventions (JITAI)

Étape suivante logique : si on détecte un état à risque (via EMA ou passive sensing), on **intervient** au bon moment avec le bon contenu.

Le framework canonique est celui de Nahum-Shani et al. (2018) [11], qui définit 6 composants : outcomes (distal/proximal), decision points, tailoring variables, intervention options, decision rules, receptivity.

**État des preuves (méta-analyse la plus récente, 2025)** :
- 23 études, N=2563, effet entre-groupes g=0.15 — significatif mais **petit** [12]
- Effet sur symptômes (dépression, anxiété) mais pas sur well-being
- Ambiguïté terminologique importante : beaucoup d'interventions labellisées "JITAI" n'ont pas de vraie règle de décision adaptative [12]
- Peu d'études en périnatalité (une seule identifiée dans la revue systématique récente) [13]

---

## 2. Les cadres théoriques sous-jacents

### 2.1 Le modèle à variable latente (approche classique DSM/CIM)

Le symptôme est un **indicateur** d'une maladie latente sous-jacente. La dépression cause les symptômes (tristesse, anhédonie, insomnie…). Ce modèle fonde le DSM et tous les scores de sévérité classiques (PHQ-9, HAM-D, etc.).

**Problème** : après des décennies de recherche, on n'a pas trouvé les marqueurs biologiques spécifiques attendus. Pour le TOC, une méta-analyse sur 73 biomarqueurs potentiels n'a identifié aucun avec sensibilité/spécificité suffisantes [14].

### 2.2 La théorie des réseaux de psychopathologie (Borsboom, 2017)

Alternative influente qui renverse la perspective : le trouble **est** l'interaction causale entre symptômes, pas une entité latente qui les cause.

Principes-clés [15, 16] :
1. Les troubles mentaux émergent de l'interaction directe entre symptômes
2. Les nœuds du réseau sont les symptômes tels que décrits dans les manuels (+ éventuellement cognitions, comportements, physiologie)
3. Les liens sont des relations causales directes (ex : insomnie → fatigue → concentration altérée)
4. La topologie du réseau explique la phénoménologie du trouble

**Implications pratiques puissantes** :
- Un réseau **fortement connecté** est auto-entretenu : une fois activé, il peut rester dans un état pathologique même après disparition du trigger (hystérésis, transition de phase)
- Un réseau **faiblement connecté** est résilient
- La comorbidité s'explique par des "symptômes-pont" (bridge symptoms) qui appartiennent à plusieurs réseaux — ex : insomnie dans PTSD ↔ dépression ↔ anxiété [16]
- Santé mentale redéfinie non comme absence de symptômes mais comme **état stable d'un réseau faiblement connecté**
- Traitement = désactivation ciblée des nœuds les plus centraux ou des liens les plus forts

**Limite méthodologique** : les réseaux transversaux entre-sujets sont différents des réseaux intra-sujet. Seule l'EMA permet d'estimer les réseaux dynamiques au niveau individuel (idiographique), souvent via des modèles VAR multiniveaux (mlVAR) [17].

### 2.3 La MAD theory (Momentary Affect Dynamics)

Extension au niveau "micro" : les dynamiques entre **états affectifs momentanés** sont les briques élémentaires qui, progressivement, construisent ou maintiennent les symptômes macroscopiques [18]. Cela justifie d'échantillonner des états affectifs simples (valence/activation) plutôt que des items de symptômes complexes lors d'EMA à haute fréquence.

### 2.4 Autres cadres pertinents

- **RDoC (Research Domain Criteria, NIMH)** : décomposition transdiagnostique en domaines (cognitif, négatif, positif, social, arousal…). Utile pour éviter la tyrannie des catégories DSM.
- **Modèle cognitivo-comportemental classique** : triangle pensées-émotions-comportements, qui fonde la quasi-totalité des apps CBT-based.
- **Modèle biopsychosocial** et **life-course approach** — fondamentaux en périnatalité.

---

## 3. Les échelles validées majeures

### 3.1 Généralistes

| Échelle | Dimension | Items | Temps passation | Propriétés |
|---|---|---|---|---|
| **PHQ-9** | Dépression | 9 | 2-3 min | Se 88% / Sp 88% @ ≥10 (primaire) ; optimal souvent ≥11 en psychiatrie [19] |
| **PHQ-2** | Dépression, triage | 2 | <1 min | Screener binaire, cut-off ≥2 |
| **GAD-7** | Anxiété généralisée | 7 | 2 min | Se 73% / Sp 70% @ ≥9 [20] ; bonne généralisation à panique, phobie sociale, PTSD |
| **PHQ-ADS** | Dépression + Anxiété combinées | 16 | 3-5 min | Composite PHQ-9 + GAD-7, α=0.8-0.9 [21] |
| **DASS-21** | Dépression, anxiété, stress | 21 | 5 min | Structure en trois facteurs bien établie |
| **K10 / K6** | Détresse psychologique | 10/6 | 2-3 min | Large utilisation épidémiologique |
| **WHO-5** | Bien-être | 5 | 1 min | Positif, bien validé |

### 3.2 Spécifiques

| Domaine | Échelle(s) de référence |
|---|---|
| Périnatal | **EPDS** (Se 81% / Sp 88%) — gold standard, valable aussi pour l'anxiété ; validée chez les pères (cut-off ≥9) [22, 23] |
| Bipolarité | YMRS (manie), ASRM, MDQ, HCL-32 |
| Psychose | PANSS, BPRS, CAPE (phénomènes psychotiques en population générale) |
| PTSD | PCL-5, IES-R |
| TCA | EDE-Q, EAT-26 |
| Idéation suicidaire | C-SSRS, SSI |
| Sommeil | PSQI, ISI |
| Fonctionnement | WSAS, WHODAS 2.0 |
| Alliance thérapeutique digitale | DTA-R |

### 3.3 Points de vigilance

- **Les cut-offs "officiels" sont dérivés de populations primaires** : en psychiatrie secondaire, il faut souvent rehausser le seuil (PHQ-9 optimal à ≥11 ou même ≥13 en psychiatrie ambulatoire) [19]
- **Spécificité faible du GAD-7 en psychiatrie secondaire** : 54% — il fonctionne bien comme screener large mais mal comme outil diagnostique [20]
- **Invariance de mesure** : pas toujours garantie entre genres, cultures, populations LGBTQ+ (des scores inflatés ont été montrés) [19]
- **Adaptations rapides par arbres de décision (CART)** : des travaux récents montrent qu'on peut reproduire le PHQ-9/GAD-7 avec 2-3 items seulement pour classifier la sévérité avec AUC > 0.9 aux extrêmes [24] — intéressant pour réduire la fatigue de passation

---

## 4. Panorama des applications existantes

### 4.1 Le paysage commercial

**Leaders de marché** (monopolisent ~83% des utilisateurs actifs mensuels du segment mental health/wellness) [25] :

| App | Positionnement | Utilisateurs actifs estimés | Points forts / faibles |
|---|---|---|---|
| **Headspace, Calm** | Méditation/mindfulness | 13,4 M combinés | Très financés, mais efficacité modeste en RCT |
| **Daylio** | Mood tracking icon-based | ~840k (avec Reflectly) | 4,8/5 sur les stores, UX minimaliste, peu adapté aux cas sévères, pas d'échelle validée |
| **Moodpath / MindDoc** | Screening PHQ-style | — | Utilise PHQ-9/GAD-7, plus clinique |
| **Moodfit** | Mood + CBT | — | Journaling + exercices CBT |
| **Wysa, Replika** | Chatbot IA | 1,5 M combinés | Engagement plus élevé que les apps classiques |
| **Youper** | Chatbot CBT | — | Suit les humeurs avec échelles validées |

### 4.2 Les outils scientifiques / recherche

- **ClinTouch DAWN-P** (Manchester) : EPDS quotidien en périnatal, concordance quasi-parfaite avec passation papier [22]
- **PETRA** (Groningue) : EMA personnalisée en psychiatrie, co-design utilisateur [26]
- **mindLAMP** (Beth Israel/Harvard, Torous) : plateforme open-source EMA + passive sensing, dominante en recherche
- **m-Path, Movisens** : plateformes EMA commerciales pour chercheurs
- **RADAR-base** : consortium IMI pour le passive sensing à grande échelle
- **StudentLife, CrossCheck** : séries historiques de travaux de Dartmouth sur phénotypage étudiant et schizophrénie

### 4.3 Constats de la littérature sur l'efficacité

La méta-analyse la plus complète à ce jour (Linardon et al., *World Psychiatry* 2024, **176 RCT**) [27] :
- Effet des apps sur dépression/anxiété : petit à modéré
- Effet plus fort quand l'app combine **psychoéducation + CBT + self-monitoring**
- Effet plus fort avec guidance humaine (même minimale)
- Effet dégradé en conditions de contrôle actif (placebo digital)

---

## 5. Les problèmes structurels du marché

### 5.1 La crise de l'engagement

Chiffres de la méta-analyse Liu, Torous, Linardon et al. (JAMA Psychiatry 2025, 79 RCT) [28] :
- Uptake : **92%** — les gens installent
- Attrition post-test : 18,6% ; en follow-up : 28,4%
- Les rappels et le contact humain **réduisent** l'attrition
- **La gamification n'améliore pas la rétention** (et pourrait la dégrader)
- En vie réelle (hors RCT), on perd **>90% des utilisateurs en 30 jours**

Les six catégories principales d'abandon identifiées [29] :
1. **Facteurs motivationnels** (31,6%) — le plus important
2. Comportement d'expérimentation (21,5%) — le marché est saturé, les gens téléchargent et comparent
3. Inadéquation du contenu / fonctionnalités manquantes
4. UX
5. Problèmes techniques
6. Confidentialité
7. Barrières économiques

### 5.2 Les trois défis structurels identifiés par consensus international (Torous, Cipriani et al. 2025) [30]

1. Absence de métriques d'engagement consensuelles
2. Absence de preuve qu'un meilleur engagement = meilleurs outcomes
3. Absence de standards pour l'implication des utilisateurs dans le design

### 5.3 Gap evidence-based vs. commercial

Les apps les plus téléchargées sont rarement évaluées scientifiquement, et les apps bien évaluées peinent à trouver leur marché. C'est un problème majeur du secteur et une opportunité claire.

### 5.4 Critiques spécifiques en périnatalité

Revue systématique des apps périnatales disponibles [31] :
- 14 apps identifiées sur Play Store + App Store qui proposent une évaluation de santé mentale périnatale
- 12/14 utilisent l'EPDS (souvent reformatée sans validation)
- Plusieurs n'ont pas été mises à jour depuis 180+ jours
- Très peu d'apps ciblent les pères (pourtant prévalence ~10% de dépression post-partum paternelle [23])
- Très peu couvrent l'anxiété périnatale, la psychose, le TOC périnatal
- La plupart mettent dangereusement l'accent sur le fitness / image corporelle (potentiellement délétère)
- Quasi aucune ne propose de features de sécurité robustes (disclosure d'idéation suicidaire, etc.)

---

## 6. Pistes de différenciation — synthèse stratégique

Ce qui suit n'est pas spéculatif : ce sont les angles morts documentés de la littérature et du marché, que je croise avec les possibilités techniques actuelles.

### 6.1 Faire un vrai produit idiographique (personne-spécifique)

Le gap théorique le plus criant : la théorie des réseaux exige des données **intra-sujet** pour être opérationnelle, mais la majorité des apps traitent tous les utilisateurs comme une moyenne. Un produit qui estimerait un réseau personnel de symptômes (via mlVAR sur données EMA), renverrait à l'utilisateur **ses propres** boucles d'entretien et **ses propres** symptômes-pont, serait un différenciant massif en termes de valeur clinique perçue.

→ Techniquement : EMA avec items dimensionnels (affect, sommeil, sociabilité, rumination, comportements spécifiques) pendant 2-4 semaines, puis visualisation du réseau + nœuds centraux.

### 6.2 Coupler EMA + passive sensing + LLM, mais **intelligemment**

Le passive sensing seul a une fiabilité hétérogène [10]. L'EMA seule fatigue les utilisateurs. Les LLMs seuls hallucinent sur le clinique.

La combinaison gagnante (hypothèse) :
- **Passive sensing** pour détecter des **écarts par rapport à la baseline individuelle** (sommeil, activité, sociabilité, rythmes circadiens — les 4 features les plus robustes)
- **EMA courte (3 items) et adaptative** : ne questionner que quand le passive sensing détecte une déviation significative (au lieu de 5 prompts/jour indifférenciés)
- **LLM** pour la **restitution** au patient et au clinicien : transformer des séries temporelles en narration clinique utile ("cette semaine, ton sommeil a baissé de 1h avant que ton humeur ne décroche — déjà observé deux fois")

Ça réduit la prompt fatigue tout en augmentant la pertinence perçue.

### 6.3 Repenser le feedback, pas juste les inputs

Étude qualitative importante [32] : les utilisateurs de mood-tracking apps ont souvent des difficultés à **interpréter leurs propres données**. Ils veulent des tendances, pas des graphes bruts. Ils veulent du sens.

Axes concrets :
- Résumés hebdomadaires générés (LLM contrôlé)
- Identification automatique des triggers (si je note "réunion" + mauvaise humeur systématiquement → signal)
- Comparaison à soi-même (pas à une population)
- Jamais de gamification (cf. preuve qu'elle nuit à la rétention [28])

### 6.4 Le pont clinicien — le plus gros angle mort

Quasi aucune app ne permet au clinicien de recevoir un résumé exploitable avant une consultation. Pourtant :
- 50% des dépressions post-natales non détectées [22]
- Les consultations sont courtes, le patient arrive sans structure
- Les cliniciens n'ont pas envie de regarder des graphes de 30 jours d'EMA

Produit potentiel : un **rapport pré-consultation** d'une page, lisible en 30 secondes, avec les tendances, les alertes, les événements de vie rapportés, les effets secondaires médicamenteux possibles. Rémunérable en B2B (services de psychiatrie, maternités, médecine libérale).

### 6.5 Niches à explorer

Là où il n'y a ni leader clair ni saturation :

- **Périnatalité paternelle** : prévalence 9-10%, pratiquement aucune app dédiée, forte demande qualitative [23]. Proche de ton expertise.
- **PTSD et troubles liés au trauma** : beaucoup d'EMA en recherche, très peu en produit
- **Troubles addictifs + comorbidités psychiatriques** : domaine où le JITAI a un vrai sens (cravings)
- **Liaison / psychiatrie d'urgence** : EMA post-urgences pour détecter les aggravations (population à risque suicidaire élevé sous-suivie)
- **Suivi de patients sous médications spécifiques** (lithium, clozapine, ISRS en périnatal…) : suivi EI + efficacité + observance

### 6.6 Safety features — condition sine qua non

Domaine massivement sous-investi dans les apps commerciales [31]. Un produit sérieux doit intégrer :
- Détection d'idéation suicidaire active (via items dédiés + NLP sur journaling)
- Protocole d'escalade clair (contact d'urgence, géolocalisation d'un service)
- Partage sécurisé contrôlé par le patient
- Conformité HDS / ANSSI / RGPD — ce que la plupart des apps US ne font pas

### 6.7 Validation clinique (et non wellness)

Le champ se sépare en deux : les apps "wellness" (jamais évaluées, marketing-driven) et les apps "clinical-grade" (validation RCT, partenariats académiques). La seconde voie est plus lente mais :
- Permet remboursement (DTx aux US, PECAN en France)
- Permet prescription par les cliniciens
- Justifie des prix B2B plus élevés

L'évolution européenne (MDR pour les DM logiciels) va accélérer la bifurcation. Se positionner d'emblée comme **dispositif médical** change tout.

### 6.8 Co-design réel (pas juste déclaratif)

La consensus recommendation Torous/Cipriani 2025 [30] insiste sur le fait que les utilisateurs **et** les cliniciens doivent être impliqués dans le design — pas juste en test utilisateur final. Les apps co-conçues performent mieux. C'est aussi un argument marketing (et un argument qui t'avantage structurellement vu ton identité clinicien-qui-code).

---

## 7. Lecture stratégique en une phrase

Le marché du suivi digital en santé mentale est saturé d'apps **grand public non validées** et pauvre en apps **cliniquement exploitables**. La littérature récente (2024-2025) converge sur trois besoins non couverts : (1) personnalisation réelle au niveau idiographique, (2) pont structuré patient-clinicien, (3) features de sécurité sérieuses. Un produit qui combine EMA adaptative courte, passive sensing minimal mais robuste, restitution LLM contrôlée et rapport pré-consultation pour le clinicien — validé au niveau dispositif médical — occuperait un espace actuellement vide, avec un modèle B2B2C naturel.

---

## Références

1. Tamm J, Takano K, Just L, et al. Ecological Momentary Assessment versus Weekly Questionnaire Assessment of Change in Depression. *Depression and Anxiety* 2024;9191823. doi:10.1155/2024/9191823

2. Yin H, Zhu H, Gu J, et al. Mobile-based ecological momentary assessment and intervention: bibliometric analysis. *Front Psychiatry* 2024;15:1300739. doi:10.3389/fpsyt.2024.1300739

3. Wenzel J, Dreschke N, Hanssen E, et al. Ecological momentary assessment (EMA) combined with unsupervised machine learning shows sensitivity to identify individuals in potential need for psychiatric assessment. *Eur Arch Psychiatry Clin Neurosci* 2024;274:1639-1649. doi:10.1007/s00406-023-01668-w

4. Kivelä LMM, Fiß F, van der Does W, Antypa N. Examination of Acceptability, Feasibility, and Iatrogenic Effects of Ecological Momentary Assessment of Suicidal Ideation. *Assessment* 2024;31(6):1292-1308.

5. Portillo-Van Diest A, Mortier P, Ballester L, et al. Ecological Momentary Assessment of Mental Health Problems Among University Students: Data Quality Evaluation Study. *J Med Internet Res* 2024;26:e55712. doi:10.2196/55712

6. Torous J, Kiang MV, Lorme J, Onnela JP. New Tools for New Research in Psychiatry: A Scalable and Customizable Platform to Empower Data Driven Smartphone Research. *JMIR Ment Health* 2016;3(2):e16.

7. Bufano P, Laurino M, Said S, Tognetti A, Menicucci D. Digital Phenotyping for Monitoring Mental Disorders: Systematic Review. *J Med Internet Res* 2023;25:e46778. doi:10.2196/46778

8. Jilka S, Giacco D. Digital phenotyping: how it could change mental health care and why we should all keep up. *J Mental Health* 2024;33(4):439-442. doi:10.1080/09638237.2024.2395537

9. Jacobson NC, Lekkas D, Huang R, Thomas N. Deep learning paired with wearable passive sensing data predicts deterioration in anxiety disorder symptoms across 17-18 years. *J Affect Disord* 2021;282:104-111.

10. Linardon J, Chen K, Gajjar S, et al. Smartphone digital phenotyping in mental health disorders: A review of raw sensors utilized, machine learning processing pipelines, and derived behavioral features. *Psychiatry Research* 2025;348:116483. doi:10.1016/j.psychres.2025.116483

11. Nahum-Shani I, Smith SN, Spring BJ, et al. Just-in-Time Adaptive Interventions (JITAIs) in Mobile Health: Key Components and Design Principles for Ongoing Health Behavior Support. *Ann Behav Med* 2018;52(6):446-462. doi:10.1007/s12160-016-9830-8

12. Effectiveness of just-in-time adaptive interventions for improving mental health and psychological well-being: a systematic review and meta-analysis. *BMJ Mental Health* 2025. PMC12481328.

13. Schulte AAS, van Genugten CR, et al. Beyond the current state of just-in-time adaptive interventions in mental health: a qualitative systematic review. *Front Digit Health* 2025;7:1460167. doi:10.3389/fdgth.2025.1460167

14. Fullana MA, et al. Diagnostic biomarkers for obsessive-compulsive disorder: a reasonable quest or ignis fatuus? *Neurosci Biobehav Rev* 2020;118:504-513.

15. Borsboom D. A network theory of mental disorders. *World Psychiatry* 2017;16:5-13. doi:10.1002/wps.20375

16. Robinaugh DJ, Hoekstra RHA, Toner ER, Borsboom D. The network approach to psychopathology: a review of the literature 2008-2018 and an agenda for future research. *Psychol Med* 2020;50:353-366.

17. Epskamp S, et al. Psychopathological networks: Theory, methods and practice. *Behav Res Ther* 2022;149:104011.

18. Bos FM, et al. A Narrative Review of Network Studies in Depression: What Different Methodological Approaches Tell Us About Depression. *Front Psychiatry* 2021;12:719490.

19. Villarreal-Zegarra D, Reátegui-Rivera CM, Otazú-Alfaro S, et al. Sensitivity and specificity of the PHQ-9, PHQ-8, PHQ-2, GAD-7 and GAD-2: cross-sectional study in a Peruvian hospital population. *BMJ Open* 2023.

20. Staškevičiūtė-Kazlauskienė G, et al. Validation of the PHQ-9 and GAD-7 in Lithuanian individuals with anxiety and mood disorders. *J Psychosom Res* 2023;174:111477.

21. Kroenke K, Wu J, Yu Z, et al. The Patient Health Questionnaire Anxiety and Depression Scale (PHQ-ADS): Initial Validation in Three Clinical Trials. *Psychosom Med* 2016;78(6):716-727.

22. Wilson N, Wynter K, Anderson C, et al. Digital screening for postnatal depression: mixed methods proof-of-concept study. *BMC Pregnancy Childbirth* 2022;22:429. doi:10.1186/s12884-022-04756-2

23. Wong O, Nguyen T, Thomas N, et al. User-centred design and evaluation of an mHealth app for fathers' perinatal mental health. *Behaviour & Information Technology* 2025. doi:10.1080/0144929X.2025.2502474

24. Sousa M, et al. Severity Classification of Anxiety and Depression Using GAD-7 and PHQ-9: National Cross-Sectional Study Applying Classification and Regression Tree Models. *JMIR Public Health Surveill* 2025;11:e72591.

25. Ng MM, et al. Determination of Markers of Successful Implementation of Mental Health Apps for Young People: Systematic Review. *J Med Internet Res* 2022.

26. Bos FM, von Klipstein L, Emerencia AC, et al. A Web-Based Application for Personalized Ecological Momentary Assessment in Psychiatric Care: User-Centered Development of the PETRA Application. *JMIR Ment Health* 2022;9(8):e36430.

27. Linardon J, Torous J, Firth J, Cuijpers P, Messer M, Fuller-Tyszkiewicz M. Current evidence on the efficacy of mental health smartphone apps for symptoms of depression and anxiety. A meta-analysis of 176 randomized controlled trials. *World Psychiatry* 2024;23:139-149. doi:10.1002/wps.21183

28. Liu C, Torous J, Fuller-Tyszkiewicz M, et al. Uptake, adherence, and attrition in clinical trials of depression and anxiety apps. *JAMA Psychiatry* 2025. doi:10.1001/jamapsychiatry.2025.3439

29. Wallace S. Why Digital Mental Health Can't Keep Its Users: A synthesis of global research on attrition and engagement. *Advances in AI for Mental Health* 2025.

30. Torous J, Cipriani A, et al. Engagement and attrition in digital mental health: current challenges and potential solutions. *npj Digital Medicine* 2025;8:201. doi:10.1038/s41746-025-01778-w

31. Spadaro B, Martin-Key NA, Funnell E, Bahn S. mHealth Solutions for Perinatal Mental Health: Scoping Review and Appraisal Following the mHealth Index and Navigation Database Framework. *JMIR Mhealth Uhealth* 2022;10(1):e30724.

32. Schueller SM, et al. Understanding People's Use of and Perspectives on Mood-Tracking Apps: Interview Study. *JMIR Ment Health* 2021;8(8):e29368.
