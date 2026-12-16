-- Relatorios como views: APEX le, nao recalcula.
create or replace view fin_vw_lancamento as
select l.id,
       c.nome  as categoria,
       c.tipo,
       p.nome  as pessoa,
       l.descricao,
       l.valor,
       l.valor - nvl(b.baixado,0) as saldo,
       l.vencimento,
       l.status,
       case when l.status in ('ABERTO','PARCIAL') and l.vencimento < trunc(sysdate)
            then 'VENCIDO' else l.status end as situacao
  from fin_lancamento l
  join fin_categoria c on c.id = l.categoria_id
  join fin_pessoa p    on p.id = l.pessoa_id
  left join (select lancamento_id, sum(valor) baixado
               from fin_baixa group by lancamento_id) b
    on b.lancamento_id = l.id;

create or replace view fin_vw_fluxo_caixa as
select trunc(vencimento,'MM') as mes,
       sum(case when tipo='R' then saldo else 0 end) as a_receber,
       sum(case when tipo='D' then saldo else 0 end) as a_pagar,
       sum(case when tipo='R' then saldo else -saldo end) as liquido
  from fin_vw_lancamento
 where status in ('ABERTO','PARCIAL')
 group by trunc(vencimento,'MM');

create or replace view fin_vw_inadimplencia as
select pessoa, count(*) titulos, sum(saldo) total_vencido,
       min(vencimento) vencimento_mais_antigo
  from fin_vw_lancamento
 where situacao = 'VENCIDO' and tipo = 'R'
 group by pessoa;
