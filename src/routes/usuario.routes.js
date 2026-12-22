import {Router} from 'express';
import {pool} from '../db.js';

const router = Router();

router.get('/Usuario', async (req, res) => {

    const {rows} = await pool.query('SELECT * FROM usuario');
    res.json(rows);
})

router.get('/Usuario/:usuarioid', async (req, res) => {
    const {usuarioid} = req.params;

    const {rows} = await pool.query('SELECT * FROM usuario WHERE id_usuario = $1', [usuarioid]);
    

    if (rows.length === 0) {
        return res.status(404).json
        ({message: 'Usuario no encontrado'})
    }

     res.json(rows [0]);
    
})

router.post('/Usuario', async (req, res) => {
    const data = req.body;

    const { rows } = await pool.query('insert into usuario (nombre_usuario, apellido_usuario, username_usuario, contrasena_usuario, id_rol, id_personal_mantenimiento) values ($1, $2, $3, $4, $5, $6) returning *',
    [data.nombre_usuario, data.apellido_usuario, data.username_usuario, data.contrasena_usuario, data.id_rol, data.id_personal_mantenimiento ?? null]
    );

    return res.status(201).json(rows[0]);
})

router.delete('/Usuario/:usuarioid', async (req, res) => {
    const {usuarioid} = req.params;
    
    const {rowCount} = await pool.query('DELETE FROM usuario WHERE id_usuario = $1 returning *', [usuarioid]); 

     if (rowCount === 0) {
        return res.status(404).json
        ({message: 'Usuario no encontrado'})
    }

    return res.sendStatus(204);
})

router.put('/Usuario/:usuarioid', async (req, res) => {
    const {usuarioid} = req.params;
    const data = req.body;

    const { rows } = await pool.query('UPDATE usuario SET nombre_usuario = $1, apellido_usuario = $2, username_usuario = $3, contrasena_usuario = $4, id_rol = $5, id_personal_mantenimiento = $6, actualizado_usuario = now() WHERE id_usuario = $7 returning *',
    [data.nombre_usuario, data.apellido_usuario, data.username_usuario, data.contrasena_usuario, data.id_rol, data.id_personal_mantenimiento ?? null, usuarioid]
    );

    if (rows.length === 0) {
        return res.status(404).json({ message: 'Usuario no encontrado' });
    }

    res.json(rows[0]);

})


export default router;
