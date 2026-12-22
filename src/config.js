const requiredEnvVars = ["DB_HOST", "DB_PORT", "DB_NAME", "DB_USER", "DB_PASSWORD"];

const missingEnvVars = requiredEnvVars.filter(
  (name) => process.env[name] === undefined
);

if (missingEnvVars.length > 0) {
  throw new Error(
    `Faltan variables de entorno requeridas: ${missingEnvVars.join(", ")}. Revisa tu archivo .env (usa .env.example como referencia).`
  );
}

const dbPort = Number(process.env.DB_PORT);

if (!Number.isInteger(dbPort) || dbPort <= 0) {
  throw new Error(`DB_PORT debe ser un puerto válido. Valor recibido: "${process.env.DB_PORT}"`);
}

export const PORT = process.env.PORT ?? 3001;
export const NODE_ENV = process.env.NODE_ENV ?? "development";

export const dbConfig = {
  host: process.env.DB_HOST,
  port: dbPort,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
};
