use libellule::model::{Grade, GradePeriod, GradeScore, GradeSubject};
use rust_decimal::Decimal;
use time::Date;

#[uniffi::remote(Record)]
pub struct GradePeriod {
    pub subjects: Vec<GradeSubject>,
}

#[uniffi::remote(Record)]
pub struct Grade {
    pub id: String,
    pub title: String,
    pub date: Date,
    pub score: GradeScore,
    pub maximum: Decimal,
    pub coefficient: Decimal,
    pub subject_id: String,
    pub group_average: GradeScore,
    pub group_highest: GradeScore,
    pub group_lowest: GradeScore,
    pub optional: bool,
    pub bonus: bool,
    pub normalized: bool,
}

#[uniffi::remote(Record)]
struct GradeSubject {
    pub id: String,
    pub name: String,
    pub grades: Vec<Grade>,
    pub average: GradeScore,
    pub group_average: GradeScore,
    pub highest_average: GradeScore,
    pub lowest_average: GradeScore,
    pub color: String,
}

#[uniffi::remote(Enum)]
pub enum GradeScore {
    Graded(Decimal),
    Absent,
    Exempt,
    NotGraded,
    Unfit,
    NotSubmitted,
    AbsentZero,
    NotSubmittedZero,
}

uniffi::custom_type!(Decimal, String, {
    remote,
    lower: |d| d.to_string(),
    try_lift: |s| Ok(Decimal::from_str_exact(&s)?),
});
