SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnGetPitTranCapitalDisplayListbyXml]
    (
	  @pXML XML				
    )
RETURNS @sList TABLE
    (
      PitTranRID BIGINT ,
      wCapitalRemark	NVARCHAR(1000)	NULL,
	  wLeaveRemark	NVARCHAR(200)	NULL
    )
AS
    BEGIN
	
	
	DECLARE @sPitTranRID TABLE(
		RowID			BIGINT
	)

	    IF @pXML IS NOT NULL
        BEGIN
		    INSERT INTO @sPitTranRID(
                RowID
            )
            SELECT 
                 T.tmp.value('(.)','BIGINT')  AS ROWID               
			 FROM @pXML.nodes('/XML/*') T(tmp);			
        END;


	-- Retrive all the value from table 'PitTranRemark' of database SUNERP_Warehouse

	--INSERT INTO @sList (PitTranRID, wCapitalRemark, wLeaveRemark)
	--SELECT PitTranRid, CapitalRemarkFull, LeaveRemark FROM SUNERP_Warehouse.dbo.PitTranRemark
	--INNER JOIN @sPitTranRID sptr ON sptr.RowID = PitTranRid

	--RETURN;






	-- Previous Version
	-- 拎本金
	;WITH cteCapitalAmt AS(
	SELECT 	
		ptc.PitTranRID,		
		 CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui.Title AS AmtDisplay
	FROM dbo.PitTranCapital ptc
	INNER JOIN @sPitTranRID pitid ON pitid.RowID=ptc.PitTranRID
	INNER JOIN dbo.LookUpItem lui
		ON lui.RecCode = ptc.AmtType
		AND lui.RecType = 'PIT_CAPITAL_TYPE'
	WHERE 
		 ptc.RecStatus = 'A'
		AND ptc.RecType = 'CAPITAL'
	)
	, cteCapitalRemark AS(	
	SELECT 
	 DISTINCT	scdl.PitTranRID,	
		STUFF(
			(SELECT 	scdl2.AmtDisplay + N' + '
				FROM cteCapitalAmt scdl2
				WHERE 				
					 scdl.PitTranRID = scdl2.PitTranRID
				
				FOR XML PATH (''))
				, 1, 0, '')  AS AmtDisplay
	FROM cteCapitalAmt scdl	
		),
	 cteLeaveRemark AS(
		SELECT 		
		ptc.PitTranRID,		
		ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui2.Title AS AmtDisplay
	FROM dbo.PitTranCapital ptc
	INNER JOIN @sPitTranRID pitid ON pitid.RowID=ptc.PitTranRID
	INNER JOIN dbo.LookUpItem lui
		ON lui.RecCode = ptc.LeaveAction
		AND lui.RecType = 'PIT_LEAVE_ACTION'
	INNER JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ptc.AmtType
		AND lui2.RecType = 'PIT_LEAVE_TYPE'
	WHERE 
	
		 ptc.RecStatus = 'A'
		AND ptc.RecType = 'LEAVE'
	),
	cteLeaveRemarkSummary AS (
	SELECT 
	 DISTINCT	scdl.PitTranRID,	
		STUFF(
			(SELECT 
				scdl2.AmtDisplay + N' + '
				FROM cteLeaveRemark scdl2
				WHERE 				
					 scdl.PitTranRID = scdl2.PitTranRID
				FOR XML PATH (''))
				, 1, 0, '')  AS AmtDisplay
	FROM cteLeaveRemark scdl	
	--INNER JOIN @sPitTranRID pitid ON pitid.RowID=scdl.PitTranRID
	)
	INSERT INTO @sList
	(	PitTranRID,
		wCapitalRemark,
		wLeaveRemark
	)
	SELECT
	CASE WHEN cteCR.PitTranRID IS NOT NULL THEN cteCR.PitTranRID ELSE cteLR.PitTranRID END,
	LEFT(cteCR.AmtDisplay, LEN(cteCR.AmtDisplay)-1) AS wCapitalRemark,
	LEFT(cteLR.AmtDisplay, LEN(cteLR.AmtDisplay)-1) AS wLeaveRemark
	FROM cteCapitalRemark cteCR
	FULL JOIN cteLeaveRemarkSummary  cteLR ON  cteCR.PitTranRID=cteLR.PitTranRID
	LEFT JOIN @sPitTranRID ptRID ON ptRID.RowID= CASE WHEN cteCR.PitTranRID IS NOT NULL THEN cteCR.PitTranRID ELSE cteLR.PitTranRID END
	WHERE (ptRID.RowID IS NOT NULL AND @pXML IS NOT NULL )	
	--   OR @pXML IS NULL
		              
        RETURN;
    END;
	


GO
GO
