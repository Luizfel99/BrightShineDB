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
