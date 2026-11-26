CREATE DATABASE master1_db;
USE master1_db;

CREATE TABLE etudiants (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50),
    prenom VARCHAR(50)


);
INSERT INTO etudiants (nom, prenom) VALUES ('ALVES', 'Jordan'), ('Dupont', 'Marie');


