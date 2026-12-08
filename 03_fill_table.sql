--documentstate
INSERT INTO documentstate(id, state) VALUES(1, 'Введен');
INSERT INTO documentstate(id, state) VALUES(2, 'Проведен');

--contragent
INSERT INTO CONTRAGENT(name) VALUES('Банк A');
INSERT INTO CONTRAGENT(name) VALUES('Клиент Б');
INSERT INTO CONTRAGENT(name) VALUES('Клиент В');

--account
INSERT INTO ACCOUNT(contragent_id, period, opening_balance, closing_balance) VALUES(2, date '1999-01-01', 0, 0);
INSERT INTO ACCOUNT(contragent_id) VALUES(1);

--CREATE TABLE document(
--  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--  documentno text NOT NULL,
--  documentdate date,
--  documentstate_id smallint NOT NULL REFERENCES documentstate (id),
--  accounta bigint NOT NULL REFERENCES account (id),
--  accountb bigint NOT NULL REFERENCES account (id),
--  amount bigint NOT NULL
--);
--document
INSERT INTO DOCUMENT(documentno, documentdate, documentstate_id, accounta, accountb, amount) VALUES ('001', now(), 1, 1, 2, 999);