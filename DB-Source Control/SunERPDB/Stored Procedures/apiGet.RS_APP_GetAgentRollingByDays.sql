SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[RS_APP_GetAgentRollingByDays]
(
    /*
		Get Agent Rolling By Months 
	*/

    -- exec apiGet.RS_APP_GetAgentRollingByDays '1000010180', '201406', 'A'
	-- exec apiGet.RS_APP_GetAgentRollingByDays '1000048637', '201506', 'B'

    @pAgentCodeIn VARCHAR(14),	-- 戶口 (必填)
    @pYearMth VARCHAR(6),		-- 顯示月份 (必填)
	@pPlayType VARCHAR(1)		-- A / B
)
AS
BEGIN
    SET NOCOUNT ON;

    --For DBML

    --SELECT
    --	YearMth	= CAST(''	AS VARCHAR(6)),				
    --	CurrCode = CAST(''	AS VARCHAR(3)),					
	--	Rolling = CAST(0 AS NUMERIC(22,4)),
	--	RefNo = CAST(''	AS VARCHAR(200)),
    --	Ratio = CAST(0 AS NUMERIC(22,4)),
	--	SetType	= CAST(''	AS VARCHAR(10)),
	--	Remark = CAST('' AS NVARCHAR(200))		
    --return	

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    --------------------------------------------------------------------------------------------------------------------------------

    DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
            @sYearMth VARCHAR(6) = @pYearMth,
			@sPlayType VARCHAR(1) = ISNULL(@pPlayType, 'A');
    --------------------------------------------------------------------------------------------------------------------------------

	WITH cteRollingDtl AS (
		SELECT ertd.wAgentCodeIn AS AgentCodeIn,
			   ertd.wYear + ertd.wMonth AS YearMth,
			   ertd.wRollDateTime AS RollDateTime,
			   ertd.wTranNo,
			   ertd.wCurrCode AS CurrCode,
			   ABS(ertd.wRolling) AS Rolling,
			   IIF(ertd.wRolling < 0, 'REFUND', IIF(ertd.wSetType='KEY',N'KEY','NORM')) AS SetType,
			   ertd.wRemark AS Remark
		FROM RollsMary.dbo.eRollTranDtl ertd
		WHERE ertd.wYear + ertd.wMonth = @sYearMth
		AND ertd.wAgentCodeIn = @sAgentCodeIn
	), cteRolling AS (
		SELECT rd.AgentCodeIn,
			   rd.YearMth,
			   rd.RollDateTime,
			   IIF(@sPlayType = 'B',ert.wRefNoBPlay,'') AS RefNo,
			   rd.CurrCode,
			   rd.Rolling,
			   rd.SetType,
			   IIF(@sPlayType = 'B',ISNULL(ebpta.wRatio,0),0) AS Ratio,
			   CONCAT(ma.wAgentCode_Display, ert.wCardCode) AS CardNo,
			   rd.Remark AS Remark
		FROM cteRollingDtl rd
		INNER JOIN RollsMary.dbo.eRollTran ert
		ON rd.wTranNo = ert.wTranNo
		INNER JOIN RollsMary.dbo.mAgent ma
		ON rd.AgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.eBPlayTran ebpt 
		ON rd.AgentCodeIn = ebpt.wAgentCodeIn
		AND ert.wRefNoBPlay = ebpt.wRefNo
		LEFT JOIN RollsMary.dbo.eBPlayTranAgent ebpta
		ON ebpt.RowID = ebpta.wBPlayTranRID		
		AND rd.AgentCodeIn = ebpta.wAgentCodeIn
		WHERE (wShowType IN ('', 'BX', 'BEX', 'E') AND @sPlayType = 'A') 
		OR (wShowType IN ('B', 'BG', 'BE') AND @sPlayType = 'B') 
	)

	SELECT * FROM cteRolling ORDER BY cteRolling.RollDateTime desc
	
    IF OBJECT_ID('tempdb..#tmpAgent') IS NOT NULL
        DROP TABLE #tmpAgent;

END;




GO
