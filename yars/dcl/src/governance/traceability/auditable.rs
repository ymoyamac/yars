use uuid::Uuid;

use crate::governance::Audit;

pub trait Auditable {
    fn audit(&self) -> &Audit;
    fn audit_mut(&mut self) -> &mut Audit;

    fn pre_update(&mut self, by: Uuid) {
        self.audit_mut().touch(by);
    }

    fn deactivate(&mut self, by: Uuid) {
        self.audit_mut().deactivate(by);
    }

    fn reactivate(&mut self, by: Uuid) {
        self.audit_mut().reactivate(by);
    }

    fn is_active(&self) -> bool {
        self.audit().is_active()
    }
}
