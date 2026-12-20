/// INR readings, doses and notes can be changed for this long after they
/// are saved; after that they are view only, so past records stay reliable.
const editWindow = Duration(hours: 24);

/// When an entry saved at [createdAt] stops being editable.
DateTime editableUntil(DateTime createdAt) => createdAt.add(editWindow);

/// Whether an entry saved at [createdAt] can no longer be changed at [now].
bool isLocked(DateTime createdAt, DateTime now) =>
    !now.isBefore(editableUntil(createdAt));
