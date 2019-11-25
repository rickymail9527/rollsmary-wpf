SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec [spq].[GetRollTranInTouchLst] 
	exec [spq].[GetRollTranInTouchLst] 25
	exec [spq].[GetRollTranInTouchLst] 0,3500030006
	select top 50 * from eRollTran order by windatetime desc
	select * from eVIPRollTranInTouch where wRollTranNo = 25000000010030
*/
CREATE PROCEDURE [spq].[GetRollTranInTouchLst]
(
	@pCompno INT = 0,
	@pAgentCodeIn VARCHAR(14) = null,
	@pFromDate DATETIME2 = null,
	@pToDate DATETIME2 = null,
	@pStatus VARCHAR(1) = null
)
AS
BEGIN
	SET NOCOUNT ON;

	
	DECLARE @sTodayDT AS DATETIME2 = GETDATE(),
			@sMonthStart AS DATETIME2,
			@sMonthEnd AS DATETIME2,
			@sSettlePeriodCompNo AS INT = 0,
			@sCounter AS int = 0;

	SET @sSettlePeriodCompNo = CASE WHEN @pCompno = 0 THEN 95 ELSE @pCompno END;

	SELECT @sCounter = COUNT(*) FROM dbo.mSettlePeriod WHERE wYear = DATEPART(yyyy, GETDATE()) AND wMonth = FORMAT(GETDATE(),'MM') AND (@sSettlePeriodCompNo = 0 OR wCompNo = @sSettlePeriodCompNo);

	IF(@sCounter = 0 )
	BEGIN
		SET @sSettlePeriodCompNo = 95;
	END
    

	--SELECT @sMonthStart = wStartDateTime, @sMonthEnd = wEndDateTime 
	--FROM dbo.mSettlePeriod WHERE wYear = DATEPART(yyyy, GETDATE()) AND wMonth = FORMAT(GETDATE(),'MM') AND (@sSettlePeriodCompNo = 0 OR wCompNo = @sSettlePeriodCompNo);

	--SELECT * FROM dbo.mSettlePeriod WHERE wYear = 2018 AND wMonth = '08'
	--SELECT DATEPART(yyyy, GETDATE()), FORMAT(GETDATE(),'MM'), @sSettlePeriodCompNo
	--SELECT @sMonthStart, @sMonthEnd;

	;WITH cteRollTran AS (
	--	SELECT * FROM dbo.eRollTran t WHERE wInDateTime BETWEEN @sMonthStart AND @sMonthEnd and t.wStatus = 'O' 
		SELECT * FROM dbo.eRollTran t WHERE t.wStatus = 'O' 
			UNION ALL
        SELECT * FROM dbo.eRollTran t WHERE CONVERT(DATE,wOutDateTime) = CONVERT(DATE,GETDATE()) and t.wStatus = 'C' 
	),
	cteRollTranInTouchFilter AS (
		select wRollTranNo ,MAX(wseq) AS wseq
        from dbo.eVIPRollTranInTouch --WHERE wRollTranNo = 10000000010114
		GROUP BY wRollTranNo
	),
	cteRollTranInTouch AS (
		SELECT intouch.* FROM eVIPRollTranInTouch intouch INNER JOIN cteRollTranInTouchFilter intouchfilter ON intouch.wRollTranNo = intouchfilter.wRollTranNo AND intouch.wSeq = intouchfilter.wSeq
	)
	SELECT
		t.wTranNo,
		mlu_Location.wCode AS wLocationCode,
		mlu_Location.wTitle AS wLocationTitle,
		t.wCompno,
		mc.wCName AS wCompCName,
		t.wAgentCodeIn,
		ag.wAgentCode_Display,
		ag.wCName AS wAgentCName,
		(SELECT wAgentType FROM fnGetAgentIdentity(ag.wAgentCodeIn)) AS wAgentIdentityType, --戶口身份
		mlu.wTitle AS wAgentIdentityTitle,
		(CASE t.wShowType 
			WHEN '' THEN 'A' 
			WHEN 'BX' THEN 'A' 
			WHEN 'E' THEN 'A' 
			WHEN 'B' THEN 'B' 
			WHEN 'BG' THEN 'B' 
			WHEN 'BE' THEN 'B' 
			ELSE
				(CASE WHEN opt.RowID IS NULL THEN N'' ELSE N'營運' end) 
			end
		 ) AS wProduct,  --Product
		t.wCurrCode, --貨幣
		t.wRollingKey, --本金
		t.wWinLoss, --殺數
		t.wInDateTime,
		ISNULL(intouch.wStatus,'N') AS wInTouchStatus
	FROM 
			cteRollTran t 
			INNER JOIN dbo.mAgent ag ON t.wAgentCodeIn = ag.wAgentCodeIn
			--INNER JOIN dbo.mAgentFollow maf ON ag.wAgentCodeIn = maf.wAgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = ''
			--INNER JOIN dbo.mDepartment d ON maf.wDeptRid = d.RowID AND d.wDeptCode_CRM = 'VIP'
			LEFT JOIN cteRollTranInTouch intouch ON t.wTranNo = intouch.wRollTranNo
			LEFT JOIN [Rollsmary].[opt].[eOPTranDtlSection] opt ON t.wRefNoOperate = opt.wRefNo
			LEFT JOIN mLookUp mlu ON ag.wAccountType = mlu.wCode AND mlu.wType = 'AGENT_ACCT_TYPE'
			INNER JOIN dbo.mCompany mc ON mc.wCompNo = t.wCompNo 
			INNER JOIN dbo.mLookUp mlu_Location ON mlu_Location.wType = 'COUNTRY' AND mc.wLocation = mlu_Location.wCode
	WHERE 
		(@pCompno = 0 OR t.wCompNo = @pCompno ) AND
		(@pAgentCodeIn IS NULL OR t.wAgentCodeIn = @pAgentCodeIn ) AND
		(@pFromDate IS NULL OR CAST(t.wInDateTime AS DATE) >= CAST(@pFromDate AS date) ) AND
		(@pToDate IS NULL OR CAST(t.wInDateTime AS DATE) <= CAST(@pToDate AS date) ) AND

		(@pStatus IS NULL OR intouch.wStatus = @pStatus )
		AND intouch.wStatus != 'N'
	ORDER BY t.wCompNo, t.wInDateTime

	
	--SELECT * FROM fnGetAgentIdentity(1000010180)
	--SELECT * FROM dbo.mAgent
	--SELECT TOP 50 * FROM dbo.eRollTran WHERE wStatus = 'O'
	--SELECT DISTINCT ert.wShowType FROM dbo.eRollTran AS ert

	--SELECT * FROM opt.eOPTranDtlSection
	--SELECT * FROM eVIPRollTranInTouch

	--SELECT * FROM dbo.mLookUp WHERE wtype  LIKE 'TOUCH_STATUS'
	
	--SELECT * FROM dbo.mLookUp WHERE wTitle = 'TOUCHED'
	--select * from mcompany

END
GO
