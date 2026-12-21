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

     res.json(rows);
    
})

router.post('/Usuario', (req, res) => {
    res.send('Creando nuevo usuario');
})

router.delete('/Usuario/:usuarioid', (req, res) => {
    res.send('Eliminando usuario');
})

router.put('/Usuario/:usuarioid', (req, res) => {
    const {usuarioid} = req.params;
    res.send('Actualizando usuario' + usuarioid);
})


export default router;
