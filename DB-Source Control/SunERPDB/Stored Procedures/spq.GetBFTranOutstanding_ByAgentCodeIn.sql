SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFTranOutstanding_ByAgentCodeIn]
    /*
			信貸欠消費popup
			EXEC [spq].[GetBFTranOutstanding_ByAgentCodeIn] '1000024831',1,20
	*/
	@pAgentCodeIn VARCHAR(14),
	@pPageNum INT,
	@pPageSize INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
		CREATE TABLE #resultTable (
			MType VARCHAR(15),
			AgentCodeIn VARCHAR(14),
			CName NVARCHAR(50),
			AgentCode_Display NVARCHAR(30),
			CurrCode VARCHAR(3),
			OutstandAmt NUMERIC(18, 4),
			OutstandAmtHKD NUMERIC(18, 4),
			YearMth VARCHAR(6),
			LastSettleDate DATE
		)
		select * from #resultTable
		RETURN;
	
	*/


	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
			@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
			@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;



	
	CREATE TABLE #sCurrRate (
		wCurrCode	VARCHAR(3),
		wToCurrCode	VARCHAR(3),
		wFxRate		NUMERIC(12,6),
		wRateType	CHAR(1)
	);

	--INSERT INTO #sCurrRate
	--(
	--    wCurrCode,
	--    wToCurrCode,
	--    wFxRate,
	--    wRateType
	--)	
	--SELECT 
	--	wToCurr AS wCurrCode,
	--	wCurr AS wToCurrCode,
	--	1/ISNULL(wFxRate,1) AS wFxRate,
	--	'D' AS wRateType
	--FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())


	;WITH cteBFTran AS
     (
	   SELECT RowID,wAgentCodeIn, wCurDateTime,wItemGrp,wActionType,wCurrCode,wInAmt,wTotSetAmt,wInAmtHKD,wTotSetAmtHKD,wPeriodCodeIn,wLastSettleDate FROM Rollsmary.dbo.eBFTran AS ebt WITH (nolock)
	   WHERE ebt.wAgentCodeIn = @sAgentCodeIn 
	   UNION ALL
	   SELECT RowID,wAgentCodeIn,  wCurDateTime,wItemGrp,wActionType,wCurrCode,wInAmt,wTotSetAmt,wInAmtHKD,wTotSetAmtHKD,wPeriodCodeIn,wLastSettleDate FROM Rollsmary.arch.vwBFTran AS vbt WITH (nolock)
	    WHERE vbt.wAgentCodeIn = @sAgentCodeIn 
     )
	 , cteResult AS (SELECT 
			ISNULL(s.wItemGrp, '') as MType, 
			s.wAgentCodeIn AS AgentCodeIn,
			ISNULL(a.wCName, '') AS CName,
			ISNULL(a.wAgentCode_Display, '') AS AgentCode_Display, 
			ISNULL(s.wCurrCode, '') AS CurrCode,
			(ISNULL(s.wInAmt,0) - ISNULL(s.wTotSetAmt,0)) AS OutstandAmt, 
			 (ISNULL(s.wInAmtHKD,0) - ISNULL(s.wTotSetAmtHKD,0)) AS OutstandAmtHKD, -- * FxRate
			SUBSTRING(s.wPeriodCodeIn, 4, 6) AS YearMth,
			s.wLastSettleDate AS LastSettleDate			
	 FROM cteBFTran s
	 --LEFT JOIN #sCurrRate scr 
		--	ON s.wCurrCode = scr.wCurrCode
	 LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = s.wAgentCodeIn AND UPPER(a.wType) = 'AGENT'
	  WHERE s.wItemGrp = 'BFEXP' 
	 AND s.wActionType= '' 
	 AND s.wAgentCodeIn  = @pAgentCodeIn 
	 AND (ISNULL(s.wInAmtHKD,0) - ISNULL(s.wTotSetAmtHKD,0))<> 0
    ),cteCnt AS (
			SELECT COUNT(*) AS RecordCount FROM cteResult
	)
	SELECT 

			MType, 
			AgentCodeIn,
			CName,
			AgentCode_Display, 
			CurrCode,
			OutstandAmt, 
			OutstandAmtHKD, 
			YearMth,
			LastSettleDate,
			cnt.RecordCount
	 FROM cteResult r, cteCnt cnt
	 ORDER BY AgentCodeIn
	 OFFSET(@sPageNum - 1) * @sPageSize ROWS
	 FETCH NEXT @sPageSize ROWS ONLY;


	 --IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		--DROP TABLE #sCurrRate
END

GO
