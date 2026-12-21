import {Router} from 'express';
import {pool} from '../db.js';

const router = Router();

router.get('/Usuario', (req, res) => {
    res.send('Obteniendo usuarios');
})

router.get('/Usuario/:usuarioid', (req, res) => {
    const {usuarioid} = req.params;
    res.send('Obteniendo usuario por ID' + usuarioid);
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
