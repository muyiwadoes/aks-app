'use strict';

const express = require('express');
const app = express();

const PORT = process.env.PORT || 8888;

app.set('views', 'views');
app.set('view engine', 'pug');

app.get('/', (req, res) => {
    res.render('home.pug');
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`AKS application listening on port ${PORT}`);
});

module.exports.getApp = app;
