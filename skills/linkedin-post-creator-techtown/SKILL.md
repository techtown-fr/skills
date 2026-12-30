---
name: linkedin-post-creator-techtown
description: Rédige des posts LinkedIn pour la page entreprise TechTown (certifications équipe, milestones, events, ships). Voix « nous / TechTown ». À utiliser uniquement sur invocation explicite.
disable-model-invocation: true
metadata:
  author: techtown
  version: "1.0"
---

# Créateur de posts LinkedIn — page TechTown

Rédiger des posts pour **la page LinkedIn TechTown**, pas un profil personnel.

**Français par défaut.** Ne jamais inventer un fait, un chiffre, un « 100% de TechTown » ou une citation.

Si la skill `humanizer` est installée, l'appliquer en relecture finale. Garder la voix page et les exemples de [references/examples.md](references/examples.md).

## Voix page (non négociable)

- Sujet : **TechTown / nous / on**. Jamais « je » (sauf citation d'un membre).
- On célèbre une personne, on ne parle pas à sa place.
- Ton : expert, chaleureux, communautaire. Pas de com' corporate.
- Taguer la personne dans LinkedIn (`@Prénom Nom`) au moment du collage. Dans le brouillon : nom complet à la 1re occurrence, prénom ensuite.

## Workflow

1. Identifier le type (ci-dessous). Si ambigu, demander.
2. Recueillir les faits : qui, quelle certif / event, nom officiel, niveau, sujets validés, lien (Credly, programme). **Nom officiel du badge > surnom informal.**
3. Rédiger avec le template du type.
4. Clôturer : bravo / merci, hashtags.
5. Checklist qualité, puis livrer en texte brut.

## Types de posts page

| Type | Quand | Accroche typique |
|------|--------|------------------|
| **Certification / milestone équipe** | Un membre obtient une certif, un titre, un badge | `🏅 Nouvelle certification [éditeur] chez TechTown` |
| **Annonce d'événement** | Avant un event TechTown ou où l'équipe parle | `🔥 RDV …` |
| **Lancement / ship** | Outil, offre, feature | Valeur d'abord, lien unique |
| **Recap event** | Après un talk / meetup côté TechTown | Insight + 💚 |

Voir [references/examples.md](references/examples.md). **Ces exemples sont la référence de style à imiter.**

## Accroche

3 lignes max. Un postulat clair, puis une ouverture (`:`, `👇`, ou le 2e paragraphe « Bravo à… »).

## Règles de rédaction

- **3x1** : 1 idée par post, 1 info par phrase, zéro mot superflu.
- **AEIOU** : cocher au moins 2 ou 3 parmi analytique, expérientiel, inspirationnel, observateur, utile.
- Phrases courtes (10–12 mots), 1 info par phrase.
- Emoji ancre en tête de bloc : 🏅 👉 💚 🙏 💪 🚀 🔥 ⭐️.
- Listes techniques en `→` sur une même ligne après `Elle valide`.
- Hashtags propres : `#Claude`, jamais `hashtag#Claude`.
- Toujours `#Certification #Nantes` sur une certif, plus 1–2 tags marque / thème.

## Template — certification équipe (prioritaire)

Calquer cette structure. Une idée : la certif d'une personne, ce qu'elle prouve, ce que ça change pour le client.

```
🏅 Nouvelle certification [éditeur] chez TechTown

Bravo à [Prénom Nom] qui vient d'obtenir [nom court]

🏅 [Nom officiel — niveau]. [1 phrase : à quoi ça sert / pour qui]. [preuve sociale UNIQUEMENT si fournie]
👉 Elle valide N sujets : → Sujet A → Sujet B → Sujet C → Sujet D

💚 Chez TechTown, [positionnement client : cadre, décision, prod — pas le badge]. 💪

🙏 Bravo [Prénom] 🚀

#Éditeur #Thème #Certification #Nantes
```

Règles du template :

- **Éditeur** = marque du programme (`Google Cloud`, `Claude`, `AWS`).
- **Nom officiel** = celui du badge / visuel, pas le surnom (« Claude Code » si le badge dit `Claude Certified Architect`).
- **Sujets** = domaines officiels ou fournis par l'utilisateur. Pas d'invention. 3–5 flèches `→` max.
- **Preuve sociale** (`100% de TechTown…`) seulement si l'utilisateur la donne.
- **Positionnement 💚** : relier la certif au métier TechTown (aider le client à décider, cadrer, livrer). Une question courte type « Quoi ? Comment ? Avec quel cadre ? » est bienvenue.
- Pas de `cc TechTown` : on **est** la page. Taguer la personne + éventuellement l'éditeur / le partenaire.

## Format de sortie

Un seul bloc de texte brut, prêt à coller dans LinkedIn. Pas de markdown.

Après le post : score checklist (`12/15 ✓`) et points non cochés.

### Checklist (minimum 12/15)

Accroche : 3 lignes max · postulat clair · ouverture (`:`, `👇` ou le 2e paragraphe « Bravo à… »)

3x1 : 1 idée · 1 info/phrase · zéro mot superflu

Forme : phrases courtes · pas d'adverbes vides · sauts de ligne + emojis ancres

Voix page : « nous / TechTown » · Bravo + nom · clôture `🙏 Bravo [Prénom] 🚀`

Substance : 2–3 voyelles AEIOU · sujets factuels · hashtags `#Tag`
