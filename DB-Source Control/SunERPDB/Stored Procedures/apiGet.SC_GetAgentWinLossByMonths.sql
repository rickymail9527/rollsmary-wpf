SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[SC_GetAgentWinLossByMonths]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	三個月上下數
	*/

	-- exec apiGet.SC_GetAgentWinLossByMonths '', 'AA1'

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(20)		-- 戶口
)
AS
BEGIN
	SET NOCOUNT ON

/*
	declare @sRtnLst as TABLE
	(
		--wAgentCodeIn		VARCHAR(14) NOT NULL,	-- AgentCodeIn
		--wAgentCode			NVARCHAR(20) NOT NULL,	-- AgentCode
		--wAgentCName			NVARCHAR(30) NOT NULL,	-- Agent中文名稱
		wYear				VARCHAR(4) NOT NULL,	-- 年份
		wMonth				VARCHAR(2) NOT NULL,	-- 月份
		wCurrCode			VARCHAR(3) NOT NULL,	-- 貨幣
		wWinLoss			DECIMAL(22,4) NOT NULL,	-- 上下數 - 本戶
		wWinLoss_DnLvl		DECIMAL(22,4) NOT NULL	-- 上下數 - 下線
	);
	select * from @sRtnLst
	return	
*/
	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn
	DECLARE @sShowMonths INT = 3
    
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM RollsMary.dbo.mAgent a 
		WHERE(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			AND wType = 'AGENT' AND wStatus = 'A'
	END
	-- Get YearMth
	DECLARE @sYear CHAR(4), @sMonth CHAR(2),
			@sFromYearMth CHAR(6)
	SELECT @sYear = MAX(wYear), @sMonth = MAX(wMonth) FROM RollsMary.dbo.mSettlePeriod sp WHERE GETDATE() BETWEEN sp.wStartDateTime AND sp.wEndDateTime

	-- testing purpose
	IF @@SERVERNAME = 'V2-DB01'
	BEGIN
		SET @sYear = '2014'
		SET @sMonth = '06'
	END
	SET @sFromYearMth = SUBSTRING(CONVERT(NVARCHAR, (DATEADD(MONTH, (@sShowMonths - 1)*-1, CONVERT(DATE, @sYear+@sMonth + '01'))), 112), 1, 6)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sFromYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sFromYearMth + '01';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--get 下線
	SELECT * INTO #subAgentCodeInRolling FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYear + @sMonth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

	
	--SELECT * FROM #subAgentCodeInRolling; return
	--------------------------------------------------------------------------------------------------------------------------------
			;WITH cteAllRollTran AS
			(
				SELECT RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
			),
			ctePitTranCapitalAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Capital'
						AND ptc.RecStatus = 'A'
						GROUP BY ptc.PitTranRID
		    ),
			ctePitTranLevelAmt AS (
						SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
						FROM  dbo.PitTranCapital  ptc 
						WHERE ptc.RecType='Leave'
						AND ptc.RecStatus = 'A'
						GROUP BY ptc.PitTranRID
	         )
			SELECT s.wYear, s.wMonth, ISNULL(pt.CurrCode, 'HKD') AS wCurrCode,
				CAST(SUM(CASE WHEN rt.wAgentCodeIn = @sAgentCodeIn THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) ELSE 0 END) AS NUMERIC(22,4)) AS wWinLoss,
				CAST(SUM(CASE WHEN rt.wAgentCodeIn <> @sAgentCodeIn THEN (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) ELSE 0 END) AS NUMERIC(22,4)) AS wWinLoss_DnLvl
			FROM PitTran pt
			LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
			LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		   	--LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			INNER JOIN cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo = pt.RollTranNo
			INNER JOIN RollsMary.dbo.mSettlePeriod s ON rt.wPeriodCodeIn = s.wPeriodCodeIn 
			INNER JOIN
        		#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
			WHERE
				pt.RecStatus <> 'D'
				AND 
					pt.CheckOutDT IS NOT NULL
				AND 
					ISNULL(rt.wShowType,'') IN ('','BX','E')
				AND
					s.wYear+ s.wMonth >= @sFromYearMth
				AND
					DATEDIFF(MONTH, CONVERT(DATE, s.wYear+ s.wMonth + '01'), CONVERT(DATE, @sYear+@sMonth + '01')) +1  > 0
					GROUP BY s.wYear, s.wMonth, pt.CurrCode

END



GO
