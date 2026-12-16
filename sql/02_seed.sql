-- Dados ficticios de demonstracao
insert into fin_categoria (nome, tipo) values ('Vendas', 'R');
insert into fin_categoria (nome, tipo) values ('Servicos', 'R');
insert into fin_categoria (nome, tipo) values ('Fornecedores', 'D');
insert into fin_categoria (nome, tipo) values ('Infraestrutura', 'D');

insert into fin_pessoa (nome, documento) values ('Cliente Exemplo LTDA', '00.000.000/0001-00');
insert into fin_pessoa (nome, documento) values ('Fornecedor Exemplo SA', '11.111.111/0001-11');

insert into fin_lancamento (categoria_id, pessoa_id, descricao, valor, vencimento)
select c.id, p.id, 'Fatura de servicos - exemplo', 4500, trunc(sysdate) + 10
  from fin_categoria c, fin_pessoa p
 where c.nome = 'Servicos' and p.nome like 'Cliente%';

insert into fin_lancamento (categoria_id, pessoa_id, descricao, valor, vencimento)
select c.id, p.id, 'Compra de insumos - exemplo', 1800, trunc(sysdate) - 5
  from fin_categoria c, fin_pessoa p
 where c.nome = 'Fornecedores' and p.nome like 'Fornecedor%';

commit;
