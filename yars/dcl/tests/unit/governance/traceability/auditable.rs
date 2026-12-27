use uuid::Uuid;
use yars_dcl::governance::{Audit, Auditable};

const CREATOR: Uuid = Uuid::from_u128(10);
const EDITOR: Uuid = Uuid::from_u128(20);

/// Minimal entity used only to test the default methods of the trait.
struct Dummy {
    audit: Audit,
}

impl Dummy {
    fn new() -> Self {
        Self {
            audit: Audit::new(CREATOR),
        }
    }
}

impl Auditable for Dummy {
    fn audit(&self) -> &Audit {
        &self.audit
    }

    fn audit_mut(&mut self) -> &mut Audit {
        &mut self.audit
    }
}

#[test]
fn pre_update_records_who_made_the_change() {
    let mut entity = Dummy::new();

    entity.pre_update(EDITOR);

    assert_eq!(entity.audit().updated_by(), EDITOR);
    assert_eq!(entity.audit().created_by(), CREATOR);
}

#[test]
fn deactivate_and_reactivate_change_the_entity_state() {
    let mut entity = Dummy::new();
    assert!(entity.is_active());

    entity.deactivate(EDITOR);
    assert!(!entity.is_active());

    entity.reactivate(EDITOR);
    assert!(entity.is_active());
}
