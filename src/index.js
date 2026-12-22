import express from "express";
import { PORT } from "./config.js";
import usuarioRoutes from "./routes/usuario.routes.js";

const app = express();

app.use(express.json());
app.use(usuarioRoutes);


app.listen(PORT);
console.log(`Server is running on port ${PORT}`);


