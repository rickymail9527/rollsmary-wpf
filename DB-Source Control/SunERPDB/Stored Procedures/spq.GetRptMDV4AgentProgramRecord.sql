SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*

*/
CREATE PROCEDURE [spq].[GetRptMDV4AgentProgramRecord]
(
	@pAgentCodeIn 		varchar(14) = ''

)
AS
BEGIN
	SET NOCOUNT ON

 --   DECLARE @lvAgentLst TABLE (
	--		AgentCodeIn VARCHAR(14)		
	--)
 --   INSERT INTO @lvAgentLst
	--    (
	--	AgentCodeIn
	--	)
	--SELECT mal.
	--FROM RollsMary.dbo.mAgentLevel mal
	--WHERE mal.wLvlAgentCodeIn=@sAgentCodeIn
	--AND mal.wExpireYearMth = ''  --AND cce.AgentCodeIn !=mal.wLvlAgentCodeIn	
	
	/* DECLARE @sRtn TABLE (
	    	ProgramName		NVARCHAR(200),
			RefNo           VARCHAR(14),
			CapitalType     VARCHAR(10),
			ShowType        VARCHAR(5),
			HasExpFreeAmt   VARCHAR(1),
			Remark          NVARCHAR(1000),
			ExpFreeAmtHKD   NUMERIC(18,4),
			RollingHKD      NUMERIC(18,4),
			AgentCName      NVARCHAR(50),
			RollingMultiple NUMERIC(18,4),
			RollingStandard VARCHAR(1),
			StartDate       DATE,
			EndDate         DATE,
			ProgramYearMth  VARCHAR(7)
	    )

	SELECT * from @sRtn
	RETURN 
	*/


	    CREATE TABLE #tmpCurrRate
	   (
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	   )

	   INSERT INTO #tmpCurrRate        
	   SELECT * FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '')	


	   ;WITH cteAgentProgramRolling AS (
	      SELECT 
		  pc.RowID,
		  MAX(pc.ExpFreeAmt* cr.wFxRate)/10000 AS ExpFreeAmtHKD,
		  SUM(etd.wRolling * etd.wFxRate * etd.wFxRateChip )/10000 as RollingHKD,
		  SUM(etd.wRolling * etd.wFxRate * etd.wFxRateChip/(p.CapitalAmt*cr.wFxRate)) AS RollingMultiple
		  FROM dbo.ProgramCentre pc
		  INNER JOIN sunerp.dbo.Program p ON pc.ProgramRID = p.RowID
		  INNER JOIN RollsMary.dbo.eRollTran et ON pc.RowID = et.wProgramCentreRID
		  INNER JOIN  RollsMary.dbo.eRollTranDtl etd ON et.wTranNo = etd.wTranNo
		  left JOIN #tmpCurrRate AS cr ON cr.wCurrCode = p.CurrCode
		  WHERE pc.RecStatus IN ('C')
		  AND (pc.AgentCodeIn = @pAgentCodeIn or @pAgentCodeIn = '')
		  GROUP BY pc.RowID
	   )

	   SELECT 
	   p.ProgramName,
	   pc.RefNo,
	   p.CapitalType,
	   p.ShowType,
	   IIF(ISNULL(capr.ExpFreeAmtHKD,0)>0,'Y','N') AS HasExpFreeAmt,
	   pc.Remark,
	   CAST(ISNULL(capr.ExpFreeAmtHKD,0) AS NUMERIC(18,4))  AS ExpFreeAmtHKD,
	   CAST(ISNULL(capr.RollingHKD,0) AS NUMERIC(18,4)) AS RollingHKD,
	   ISNULL(pc.CustName,'') AS AgentCName,
	   CAST(capr.RollingMultiple AS NUMERIC(18,4)) AS RollingMultiple,
	   IIF(CAST(ISNULL(capr.RollingHKD,0) AS NUMERIC(18,4))>
	   CAST((SELECT LEFT(p.RollingMultipleSet+',', charindex(',', p.RollingMultipleSet+',') - 1)) AS NUMERIC(18,4)),'Y','N') AS RollingStandard,
	   pc.StartDate,
	   pc.EndDate,
	   LEFT(pc.EndDate,7) AS ProgramYearMth
	   FROM cteAgentProgramRolling capr
	   INNER JOIN dbo.ProgramCentre pc ON pc.RowID = capr.RowID
	   INNER JOIN dbo.Program p ON p.RowID = pc.ProgramRID
	   LEFT JOIN  RollsMary.dbo.mAgent m ON pc.AgentCodeIn = m.wAgentCodeIn --AND (@pIncludeInactiveAccount = 'Y' OR(@pIncludeInactiveAccount = 'N' and m.wStatus = 'A')) 
	   ORDER BY pc.StartDate,pc.EndDate

	   IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate


END

GO
