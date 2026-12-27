use time::{Duration, OffsetDateTime};
use uuid::Uuid;
use yars_dcl::governance::{Audit, AuditErr};

const CREATOR: Uuid = Uuid::from_u128(10);
const EDITOR: Uuid = Uuid::from_u128(20);

/// Fixed past date, so any later change produces a different `updated_at`.
const PAST: OffsetDateTime = OffsetDateTime::UNIX_EPOCH;

fn active_audit() -> Audit {
    Audit::restore(3, PAST, CREATOR, PAST, CREATOR, true, None).unwrap()
}

fn inactive_audit() -> Audit {
    Audit::restore(3, PAST, CREATOR, PAST, CREATOR, false, Some(PAST)).unwrap()
}

// new

#[test]
fn new_creates_an_active_record() {
    let audit = Audit::new(CREATOR);

    assert!(audit.is_active());
    assert_eq!(audit.deactivated_at(), None);
    assert_eq!(audit.version(), 0);
}

#[test]
fn new_uses_the_same_user_and_date_for_creation_and_update() {
    let audit = Audit::new(CREATOR);

    assert_eq!(audit.created_by(), CREATOR);
    assert_eq!(audit.updated_by(), CREATOR);
    assert_eq!(audit.created_at(), audit.updated_at());
}

// touch

#[test]
fn touch_changes_only_the_update_fields() {
    let mut audit = active_audit();

    audit.touch(EDITOR);

    assert!(audit.updated_at() > PAST);
    assert_eq!(audit.updated_by(), EDITOR);
    assert_eq!(audit.created_at(), PAST);
    assert_eq!(audit.created_by(), CREATOR);
    assert_eq!(audit.version(), 3);
    assert!(audit.is_active());
}

#[test]
fn touch_never_moves_updated_at_backwards() {
    let future = OffsetDateTime::now_utc() + Duration::days(1);
    let mut audit = Audit::restore(0, future, CREATOR, future, CREATOR, true, None).unwrap();

    audit.touch(EDITOR);

    assert_eq!(audit.updated_at(), future);
    assert_eq!(audit.updated_by(), EDITOR);
}

// deactivate

#[test]
fn deactivate_marks_the_record_as_inactive() {
    let mut audit = active_audit();

    audit.deactivate(EDITOR);

    assert!(!audit.is_active());
    assert_eq!(audit.updated_by(), EDITOR);
    assert!(audit.updated_at() > PAST);
    assert_eq!(audit.deactivated_at(), Some(audit.updated_at()));
}

#[test]
fn deactivate_twice_keeps_the_original_data() {
    let mut audit = inactive_audit();
    let before = audit.clone();

    audit.deactivate(EDITOR);

    assert_eq!(audit, before);
}

// reactivate

#[test]
fn reactivate_marks_the_record_as_active() {
    let mut audit = inactive_audit();

    audit.reactivate(EDITOR);

    assert!(audit.is_active());
    assert_eq!(audit.deactivated_at(), None);
    assert_eq!(audit.updated_by(), EDITOR);
    assert!(audit.updated_at() > PAST);
}

#[test]
fn reactivate_an_active_record_changes_nothing() {
    let mut audit = active_audit();
    let before = audit.clone();

    audit.reactivate(EDITOR);

    assert_eq!(audit, before);
}

// restore

#[test]
fn restore_keeps_every_stored_value() {
    let updated_at = PAST + Duration::days(1);

    let audit = Audit::restore(
        7,
        PAST,
        CREATOR,
        updated_at,
        EDITOR,
        false,
        Some(updated_at),
    )
    .unwrap();

    assert_eq!(audit.version(), 7);
    assert_eq!(audit.created_at(), PAST);
    assert_eq!(audit.created_by(), CREATOR);
    assert_eq!(audit.updated_at(), updated_at);
    assert_eq!(audit.updated_by(), EDITOR);
    assert!(!audit.is_active());
    assert_eq!(audit.deactivated_at(), Some(updated_at));
}

#[test]
fn restore_rejects_an_update_before_the_creation() {
    let before_creation = PAST - Duration::seconds(1);

    let result = Audit::restore(0, PAST, CREATOR, before_creation, CREATOR, true, None);

    assert_eq!(result, Err(AuditErr::UpdatedBeforeCreated));
}

#[test]
fn restore_rejects_an_active_record_with_deactivation_date() {
    let result = Audit::restore(0, PAST, CREATOR, PAST, CREATOR, true, Some(PAST));

    assert_eq!(result, Err(AuditErr::InconsistentDeactivation));
}

#[test]
fn restore_rejects_an_inactive_record_without_deactivation_date() {
    let result = Audit::restore(0, PAST, CREATOR, PAST, CREATOR, false, None);

    assert_eq!(result, Err(AuditErr::InconsistentDeactivation));
}
