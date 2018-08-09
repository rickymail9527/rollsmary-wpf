SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSummaryInHKD]
(	
	/*
	SUN Apps 2016, 
	1.13   Get Agent Summary In HKD
	列出戶口概況-折算成HKD
	 exec [apiGet].[SUN_GetAgentSummaryInHKD] '1000010180'
	 exec [apiGet].[SUN_GetAgentSummaryInHKD] '1000010180','201510'	
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6)=''
)
AS
BEGIN

	SET NOCOUNT ON

	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
		wSumCapital				NUMERIC(18,4) default 0,			-- 總股本
		wSumChip				NUMERIC(18,4) default 0,			-- 總存款
		wSumRoll				NUMERIC(22,4) default 0,			-- 總轉碼 (連下線)
		wSumWinLoss				NUMERIC(22,4) default 0,			-- 總上下數 (連下線)
		wExpense				NUMERIC(18,4) default 0				-- 本月消費
	);
	select * from @sRtnLst
	return
	*/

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
		wExpense				NUMERIC(18,4) default 0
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

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01')

	-- All RollTranDtl
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wRolling, wTranNo, wYear, wMonth, wSettleInstantTranNo 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wRolling, wTranNo, wYear, wMonth, wSettleInstantTranNo 
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd WITH (nolock)
	INNER JOIN #subAgentCodeInRolling s ON s.wAgentCodeIn = rtd.wAgentCodeIn
	WHERE rtd.wYear = @pYear AND rtd.wMonth = @pMonth
	
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT Distinct rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt WITH (nolock)
	INNER JOIN #sAllRollTranDtl rtd ON rtd.wTranNo = rt.wTranNo

	;WITH cteAllWinLossTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT wl.* INTO #sAllWinLossTran
	FROM cteAllWinLossTran wl WITH (nolock)
	INNER JOIN
        	#subAgentCodeInRolling al WITH (nolock) ON wl.wAgentCodeIn = al.wAgentCodeIn
	INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn = wl.wPeriodCodeIn 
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
		wRoll				numeric(18,4)		
	)
	CREATE table #sWinLoss (
		wAgentCodeIn		VARCHAR(14),
		wWinLoss			numeric(18,4)		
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
		LEFT JOIN			
			dbo.mAgentBal ab 
		ON a.wAgentCodeIn = ab.wAgentCodeIn
		LEFT JOIN
			#tmpCurrRate curr
		ON ab.wCurrCode = curr.wCurrCode
		WHERE 
			a.wAgentCodeIn = @sAgentCodeIn
		GROUP BY 
			a.wAgentCodeIn 			 

	--總轉碼
	------------------------------------------------------------------------
	insert into #sRolling (wAgentCodeIn, wRoll)
	   SELECT 			
			al.wLvlAgentCodeIn,
			sum(rtd.wRolling * curr.wFxRate_Mth)
    	--FROM
        ---	mSettlePeriod s WITH (NOLOCK) 
		FROM
        	#sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
        	#sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rtd.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN
			#tmpCurrRate curr ON rtd.wCurrCode = curr.wCurrCode
		WHERE 
        	--s.wYear = @pYear AND s.wMonth = @pMonth
			rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		GROUP BY			
			al.wLvlAgentCodeIn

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
	INSERT INTO #sWinLoss (wAgentCodeIn, wWinLoss) --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
	SELECT al.wLvlAgentCodeIn, SUM(IIF(curr.wFxRate_Mth IS NULL,abrm.wWinLossAPlayHKD + abrm.wWinLossBPlayHKD,(abrm.wWinLossAPlay + abrm.wWinLossBPlay) * curr.wFxRate_Mth))
	FROM dbo.mAgentBalRollingMonth abrm WITH(NOLOCK)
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
			INNER JOIN
				#tmpCurrRate curr with (nolock) on e.wCurCode = curr.wCurrCode
			WHERE 
				wAgentCodeIn = @pAgentCodeIn
				and m.wYear+m.wMonth=@sYearMth
			GROUP BY e.wAgentCodeIn 

	--Return Result Table
	------------------------------------------------------------------------------

	insert into  @sRtnList
				(wAgentCodeIn,wCurrCode,wSumCapital,wSumChip,wSumRoll,wSumWinLoss,wExpense)
		SELECT  
				c.wAgentCodeIn,
				'HKD' AS wCurrCode,
				ISNULL(c.wCapital,0),
				ISNULL(c.wChip,0),
				ISNULL(r.wRoll,0),
				ISNULL(wl.wWinLoss,0),
				ISNULL(e.wExpense,0)
		FROM 
			#sChip AS c
			LEFT JOIN #sRolling as r ON  c.wAgentCodeIn = r.wAgentCodeIn
			LEFT JOIN #sWinLoss AS wl ON c.wAgentCodeIn = wl.wAgentCodeIn
			LEFT JOIN #sExpense AS e ON c.wAgentCodeIn = e.wAgentCodeIn
	-- Return
	Select 
		wAgentCodeIn,wCurrCode,wSumCapital,wSumChip,wSumRoll,wSumWinLoss,wExpense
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
END




GO
