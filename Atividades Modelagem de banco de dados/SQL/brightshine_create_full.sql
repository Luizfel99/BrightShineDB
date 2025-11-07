
-- Bright & Shine Pro Services - Database Setup
-- This script creates the schema, tables (in the correct FK order), and inserts sample data.
-- You can run the whole file at once in MySQL Workbench.
-- If something goes wrong, read the troubleshooting notes at the end of your chat instructions.

-- 0) (Optional) Clean slate for re-runs in a local test environment
DROP DATABASE IF EXISTS BrightShineDB;

-- 1) Create database and select it
CREATE DATABASE IF NOT EXISTS BrightShineDB
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE BrightShineDB;

-- 2) Ensure default storage engine supports FKs
SET default_storage_engine=INNODB;

-- 3) Create tables in FK-safe order

-- 3.1) CLIENTE
CREATE TABLE Cliente (
  id_cliente     INT PRIMARY KEY AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  telefone       VARCHAR(20),
  email          VARCHAR(100),
  UNIQUE KEY uk_cliente_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.2) FUNCIONARIO
CREATE TABLE Funcionario (
  id_funcionario INT PRIMARY KEY AUTO_INCREMENT,
  nome           VARCHAR(100) NOT NULL,
  funcao         VARCHAR(50),
  telefone       VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.3) IMOVEL  (depends on Cliente)
CREATE TABLE Imovel (
  id_imovel   INT PRIMARY KEY AUTO_INCREMENT,
  endereco    VARCHAR(200) NOT NULL,
  tipo_imovel VARCHAR(50),
  id_cliente  INT NOT NULL,
  CONSTRAINT fk_imovel_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES Cliente(id_cliente)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.4) SERVICO  (depends on Imovel, Funcionario)
CREATE TABLE Servico (
  id_servico     INT PRIMARY KEY AUTO_INCREMENT,
  data_servico   DATE NOT NULL,
  hora_servico   TIME,
  tipo_servico   VARCHAR(50),
  id_imovel      INT NOT NULL,
  id_funcionario INT NOT NULL,
  CONSTRAINT fk_servico_imovel
    FOREIGN KEY (id_imovel)
    REFERENCES Imovel(id_imovel)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_servico_funcionario
    FOREIGN KEY (id_funcionario)
    REFERENCES Funcionario(id_funcionario)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  INDEX idx_servico_data (data_servico),
  INDEX idx_servico_imovel (id_imovel),
  INDEX idx_servico_func (id_funcionario)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.5) PAGAMENTO  (depends on Servico)
CREATE TABLE Pagamento (
  id_pagamento  INT PRIMARY KEY AUTO_INCREMENT,
  valor         DECIMAL(10,2) NOT NULL,
  data_pagamento DATE,
  status        VARCHAR(20) DEFAULT 'Pendente',
  id_servico    INT NOT NULL,
  CONSTRAINT fk_pagamento_servico
    FOREIGN KEY (id_servico)
    REFERENCES Servico(id_servico)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  INDEX idx_pagamento_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3.6) AVALIACAO  (depends on Servico)
CREATE TABLE Avaliacao (
  id_avaliacao INT PRIMARY KEY AUTO_INCREMENT,
  nota         INT CHECK (nota BETWEEN 1 AND 5),
  comentario   TEXT,
  id_servico   INT NOT NULL,
  CONSTRAINT fk_avaliacao_servico
    FOREIGN KEY (id_servico)
    REFERENCES Servico(id_servico)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4) Sample data (minimal and coherent)
INSERT INTO Cliente (nome, telefone, email) VALUES
  ('Luiz Felipe', '(603)294-8193', 'contact@brightshinepro.com'),
  ('Nicole Bustos', '(858)555-8821', 'nicole@airbnb.com');

INSERT INTO Funcionario (nome, funcao, telefone) VALUES
  ('Ana Souza', 'Cleaner', '(619)111-2222'),
  ('Carlos Lima', 'Supervisor', '(619)333-4444');

INSERT INTO Imovel (endereco, tipo_imovel, id_cliente) VALUES
  ('4555 Vandever Ave, San Diego, CA', 'Residencial', 1),
  ('920 Camino Del Rio N, San Diego, CA', 'Airbnb', 2);

INSERT INTO Servico (data_servico, hora_servico, tipo_servico, id_imovel, id_funcionario) VALUES
  ('2025-11-05', '10:00:00', 'Deep Cleaning', 1, 1),
  ('2025-11-06', '14:30:00', 'Turnover',      2, 2);

INSERT INTO Pagamento (valor, data_pagamento, status, id_servico) VALUES
  (150.00, '2025-11-05', 'Pago', 1),
  (220.00, NULL,         'Pendente', 2);

INSERT INTO Avaliacao (nota, comentario, id_servico) VALUES
  (5, 'Excelente trabalho. Recomendado!', 1);

-- 5) Quick verification queries
SELECT * FROM Cliente;
SELECT * FROM Imovel;
SELECT * FROM Funcionario;
SELECT * FROM Servico;
SELECT * FROM Pagamento;
SELECT * FROM Avaliacao;

-- Example JOIN to verify relationships
SELECT c.nome AS cliente, i.endereco, s.tipo_servico, p.status
FROM Cliente c
JOIN Imovel i ON i.id_cliente = c.id_cliente
JOIN Servico s ON s.id_imovel = i.id_imovel
LEFT JOIN Pagamento p ON p.id_servico = s.id_servico
ORDER BY s.data_servico DESC;
SHOW TABLES;
DESCRIBE Cliente;
DESCRIBE Funcionario;
DESCRIBE Imovel;
DESCRIBE Servico;
DESCRIBE Pagamento;
DESCRIBE Avaliacao;
SELECT * FROM Cliente;
SELECT * FROM Funcionario;
SELECT * FROM Imovel;
SELECT * FROM Servico;
SELECT * FROM Pagamento;
SELECT * FROM Avaliacao;

SELECT
  c.nome        AS cliente,
  i.endereco    AS endereco,
  s.tipo_servico,
  s.data_servico,
  COALESCE(p.status, 'Sem pagamento') AS status_pagamento,
  p.valor
FROM Cliente c
JOIN Imovel   i ON i.id_cliente  = c.id_cliente
JOIN Servico  s ON s.id_imovel   = i.id_imovel
LEFT JOIN Pagamento p ON p.id_servico = s.id_servico
ORDER BY s.data_servico DESC;
