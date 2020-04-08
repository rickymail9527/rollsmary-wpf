SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMUsr_ById_Booking]
    (
      @pRowId AS BIGINT ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
        SET NOCOUNT ON;
	
        SELECT  CASE WHEN @pwLangCd = 'en-GB' THEN wName
                     ELSE wCName
                END AS wCName ,
                wCName AS ChName ,
                RowID
        FROM    RollsMary.dbo.mUsr
        WHERE   @pRowId = RowID;
    END;





GO
