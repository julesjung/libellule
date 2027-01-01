use std::collections::HashMap;

use rust_decimal::Decimal;

use crate::convert::value::date;
use crate::error::ConversionError;
use crate::model;
use crate::protocol;

pub(crate) fn grade_period(
    raw: protocol::GradePeriod,
) -> Result<model::GradePeriod, ConversionError> {
    let mut grades = HashMap::<String, Vec<model::Grade>>::new();

    for raw in raw.grades.0.into_iter() {
        let grade = grade(raw)?;
        let subject_id = grade.subject_id.clone();
        grades.entry(subject_id).or_default().push(grade);
    }

    let subjects = raw
        .subjects
        .0
        .into_iter()
        .map(|raw| {
            let subject_id = raw.id.clone();
            self::grade_subject(raw, grades.remove_entry(&subject_id).unwrap().1)
        })
        .collect();

    Ok(model::GradePeriod { subjects })
}

fn grade_subject(raw: protocol::GradeSubject, grades: Vec<model::Grade>) -> model::GradeSubject {
    model::GradeSubject {
        id: raw.id,
        name: raw.name,
        grades,
        average: score(raw.average.0),
        group_average: score(raw.group_average.0),
        highest_average: score(raw.highest_average.0),
        lowest_average: score(raw.lowest_average.0),
        color: raw.color.0,
    }
}

fn grade(raw: protocol::Grade) -> Result<model::Grade, ConversionError> {
    Ok(model::Grade {
        id: raw.id,
        title: raw.title,
        date: date(raw.date)?,
        score: score(raw.score.0),
        maximum: Decimal::from_str_exact(&raw.maximum.0.replace(",", ".")).unwrap(),
        coefficient: Decimal::from_f32_retain(raw.coefficient).unwrap(),
        subject_id: raw.subject.0.id,
        group_average: score(raw.group_average.0),
        group_highest: score(raw.group_highest.0),
        group_lowest: score(raw.group_lowest.0),
        optional: raw.optional,
        bonus: raw.bonus,
        normalized: raw.normalized,
    })
}

fn score(raw: String) -> model::GradeScore {
    match raw.as_str() {
        "|1" => model::GradeScore::Absent,
        "|2" => model::GradeScore::Exempt,
        "|3" => model::GradeScore::NotGraded,
        "|4" => model::GradeScore::Unfit,
        "|5" => model::GradeScore::NotSubmitted,
        "|6" => model::GradeScore::AbsentZero,
        "|7" => model::GradeScore::NotSubmittedZero,
        _ => model::GradeScore::Graded(Decimal::from_str_exact(&raw.replace(",", ".")).unwrap()),
    }
}
