\c :"dbname";
SET ROLE :"dbuser";

CREATE TABLE documentstate(
  id smallint PRIMARY KEY,
  state text UNIQUE
);

COMMENT ON TABLE documentstate IS 'Справочник состояний документа';
COMMENT ON COLUMN documentstate.id IS 'Идентификатор состояния';
COMMENT ON COLUMN documentstate.state IS 'Наименование состояния';

CREATE TABLE contragent(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL UNIQUE
);

COMMENT ON TABLE contragent IS 'Контрагенты';
COMMENT ON COLUMN contragent.id IS 'Идентификатор';
COMMENT ON COLUMN contragent.name IS 'Наименование';

CREATE TABLE account(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  contragent_id bigint NOT NULL REFERENCES contragent (id),
  period date NOT NULL DEFAULT NOW(),
  opening_balance bigint DEFAULT 0,
  closing_balance bigint DEFAULT 0
);

COMMENT ON TABLE account IS 'Счета контрагентов';
COMMENT ON COLUMN account.id IS 'Идентификатор';
COMMENT ON COLUMN account.contragent_id IS 'Контрагент (contragent.id)';
COMMENT ON COLUMN account.period IS 'Дата счёта (по умолчанию текущий день)';
COMMENT ON COLUMN account.opening_balance IS 'Входящий остаток';
COMMENT ON COLUMN account.closing_balance IS 'Исходящий остаток';

CREATE TABLE document(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  documentno text NOT NULL UNIQUE,
  documentdate date,
  documentstate_id smallint NOT NULL REFERENCES documentstate (id),
  accounta bigint NOT NULL REFERENCES account (id),
  accountb bigint NOT NULL REFERENCES account (id),
  amount bigint NOT NULL,
  CHECK (accounta <> accountb),
  CHECK (amount > 0)
);

COMMENT ON TABLE document IS 'Документы (перемещение денег между счетами)';
COMMENT ON COLUMN document.id IS 'Идентификатор';
COMMENT ON COLUMN document.documentno IS 'Номер документа';
COMMENT ON COLUMN document.documentdate IS 'Дата документа';
COMMENT ON COLUMN document.documentstate_id IS 'Состояние (documentstate.id)';
COMMENT ON COLUMN document.accounta IS 'Счёт списания (account.id)';
COMMENT ON COLUMN document.accountb IS 'Счёт зачисления (account.id)';
COMMENT ON COLUMN document.amount IS 'Сумма';

-- Индексы на FK (PostgreSQL не создаёт их автоматически)
CREATE INDEX account_contragent_id_idx ON account (contragent_id);
CREATE INDEX document_documentstate_id_idx ON document (documentstate_id);
CREATE INDEX document_accounta_idx ON document (accounta);
CREATE INDEX document_accountb_idx ON document (accountb);
