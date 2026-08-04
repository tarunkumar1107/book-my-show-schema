# BookMyShow — theatre & shows schema (normalization case study)

**Scenario:** a user picks a theatre, picks one of the next 7 dates, and sees every movie running that day with its language, format (2D/3D), and showtimes — e.g. PVR: Nexus, 25 APR, "Kisi Ka Bhai Kisi Ka Jaan" — Hindi, 2D — 01:00 PM / 04:10 PM (4K ATMOS) / 07:20 PM / 10:30 PM (Dolby 7.1).

Files in this repo:
- `README.md` — this write-up (P1: entities, normalization walkthrough)
- `schema.sql` — final `CREATE TABLE` statements (P1)
- `sample_data.sql` — sample `INSERT` statements (P1)
- `queries.sql` — query for shows on a given date/theatre (P2)

---

## Entities identified

| Entity | Represents |
|---|---|
| THEATRE | A physical cinema location (e.g. PVR: Nexus, Forum Mall) |
| SCREEN | One auditorium inside a theatre, with its own sound system |
| MOVIE | A film, independent of where/when it's shown |
| SHOW | One specific screening: a movie, on a screen, at a date+time, in a format |

---

## Step 0 — Unnormalized form (UNF)

Dumping the screen straight into one row per theatre-date looks like this:

| Theatre_Name | City | Show_Date | Movie_Title | Language | Format | ShowTimes |
|---|---|---|---|---|---|---|
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | 01:00 PM (4K ATMOS), 04:10 PM (4K ATMOS), 07:20 PM (Dolby 7.1), 10:30 PM (Dolby 7.1) |
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Avatar: The Way of Water | English | 3D | 01:20 PM (Playhouse 4K) |

**Violation identified:** `ShowTimes` holds multiple values in one cell — a repeating group. This isn't eligible to be judged as 1NF/2NF/3NF yet; it must be flattened first.

---

## 1NF — First Normal Form

**Rule:** every column holds a single atomic value; no repeating groups.

**Violation identified:** the `ShowTimes` list above.

**Fix applied:** one row per showtime.

**Resulting table:**

| Theatre_Name | City | Show_Date | Movie_Title | Language | Format | Show_Time | Sound_Type |
|---|---|---|---|---|---|---|---|
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | 01:00 PM | 4K ATMOS |
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | 04:10 PM | 4K ATMOS |
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Kisi Ka Bhai Kisi Ka Jaan | Hindi | 2D | 07:20 PM | Dolby 7.1 |
| PVR: Nexus (Forum) | Bangalore | 2026-04-25 | Avatar: The Way of Water | English | 3D | 01:20 PM | Playhouse 4K |

This is now 1NF. Working candidate key: `(Theatre_Name, Movie_Title, Show_Date, Show_Time)`.

---

## 2NF — Second Normal Form

**Rule:** must be in 1NF, and every non-key attribute must depend on the *whole* composite key, not part of it.

**Violation identified:**
- `City` depends only on `Theatre_Name` (one piece of the key) — partial dependency.
- `Language` depends only on `Movie_Title` (one piece of the key) — partial dependency.

**Fix applied:** move theatre facts and movie facts into their own tables, keyed by the thing they actually depend on.

**Resulting tables:**
- `THEATRE(Theatre_Name → City, Location)`
- `MOVIE(Movie_Title → Language, Genre, Certificate)`
- `SHOW(Theatre_Name, Movie_Title, Show_Date, Show_Time → Format, Sound_Type)`

---

## 3NF — Third Normal Form

**Rule:** must be in 2NF, and no non-key attribute may depend on another non-key attribute (no transitive dependency).

**Violation identified:** inside `SHOW`, `Sound_Type` doesn't really describe the show — it describes the **screen** the show plays on (Screen 1 is always Dolby Atmos, regardless of movie/date/time). The chain is:

```
Show_Time → Screen_ID → Sound_Type
```

`Sound_Type` depends on `Screen_ID` (a non-key column), not directly on the show's key. Left as-is, updating one screen's speakers means updating every show row that ever used that screen.

**Fix applied:** introduce a `SCREEN` entity and move `Sound_Type` there.

**Resulting tables:**
- `SCREEN(Screen_ID → Theatre_ID, Screen_Number, Sound_Type, Seating_Capacity)`
- `SHOW(Show_ID → Movie_ID, Screen_ID, Show_Date, Show_Time, Format)`

---

## BCNF — Boyce-Codd Normal Form

**Rule:** must be in 3NF, and for every functional dependency `X → Y`, `X` must be a full candidate key (not just part of one, and not some other ordinary column).

**Check performed** on `SHOW(Show_ID PK, Movie_ID, Screen_ID, Show_Date, Show_Time, Format)`:
- `Show_ID → everything` — fine, it's the primary key.
- `(Screen_ID, Show_Date, Show_Time) → Show_ID` — also true (a screen can only run one show at a given time), and this combination is a legitimate second candidate key, enforced with a `UNIQUE` constraint. No violation, since it's a full candidate key, not a stray column.

**Check performed** on `SCREEN`, `MOVIE`, `THEATRE`: each has a single obvious key and no other column determines another column outside that key.

**Result:** no violations found — all four tables satisfy BCNF as designed. (A common BCNF trap worth naming: if `Screen_Number` were globally unique across every theatre in the chain, `Screen_Number → Theatre_Name` would be a dependency where `Screen_Number` isn't the table's key — that would violate BCNF. Giving `SCREEN` its own table with `Screen_ID` as the key, as done above, avoids this trap entirely.)

---

## Final schema

- **THEATRE**(Theatre_ID PK, Theatre_Name, Location, City)
- **SCREEN**(Screen_ID PK, Theatre_ID FK, Screen_Number, Sound_Type, Seating_Capacity)
- **MOVIE**(Movie_ID PK, Title, Language, Genre, Certificate, Duration_Min)
- **SHOW**(Show_ID PK, Movie_ID FK, Screen_ID FK, Show_Date, Show_Time, Format, UNIQUE(Screen_ID, Show_Date, Show_Time))

```
THEATRE ──1:N── SCREEN ──1:N── SHOW ──N:1── MOVIE
```

See `schema.sql` for the DDL, `sample_data.sql` for sample rows, and `queries.sql` for the P2 query (all shows at a given theatre on a given date, with timings).

---

## Recap — what each normal form buys you

| Form | Fixes | Symptom before fixing |
|---|---|---|
| 1NF | Repeating groups / multi-valued cells | Can't query a single showtime without parsing a string |
| 2NF | Attributes depending on part of a composite key | Theatre's city repeated on every show row for that theatre |
| 3NF | Attributes depending on other non-key attributes | Sound type duplicated on every show; changing a screen's speakers means updating many rows |
| BCNF | Hidden determinants that aren't full candidate keys | A column outside the key silently determines another column, allowing contradictory duplicate facts |
