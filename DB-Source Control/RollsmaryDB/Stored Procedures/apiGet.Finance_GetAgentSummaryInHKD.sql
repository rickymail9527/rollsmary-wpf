SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentSummaryInHKD]
(	
	/*
		Finance App
		7.1 Get Agent Summary In HKD 戶口概況 [折算成HKD]

		 exec [apiGet].[Finance_GetAgentSummaryInHKD] '1000010180'
		 exec [apiGet].[Finance_GetAgentSummaryInHKD] '1000010110','202008','B','MACAU'	
		 exec [apiGet].[Finance_GetAgentSummaryInHKD] '1000010180','202010','B','INTERNATIONAL'	
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6)='',
	@pType    VARCHAR(3)='',
	@pAppType VARCHAR(20)=''

	--2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
	--2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
)
AS
BEGIN

	SET NOCOUNT ON
	--DECLARE @sThisTableName TABLE ( [wAgentCodeIn] varchar(14), [wCurrCode] varchar(3), [wSumCapital] decimal(18,4), [wSumChip] decimal(18,4), [wSumRoll] decimal(22,4), [wSumWinLoss] decimal(22,4), [wExpense] decimal(18,4), [wType] varchar(3) )
	--SELECT * FROM @sThisTableName
	--return

	--2021 Add AppType -kim
	CREATE TABLE #AllLocComp
	(
		wCompNo INT
	)
		
	IF UPPER(@pAppType) = 'MACAU' 
		INSERT INTO #AllLocComp SELECT DISTINCT wCompNo FROM mcompany WHERE wlocation = 'MACAU'
	ELSE
		INSERT INTO #AllLocComp SELECT DISTINCT wCompNo FROM mcompany WHERE wlocation <> 'MACAU'
	
	
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn			VARCHAR(14),						-- 戶口
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	- wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
	--	wSumCapital				NUMERIC(18,4) default 0,			-- 總股本
	--	wSumChip				NUMERIC(18,4) default 0,			-- 總存款
	--	wSumRoll				NUMERIC(22,4) default 0,			-- 總轉碼 (連下線)
	--	wSumWinLoss				NUMERIC(22,4) default 0,			-- 總上下數 (連下線)
	--	wExpense				NUMERIC(18,4) default 0	,			-- 本月消費
	--	wType                   VARCHAR(3)  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--);
	--select * from @sRtnLst
	--return
	

    DECLARE
    	@sAgentCodeIn varchar(14)

	declare @sRtnList as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),
		wCurrCode				VARCHAR(3),		
		wSumCapital				NUMERIC(18,4) default 0,			
		wSumChip				NUMERIC(18,4) default 0,			
		wSumRoll				NUMERIC(22,4) default 0,
		wSumWinLoss				NUMERIC(22,4) default 0,
		wExpense				NUMERIC(18,4) default 0,
		wType                   VARCHAR(3)  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	)

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)

	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn

	-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end

	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	
	set @pYear = convert(varchar(4),Year(@sCutOffDate))
	set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)

	
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	

	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WITH (NOLOCK)  WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
     END

	if isnull(@sAgentCode,'')=''		-- Return No Record
	begin
		SELECT * FROM @sRtnList		
		return 
	end

	--Get Currency Rate------------------------------------------------------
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
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', @pYearMth, '')

	---------------------------------------------------------------------------------------------------------------------
    -- 下線戶口 (不包直接授信)--------------------------------------------------------------------------------------------------------------------
    --SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetDirectCreditAccAgentList(@sAgentCodeIn,'N')
	DECLARE @sAgentShareLevelUse INT

    SET @sAgentShareLevelUse = (SELECT wShareLevel FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn)
	
	
	SELECT v.wAgentCodeIn, v.wLvlAgentCodeIn, a.wShareLevel 
	INTO #subAgentCodeInRolling
	FROM 
		mAgentLevel v
	INNER join 
		magent a ON a.wAgentCodeIn=v.wAgentCodeIn

	WHERE (v.wEffectYearMth <= @sYearMth And (v.wExpireYearMth='' OR v.wExpireYearMth>= @sYearMth))
		AND v.wLvlAgentCodeIn=@sAgentCodeIn And a.wShareLevel=@sAgentShareLevelUse
	--------------------------------------------------------------------------------------------------------------------------------

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @sYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- All RollTranDtl
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wRolling, wTranNo, wYear, wMonth, wSettleInstantTranNo 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wRolling, wTranNo, wYear, wMonth, wSettleInstantTranNo 
		from dbo.eRollTranDtl a WITH (nolock) 
		INNER JOIN #AllLocComp alc WITH (NOLOCK) ON a.wCompNo = alc.wCompNo --2021 Add AppType -kim
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN #subAgentCodeInRolling s ON s.wAgentCodeIn = rtd.wAgentCodeIn
	WHERE rtd.wYear = @pYear AND rtd.wMonth = @pMonth
	
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran a WITH (nolock)
		INNER JOIN #AllLocComp alc WITH (NOLOCK) ON a.wCompNo = alc.wCompNo --2021 Add AppType -kim
	)
	SELECT Distinct rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt WITH (nolock)
	INNER JOIN #sAllRollTranDtl rtd ON rtd.wTranNo = rt.wTranNo

	;WITH cteAllWinLossTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from dbo.eRollTran a WITH (nolock)
		INNER JOIN #AllLocComp alc WITH (NOLOCK) ON a.wCompNo = alc.wCompNo --2021 Add AppType -kim
	)
	SELECT wl.* INTO #sAllWinLossTran
	FROM cteAllWinLossTran wl WITH (nolock)
	INNER JOIN
        	#subAgentCodeInRolling al WITH (nolock) ON wl.wAgentCodeIn = al.wAgentCodeIn
	INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn = wl.wPeriodCodeIn 
	INNER JOIN #AllLocComp alc WITH (NOLOCK) ON m.wCompNo = alc.wCompNo --2021 Add AppType -kim
	WHERE ISNULL(wl.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 				
				m.wYear +m.wMonth = @sYearMth 
	--------------------------------------------------------------------------------------------------------------------------------
	CREATE table #sChip (
		wAgentCodeIn	VARCHAR(14),
		wChip	 		numeric(18,4),
		wCapital		NUMERIC(18,4)		
	)
	CREATE table #sRolling (
		wAgentCodeIn		VARCHAR(14),
		wRoll				numeric(18,4),
		wRollA				numeric(18,4), -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		wRollB				numeric(18,4),  -- 2018-05-28 OP#19300  
		wType               VARCHAR(3) 
	)
	CREATE table #sWinLoss (
		wAgentCodeIn		VARCHAR(14),
		wWinLoss			numeric(18,4),
		wWinLossA			numeric(18,4), -- 2018-05-28 OP#19300 
		wWinLossB			numeric(18,4)  -- 2018-05-28 OP#19300
	)		
	Create table #sExpense (
		wAgentCodeIn		VARCHAR(14),
		wExpense			numeric(18,4)
	)
		
	--總存款
	---------------------------------------------------------------------	
	--Get Total Deposit Of Agent in HKD
	insert into #sChip (wAgentCodeIn,wChip,wCapital)
	    SELECT 
			a.wAgentCodeIn,
			wChipBAmtHKD = SUM((ISNULL(ab.wStoreCashChip, 0) + ISNULL(wMthInterestAmt, 0) + ISNULL(wStoreChip, 0)) * ISNULL(curr.wFxRate,0)) ,
			wCapitalAmtHKD = SUM((ISNULL(wCapitalAmt, 0) + ISNULL(wForeignCapitalAmt, 0)) * ISNULL(curr.wFxRate,0)) 
		FROM 
			dbo.mAgent a
		--INNER JOIN #AllLocComp alc WITH (NOLOCK) ON a.wCompNo = alc.wCompNo   --2021 Add AppType -kim 
		LEFT JOIN			
			dbo.mAgentBal ab 
		ON a.wAgentCodeIn = ab.wAgentCodeIn
		AND ab.wLineGrp = ''
		LEFT JOIN
			#tmpCurrRate curr
		ON ab.wCurrCode = curr.wCurrCode
		WHERE 
			a.wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			a.wAgentCodeIn 			 

	
	--總轉碼
	------------------------------------------------------------------------
	insert into #sRolling (wAgentCodeIn, wRoll,wRollA,wRollB,wType)
	   SELECT al.wLvlAgentCodeIn,sum(rtd.wRolling * curr.wFxRate_Mth),
	   SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E') THEN (rtd.wRolling * curr.wFxRate_Mth) ELSE 0 END),  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type 
	   SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('B','BG','BE') THEN (rtd.wRolling * curr.wFxRate_Mth) ELSE 0 END), -- 2018-05-28 OP#19300  
		wType = CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') in ('B','BG','BE') THEN 'B' END
		FROM #sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN #sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN #subAgentCodeInRolling al ON rtd.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN #tmpCurrRate curr ON rtd.wCurrCode = curr.wCurrCode
		WHERE rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		GROUP BY al.wLvlAgentCodeIn,CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E') THEN 'A' WHEN ISNULL(rt.wShowType,'') in ('B','BG','BE') THEN 'B' END

	--總上下數
	-------------------------------------------------------------------------------------------
	/* --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
	insert into #sWinLoss (wAgentCodeIn, wWinLoss)
	SELECT 		
			al.wLvlAgentCodeIn,
			SUM(winloss.wWinloss * curr.wFxRate_Mth) AS wWinLossDnLvl
		FROM 
		--	dbo.mCustomer AS cust WITH (NOLOCK) 
		--INNER JOIN 
			dbo.eCustWinLossTran winloss WITH (NOLOCK) --ON cust.RowID = winloss.wCustomerRid
		INNER JOIN 
			#sAllWinLossTran rt WITH (NOLOCK)  ON rt.wTranNo = winloss.wRollTranNo  -- rd.wTranNo
		INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn =rt.wPeriodCodeIn 
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
		INNER JOIN
			#tmpCurrRate curr ON winloss.wCurrCode = curr.wCurrCode
		WHERE winloss.wStatus = 'C'
			--AND 
			--	wRealEndTime IS NOT NULL 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 				
				m.wYear +m.wMonth = @sYearMth 
		GROUP BY 
			al.wLvlAgentCodeIn
	*/
	INSERT INTO #sWinLoss (wAgentCodeIn, wWinLoss,wWinLossA,wWinLossB) --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
	SELECT al.wLvlAgentCodeIn, SUM(IIF(curr.wFxRate_Mth IS NULL,abrm.wWinLossAPlayHKD + abrm.wWinLossBPlayHKD,(abrm.wWinLossAPlay + abrm.wWinLossBPlay) * curr.wFxRate_Mth)),
	       SUM(IIF(curr.wFxRate_Mth IS NULL,abrm.wWinLossAPlayHKD,abrm.wWinLossAPlay * curr.wFxRate_Mth)),    -- 2018-05-28 OP#19300  
		   SUM(IIF(curr.wFxRate_Mth IS NULL,abrm.wWinLossBPlayHKD,abrm.wWinLossBPlayHKD * curr.wFxRate_Mth))  -- 2018-05-28 OP#19300 
	FROM dbo.mAgentBalRollingMonth abrm WITH(NOLOCK)
	INNER JOIN #AllLocComp alc WITH (NOLOCK) ON abrm.wCompNo = alc.wCompNo  --2021 Add AppType -kim
	INNER JOIN #subAgentCodeInRolling al ON abrm.wAgentCodeIn = al.wAgentCodeIn
	LEFT JOIN #tmpCurrRate curr ON abrm.wCurrCode = curr.wCurrCode	
	WHERE abrm.wYearMth = @sYearMth
	GROUP BY al.wLvlAgentCodeIn


	--消費
	------------------------------------------------------------------------------
		insert into #sExpense (wAgentCodeIn, wExpense)
			SELECT 
				e.wAgentCodeIn,
				SUM(ISNULL(e.wAmount, 0) * curr.wFxRate)				 		
			FROM 
				eExpTran e with (nolock) 
			INNER JOIN 
				mSettlePeriod m with (nolock) on m.wPeriodCodeIn=e.wPeriodCodeIn
			INNER JOIN #AllLocComp alc WITH (NOLOCK) ON e.wCompNo = alc.wCompNo --2021 Add AppType -kim
			INNER JOIN
				#tmpCurrRate curr with (nolock) on e.wCurCode = curr.wCurrCode
			WHERE 
				wAgentCodeIn = @pAgentCodeIn
				and m.wYear+m.wMonth=@sYearMth
			GROUP BY e.wAgentCodeIn 

	--Return Result Table
	------------------------------------------------------------------------------
	insert into  @sRtnList
				(wAgentCodeIn,wCurrCode,wSumCapital,wSumChip,wSumRoll,wSumWinLoss,wExpense,wType)
		SELECT c.wAgentCodeIn,
				'HKD' AS wCurrCode,
				ISNULL(c.wCapital,0),
				ISNULL(c.wChip,0),
				SUM(ISNULL(r.wRoll,0)),
				ISNULL(wl.wWinLoss,0),
				ISNULL(e.wExpense,0),
				'All' AS wType
		FROM #sChip AS c
		LEFT JOIN #sRolling as r ON  c.wAgentCodeIn = r.wAgentCodeIn
		LEFT JOIN #sWinLoss AS wl ON c.wAgentCodeIn = wl.wAgentCodeIn 
		LEFT JOIN #sExpense AS e ON c.wAgentCodeIn = e.wAgentCodeIn
		WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''
		GROUP BY c.wAgentCodeIn, c.wCapital, c.wChip, wl.wWinLoss, e.wExpense
		UNION ALL  -- 2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		SELECT c.wAgentCodeIn,
				'HKD' AS wCurrCode,
				ISNULL(c.wCapital,0),
				ISNULL(c.wChip,0),
				ISNULL(r.wRollA,0),
				ISNULL(wl.wWinLossA,0),
				ISNULL(e.wExpense,0),
				'A' AS wType
		FROM #sChip AS c
		LEFT JOIN #sRolling as r ON  c.wAgentCodeIn = r.wAgentCodeIn
		LEFT JOIN #sWinLoss AS wl ON c.wAgentCodeIn = wl.wAgentCodeIn 
		LEFT JOIN #sExpense AS e ON c.wAgentCodeIn = e.wAgentCodeIn
		WHERE (ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '')) AND (r.wType = 'A'  --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		OR r.wType is null) --2021 Add AppType -kim
		UNION ALL  -- 2018-05-28 OP#19300 
		SELECT c.wAgentCodeIn,
				'HKD' AS wCurrCode,
				ISNULL(c.wCapital,0),
				ISNULL(c.wChip,0),
				ISNULL(r.wRollB,0),
				ISNULL(wl.wWinLossB,0),
				ISNULL(e.wExpense,0),
				'B' AS wType
		FROM #sChip AS c
		LEFT JOIN #sRolling as r ON  c.wAgentCodeIn = r.wAgentCodeIn
		LEFT JOIN #sWinLoss AS wl ON c.wAgentCodeIn = wl.wAgentCodeIn 
		LEFT JOIN #sExpense AS e ON c.wAgentCodeIn = e.wAgentCodeIn
		WHERE (ISNULL(@pType,'') = 'B' OR (@pType IS NOT NULL AND @pType = '')) AND (r.wType = 'B' --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)
		OR r.wType is null) --2021 Add AppType -kim
	-- Return
	Select 
		wAgentCodeIn,wCurrCode,wSumCapital,wSumChip,wSumRoll,wSumWinLoss,wExpense,wType
	from 
		@sRtnList
	--SELECT  
	--			i.wAgentCodeIn,
	--			i.wCapitalAmt,
	--			i.wMthInterestAmt,
	--			i.wCreditAmt,
	--			i.wCreditCapitalAmt,
	--			i.wMasterCasinoCreditAmt,
	--			i.wCreditAmtForeign,
	--			i.wCreditAmtYellow
	--FROM #sIOU i

		
	IF OBJECT_ID('tempdb..#sChip') IS NOT NULL
		DROP TABLE #sChip
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
		DROP TABLE 	#sRolling
	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL
		DROP TABLE #sWinLoss
	IF OBJECT_ID('tempdb..#sExpense') IS NOT NULL
		DROP TABLE #sExpense
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROp TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
	IF OBJECT_ID('tempdb..#sAllWinLossTran') IS NOT NULL
		DROP TABLE #sAllWinLossTran
	IF OBJECT_ID('tempdb..#AllLocComp') IS NOT NULL
		DROP TABLE #AllLocComp

		
END





GO
