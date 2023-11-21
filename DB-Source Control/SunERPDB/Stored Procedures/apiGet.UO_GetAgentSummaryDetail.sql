SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[UO_GetAgentSummaryDetail]
(	
	/*
	Uo Apps 2015, 
	1.2   Get Agent Rolling Detail
	1.3   Get Agent Win Loss Detail
	列出本戶/下線的轉碼/上下數明細
	*/
	-- exec [apiGet].[UO_GetAgentSummaryDetail] '4000029818', 'HKD', 'ROLL', 'N'
	-- exec [apiGet].[UO_GetAgentSummaryDetail] '1000010180', 'HKD', 'ROLL', 'N','201510'
	-- exec [apiGet].[UO_GetAgentSummaryDetail] '1000010180', 'HKD', 'WIN', 'N','201410'
	-- exec [apiGet].[UO_GetAgentSummaryDetail] '4000029818', 'HKD', 'WIN', 'N'

	@pAgentCodeIn	VARCHAR(14),				-- 戶口 (必填)
	@pCurrCode		VARCHAR(3) = '',			-- 貨幣  HKD, CNY, PHP, AUD, KRW, ''顯示全部
	@pShowType		VARCHAR(10),				-- WINLOSS:上下數, ROLL:轉碼
	@pShowSubLevel	CHAR(1) = 'N',				-- N: 單一, Y:下線(不包括自己)
	@pYearMth		VARCHAR(6)=''				-- YYYY MM, @pYearMth='' = 當月
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	/*
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn		VARCHAR(14),						-- 戶口CodeIn
		wAgentCode			NVARCHAR(20),						-- 戶口
		wAgentCName			NVARCHAR(50),						-- 戶口 中文名
		wCurrCode			VARCHAR(3),							-- 貨幣
		wCurrCName			NVARCHAR(50),						-- 貨幣 中文名
		wCurrCode_TT		VARCHAR(50),						-- CurrCode Translate Type
		wDate				DATE,								-- 日期
		wTranNo				VARCHAR(14),						-- 轉碼單編號
        wAmt				NUMERIC(18,4) default 0				-- 金額
	);
	select * from @sRtnLst
	return
	--*/

    DECLARE
    	@sAgentCodeIn varchar(14)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @pYear varchar(4),@pMonth varchar(2)
	DECLARE @sSameAgentCodeIn varchar(14) = ''
	Declare @sCutOffDate Datetime

	-- User Assigned YYYYMM
	If @pYearMth !=''
	begin
		Set @sCutOffDate = convert(datetime, @pYearMth+'01', 112)
	end
	ELSE
	BEGIN
		-- Get Current Date of Shift
		SET @sCutOffDate = CONVERT(DATE, GETDATE())
	END

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	
	--######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201405';
	--	set @pYear = '2014'
	--	set @pMonth = '05'
	--END

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 SET @sAgentCodeIn = @pAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
    -- GET 下線戶口 / 本戶
	IF (@pShowSubLevel = 'N')
	BEGIN
		SET @sSameAgentCodeIn = @sAgentCodeIn
	END
 
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	SELECT * INTO #subAgentCodeInRolling FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', @sSameAgentCodeIn, @sAgentCodeIn, 0, 'N')
	--SELECT * FROM dbo.fnGetLevelListWithFilter(NULL, '201507', 'N', 'Y', '1000010180', '1000010180', 0, 'N')
	--SELECT * FROM dbo.fnGetLevelListWithFilter(NULL, '201507', 'N', 'Y', '', '1000010180', 0, 'N')
	--SELECT * from #subAgentCodeInRolling
    --------------------------------------------------------------------------------------------------------------------------------
	CREATE NONCLUSTERED INDEX IDX_SUBAGENTCODELIST ON  #subAgentCodeInRolling (wAgentCodeIn)
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYearMth + '01';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- Return Rolling
	IF (@pShowType = 'ROLL')
	BEGIN
		;WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK) 
		), cteAllRollTranDtl AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRolling, wPeriodCodeIn FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRolling, wPeriodCodeIn  FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK) 
		), cteRoll AS (
    	SELECT 
			rt.wAgentCodeIn,
			rt.wTranNo,
			MAX(rtd.wCurrCode) AS wCurrCode,
			MAX(rt.wDate) AS wDate,
			SUM(rtd.wRolling) AS wRoll
    	FROM
        	RollsMary.dbo.mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	cteAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		WHERE 
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND
			(
			 (@pShowSubLevel = 'Y' AND rtd.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rtd.wAgentCodeIn = @sAgentCodeIn)
			)
		AND
			(@pCurrCode = '' OR @pCurrCode = rtd.wCurrCode)
		AND 
			ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
		GROUP BY
			rt.wAgentCodeIn, rt.wTranNo
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   r.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, r.wRoll AS wAmt, r.wTranNo AS wTranNo, r.wDate AS wDate
		FROM
			cteRoll r
		INNER JOIN
			RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn = r.wAgentCodeIn
		INNER JOIN
			RollsMary.dbo.mLookUp l WITH (NOLOCK) ON r.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		WHERE 
			r.wRoll<>0
		ORDER BY 
			r.wDate DESC
 
	END
	-- return WinLoss 
	ELSE IF (@pShowType = 'WIN')
	BEGIN
		
				
		;WITH cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wDate, wShowType, wPeriodCodeIn, wCurrCode FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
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
        ),
		    cteWinLoss AS (
		SELECT 		
			cr.AgentCodeIn AS wAgentCodeIn,
			rt.wTranNo,
			MAX(ISNULL(pt.CurrCode, 'HKD')) AS wCurrCode,
			--MAX(l.wTitle) AS wCurrCName,
			MAX(rt.wDate) AS wDate,
			SUM(ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc1.CapitalAmt,0)) AS wWinLoss
		FROM 
			Customer AS cust WITH (NOLOCK)
		INNER JOIN
		    CustomerRelate cr ON cust.RowID = cr.CustomerRID
		INNER JOIN
		    PitTranCust ptc ON cust.RowID = ptc.ReferRID
		INNER JOIN 
			PitTran pt WITH (NOLOCK)  ON ptc.PitTranRID = pt.RowID 
		--LEFT JOIN 
			-- dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN
		    ctePitTranCapitalAmt ptc1 ON ptc1.PitTranRID = pt.RowID
		LEFT JOIN
		    ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		--INNER JOIN 
		--	eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn		
		INNER JOIN 
			cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = pt.RollTranNo  --rd.wTranNo
		--INNER JOIN 
		--	mSettlePeriod s WITH (NOLOCK) on s.wCompNo =winloss.wCompNo and winloss.wDate between s.wStartDate and s.wEndDate		--rt.wPeriodCodeIn =s.wPeriodCodeIn 
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod s WITH (NOLOCK) ON s.wPeriodCodeIn =rt.wPeriodCodeIn 
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn
		--INNER JOIN
			--mLookUp l ON rd.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
		WHERE 
			--AND 
			--	wRealEndTime IS NOT NULL		
			(
			 (@pShowSubLevel = 'Y' AND rt.wAgentCodeIn <> @sAgentCodeIn) OR 
			 (@pShowSubLevel = 'N' AND rt.wAgentCodeIn = @sAgentCodeIn)
			)
			AND
				(@pCurrCode = '' OR @pCurrCode = rt.wCurrCode)
			AND 
				ISNULL(rt.wShowType,'') IN ('','BX','B','BG','E','BE')
			AND 
				s.wYear +s.wMonth = @sYearMth
			AND pt.RecStatus <>'D'
		GROUP BY 
			cr.AgentCodeIn, rt.wTranNo
		)
		SELECT m.wAgentCode AS wAgentCode, m.wAgentCodeIn AS wAgentCodeIn, m.wCName AS wAgentCName,
			   w.wCurrCode AS wCurrCode,'TT_CURRENCY' AS wCurrCode_TT, l.wTitle AS wCurrCName, 
			   w.wWinLoss AS wAmt, w.wTranNo AS wTranNo, w.wDate AS wDate
		FROM
			cteWinLoss w
		INNER JOIN
			RollsMary.dbo.mAgent m ON m.wAgentCodeIn = w.wAgentCodeIn
		INNER JOIN
			RollsMary.dbo.mLookUp l ON w.wCurrCode = l.wCode AND l.wType = 'ACCT_CURR_CODE'
	END

	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#stemp_PitTranRollTotal') IS NOT NULL
		DROP TABLE #stemp_PitTranRollTotal
		

END



GO
