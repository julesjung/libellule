use libellule::model::{
    BoundaryDates, Group, Lesson, Location, LunchBreak, Timetable, TimetableSubject,
};
use time::{Date, Time};

#[uniffi::remote(Record)]
pub struct Timetable {
    pub lessons: Vec<Lesson>,
    pub lunch_break: LunchBreak,
}

#[uniffi::remote(Record)]
pub struct Lesson {
    pub id: String,
    pub kind: u32,
    pub start: Time,
    pub end: Time,
    pub subject: TimetableSubject,
    pub teachers: Vec<String>,
    pub groups: Vec<Group>,
    pub locations: Vec<Location>,
    pub staff: Vec<String>,
    pub color: String,
    pub status: Option<String>,
    pub cancelled: bool,
}

#[uniffi::remote(Record)]
pub struct Location {
    pub id: String,
    pub name: String,
}

#[uniffi::remote(Record)]
pub struct Group {
    pub id: String,
    pub name: String,
}

#[uniffi::remote(Record)]
pub struct LunchBreak {
    pub start: Time,
    pub end: Time,
}

#[uniffi::remote(Record)]
pub struct BoundaryDates {
    start: Date,
    end: Date,
}

#[uniffi::remote(Record)]
pub struct TimetableSubject {
    id: String,
    name: String,
}
