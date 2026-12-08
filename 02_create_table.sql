\c :"dbname";
SET ROLE :"dbuser";

CREATE TABLE documentstate(
  id smallint PRIMARY KEY,
  state text
);

CREATE TABLE contragent(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL
);

CREATE TABLE account(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  contragent_id bigint NOT NULL REFERENCES contragent (id),
  period date NOT NULL DEFAULT NOW(),
  opening_balance bigint DEFAULT 0,
  closing_balance bigint DEFAULT 0
);

CREATE TABLE document(
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  documentno text NOT NULL,
  documentdate date,
  documentstate_id smallint NOT NULL REFERENCES documentstate (id),
  accounta bigint NOT NULL REFERENCES account (id),
  accountb bigint NOT NULL REFERENCES account (id),
  amount bigint NOT NULL
);
