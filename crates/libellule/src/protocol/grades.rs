use serde::Deserialize;

use crate::protocol::{Array, Color, Date, GradeScore, Object, Reference};

#[derive(Debug, Deserialize)]
pub(crate) struct GradePeriod {
    #[serde(rename = "listeServices")]
    pub(crate) subjects: Array<GradeSubject>,

    #[serde(rename = "listeDevoirs")]
    pub(crate) grades: Array<Grade>,
}

#[derive(Debug, Deserialize)]
pub(crate) struct GradeSubject {
    #[serde(rename = "N")]
    pub(crate) id: String,

    #[serde(rename = "L")]
    pub(crate) name: String,

    #[serde(rename = "moyEleve")]
    pub average: GradeScore,

    #[serde(rename = "moyClasse")]
    pub group_average: GradeScore,

    #[serde(rename = "moyMax")]
    pub highest_average: GradeScore,

    #[serde(rename = "moyMin")]
    pub lowest_average: GradeScore,

    #[serde(rename = "couleur")]
    pub color: Color,
}

#[derive(Deserialize, Debug)]
pub(crate) struct Grade {
    #[serde(rename = "N")]
    pub(crate) id: String,

    #[serde(rename = "commentaire")]
    pub(crate) title: String,

    pub(crate) date: Date,

    #[serde(rename = "note")]
    pub(crate) score: GradeScore,

    #[serde(rename = "bareme")]
    pub(crate) maximum: GradeScore,

    pub(crate) coefficient: f32,

    #[serde(rename = "service")]
    pub(crate) subject: Object<Reference>,

    #[serde(rename = "moyenne")]
    pub(crate) group_average: GradeScore,

    #[serde(rename = "noteMax")]
    pub(crate) group_highest: GradeScore,

    #[serde(rename = "noteMin")]
    pub(crate) group_lowest: GradeScore,

    #[serde(rename = "estRamenerSur20")]
    pub(crate) normalized: bool,

    #[serde(rename = "estFacultatif")]
    pub(crate) optional: bool,

    #[serde(rename = "estBonus")]
    pub(crate) bonus: bool,
}
