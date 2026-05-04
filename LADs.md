# Leicestershire Local Authority Districts: ONS Code Reference

The Leicestershire County Council (LCC) area is made up of seven district authorities. Below are their official ONS district codes, used as `local_authority_ons_district` in the STATS19 dataset.

| District | ONS code | Approx population (mid-2023) |
|---|---|---|
| Blaby | E07000129 | 102,220 |
| Charnwood | E07000130 | 184,790 |
| Harborough | E07000131 | 98,290 |
| Hinckley and Bosworth | E07000132 | 116,120 |
| Melton | E07000133 | 51,650 |
| North West Leicestershire | E07000134 | 105,080 |
| Oadby and Wigston | E07000135 | 58,610 |

**Total LCC area population (mid-2023)**: approximately 716,760

## Important: Leicester city is a separate authority

Leicester is the largest city in the county geographically, but is administratively a unitary authority (code E06000016), separate from Leicestershire County Council. LCC's responsibilities cover the seven districts above; Leicester city handles its own services.

This is why the analysis filters specifically to the seven LCC district codes and excludes E06000016. If a query "for Leicestershire" included Leicester city, it would be technically wrong from a council services perspective.

## Population estimate source

ONS Mid-Year Population Estimates, latest published release. Source: Office for National Statistics at ons.gov.uk.

These figures are used in Question 1 of the analysis to normalise raw collision counts by population, which gives a fairer comparison between districts of different sizes.

## How LCC's structure influences the analysis

The seven districts vary widely in:

- **Population size**: Charnwood (184k) is more than three times the size of Melton (51k)
- **Urbanisation**: Hinckley and Bosworth, Charnwood, and Blaby are largely urban; Harborough, Melton, and parts of North West Leicestershire are more rural
- **Road network**: Charnwood includes the M1 corridor; Harborough includes the A14; Melton has more rural B roads
- **Demographics**: Oadby and Wigston has a higher proportion of older residents; Charnwood includes Loughborough University and a younger population

These differences matter when interpreting the analysis. A high collision count in Charnwood is not surprising given its size and the M1; a high collision count per 10,000 residents in a smaller district would be more notable.
