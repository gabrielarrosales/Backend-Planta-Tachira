export function notFound(req, res) {
  res.status(404).json({ message: "Ruta no encontrada" });
}

const pgErrorMap = {
  "23505": { status: 409, message: "El registro ya existe" },
  "23503": { status: 409, message: "Referencia inválida: el registro relacionado no existe" },
  "23502": { status: 400, message: "Faltan campos obligatorios" },
  "23514": { status: 400, message: "Datos inválidos: no cumplen las reglas de validación" },
  "22P02": { status: 400, message: "Formato inválido en los datos enviados" },
};

export function errorHandler(err, req, res, next) {
  if (res.headersSent) {
    return next(err);
  }

  if (err.type === "entity.parse.failed") {
    return res.status(400).json({ message: "JSON inválido en el cuerpo de la solicitud" });
  }

  const mapped = pgErrorMap[err.code];
  if (mapped) {
    return res.status(mapped.status).json({ message: mapped.message });
  }

  const status = err.status ?? err.statusCode;
  if (Number.isInteger(status) && status >= 400 && status < 500) {
    return res.status(status).json({ message: err.message ?? "Solicitud inválida" });
  }

  console.error(err);
  return res.status(500).json({ message: "Error interno del servidor" });
}
