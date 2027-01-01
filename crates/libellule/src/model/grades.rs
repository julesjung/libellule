use rust_decimal::Decimal;
use time::Date;

#[derive(Debug)]
pub struct GradePeriod {
    pub subjects: Vec<GradeSubject>,
}

#[derive(Debug)]
pub struct GradeSubject {
    pub id: String,
    pub name: String,
    pub grades: Vec<Grade>,
    pub average: GradeScore,
    pub group_average: GradeScore,
    pub highest_average: GradeScore,
    pub lowest_average: GradeScore,
    pub color: String,
}

#[derive(Debug)]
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
    pub normalized: bool,
    pub optional: bool,
    pub bonus: bool,
}

#[derive(Debug)]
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
