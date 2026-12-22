import express from "express";
import morgan from "morgan";
import { PORT, NODE_ENV } from "./config.js";
import usuarioRoutes from "./routes/usuario.routes.js";
import { notFound, errorHandler } from "./middlewares/errorHandler.js";

const app = express();

app.use(morgan(NODE_ENV === "production" ? "combined" : "dev"));
app.use(express.json());
app.use(usuarioRoutes);

app.use(notFound);
app.use(errorHandler);

app.listen(PORT);
console.log(`Server is running on port ${PORT}`);
