-- Regra de negocio financeira em um unico lugar.
-- APEX, Forms ou API chamam esta package; nenhuma tela reimplementa a regra.
create or replace package fin_pkg as
  e_lancamento_invalido exception;
  pragma exception_init(e_lancamento_invalido, -20001);
  e_baixa_maior_que_saldo exception;
  pragma exception_init(e_baixa_maior_que_saldo, -20002);

  function saldo(p_lancamento_id in number) return number;
  procedure baixar(p_lancamento_id in number,
                   p_valor         in number,
                   p_data          in date default trunc(sysdate),
                   p_observacao    in varchar2 default null);
  procedure cancelar(p_lancamento_id in number);
end fin_pkg;
/

create or replace package body fin_pkg as

  function saldo(p_lancamento_id in number) return number is
    v_valor number;
    v_baixado number;
  begin
    select valor into v_valor from fin_lancamento where id = p_lancamento_id;
    select nvl(sum(valor),0) into v_baixado
      from fin_baixa where lancamento_id = p_lancamento_id;
    return v_valor - v_baixado;
  exception
    when no_data_found then
      raise_application_error(-20001, 'Lancamento inexistente: ' || p_lancamento_id);
  end saldo;

  procedure baixar(p_lancamento_id in number,
                   p_valor         in number,
                   p_data          in date default trunc(sysdate),
                   p_observacao    in varchar2 default null) is
    v_status fin_lancamento.status%type;
    v_saldo  number;
  begin
    if p_valor is null or p_valor <= 0 then
      raise_application_error(-20001, 'Valor da baixa deve ser positivo.');
    end if;

    -- trava a linha: duas baixas simultaneas nao passam do saldo
    select status into v_status
      from fin_lancamento where id = p_lancamento_id for update;

    if v_status in ('BAIXADO','CANCELADO') then
      raise_application_error(-20001, 'Lancamento ' || lower(v_status) || ' nao aceita baixa.');
    end if;

    v_saldo := saldo(p_lancamento_id);
    if p_valor > v_saldo then
      raise_application_error(-20002,
        'Baixa maior que o saldo. Saldo atual: ' || to_char(v_saldo,'FM999G999G990D00'));
    end if;

    insert into fin_baixa (lancamento_id, valor, data_baixa, observacao)
    values (p_lancamento_id, p_valor, p_data, p_observacao);

    update fin_lancamento
       set status = case when p_valor = v_saldo then 'BAIXADO' else 'PARCIAL' end
     where id = p_lancamento_id;
  end baixar;

  procedure cancelar(p_lancamento_id in number) is
    v_baixas number;
  begin
    select count(*) into v_baixas from fin_baixa where lancamento_id = p_lancamento_id;
    if v_baixas > 0 then
      raise_application_error(-20001, 'Lancamento com baixa nao pode ser cancelado; estorne antes.');
    end if;
    update fin_lancamento set status = 'CANCELADO' where id = p_lancamento_id;
    if sql%rowcount = 0 then
      raise_application_error(-20001, 'Lancamento inexistente: ' || p_lancamento_id);
    end if;
  end cancelar;

end fin_pkg;
/
