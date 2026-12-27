use thiserror::Error;

#[derive(Debug, PartialEq, Eq, Error)]
pub enum AuditErr {
    #[error("actor must not be empty")]
    EmptyUuidActor,
    #[error("updated_at connot be earlier than created_at")]
    UpdatedBeforeCreated,
    #[error("is_active and deactivated_at contradict each other")]
    InconsistentDeactivation,
}
