/// Exception thrown when the model file cannot be found or is corrupted.
class ModelLoadException extends AppException {
  const ModelLoadException(super.message);
}
