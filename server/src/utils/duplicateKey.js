const DUPLICATE_KEY = 11000;

export const isDuplicateKeyError = (error) => error?.code === DUPLICATE_KEY;
