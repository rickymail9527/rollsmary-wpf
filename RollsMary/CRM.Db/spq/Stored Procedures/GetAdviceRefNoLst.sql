CREATE PROCEDURE [spq].[GetAdviceRefNoLst] 
AS
    BEGIN
        SET NOCOUNT ON;
	
        SELECT  a.wRefNo ,
                a.RowID
        FROM    dbo.eAdvice a
        WHERE   a.wRefNo IS NOT NULL
        ORDER BY a.wRefNo ASC;	
	

    END;