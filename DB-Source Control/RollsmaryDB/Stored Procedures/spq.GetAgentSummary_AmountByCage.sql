SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_AmountByCage] 
(
	/*		
	   版面:  Api_For_UO/AgentInfo/AgentSummary.aspx  apiName=AgentSummary
	   --注 2019-05-29 有人修改過, 未上UAT, eIOUTran加wTranType='PO', 加的原因不清楚

	   2019-09-19 18:22:21 OP#33757 Fix BFDrinkAmount重複問題, 將積分相關的Join CompNo, 加上CageCodeIn(wExpAmount,  wExpAmoutIOU, wBFExpAmount, wBFDrinkAmout)   ***s***

		exec spq.GetAgentSummary_AmountByCage '1000057850', '2013', '02', '', 'Y'			-- A
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2013', '02', '', 'Y'			-- AA1
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2014', '04', '', 'Y','global'	-- AA1
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2015', '10', '', 'Y'			-- AA1
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2013', '02', '', 'Y'			-- AA1
		exec spq.GetAgentSummary_AmountByCage '1000048718', '2014', '06', '', 'Y'			-- AA9811
		exec spq.GetAgentSummary_AmountByCage '1000048718', '2016', '06', '', 'Y','global'	-- AA9811
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2014', '10', '', 'Y','global'	-- AA1
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2014', '10', '', 'Y'			-- AA1

		exec spq.GetAgentSummary_AmountByCage '1000048777', '2014', '10', '', 'N', 'macau'
		exec spq.GetAgentSummary_AmountByCage '1000010245', '2014', '10', '', 'N', 'macau', 'CNY'
		exec spq.GetAgentSummary_AmountByCage '1000010245', '2014', '10', '', 'N', 'manila', 'CNY'		

		-- Show 場面資料 for API
		exec spq.GetAgentSummary_AmountByCage '1000048718', '2014', '06', '', 'Y','MACAU','HKD', 'Y'	-- AA9811
		exec spq.GetAgentSummary_AmountByCage '1000010180', '2014', '10', '', 'Y','MACAU','HKD', 'Y' -- AA1	

		

	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pYear AS VARCHAR(4),
	@pMonth AS VARCHAR(2),
	@pCardCodeIn AS VARCHAR(14),
	@pShowCommDrink AS VARCHAR(1) = 'N',
	@pLocation AS NVARCHAR(15) = 'MACAU', -- 'global' = SHOW 環球概況
	@pCurrCode AS VARCHAR(3) ='HKD',
	@pShowPlaceInfo VARCHAR(1) = 'N'		  -- 顯示 場面資料 if 'Y' (for api use only) 
	)
AS
BEGIN
	SET NOCOUNT ON

	-- Jay: Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCompNo				int,
		wLocation			NVARCHAR(15),
		wLocationName		NVARCHAR(30),
		wCurrCode			VARCHAR(3),
        wCageCodeIn			VARCHAR(14),
        wAgentCodeIn		VARCHAR(14),
        wCompCName			NVARCHAR(30),
        wCageCName			NVARCHAR(30),
        wIOUAmount			NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount	NUMERIC (18,4) DEFAULT 0,
		wIOUPenalty			NUMERIC (18,4) DEFAULT 0,
        wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
        wRollingAmount		NUMERIC (22,4) DEFAULT 0,
        wExpAmount			NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO		NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount		NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount		NUMERIC (18,4) DEFAULT 0,
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		wCommAmount			NUMERIC (18,4) DEFAULT 0,
		wBonusPoints		NUMERIC (18,4) DEFAULT 0,
		wHoldChipAmt			NUMERIC (18,4) DEFAULT 0,
		wEntryStatus			NVARCHAR(30),
		wIntroducer			NVARCHAR(100),
		wLstEntryDate		DATETIME2,
		wMthEntryCount			INT,
		wLst30DayEntryCount INT,
		wCustChipBAmt		NUMERIC (18,4) DEFAULT 0,
		wBPlayDrinkAmount NUMERIC(18, 4) DEFAULT 0,
		wBPlayCommAmount NUMERIC(18, 4) DEFAULT 0
	);
	
	SELECT * FROM @sRtnLst
--	*/
	-- End ---------------------------------------
	Create table #LocCompList
    (	
		wRowId int identity(1,1) primary key,
        wCompNo int
    ); 

	CREATE TABLE #RtnList (
		RowID BIGINT,
		wCompNo INT,
		wLocation VARCHAR(15),
		wLocationName NVARCHAR(30),
		wCurrCode varchar(3),
		wCageCodeIn varchar(14),
		wAgentCodeIn VARCHAR(14),
		wCompCName NVARCHAR(30),
		wCageCName NVARCHAR(30),
		wIOUAmount NUMERIC(18, 4) DEFAULT 0,
		wIOUExpireAmount NUMERIC(18, 4) DEFAULT 0,
		wIOUPenalty NUMERIC(18, 4) DEFAULT 0,
		wIAmount NUMERIC(18, 4) DEFAULT 0,
		wBAmount NUMERIC(18, 4) DEFAULT 0,
		wRollingAmount NUMERIC(22, 4) DEFAULT 0,
		wExpAmount NUMERIC(18, 4) DEFAULT 0,
		wExpAmountUO NUMERIC(18, 4) DEFAULT 0,
		wBFExpAmount NUMERIC(18, 4) DEFAULT 0,
		wBFDrinkAmount NUMERIC(18, 4) DEFAULT 0,
		wDrinkShareAmount NUMERIC(18, 4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC(18, 4) DEFAULT 0,
		wBonusPoints NUMERIC(18, 4) DEFAULT 0,
		wCommAmount NUMERIC(18, 4) DEFAULT 0,
		wCustChipBAmt NUMERIC(18, 4) DEFAULT 0,
		wBPlayDrinkAmount NUMERIC(18, 4) DEFAULT 0,
		wBPlayCommAmount NUMERIC(18, 4) DEFAULT 0
		);

	Create table #CommList
    (	
		wRID bigint,
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wDnAgentCodeIn varchar(14),
    	wRollTypeCode varchar(10),
		wTableType varchar(10),
		wPlayType varchar(10),
		wChipCode varchar(10),
    	wCurr varchar(3),
		wCustType varchar(1),
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wCommRate NUMERIC(18,6) default 0,
    	wDrinkRate NUMERIC(18,6) default 0,
		wRollingOrg NUMERIC(22,4) default 0,		
    	wCommOrg NUMERIC(18,4) default 0,
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
		wRolling NUMERIC(22,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wDrinkGrp int,
    	wIsBonus varchar(1) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wBonusType varchar(10) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo varchar(14),
		wSettleCurrCode varchar(3) default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommDeductPriority smallint null,
		wIsLocalCapital char(1),		-- for oversea
		wShowType varchar(3),
    );  

	/*

	CREATE TABLE #CommList (
		wCompNo INT,
		wAgentCode NVARCHAR(20),
		wAgentCodeIn varchar(14),
		wComm NUMERIC(18, 4) DEFAULT 0,
		wBFDrinkShare NUMERIC(18, 4) DEFAULT 0,
		wBFDrinkNonShare NUMERIC(18, 4) DEFAULT 0,
		wDrinkShare NUMERIC(18, 4) DEFAULT 0,
		wDrinkNonShare NUMERIC(18, 4) DEFAULT 0,
		wExpense NUMERIC(18, 4) DEFAULT 0,
		wExpenseC NUMERIC(18, 4) DEFAULT 0
		);
	*/

	CREATE TABLE #BPlayDrinkList (
		wCompNo INT,
		wAgentCode NVARCHAR(20),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wDrink NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #BPlayCommList (
		wCompNo INT,
		wAgentCode NVARCHAR(20),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wComm NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #PlaceInfo (
		wCompNo INT,
		wAgentCodeIn VARCHAR(20),
		wEntryStatus NVARCHAR(30),
		wLstEntryDate DATETIME2(7),
		wMthEntryCount INT,
		wLst30DayEntryCount INT
	)

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	DECLARE @sLocaion NVARCHAR(15), @sLocationGrp varchar(15)
	IF (@pLocation = 'global')
	BEGIN
		SET @sLocaion = ''
		SET @sLocationGrp = ''
	END
	ELSE
	BEGIN
		SET @sLocaion = @pLocation
		SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation=@pLocation)
	END

	IF (@pLocation = '')
	BEGIN
		SET @pLocation = 'MACAU'
		SET @sLocaion = @pLocation
		SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation=@pLocation)
	END

	IF(@pCurrCode='')
	BEGIN
		SET @pCurrCode = 'HKD'
	END

	--SELECT * FROM @sRtnLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (wAgentCodeIn VARCHAR(14) PRIMARY KEY)

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N',
		@sIntroducer NVARCHAR(100) = '',
		@sHoldChipAmt NUMERIC(18, 4) = 0,
		@sBonusPoints NUMERIC(18, 4) = 0

	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @pShowCommDrink = 'N';
		SET @sSHRInterfaceOn = 'Y';

		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn
		FROM dbo.fnGetLevelListWithFilter(NULL, @pYear + @pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y') GROUP BY wAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT @pAgentCodeIn
	END

	----------------------------------------------------------------------------
	----------wBonusPoints
	SELECT @sBonusPoints = SUM(wPoints)
	FROM vwBonusPoints
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wYearMth = @pYear + @pMonth - 1

	----------------------------------------------------------------------------
	----------wHoldChipAmt
	CREATE TABLE #tmpHoldChipAmt (
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCurrCode varchar(3),
		wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		)

	INSERT INTO #tmpHoldChipAmt
	SELECT wAgentCodeIn,
		wCompNo,
		wCurrCode,
		Sum(wHoldChipAmt) AS wHoldChipAmt
	FROM mAgentBal
	WHERE wAgentCodeIn = @pAgentCodeIn
	AND	
		(@pLocation ='global' OR wCurrCode = @pCurrCode)
	GROUP BY wAgentCodeIn,
		wCompNo,wCurrCode

	SELECT @sHoldChipAmt = Sum(wHoldChipAmt)
	FROM #tmpHoldChipAmt

	----------------------------------------------------------------------------
	---------@sIntroducer
	SELECT @sIntroducer = isnull(ma2.wAgentCode, '') + isnull(ma2.wCName, '') + CASE WHEN ma3.wAgentCode IS NOT NULL THEN ',' END + isnull(ma3.wAgentCode, '') + isnull(ma3.wCName, '')
	FROM (
		SELECT wAgentCodeIn,
			wIntroducerCodeIn,
			wIntroducerCodeIn2
		FROM mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn
		) AS ma1
	LEFT JOIN mAgent ma2
		ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
	LEFT JOIN mAgent ma3
		ON ma1.wIntroducerCodeIn2 = ma3.wAgentCodeIn
	--------------------------------------------------------------------------------------
	-- All Roll Tran Data
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt 
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt  
		from dbo.eRollTran WITH (nolock)
	)
	Select rt.* Into #sAllRollTran
	From cteAllRollTran rt WITH (NOLOCK)
	INNER JOIN #sTmpLevelList a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn

	;With cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCompNo, wYear, wMonth  from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	INNER JOIN #sTmpLevelList a WITH (NOLOCK) ON rtd.wAgentCodeIn = a.wAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sShowIOU VARCHAR(1),
		@sShowIOU_DnLv VARCHAR(1),
		@sShowDeposit VARCHAR(1),
		@sShowDepositCard VARCHAR(1),
		@sShowCustomerDepositCard VARCHAR(1),
		@sShowRoll VARCHAR(1),
		@sShowRoll_DnLv VARCHAR(1)
	DECLARE @sShowExp VARCHAR(1),
		@sShowComm VARCHAR(1),
		@sShowDrink VARCHAR(1),
		@sYearMth VARCHAR(6)
	DECLARE @sPrvYearMth varchar(6),
		@sPrvMthEndExist NVARCHAR(1),
		@sLineGrp NVARCHAR(10)

	DECLARE @sCutOffDate DATETIME
	
	--
	SET @sYearMth = @pYear + @pMonth;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	
	--- In ('V','P','Q','F')		
	--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	SELECT @sLineGrp = g.wLineGrp
	From mAgent m 
			Left join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp,m.wViewGrp)
	WHERE wAgentCodeIn = @pAgentCodeIn And g.wLineGrp is not null

	IF (@sLineGrp IS NULL)
	BEGIN
		SET @sLineGrp = '';
	END

	-- If CardCodeIn is not empty, check which info can show
	SELECT @sShowIOU = 'Y',
		@sShowIOU_DnLv = 'Y',
		@sShowDeposit = 'Y',
		@sShowDepositCard = 'Y',
		@sShowRoll = 'Y',
		@sShowRoll_DnLv = 'Y',
		@sShowExp = 'Y',
		@sShowComm = 'Y',
		@sShowDrink = 'Y',
		@sShowCustomerDepositCard = 'Y';

	IF (@pCardCodeIn != '')
	BEGIN
		SELECT @sShowIOU = wShowIOU,
			@sShowIOU_DnLv = wShowIOU_DnLv,
			@sShowDeposit = wShowDeposit,
			@sShowDepositCard = wShowDepositCard,
			@sShowRoll = wShowRoll,
			@sShowRoll_DnLv = wShowRoll_DnLv,
			@sShowExp = wShowExp,
			@sShowComm = wShowComm,
			@sShowDrink = wShowDrink
		FROM mAgentCard
		WHERE wCardCodeIn = @pCardCodeIn
	END

	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	SET @sPrvYearMth = Convert(NVARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@sPrvYearMth, '01')
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;

	SET @sTable = 'eBPlayTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'eExpTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'))

		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
	     )
		SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		FROM cteAllSettleTran
		WHERE wYearMth = @sPrvYearMth
			AND wSettleLineGrp = @sLineGrp

		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V'
			SET @sPrvMthEndExist = 'Y'
	END

	-- Get Current Date of Shift
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	--------------------------------------------------------------------------------------------------------------------------------
	IF @pShowCommDrink = 'Y'
	BEGIN
		--EXEC dbo.spqGetMthEndInfo 10, @sYearMth, @pAgentCodeIn, '', 'H', 'N', 'N', 1, '', 0, 0, null, 1000000000, 0, ''
		Declare @sMaxTryCnt INT
		Declare @sTryCnt INT
		Declare @sCnt INT
		DECLARE @Delay2 DATETIME
		DECLARE @sHoldTimeInSec INT		
		DECLARE @sRollCnt INT

		;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wYearMth, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg 
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wYearMth, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg  
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		)
		SELECT tOP 1 @sRollCnt= count(*)
			FROM  
				cteAllSettleTranDtl_TryRun e WITH (NOLOCK)
			WHERE 
				e.wAgentCodeIn=@pAgentCodeIn 
					and e.wYearMth =@sYearMth
					and (e.wC_RollOrg<>0 or e.wS_RollOrg<>0 or e.wI_RollOrg<>0 or e.wCI_RollOrg<>0 OR e.wMI_RollOrg<>0)

		IF (@sRollCnt >0) BEGIN
			set @sMaxTryCnt =10
			set @sTryCnt =1
			set @sHoldTimeInSec =1
			--SELECT @Delay2 = dateadd(SECOND, 4, convert(DATETIME, 0))
		
			-- Wait for at least 4 sec. first
			--WAITFOR DELAY @Delay2

			SELECT @Delay2 = dateadd(SECOND, 1, convert(DATETIME, 0))
		
			-- Loop for waiting Sql's Always on 
			while @sTryCnt <= @sMaxTryCnt 
			begin
				;WITH cteAllSettleTranDtl_TryRun AS (
					SELECT RowID, wSettleCompNo, wAgentCodeIn, wYearMth, wTranType FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
					UNION ALL
					SELECT RowID, wSettleCompNo, wAgentCodeIn, wYearMth, wTranType FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
				)
				Select @sCnt=count(*) 
						from  
							cteAllSettleTranDtl_TryRun e with (nolock)
  						inner join 
							mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
						where 
							wAgentCodeIn=@pAgentCodeIn
							 and wYearMth =@sYearMth
							 and wTranType ='H' 
							 --and wTranType ='D' 
							 --and wAgentCodeIn=wDnAgentCodeIn
							 AND (@sLocationGrp = '' OR m.wLocationGrp = @sLocationGrp)
			
				if isnull(@sCnt, 0)=0
				begin
					set @sTryCnt =@sTryCnt + 1
					WAITFOR DELAY @Delay2
				end
				else
					break
			end

			;WITH cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wAgentCodeIn, wCurrCode, wCurrCodeLocal, wC_Comm, wS_Comm, wI_Comm, wCI_Comm,
				wC_DrinkOrg, wS_DrinkOrg, wI_DrinkOrg, wCI_DrinkOrg, wYearMth, wTranType, wDnAgentCodeIn
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wAgentCodeIn, wCurrCode, wCurrCodeLocal, wC_Comm, wS_Comm, wI_Comm, wCI_Comm,
				wC_DrinkOrg, wS_DrinkOrg, wI_DrinkOrg, wCI_DrinkOrg, wYearMth, wTranType, wDnAgentCodeIn 
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			)
			INSERT INTO #CommList (
				wCompNo,
				wAgentCodeIn,
				wCurr,
				wCurrCodeLocal,
				wCommOrg,
				wDrinkShare,
				wDrinkNonShare
			)
			SELECT     
				e.wSettleCompNo as wCompNo,
				e.wAgentCodeIn,
				e.wCurrCode,
				e.wCurrCodeLocal,
				sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wCommOrg,
				sum((case when m.wDrinkGrp=0 then wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg else 0 end)) as wDrinkShare,
				sum((case when m.wDrinkGrp=1 then wC_DrinkOrg+wS_DrinkOrg+wI_DrinkOrg+wCI_DrinkOrg else 0 end)) as wDrinkNonShare
			from 
				cteAllSettleTranDtl_TryRun e  with (nolock)
  			inner join 
				mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			where 
				wAgentCodeIn=@pAgentCodeIn 
				 and wYearMth =@sYearMth
				 and wTranType ='D' 
				 and wAgentCodeIn=wDnAgentCodeIn			 
				 AND (@sLocationGrp = '' OR m.wLocationGrp = @sLocationGrp)
			group by 
				e.wAgentCodeIn, e.wSettleCompNo, e.wCurrCode, e.wCurrCodeLocal 
		END

		--if isnull((Select count(*) from #CommList ),0)=0
		--begin
		--	Select * from @sRtnLst
		--	goto EndProcess 
		--end

		/*
		INSERT INTO #CommList (
			wRID,
			wCompNo,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wRollTypeCode,
			wTableType,
			wPlayType,
			wChipCode,
			wCurr,
			wCustType,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wCommRate,
			wDrinkRate,
			wRollingOrg,
			wCommOrg,
			wDrinkShareOrg,
			wDrinkNonShareOrg,
			wRolling,
			wComm,
			wDrinkShare,
			wDrinkNonShare,
			wDrinkGrp,
			wIsBonus, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
			wBonusType, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
			wCondition, -- KEEP
			wRollTranNo,
			wSettleCurrCode,
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommDeductPriority,
			wIsLocalCapital, -- for oversea
			wShowType
			)
		SELECT RowID,
			wCompNo,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wRollTypeCode,
			wTableType,
			wPlayType,
			wChipCode,
			wCurr,
			wCustType,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wCommRate,
			wDrinkRate,
			wRollingOrg,
			wCommOrg,
			wDrinkShareOrg,
			wDrinkNonShareOrg,
			wRolling,
			wComm,
			wDrinkShare,
			wDrinkNonShare,
			wDrinkGrp,
			wIsBonus, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
			wBonusType, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
			wCondition, -- KEEP
			wRollTranNo,
			wSettleCurrCode,
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,
			wCommDeductPriority,
			wIsLocalCapital, -- for oversea
			wShowType
		FROM eAgentCommDrinkDtl
		WHERE wAgentCodeIn = @pAgentCodeIn AND wYearMth = @sYearMth
		*/
		--SELECT * FROM #CommList return;

		/* B play drink */
		;WITH cteAllBplayTran AS (
		  SELECT RowID, wLastSeqNo FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wLastSeqNo FROM arch.vwBPlayTran AS vbpt WHERE @sUseArcheBPlayTran = 'Y'
		),
		cteAllBplayTranDtl AS (
		  SELECT RowID, wGameSite, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wGameSite, wBPlayTranRID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArcheBPlayTran = 'Y'
		),
		cteAllBPlayTranSettle AS (
		  SELECT RowID, wBPlayAgentCodeIn, wCapitalCurrCode, wCapitalDrink, wBPlayTranRID, wType, wSettleInstantTranNo, wRollTranYearMth 
		  FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT RowID, wBPlayAgentCodeIn, wCapitalCurrCode, wCapitalDrink, wBPlayTranRID, wType, wSettleInstantTranNo, wRollTranYearMth  
		  FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArcheBPlayTran = 'Y'
		)
		INSERT INTO #BPlayDrinkList
		(
		    wCompNo,
		    wAgentCode,
		    wAgentCodeIn,
			wCurrCode,
		    wDrink
		)
		SELECT CAST(ebtd.wGameSite AS int) AS wCompNo,
			   ag.wAgentCode,
			   wBPlayAgentCodeIn,
			   st.wCapitalCurrCode,
			   sum(st.wCapitalDrink) AS wBPlayDrink
		FROM cteAllBPlayTranSettle st
		INNER JOIN mAgent ag ON
			st.wBPlayAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN cteAllBplayTran ebt ON
			ebt.RowID = st.wBPlayTranRID
		INNER JOIN cteAllBplayTranDtl ebtd ON ebt.RowID = ebtd.wBPlayTranRID AND ebt.wLastSeqNo = ebtd.wSeqNo 
		WHERE st.wType = 'COMP' 
	    AND wBPlayAgentCodeIn = @pAgentCodeIn 
		AND wCapitalDrink > 0
		AND isnull(st.wSettleInstantTranNo,'')  = ''
		AND st.wRollTranYearMth = @sYearMth
		GROUP BY CAST(ebtd.wGameSite AS int), ag.wAgentCode, wBPlayAgentCodeIn, st.wCapitalCurrCode

		/* B play Commission */
		;WITH cteAllBplayTran AS (
		  SELECT RowID, wLastSeqNo FROM dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wLastSeqNo FROM arch.vwBPlayTran AS vbpt WHERE @sUseArcheBPlayTran = 'Y'
		),
		cteAllBplayTranDtl AS (
		  SELECT RowID, wGameSite, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wGameSite, wBPlayTranRID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArcheBPlayTran = 'Y'
		),
		cteAllBPlayTranSettle AS (
		  SELECT RowID, wBPlayAgentCodeIn, wSettleCurrCode, wSettleCommission, wBPlayTranRID, wType, wSettleInstantTranNo, wRollTranYearMth 
		  FROM dbo.eBPlayTranSettle AS ebpts
		  UNION ALL
		  SELECT RowID, wBPlayAgentCodeIn, wSettleCurrCode, wSettleCommission, wBPlayTranRID, wType, wSettleInstantTranNo, wRollTranYearMth  
		  FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArcheBPlayTran = 'Y'
		)
		INSERT INTO #BPlayCommList
		(
		    wCompNo,
		    wAgentCode,
		    wAgentCodeIn,
			wCurrCode,
		    wComm
		)
		SELECT CAST(ebtd.wGameSite AS int) AS wCompNo,
			   ag.wAgentCode,
			   wBPlayAgentCodeIn,
			   st.wSettleCurrCode,
			   sum(st.wSettleCommission) AS wBPlayCommission
		FROM cteAllBPlayTranSettle st
		INNER JOIN mAgent ag ON
			st.wBPlayAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN cteAllBplayTran ebt ON
			ebt.RowID = st.wBPlayTranRID
		INNER JOIN cteAllBplayTranDtl ebtd ON ebt.RowID = ebtd.wBPlayTranRID AND ebt.wLastSeqNo = ebtd.wSeqNo 
		WHERE st.wType = 'MTHCOMM'
		AND wBPlayAgentCodeIn = @pAgentCodeIn 
		AND isnull(st.wSettleInstantTranNo,'')  = ''
		AND st.wRollTranYearMth = @sYearMth
		GROUP BY CAST(ebtd.wGameSite AS int), ag.wAgentCode, wBPlayAgentCodeIn, st.wSettleCurrCode

	END

	--select * from #BPlayDrinkList;return;
	--select * from #BPlayCommList;return;
	--select * from #CommList;return;
	--------------------------------------------------------------------------------------------------------------------------------

	;WITH cteAllIOUTran AS (
		SELECT RowID, wCompNo, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime, wCurDateTime,
		wTranType, wStatus, wAgentCodeIn FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT RowID, wCompNo, wCurrCode, wAmount, wTotSetAmt, wCreditDay, wCheckOutDateTime, wCurDateTime,
		wTranType, wStatus, wAgentCodeIn FROM arch.vwIOUTran AS vit
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCurrCode, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCurDateTime,
		wTranType, wStatus, wAgentCodeIn, wType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCurrCode, wAmountHKD, wTotSetAmtHKD, wCreditDay, wCurDateTime,
		wTranType, wStatus, wAgentCodeIn, wType FROM arch.vwSpecialIOUTran AS vsit
	),
	TmpAllIOUTranDtl
	AS (
		SELECT e.wCompNo,
			--CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE e.wCurrCode END AS wCurrCode,
			 e.wCurrCode AS wCurrCode,
			sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount,
			sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0) ELSE 0 END)) AS wIOUExpireAmount
		FROM cteAllIOUTran e
		WHERE e.wTranType IN ('SO', 'IO', 'CIO','PO') --注 2019-05-29 有人修改過, 未上UAT, 加的原因不詳
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			AND e.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
		GROUP BY e.wCompNo,e.wCurrCode

		UNION ALL

		SELECT e.wCompNo,
			'HKD' AS wCurrCode,
			sum(isnull(e.wAmountHKD, 0) - isnull(e.wTotSetAmtHKD, 0)) AS wAmount,
			sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, e.wCurDateTime)) < @sCutOffDate THEN isnull(e.wAmountHKD, 0) - isnull(e.wTotSetAmtHKD, 0) ELSE 0 END)) AS wIOUExpireAmount
		FROM cteAllSpecialIOUTran e
		WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO')
			AND e.wType IN ('F', 'Y')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			AND e.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND @sSHRInterfaceOn = 'Y'
		GROUP BY e.wCompNo
		)
	, TmpAllIOUTran
	AS (
		SELECT e.wCompNo,
			e.wCurrCode,
			sum(isnull(e.wAmount, 0)) AS wAmount,
			sum(isnull(e.wIOUExpireAmount,0)) AS wIOUExpireAmount
		FROM TmpAllIOUTranDtl e
		GROUP BY e.wCompNo,e.wCurrCode
		)

	,comp 
	 (
		wCompNo,
		wLocation,
		wCName,
		wStatus,
		wSortSeq,
		wCurrCode,
		wCurrCodeAvailable
	)
	AS (
	SELECT wCompNo,
		wLocation,
		wCName,
		wStatus,
		wSortSeq,
		CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
		STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
	FROM mCompany mc

	UNION ALL

	SELECT wCompNo,
		wLocation,
		wCName,
		wStatus,
		wSortSeq,
		CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
		STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
	FROM comp
	WHERE wCurrCodeAvailable > ''
	),
	cteAllBFTran AS (
				    SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wInAmt, wOutAmt, wPeriodCodeIn_Process, wAgentCodeIn, wItemGrp, wActionType, wSettleTranNo, wExpirePeriod FROM dbo.eBFTran AS ebt
				    UNION ALL
				    SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wInAmt, wOutAmt, wPeriodCodeIn_Process, wAgentCodeIn, wItemGrp, wActionType, wSettleTranNo, wExpirePeriod FROM arch.vwBFTran AS vbt
				),
     cteAllBFTranSettle AS (
				    SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts
				    UNION ALL
				    SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts
				),
	cteAllChipTran AS (
		SELECT RowID, wCompNo, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wAgentCodeIn, wTranType, wStatus, wType
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wAgentCodeIn, wTranType, wStatus, wType 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	),
	cteAllExpTran AS (
		  SELECT wCompNo, wCageCodeIn, wCurCode, wExpGroup, wAmount, wPeriodCodeIn, wAgentCodeIn FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wCurCode, wExpGroup, wAmount, wPeriodCodeIn, wAgentCodeIn FROM arch.vwExpTran AS vet WITH (NOLOCK) WHERE @sUseArcheExpTran = 'Y'
	)
	INSERT INTO #RtnList
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID,
		comp.wCompNo,
		comp.wLocation,
		ml.wTitle AS wLocationName,
		comp.wCurrCode,
		cage.wCageCodeIn AS wCageCodeIn,
		@pAgentCodeIn AS wAgentCodeIn,
		comp.wCName AS wCompCName,
		cage.wCName AS wCageCName,
		iou.wAmount AS wIOUAmount,
		iou.wIOUExpireAmount AS wIOUExpireAmount,
		0 AS wIOUPenalty,
		chip.wIAmount AS wIAmount,
		chipb.wBAmount AS wBAmount,
		rolling.wAmount AS wRollingAmount,
		exp.wAmount AS wExpAmount,
		exp.wUOAmount AS wExpAmountUO,
		bfExp.wBFExpAmount AS wBFExpAmount,
		bfdrink.wBFDrinkAmount AS wBFDrinkAmount,
		dks.wDrink_Share AS wDrink_Share,
		dkns.wDrink_NonShare AS wDrink_NonShare,
		NULL AS wBonusPoints,
		comm.wComm AS wComm,
		custChipB.wCustChipBAmt AS wCustChipBAmt,
		bPlayDrink.wDrink AS wBPlayDrinkAmt,
		bPlayComm.wComm AS wBPlayCommAmt
	FROM comp comp
	INNER JOIN mCage cage
		ON comp.wCompNo = cage.wCompNo
	LEFT JOIN
		-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
		(
		SELECT wCompNo,
			wCurrCode,
			SUM(wAmount) AS wAmount,
			SUM(wIOUExpireAmount) AS wIOUExpireAmount
		FROM TmpAllIOUTran
		GROUP BY wCompNo,wCurrCode
		) AS iou
		ON iou.wCompNo = comp.wCompNo AND iou.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Deposit (I)
		/*  -- Remark by Lego 2015-04-27
		(
		SELECT wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE wCurrCode END AS wCurrCode,
			SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
		FROM eChipTran
		WHERE wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND (
				@sShowDeposit = 'Y'
				AND wType = 'I'
				)
		GROUP BY wCompNo,wCurrCode
		) AS chip
		ON chip.wCompNo = comp.wCompNo AND chip.wCurrCode = comp.wCurrCode
		*/
		(
		SELECT wCompNo, wCurrCode,
			SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
		FROM cteAllChipTran
		WHERE wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND (
				@sShowDeposit = 'Y'
				AND wType = 'I'
				)
		GROUP BY wCompNo,wCurrCode
		) AS chip
		ON chip.wCompNo = comp.wCompNo AND chip.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Deposit (B)
		(
		--Request By Jay Change to use mAgentBal
		--SELECT wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE wCurrCode END AS wCurrCode,
		--	SUM((CASE WHEN wTranType = 'CS' THEN 1 ELSE - 1 END) * (isnull(wCashChip, 0) + isnull(wNNChip, 0))) AS wBAmount
		--FROM eChipTran
		--WHERE wAgentCodeIn IN (
		--		SELECT wAgentCodeIn
		--		FROM #sTmpLevelList
		--		)
		--	AND (
		--		@sShowDepositCard = 'Y'
		--		AND wType = 'B'
		--		)
		--GROUP BY wCompNo,wCurrCode
		--SELECT mab.wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE wCurrCode END AS wCurrCode,
		SELECT mab.wCompNo,wCurrCode AS wCurrCode,
		SUM(mab.wStoreCashChip)  as wBAmount
		 FROM dbo.mAgentBal mab
		 WHERE wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND (
				@sShowDepositCard = 'Y'
				)
		GROUP BY wCompNo,wCurrCode
		) AS chipb
		ON chipb.wCompNo = comp.wCompNo AND chipb.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Rolling
		(
		SELECT tmp.wCompNo,tmp.wCurrCode,wAmount = SUM(wAmount) FROM (SELECT rd.wCompNo,
			--CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE rd.wCurrCode END AS wCurrCode,
			--sum(CASE WHEN @pLocation = 'MACAU' THEN rd.wRolling * rd.wFxRate ELSE rd.wRolling END) AS wAmount
			t.wCurrCode AS wCurrCode,
			sum(rd.wRolling) AS wAmount
		FROM
        	#sAllRollTranDtl rd WITH (NOLOCK)
		INNER JOIN 
        	#sAllRollTran t WITH (NOLOCK) ON t.wTranNo = rd.wTranNo
        INNER JOIN
        	#sTmpLevelList a ON rd.wAgentCodeIn = a.wAgentCodeIn 
		WHERE 
        	rd.wYear = @pYear AND rd.wMonth = @pMonth
		AND 
        	@sShowRoll = 'Y'
		AND 
        	ISNULL(t.wShowType,'') in ('','BX','E')
		GROUP BY rd.wCompNo,t.wCurrCode) tmp  GROUP BY  wCompNo,wCurrCode
		) AS rolling
		ON rolling.wCompNo = comp.wCompNo AND rolling.wCurrCode = comp.wCurrCode
	LEFT JOIN
		-- Get Expense ('' - 食飛)
		(
		--SELECT tmp.wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE tmp.wCurCode END AS wCurrCode,
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode AS wCurrCode, --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
			SUM(CASE WHEN wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount,
			SUM(CASE WHEN wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
		FROM mSettlePeriod s
		INNER JOIN cteAllExpTran tmp ON tmp.wPeriodCodeIn = s.wPeriodCodeIn
        INNER JOIN #sTmpLevelList a ON tmp.wAgentCodeIn = a.wAgentCodeIn
		WHERE  
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND 
        	@sShowExp = 'Y'
		GROUP BY tmp.wCompNo,tmp.wCageCodeIn, tmp.wCurCode --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
		) AS exp
		ON exp.wCompNo = comp.wCompNo AND exp.wCageCodeIn = cage.wCageCodeIn AND  exp.wCurrCode = comp.wCurrCode  --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
	-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	LEFT JOIN (
		--SELECT tmp.wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE tmp.wCurrCode END AS wCurrCode,
		SELECT tmp.wCompNo,tmp.wCageCodeIn ,tmp.wCurrCode AS wCurrCode,  --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
			SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM mSettlePeriod s
		INNER JOIN cteAllBFTran tmp
			ON tmp.wPeriodCodeIn_Process = s.wPeriodCodeIn
		WHERE wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND wItemGrp = 'BFEXP'
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND NOT (
				tmp.wActionType = 'ADJ'
				AND s.wYear + s.wMonth = @pYear + @pMonth
				AND (isnull(tmp.wSettleTranNo, '') <> '')
				)
			--AND
			--	wExpGroup = 'BFEXP'
			AND @sShowExp = 'Y'
		GROUP BY tmp.wCompNo,tmp.wCageCodeIn,tmp.wCurrCode --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
		) AS bfExp
		ON bfExp.wCompNo = comp.wCompNo AND bfExp.wCageCodeIn = cage.wCageCodeIn AND bfExp.wCurrCode = comp.wCurrCode   --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
	-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	-- When @sPrvMthEndExist ='Y', 先顯示  -- So will not show when 未月結, 但又到左下一個月 (eg. 31號-5號)
	LEFT JOIN (
		--SELECT e.wCompNo,CASE WHEN @pLocation = 'MACAU' THEN 'HKD' ELSE e.wCurrCode END AS wCurrCode,
		SELECT e.wCompNo, e.wCageCodeIn,e.wCurrCode AS wCurrCode,   --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
			SUM(e.wInAmt - isnull(bfs.wSettleAmt, 0)) AS wBFDrinkAmount
		FROM mSettlePeriod s
		INNER JOIN cteAllBFTran e
			ON e.wPeriodCodeIn_Process = s.wPeriodCodeIn
		LEFT JOIN (
			SELECT b.wBFRID,
				e.wAgentCodeIn AS wAgentCodeIn,
				SUM(b.wAmount) AS wSettleAmt
			FROM cteAllBFTranSettle b
			INNER JOIN cteAllBFTran e
				ON e.RowID = b.wSettleRID
			INNER JOIN mSettlePeriod s
				ON s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			WHERE e.wItemGrp = 'DRINK'
				AND e.wActionType != ''
				AND e.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND s.wYear + s.wMonth <= @pYear + @pMonth
				-- Add this to filter all deduct which is create at current month monthend and instant settle,
				-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
				AND NOT (
					e.wActionType = 'ADJ'
					AND s.wYear + s.wMonth = @pYear + @pMonth
					AND (isnull(e.wSettleTranNo, '') <> '')
					)
			GROUP BY b.wBFRID,
				e.wAgentCodeIn
			) AS bfs
			ON bfs.wBFRID = e.RowID
				AND bfs.wAgentCodeIn = e.wAgentCodeIn
		WHERE wItemGrp = 'DRINK'
			AND wActionType = ''
			AND e.wAgentCodeIn IN (
				SELECT wAgentCodeIn
				FROM #sTmpLevelList
				)
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND (
				e.wExpirePeriod = ''
				OR e.wExpirePeriod >= @pYear + @pMonth
				)
			AND @sPrvMthEndExist = 'Y'
		GROUP BY e.wCompNo,e.wCageCodeIn, e.wCurrCode   --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
		) AS bfDrink
		ON bfDrink.wCompNo = comp.wCompNo AND bfDrink.wCageCodeIn = cage.wCageCodeIn AND bfDrink.wCurrCode = comp.wCurrCode   --2019-09-19 18:22:21  OP#33757  將積分相關的Join CompNo, 加上CageCodeIn
	-- Get Drink (Share)
	LEFT JOIN (
		SELECT wCompNo, wCurrCodeLocal, sum(wDrinkShare) AS wDrink_Share FROM #CommList
		GROUP BY wCompNo, wCurrCodeLocal
		--SELECT wCompNo,
		--	sum(wDrinkShare) AS wDrink_Share
		--FROM #CommList
		--GROUP BY wCompNo
		) AS dks
		ON dks.wCompNo = comp.wCompNo AND comp.wCurrCode = dks.wCurrCodeLocal
	-- Get Drink (Not Share)
	LEFT JOIN (
		SELECT wCompNo, wCurrCodeLocal, sum(wDrinkNonShare) AS wDrink_NonShare FROM #CommList
		GROUP BY wCompNo, wCurrCodeLocal
		--SELECT wCompNo,
		--	sum(wDrinkNonShare) AS wDrink_NonShare
		--FROM #CommList
		--GROUP BY wCompNo
		) AS dkns
		ON dkns.wCompNo = comp.wCompNo AND comp.wCurrCode = dkns.wCurrCodeLocal
	-- Get Comm
	LEFT JOIN (
		SELECT wCompNo, wCurr, sum(wCommOrg) AS wComm FROM #CommList
		GROUP BY wCompNo, wCurr
		--SELECT wCompNo,
		--	sum(wComm) AS wComm
		--FROM #CommList
		--GROUP BY wCompNo
		) AS comm
		ON comm.wCompNo = comp.wCompNo AND comp.wCurrCode = comm.wCurr
	-- Get BPlay Comm
	LEFT JOIN #BPlayDrinkList AS bPlayDrink
		ON bPlayDrink.wCompNo = comp.wCompNo AND bPlayDrink.wCurrCode = comp.wCurrCode
	-- Get BPlay Comm
	LEFT JOIN #BPlayCommList AS bPlayComm
		ON bPlayComm.wCompNo = comp.wCompNo AND bPlayComm.wCurrCode = comp.wCurrCode
	LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	LEFT JOIN
		-- Get Customer Deposit (TB)
		(
			SELECT mcb.wCompNo,
				wCurrCode AS wCurrCode,
				SUM(isnull(mcb.wTelBChip, 0)) AS wCustChipBAmt
			FROM dbo.mCustomerBal mcb
			INNER JOIN dbo.mCustomer mc
				ON mcb.wCustomerRID = mc.RowID
					AND mc.wStatus = 'A'
			WHERE mc.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND (@sShowCustomerDepositCard = 'Y')
			GROUP BY mcb.wCompNo,
				wCurrCode
		) AS custChipB
		ON custChipB.wCompNo = comp.wCompNo AND custChipB.wCurrCode = comp.wCurrCode
	WHERE comp.wStatus <> 'T'
		AND (
			@sLocaion = ''
			OR (wLocation = @sLocaion AND comp.wCurrCode = @pCurrCode)
			)
	ORDER BY comp.wSortSeq;

	--------------------------------------------------------------------------------------------------------------
	IF @pLocation != 'global'
	BEGIN
		INSERT INTO #RtnList
		SELECT 0,
			0 AS wCompNo,
			@pLocation AS wLocation,
			'' AS wLocationName,
			wCurrCode AS wCurrCode,
			0 AS wCageCodeIn,
			@pAgentCodeIn AS wAgentCodeIn,
			N'總計' AS wCompCName,
			N'總計' AS wCageCName,
			SUM(wIOUAmount) AS wIOUAmount,
			SUM(wIOUExpireAmount) AS wIOUExpireAmount,
			0 AS wIOUPenalty,
			SUM(wIAmount),
			SUM(wBAmount),
			SUM(wRollingAmount) AS wRollingAmount,
			SUM(wExpAmount) AS wExpAmount,
			SUM(wExpAmountUO) AS wExpAmountUO,
			SUM(wBFExpAmount) AS wBFExpAmount,
			SUM(wBFDrinkAmount) AS wBFDrinkAmount,
			SUM(wDrinkShareAmount) AS wDrinkShareAmount,
			SUM(wDrinkNonShareAmount) AS wDrinkNonShareAmount,
			@sBonusPoints AS wBonusPoints,
			SUM(wCommAmount) AS wCommAmount,
			SUM(wCustChipBAmt) AS wCustChipBAmt,
			SUM(wBPlayDrinkAmount) AS wBPlayDrinkAmount,
			SUM(wBPlayCommAmount) AS wBPlayCommAmount
		FROM #RtnList
		GROUP BY wCurrCode

		--------------------------------------------------------------------------------------------------------------
		IF @pShowPlaceInfo = 'Y'
		BEGIN
			------------------
			Declare @sFirstCompNo int
			Insert into #LocCompList
				Select wCompNo From mCompany c
					Where c.wStatus <> 'T' AND (@sLocationGrp = '' OR wLocationGrp = @sLocationGrp)
					Order by c.wSortSeq
			SET @sFirstCompNo = 0 -- RowID = 0 (Global)
--select @sFirstCompNo

			----------(入場狀態：首次集團／本月第4場／35天前到訪)
			;WITH CTEtmpCheckIn
				AS (
					SELECT er1.wAgentCodeIn,						
						er1.wCompNo,
						CASE WHEN er1.wTtlEntryStatus = 1 THEN N'首次集團' ELSE CASE WHEN er1.wYearMth = (@pYear + @pMonth) THEN N'本月第' + Convert(VARCHAR(10), er1.wEntryStatus) + N'場' ELSE Convert(NVARCHAR(10), er1.wOutDateTime) + N'天前到訪' END END AS wEntryStatus
					FROM (
						SELECT er1.wAgentCodeIn,
							er1.wCompNo,
							er1.wTtlEntryStatus,
							er2.wTtlEntryStatus AS wEntryStatus,
							CASE WHEN er2.wYearMth IS NOT NULL THEN er2.wYearMth ELSE er1.wYearMth END AS wYearMth,
							er1.wOutDateTime
						FROM (
							SELECT wAgentCodeIn,
								@sFirstCompNo as wCompNo,
								--wCompNo,
								Count(*) AS wTtlEntryStatus,
								Max(Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)) AS wYearMth,
								DateDiff(Day, Max(isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE()))), DATEADD(HOUR, 8, GETUTCDATE())) AS wOutDateTime
							FROM #sAllRollTran
							WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wShowType,'') in ('','BX','E')
									AND wCompNo In (Select wCompNo From #LocCompList)
							GROUP BY wAgentCodeIn
								--,wCompNo
							) AS er1
						LEFT JOIN (
							SELECT wAgentCodeIn,
								@sFirstCompNo as wCompNo,
								--wCompNo,
								Count(*) AS wTtlEntryStatus,
								Max(Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)) AS wYearMth
							FROM #sAllRollTran
							WHERE wAgentCodeIn = @pAgentCodeIn
								AND Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112) = (@pYear + @pMonth)
								AND ISNULL(wShowType,'') in ('','BX','E')
								AND wCompNo In (Select wCompNo From #LocCompList)
							GROUP BY wAgentCodeIn
								--,wCompNo
							) AS er2
							ON er1.wAgentCodeIn = er2.wAgentCodeIn
								--AND er1.wCompNo = er2.wCompNo
						) AS er1
					INNER JOIN (
						SELECT wAgentCodeIn,
							@sFirstCompNo as wCompNo,
							--wCompNo,
							Count(*) AS wTtlEntryStatus,
							Convert(VARCHAR(20), Count(*)) AS wEntryStatus,
							Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112) AS wYearMth
						FROM #sAllRollTran
						WHERE wAgentCodeIn = @pAgentCodeIn AND ISNULL(wShowType,'') in ('','BX','E')
								AND wCompNo In (Select wCompNo From #LocCompList)
						GROUP BY wAgentCodeIn,
							--wCompNo,
							Convert(VARCHAR(6), isnull(wOutDateTime, DATEADD(HOUR, 8, GETUTCDATE())), 112)
						) AS er2
						ON er1.wAgentCodeIn = er2.wAgentCodeIn
							--AND er1.wCompNo = er2.wCompNo
							AND er1.wYearMth = er2.wYearMth
					),
			cteLstRollEntryDate
				AS (
					SELECT --ert.wCompNo,
						@sFirstCompNo as wCompNo,
						wLstEntryDate = Max(ert.wInDateTime)
					FROM #sAllRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn AND ISNULL(ert.wShowType,'') in ('','BX','E')
							AND wCompNo In (Select wCompNo From #LocCompList)
					--GROUP BY ert.wCompNo
					),
			cteRollMthCount
				AS (
					SELECT --ert.wCompNo,
						@sFirstCompNo as wCompNo,
						wMthCount = COUNT(*)
					FROM #sAllRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND ert.wPeriodCodeIn LIKE '%' + @pYear + @pMonth + '%'
						AND ISNULL(ert.wShowType,'') in ('','BX','E')
						AND wCompNo In (Select wCompNo From #LocCompList)
					--GROUP BY ert.wCompNo
					),
			cteRollLst30DayCount
				AS (
					SELECT --ert.wCompNo,
						@sFirstCompNo as wCompNo,
						wLst30DayCount = COUNT(*)
					FROM #sAllRollTran ert
					WHERE ert.wAgentCodeIn = @pAgentCodeIn
						AND CONVERT(DATE, ert.wUpdDt) <= CONVERT(DATE, DATEADD(HOUR, 8, GETUTCDATE()))
						AND CONVERT(DATE, ert.wUpdDt) >= (DATEADD(DAY, - 30, (DATEADD(HOUR, 8, GETUTCDATE()))))
						AND ISNULL(ert.wShowType,'') in ('','BX','E')
						AND wCompNo In (Select wCompNo From #LocCompList)
					--GROUP BY ert.wCompNo
					)
			INSERT INTO #PlaceInfo
				SELECT wCompNo = rl.wCompNo, 
					wAgentCodeIn = rl.wAgentCodeIn, 
					wEntryStatus = ci.wEntryStatus,
					wLstEntryDate = clred.wLstEntryDate,
					wMthEntryCount = crmc.wMthCount,
					wLst30DayEntryCount = crldc.wLst30DayCount
				FROM
					#RtnList rl
					LEFT JOIN CTEtmpCheckIn ci
						ON rl.wAgentCodeIn = ci.wAgentCodeIn
							AND rl.wCompNo = ci.wCompNo
					LEFT JOIN cteLstRollEntryDate clred
						ON clred.wCompNo = rl.wCompNo
					LEFT JOIN cteRollMthCount crmc
						ON crmc.wCompNo = rl.wCompNo
					LEFT JOIN cteRollLst30DayCount crldc
						ON crldc.wCompNo = rl.wCompNo
		END
		------------------------------------------------


		SELECT rl.*,
			CASE WHEN rl.wCompNo = 0 THEN @sHoldChipAmt ELSE isnull(hca.wHoldChipAmt, 0) END AS wHoldChipAmt,
			p.wEntryStatus AS wEntryStatus,
			isnull(@sIntroducer, '') AS wIntroducer,
			p.wLstEntryDate as wLstEntryDate,
			ISNULL(p.wMthEntryCount, 0) as wMthEntryCount,
			ISNULL(p.wLst30DayEntryCount, 0) as wLst30DayEntryCount
		FROM #RtnList rl
		LEFT JOIN #tmpHoldChipAmt hca
			ON rl.wAgentCodeIn = hca.wAgentCodeIn
				AND rl.wCompNo = hca.wCompNo
		LEFT JOIN #PlaceInfo p
			ON --rl.wCompNo = p.wCompNo AND
				rl.wAgentCodeIn = p.wAgentCodeIn
		ORDER BY rl.RowId
			--SELECT * FROM @sRtnLst

	END
	ELSE
	BEGIN
		CREATE TABLE #tmpIOUPenalty (
			wLocation VARCHAR(15),
			wCurrCode varchar(3),
			wIOUPenalty NUMERIC(18, 4) DEFAULT 0
			)

		IF @sSHRInterfaceOn = 'Y'
		BEGIN
			WITH cteAllIOUPenalty AS (
				SELECT RowID, wCurrCode, wCurPenalty, wTotSettleAmt, wAgentCodeIn, wCompNo, wActionType, wDisable_Current,
				wDisable_Permanent, wStatus FROM dbo.eIOUPenalty AS eip
				-- UNION ALL
				-- SELECT RowID, wCurrCode, wCurPenalty, wTotSettleAmt, wAgentCodeIn, wCompNo, wActionType, wDisable_Current,
				-- wDisable_Permanent, wStatus FROM arch.vwIOUPenalty AS vip
			)
			INSERT INTO #tmpIOUPenalty
			SELECT mc.wLocation AS wLocation,ip.wCurrCode,
				wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
			FROM cteAllIOUPenalty ip
			INNER JOIN #sTmpLevelList v
				ON v.wAgentCodeIn = ip.wAgentCodeIn
			INNER JOIN mCompany mc
				ON ip.wCompNo = mc.wCompNo
			WHERE ip.wActionType = ''
				AND ip.wDisable_Current != 1
				AND ip.wDisable_Permanent != 1
				AND ip.wStatus = 'O'
			GROUP BY mc.wLocation,ip.wCurrCode
		END
		ELSE
		BEGIN
			WITH cteAllIOUPenalty AS (
				SELECT RowID, wCurrCode, wCurPenalty, wTotSettleAmt, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, 
				wStatus, wAgentCodeIn FROM dbo.eIOUPenalty AS eip
				-- UNION ALL
				-- SELECT RowID, wCurrCode, wCurPenalty, wTotSettleAmt, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, 
				-- wStatus, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
			)
			INSERT INTO #tmpIOUPenalty
			SELECT mc.wLocation AS wLocation,ip.wCurrCode,
				wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
			FROM cteAllIOUPenalty ip
			INNER JOIN mCompany mc
				ON ip.wCompNo = mc.wCompNo
			WHERE ip.wActionType = ''
				AND ip.wDisable_Current != 1
				AND ip.wDisable_Permanent != 1
				AND ip.wStatus = 'O'
				AND ip.wAgentCodeIn = @pAgentCodeIn
			GROUP BY mc.wLocation,ip.wCurrCode
		END
		SELECT ROW_NUMBER() OVER (
				ORDER BY rt.wLocation
				) AS RowID,
			0 AS wCompNo,
			rt.wLocation AS wLocation,
			wLocationName,
			rt.wCurrCode,
			'' AS wCageCodeIn,
			@pAgentCodeIn AS wAgentCodeIn,
			'' AS wCompCName,
			'' AS wCageCName,
			SUM(wIOUAmount) AS wIOUAmount,
			SUM(wIOUExpireAmount) AS wIOUExpireAmount,
			MAX(ISNULL(ip.wIOUPenalty, 0)) AS wIOUPenalty,
			SUM(wIAmount) AS wIAmount,
			SUM(wBAmount) AS wBAmount,
			SUM(wRollingAmount) AS wRollingAmount,
			SUM(wExpAmount) AS wExpAmount,
			SUM(wExpAmountUO) AS wExpAmountUO,
			SUM(wBFExpAmount) AS wBFExpAmount,
			SUM(wBFDrinkAmount) AS wBFDrinkAmount,
			SUM(wDrinkShareAmount) AS wDrinkShareAmount,
			SUM(wDrinkNonShareAmount) AS wDrinkNonShareAmount,
			SUM(wCommAmount) AS wCommAmount,
			NULL AS wBonusPoints,
			Convert(NUMERIC(18, 4), 0) AS wHoldChipAmt,
			null AS wEntryStatus,
			Convert(NVARCHAR(100), '') AS wIntroducer,
			wLstEntryDate = NULL,
			wMthEntryCount = 0,
			wLst30DayEntryCount = 0,
			SUM(wCustChipBAmt) AS wCustChipBAmt,
			sum(rt.wBPlayDrinkAmount) AS wBPlayDrinkAmount,
			sum(rt.wBPlayCommAmount) AS wBPlayCommAmount
		FROM #RtnList rt
		LEFT JOIN #tmpIOUPenalty ip
			ON rt.wLocation = ip.wLocation AND rt.wCurrCode = ip.wCurrCode
		GROUP BY rt.wLocation,
			wLocationName,
			rt.wCurrCode
			--SELECT * FROM @sRtnLst
	END

	IF OBJECT_ID('tempdb..#PlaceInfo') IS NOT NULL
		DROP TABLE #PlaceInfo

	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		DROP TABLE #tmpIOUPenalty

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList

	IF OBJECT_ID('tempdb..#BPlayDrinkList') IS NOT NULL
		DROP TABLE #BPlayDrinkList

	IF OBJECT_ID('tempdb..#BPlayCommList') IS NOT NULL
		DROP TABLE #BPlayCommList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
		DROP TABLE #tmpHoldChipAmt
END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON



GO
