SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SP2] AS
BEGIN
    DECLARE @sRtn TABLE (
	   wField VARCHAR(50)
    );

    BEGIN TRY        
            INSERT INTO @sRtn
            	   ( wField )
            EXEC test.SP1;
    END TRY
    BEGIN CATCH
        INSERT INTO @sRtn
        	   ( wField )
        VALUES
        	   ( 'test.SP2'  -- wField - varchar(50)
        		)
    END CATCH

    SELECT * FROM @sRtn AS sr;
END
GO
