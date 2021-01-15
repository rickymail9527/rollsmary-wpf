SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnGetPitTranCapitalDisplayList]
    (
      @pPitTranRID BIGINT
     
    )
RETURNS @sList TABLE
    (
      PitTranRID BIGINT ,
      wCapitalRemark	nvarchar(1000)	NULL,
	  wLeaveRemark	nvarchar(200)	NULL
    )
AS
    BEGIN
	
	-- 拎本金

	;WITH cteCapitalAmt AS (
		SELECT 
			ptc.PitTranRID,
			ptc.RecType,
			SUM(CASE WHEN ptc.AmtType IN ('M','SM', 'WKM') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_M,
			SUM(CASE WHEN ptc.AmtType IN ('C', 'WC', 'CC', 'CA', 'CCRD', 'WKC') THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_C,
			SUM(CASE WHEN ptc.AmtType = 'CH' THEN ptc.Amt ELSE 0 END) / 10000 AS Amt_NN
		FROM dbo.PitTranCapital ptc		
		WHERE 
			(ptc.PitTranRID = @pPitTranRID OR @pPitTranRID=0) AND 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'		
		GROUP BY 
			ptc.PitTranRID,
			ptc.RecType
	)
	,ctePitCapital AS(	
	SELECT 
		cca.PitTranRID,
		RecType,
        cca.Amt_M,
		CASE WHEN cca.Amt_M > 0 THEN CAST(FORMAT(cca.Amt_M , '0.####') AS VARCHAR(10)) + 'M + ' ELSE '' END AS Amt_M_Display,
        cca.Amt_C,
		CASE WHEN cca.Amt_C > 0 THEN CAST(FORMAT(cca.Amt_C , '0.####') AS VARCHAR(10)) + 'C + ' ELSE '' END AS Amt_C_Display,
		cca.Amt_NN,
		CASE WHEN cca.Amt_NN > 0 THEN CAST(FORMAT(cca.Amt_NN , '0.####') AS VARCHAR(10)) + 'NN + ' ELSE '' END AS Amt_NN_Display
	FROM cteCapitalAmt cca
	)
	, cteCapitalRemark AS(	
	SELECT 
		spc.PitTranRID,        
		LEFT(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display, 
		CASE WHEN (LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2) > 0 THEN 
			LEN(Amt_M_Display + spc.Amt_C_Display + spc.Amt_NN_Display) - 2 ELSE 0 END)
		AS AmtDisplay
	FROM ctePitCapital spc
		),
	 cteLeaveRemark AS(
		SELECT 		
		ptc.PitTranRID,		
		ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + lui2.Title AS AmtDisplay
	FROM dbo.PitTranCapital ptc
	LEFT JOIN dbo.LookUpItem lui
		ON lui.RecCode = ptc.LeaveAction
		AND lui.RecType = 'PIT_LEAVE_ACTION'
	INNER JOIN dbo.LookUpItem lui2
		ON lui2.RecCode = ptc.AmtType
		AND lui2.RecType = 'PIT_LEAVE_TYPE'
	WHERE 
		(ptc.PitTranRID = @pPitTranRID OR @pPitTranRID=0) and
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
	)

	INSERT INTO @sList
	(	PitTranRID,
		wCapitalRemark,
		wLeaveRemark
	)
	SELECT
	CASE WHEN cteCR.PitTranRID IS NOT NULL THEN cteCR.PitTranRID ELSE cteLR.PitTranRID END,
	cteCR.AmtDisplay AS wCapitalRemark,
	LEFT(cteLR.AmtDisplay, LEN(cteLR.AmtDisplay)-1)	 AS wLeaveRemark
	FROM cteCapitalRemark cteCR
	FULL JOIN cteLeaveRemarkSummary  cteLR ON  cteCR.PitTranRID=cteLR.PitTranRID
             
        RETURN;
    END;





GO
