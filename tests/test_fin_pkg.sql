-- Testes com asserts proprios (sem dependencia externa).
-- Rode apos 01-04. Qualquer falha levanta erro e interrompe.
set serveroutput on
declare
  v_id number;
  procedure assert(p_cond boolean, p_msg varchar2) is
  begin
    if not p_cond then raise_application_error(-20999, 'FALHOU: ' || p_msg); end if;
    dbms_output.put_line('OK: ' || p_msg);
  end;
begin
  insert into fin_lancamento (categoria_id, pessoa_id, descricao, valor, vencimento)
  select c.id, p.id, 'Teste baixa', 1000, trunc(sysdate)+30
    from fin_categoria c, fin_pessoa p
   where c.nome='Servicos' and p.nome like 'Cliente%'
  returning id into v_id;

  assert(fin_pkg.saldo(v_id) = 1000, 'saldo inicial');
  fin_pkg.baixar(v_id, 400);
  assert(fin_pkg.saldo(v_id) = 600, 'baixa parcial reduz saldo');

  begin
    fin_pkg.baixar(v_id, 9999);
    assert(false, 'baixa maior que saldo deveria falhar');
  exception when fin_pkg.e_baixa_maior_que_saldo then
    dbms_output.put_line('OK: baixa maior que saldo recusada');
  end;

  fin_pkg.baixar(v_id, 600);
  assert(fin_pkg.saldo(v_id) = 0, 'baixa total zera saldo');
  rollback; -- teste nao deixa residuo
  dbms_output.put_line('TODOS OS TESTES PASSARAM');
end;
/
