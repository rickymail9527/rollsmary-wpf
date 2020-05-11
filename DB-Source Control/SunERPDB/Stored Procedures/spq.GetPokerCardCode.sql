SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerCardCode]
(
    @pCompNo AS INT,
    @pAgentCodeIn AS VARCHAR(14),
    @pUsingCardCodeXML AS XML
)
AS
BEGIN
   
    SET NOCOUNT ON;
	/*-- for dbml
	DECLARE @rtn TABLE
    (
	CardCode VARCHAR(10),
	IsNewCode  VARCHAR(1)
	
	)
	SELECT CardCode,
           IsNewCode FROM @rtn
		*/
	
	

   CREATE TABLE #sCardCodeList
    (
        CompNo INT,
        CardCode NVARCHAR(10),
        RowID BIGINT      
    );
	


    DECLARE @sDocHandle INT;
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pUsingCardCodeXML;

    INSERT INTO #sCardCodeList
    SELECT CompNo,
           CardCode,
           RowID
   FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            CompNo INT,
            CardCode NVARCHAR(10),
            RowID BIGINT
        );


    WITH cteAllPokerAgentRoll
    AS (
		SELECT RowID,
               AgentCodeIn,
               CompNo,
               CardCode,
			   RecStatus,
			   RecStage             
        FROM PokerAgentRoll WITH (NOLOCK))
    INSERT INTO #sCardCodeList
    SELECT par.CompNo,
           par.CardCode,
           par.RowID
    FROM cteAllPokerAgentRoll par
    WHERE par.CompNo = @pCompNo
          AND par.AgentCodeIn = @pAgentCodeIn
          AND par.RecStatus='A' AND par.RecStage='ACTIVE'

		  
		  
    

    SELECT TOP 1
           mc.wCardCode AS CardCode,
           'Y' AS IsNewCode
    FROM RollsMary.dbo.mRollCardCombo mc
        LEFT JOIN #sCardCodeList sc
            ON mc.wCardCode = sc.CardCode
    WHERE sc.CardCode IS NULL    
		  AND mc.wCardCode NOT LIKE '%Z%'
    ORDER BY mc.RowId;



    IF OBJECT_ID('tempdb..#sCardCodeList') IS NOT NULL
        DROP TABLE #sCardCodeList;

END;

GO
