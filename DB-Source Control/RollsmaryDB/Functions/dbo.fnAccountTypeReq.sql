SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnAccountTypeReq] ( )
RETURNS @sList TABLE
    (
      wAccountType VARCHAR(5),
      wAmount NUMERIC(22, 4),
      wIsSupremacy INT DEFAULT 0
    )
AS
    BEGIN
        IF CONVERT(DATE, dbo.fnUTC8Now()) > CONVERT(DATE, '2046-12-31') -- effective date MUST be set to the date of deployment (e.g. '2016-12-31')
            BEGIN

                INSERT  INTO @sList
                        ( wAccountType, wAmount, wIsSupremacy )
                VALUES  ( '1', 0, 0 ),
                        ( '2', 1, 0 ),
                        ( '3', 100000000, 0 ),
                        ( '4', 300000000, 1 ),
                        ( '5', 999999999999999999.9999, 0 );
            END;
        ELSE
            IF CONVERT(DATE, dbo.fnUTC8Now()) > CONVERT(DATE, '2015-07-01')
                BEGIN

                    INSERT  INTO @sList
                            ( wAccountType, wAmount, wIsSupremacy )
                    VALUES  ( '1', 0, 0 ),
                            ( '2', 1, 0 ),
                            ( '3', 100000000, 0 ),
                            ( '4', 300000000, 0 ),
                            ( '5', 600000000, 0 ),
                            ( '6', 1000000000, 0 ),
                            ( '7', 1500000000, 0 ),
                            ( '8', 999999999999999999.9999, 0 );
                END;
            ELSE
                BEGIN
                    INSERT  INTO @sList
                            ( wAccountType, wAmount, wIsSupremacy )
                    VALUES  ( '1', 0, 0 ),
                            ( '2', 1, 0 ),
                            ( '3', 100000000, 0 ),
                            ( '4', 500000000, 0 ),
                            ( '5', 1000000000, 0 ),
                            ( '6', 1500000000, 0 ),
                            ( '7', 2000000000, 0 ),
                            ( '8', 999999999999999999.9999, 0 );
                END;
        RETURN;
    END;


GO
