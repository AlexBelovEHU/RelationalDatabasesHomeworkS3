
drop function nextMove;
CREATE OR REPLACE FUNCTION newGame()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
drop table if exists board;
create table board(r INT, c0 INT, c1 INT, c2 INT);
insert into board values(0, -1, -1, -1);
insert into board values(1, -1, -1, -1);
insert into board values(2, -1, -1, -1);
drop table if exists curturn;
create table curturn(turn INT);
insert into curturn values(1);
drop table if exists crisscrossmap;
create table crisscrossmap(nolik TEXT, krestik TEXT, pustota TEXT);
insert into crisscrossmap (nolik, krestik, pustota) values ('O', 'X', ' ');
END;
$$;


CREATE OR REPLACE FUNCTION nextMove(x INT, y INT)
RETURNS TABLE (c0 text, c1 text, c2 text)
LANGUAGE plpgsql
AS $$
DECLARE
    game_result INT;
BEGIN
    IF x IN (0,1,2) AND y IN (0,1,2) THEN

        IF x = 0 THEN
            IF (SELECT b.c0 FROM board b WHERE b.r = y) = -1 THEN
                UPDATE board b
                SET c0 = (SELECT turn FROM curturn)
                WHERE b.r = y;

                UPDATE curturn SET turn = 1 - turn;
            END IF;

        ELSIF x = 1 THEN
            IF (SELECT b.c1 FROM board b WHERE b.r = y) = -1 THEN
                UPDATE board b
                SET c1 = (SELECT turn FROM curturn)
                WHERE b.r = y;

                UPDATE curturn SET turn = 1 - turn;
            END IF;

        ELSIF x = 2 THEN
            IF (SELECT b.c2 FROM board b WHERE b.r = y) = -1 THEN
                UPDATE board b
                SET c2 = (SELECT turn FROM curturn)
                WHERE b.r = y;

                UPDATE curturn SET turn = 1 - turn;
            END IF;
        END IF;

    END IF;

    game_result := checkGameEnded();
    
    IF game_result = 0 THEN
        RETURN QUERY SELECT 'O wins!'::text, ''::text, ''::text;
        RETURN;
    ELSIF game_result = 1 THEN
        RETURN QUERY SELECT 'X wins!'::text, ''::text, ''::text;
        RETURN;
    ELSIF game_result = -1 THEN
        RETURN QUERY SELECT 'Draw!'::text, ''::text, ''::text;
        RETURN;
    END IF;

    RETURN QUERY --map to x 0 _
SELECT
    CASE b.c0
        WHEN 0 THEN m.nolik
        WHEN 1 THEN m.krestik
        WHEN -1 THEN m.pustota
    END AS c0,
    CASE b.c1
        WHEN 0 THEN m.nolik
        WHEN 1 THEN m.krestik
        WHEN -1 THEN m.pustota
    END AS c1,
    CASE b.c2
        WHEN 0 THEN m.nolik
        WHEN 1 THEN m.krestik
        WHEN -1 THEN m.pustota
    END AS c2
FROM board b
CROSS JOIN crisscrossmap m
ORDER BY r;

END;
$$;


CREATE OR REPLACE FUNCTION checkGameEnded()
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    winner INT;
BEGIN

    SELECT c0 INTO winner FROM board WHERE c0 = c1 AND c1 = c2 AND c0 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;


    SELECT b0.c0 INTO winner FROM board b0, board b1, board b2 
    WHERE b0.r = 0 AND b1.r = 1 AND b2.r = 2 
    AND b0.c0 = b1.c0 AND b1.c0 = b2.c0 AND b0.c0 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;

    SELECT b0.c1 INTO winner FROM board b0, board b1, board b2 
    WHERE b0.r = 0 AND b1.r = 1 AND b2.r = 2 
    AND b0.c1 = b1.c1 AND b1.c1 = b2.c1 AND b0.c1 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;

    SELECT b0.c2 INTO winner FROM board b0, board b1, board b2 
    WHERE b0.r = 0 AND b1.r = 1 AND b2.r = 2 
    AND b0.c2 = b1.c2 AND b1.c2 = b2.c2 AND b0.c2 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;


    SELECT b0.c0 INTO winner FROM board b0, board b1, board b2 
    WHERE b0.r = 0 AND b1.r = 1 AND b2.r = 2 
    AND b0.c0 = b1.c1 AND b1.c1 = b2.c2 AND b0.c0 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;


    SELECT b0.c2 INTO winner FROM board b0, board b1, board b2 
    WHERE b0.r = 0 AND b1.r = 1 AND b2.r = 2 
    AND b0.c2 = b1.c1 AND b1.c1 = b2.c0 AND b0.c2 != -1;
    IF winner IS NOT NULL THEN RETURN winner; END IF;

    IF NOT EXISTS (SELECT 1 FROM board WHERE c0 = -1 OR c1 = -1 OR c2 = -1) THEN
        RETURN -1;
    END IF;

    RETURN 2;
END;
$$;


select * from  newGame();
select * from  nextMove(0,0);
select * from  nextMove(1,0);
select  * from nextMove(1,1);
select * from  nextMove(2,2);
select * from  nextMove(0,2);
select * from  nextMove(2,0);
--select * from newGame();
select * from nextMove(0,1);
