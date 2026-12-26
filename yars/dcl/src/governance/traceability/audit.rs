use time::OffsetDateTime;
use uuid::Uuid;
use yars_shared::utils::now_utc;

use crate::governance::traceability::audit_err::AuditErr;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Audit {
    version: u32,
    created_at: OffsetDateTime,
    created_by: Uuid,
    updated_at: OffsetDateTime,
    updated_by: Uuid,
    is_active: bool,
    deactivated_at: Option<OffsetDateTime>,
}

impl Audit {
    pub fn new(by: Uuid) -> Self {
        let now = now_utc();
        Self {
            version: 0,
            created_at: now,
            created_by: by,
            updated_at: now,
            updated_by: by,
            is_active: true,
            deactivated_at: None,
        }
    }

    pub fn version(&self) -> u32 {
        self.version
    }

    pub fn created_at(&self) -> OffsetDateTime {
        self.created_at
    }

    pub fn created_by(&self) -> Uuid {
        self.created_by
    }

    pub fn updated_at(&self) -> OffsetDateTime {
        self.updated_at
    }

    pub fn updated_by(&self) -> Uuid {
        self.updated_by
    }

    pub fn is_active(&self) -> bool {
        self.is_active
    }

    pub fn deactivated_at(&self) -> Option<OffsetDateTime> {
        self.deactivated_at
    }

    pub fn touch(&mut self, by: Uuid) {
        self.updated_at = now_utc().max(self.updated_at);
        self.updated_by = by;
    }

    pub fn restore(
        version: u32,
        created_at: OffsetDateTime,
        created_by: Uuid,
        updated_at: OffsetDateTime,
        updated_by: Uuid,
        is_active: bool,
        deactivated_at: Option<OffsetDateTime>,
    ) -> Result<Self, AuditErr> {
        if updated_at < created_at {
            return Err(AuditErr::UpdatedBeforeCreated);
        }
        if is_active == deactivated_at.is_some() {
            return Err(AuditErr::InconsistentDeactivation);
        }

        Ok(Self {
            version,
            created_at,
            created_by,
            updated_at,
            updated_by,
            is_active,
            deactivated_at,
        })
    }

    pub fn deactivate(&mut self, by: Uuid) {
        if !self.is_active {
            return;
        }
        self.touch(by);
        self.is_active = false;
        self.deactivated_at = Some(self.updated_at);
    }

    pub fn reactivate(&mut self, by: Uuid) {
        if self.is_active {
            return;
        }
        self.touch(by);
        self.is_active = true;
        self.deactivated_at = None;
    }
}
