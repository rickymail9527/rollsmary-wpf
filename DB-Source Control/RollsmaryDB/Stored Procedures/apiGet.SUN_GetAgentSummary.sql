SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSummary]
(	
	/*
	SUN Apps 2016, 
	1.2   Get Agent Summary
	列出戶口概況
	 exec [apiGet].[SUN_GetAgentSummary] '1000010180'
	 exec [apiGet].[SUN_GetAgentSummary] '1000010180','201510',''	
	 exec [test].[SUN_GetAgentSummary] '1000010180','201609'	
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6)='',
	@pType varchar(3)=''   --2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
	                         -- 2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)	
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN

	SET NOCOUNT ON

	DECLARE  @sRtnLst as TABLE
	(
    	wAgentCodeIn			VARCHAR(14),						-- 戶口
		wCurrCode				VARCHAR(3),							-- 貨幣
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
        wIOU					NUMERIC(18,4) default 0,			-- IOU
		wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU
        wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息
		wChipB					NUMERIC(18,4) default 0,			-- 存卡
		wChipI					NUMERIC(18,4) default 0,			-- 存單
		wMthInterestAmt			NUMERIC(18,4) default 0,			-- 月息單
		wCapitalAmt				NUMERIC(18,4) default 0,			-- 股本存款
		wRoll					NUMERIC(22,4) default 0,			-- 轉碼(自己)
		wRollDnLvl				NUMERIC(22,4) default 0,			-- 下線轉碼(不包括自己)	
		wWinLoss				NUMERIC(22,4) default 0,			-- 上下數(自己)
		wWinLossDnLvl			NUMERIC(22,4) default 0,			-- 下線上下數(不包括自己)	
		wHoldChipAmt			NUMERIC(18,4) default 0,			-- 凍結存款				
		wFreezeAmt				NUMERIC(18,4) default 0,			-- 凍結貸款(自己)				
		wRoll_Instant			NUMERIC(22,4) default 0,			-- 即出轉碼(自己)
		wRollDnLvl_Instant		NUMERIC(22,4) default 0,				-- 下線即出轉碼(不包括自己),
		wType					VARCHAR(3) --  2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	);

	--FOR DBML
	/*

	select * from @sRtnLst
	return
	*/

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	);

	
	CREATE TABLE #sRtnList 
	(
		wAgentCodeIn		varchar(14),
		wCurrCode				VARCHAR(3),							-- 貨幣
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
        wIOU					NUMERIC(18,4) ,			-- IOU
		wIOUOverdue				NUMERIC(18,4),			-- 過期IOU
        wIOUPenalty				NUMERIC(18,4),			-- 罰息
		wChipB					NUMERIC(18,4),			-- 存卡
		wChipI					NUMERIC(18,4),			-- 存單
		wMthInterestAmt			NUMERIC(18,4),			-- 月息單
		wCapitalAmt				NUMERIC(18,4),			-- 股本存款
		wRoll					NUMERIC(22,4),			-- 轉碼(自己)
		wRollDnLvl				NUMERIC(22,4),			-- 下線轉碼(不包括自己)	
		wWinLoss				NUMERIC(22,4),			-- 上下數(自己)
		wWinLossDnLvl			NUMERIC(22,4),			-- 下線上下數(不包括自己)	
		wHoldChipAmt			NUMERIC(18,4),			-- 凍結存款				
		wFreezeAmt				NUMERIC(18,4),			-- 凍結貸款(自己)				
		wRoll_Instant			NUMERIC(22,4),			-- 即出轉碼(自己)
		wRollDnLvl_Instant		NUMERIC(22,4),				-- 下線即出轉碼(不包括自己),
		wType					VARCHAR(3) --  2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	)
	/*
	CREATE TABLE #CommList 
    (	
		wCompNo int,    	
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
    );
	*/

	/*
	CREATE TABLE #sDrinkList 
    (	
		RowID int,
		wExpAmount NUMERIC(18,4) default 0,	
		wCardExpAmountInt NUMERIC(18,4) default 0,	
		wCardExpAmountExt NUMERIC(18,4) default 0,	
		wBFExpAmount	 NUMERIC(18,4) default 0,
		wBFDrinkAmount	 NUMERIC(18,4) default 0,
		wDrinkShareAmount	NUMERIC(18,4) default 0,
		wDrinkNonShareAmount NUMERIC(18,4) default 0,	
		wCommAmount	 NUMERIC(18,4) default 0,
		wBonusPoints NUMERIC(18,4) default 0,
		wCurrCode varchar(3),
		wCurrFDShareAmt NUMERIC(18,4) default 0,
		wNextFDShareAmt NUMERIC(18,4) default 0,
		wCurrFDNonShareAmt NUMERIC(18,4) default 0,
		wNextFDNonShareAmt NUMERIC(18,4) default 0,
		wNextFDShareNetAmt NUMERIC(18,4) default 0,
		wNextFDNonShareNetAmt NUMERIC(18,4) default 0,
		wCommNetAmt NUMERIC(18,4) default 0					
    );
	*/	
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYearMth varchar(6)
	Declare @sPrvYearMth varchar(6), @sPrvMthEndExist nvarchar(1), @sLineGrp nvarchar(10)
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
	declare @pCardCodeIn nvarchar(10),@pShowCommDrink VARCHAR(1)
	-- 4/5/2015 update MulitCurrency: 改 LocationGrp replace Location; 加wCurrCode filter
	----Set 不分Location 顯示全部Location 及用港幣顯示
	
	--SET @pLocation = ''
	--SET @pLocationGrp = ''
	set @pCardCodeIn  = ''
    set @pShowCommDrink  = 'N'
	-- GET AgentCodeIn
    SET @sAgentCodeIn = @pAgentCodeIn
--	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM mAgent WHERE (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode)  
--					AND wStatus='A' AND wType='AGENT'

--	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

-- Get avaiable curr lst from current active company
	INSERT INTO @sCurrLst Select DISTINCT item from dbo.fnSplit((SELECT stuff( (SELECT ','+ m.wCurrCodeAvailable 
               FROM dbo.mCompany m
               FOR XML PATH(''), TYPE).value('.', 'varchar(max)')
			,1,1,'')), ',') Order by item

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

	--2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
	SELECT @sYearMth = msp.wYear + msp.wMonth, @pYear = msp.wYear, @pMonth = msp.wMonth
	FROM dbo.mSettlePeriod msp WITH(NOLOCK)
	WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	--SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	
	--set @pYear = convert(varchar(4),Year(@sCutOffDate))
	--set @pMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	

	--######Testing purpose
	
	--SET @sYearMth = '201509';
	--set @pYear = '2015'
	--set @pMonth = '09'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WITH (NOLOCK)  WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	if isnull(@sAgentCode,'')=''		-- Return No Record
	begin
		SELECT * FROM @sRtnLst		
		return 
	end

	--print @sYearMth + ' ' + @pYear + ' ' + @pMonth

	Select @sLineGrp = g.wLineGrp 
		From mAgent m WITH (NOLOCK) 
		inner join 
			(select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where wAgentCodeIn = @sAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	end		
	
	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	Set @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)
	IF (@sYearMth <='201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN	
		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>0 THEN 'Y' ELSE 'N' END) From eSettleTran WITH (NOLOCK) 
			Where wYearMth=@sPrvYearMth And wSettleLineGrp = @sLineGrp
		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V' SET @sPrvMthEndExist = 'Y'
	END
	
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	--------------------------------------------------------------------------------------------------------------------------------
	/*
	Insert into #CommList
		EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @sAgentCodeIn, @sAgentCodeIn, 'Y', 'Y', 'Y', '', '';
		--EXEC dbo.spqGetAgentCommDrink 0, '201505', '1000010180', '1000010180', 'Y', 'Y', 'Y', '', '';
	*/

	/*
	------------------------------------------------------------------------
	declare @sLocationGrp varchar(15), @sCurrCode varchar(3)
	DECLARE cur1 CURSOR LOCAL FOR
		SELECT wLocationGrp , wCurrCode   
		FROM mCompany WITH (nolock) 
		WHERE wStatus='A' 
		GROUP BY wLocationGrp , wCurrCode 
	OPEN cur1
	FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		insert into #sDrinkList (RowID,	wExpAmount,	wCardExpAmountInt,	wCardExpAmountExt,	wBFExpAmount, wBFDrinkAmount,	
									wDrinkShareAmount,	wDrinkNonShareAmount,	wCommAmount, wBonusPoints)
				exec dbo.spqGetFoodDrinkBalByDrinkGrp @sAgentCodeIn, 0, @sYearMth, @sLocationGrp

			update s  set s.wCurrCode=@sCurrCode 
				from #sDrinkList s where isnull(wCurrCode,'') =''
		FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	END
	CLOSE cur1
	DEALLOCATE cur1	
	-- Share Point
	--select * from #sDrinkList 

	update e set 
			 wCurrFDShareAmt = wBFDrinkAmount,
			 wNextFDShareAmt = wBFDrinkAmount + wDrinkShareAmount,
			 wNextFDShareNetAmt = wBFDrinkAmount + wDrinkShareAmount,
			 wBonusPoints = (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)>0

	update e set 
				wCurrFDShareAmt = wBFDrinkAmount - wExpAmount - wCardExpAmountInt - wCardExpAmountExt + wBonusPoints,
				wNextFDShareAmt = wBFDrinkAmount + wDrinkShareAmount - wExpAmount - wCardExpAmountInt - wCardExpAmountExt + wBonusPoints,
				wNextFDShareNetAmt = wBFDrinkAmount + wDrinkShareAmount + wBonusPoints
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)<=0

	update e set 
				wBonusPoints = 0
	from #sDrinkList e where RowID =0 and (wBonusPoints - wExpAmount - wCardExpAmountInt - wCardExpAmountExt)<=0

	-- Non-Share Point
	update e set 
				wCurrFDNonShareAmt = wBFDrinkAmount,
				wNextFDNonShareAmt = wBFDrinkAmount + wDrinkNonShareAmount,
				wNextFDNonShareNetAmt = wBFDrinkAmount + wDrinkNonShareAmount
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)>0

	update e set
				wCurrFDNonShareAmt = wBFDrinkAmount - wExpAmount + wBonusPoints,
				wNextFDNonShareAmt = wBFDrinkAmount + wDrinkNonShareAmount - wExpAmount + wBonusPoints,
				wNextFDNonShareNetAmt = wBFDrinkAmount + wDrinkNonShareAmount + wBonusPoints
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)<=0

	update e set
				 wBonusPoints = 0
	from #sDrinkList e where RowID =1 and (wBonusPoints - wExpAmount)<=0

	update e set
			wCommAmount= wCommAmount - wBFExpAmount,
			wCommNetAmt= wCommAmount 
    from #sDrinkList e

	*/

	--print 'Start ' + cast(sysdatetime() as varchar)
	
	--------------------------------------------------------------------------------------------------------------------------------
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------	
    -- SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')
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
		Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT Distinct rt.* INTO #sAllRollTran
	FROM cteAllRollTran rt WITH (nolock)
	INNER JOIN #sAllRollTranDtl rtd ON rtd.wTranNo = rt.wTranNo

	;WITH cteAllWinLossTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wStatus, wShowType from dbo.eRollTran WITH (nolock)
	)
	SELECT wl.* INTO #sAllWinLossTran
	FROM cteAllWinLossTran wl WITH (nolock)
	INNER JOIN
        	#subAgentCodeInRolling al ON wl.wAgentCodeIn = al.wAgentCodeIn
	INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn = wl.wPeriodCodeIn 
	WHERE ISNULL(wl.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 				
				m.wYear +m.wMonth = @sYearMth 
	--------------------------------------------------------------------------------------------------------------------------------
	delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn

	--print 'End ' + cast(sysdatetime() as varchar)
	CREATE table #sIOU (		
		wCurrCode	 varchar(3),
		wIOU		 numeric(18,4),
		wIOUOverdue	 numeric(18,4)
	)

	CREATE table #sPenaltySettle (
		RowID		bigint,
		wSettleAmt	numeric(18,4)
	)
	CREATE table #sIOUPenalty (		
		wCurrCode	 varchar(3),
		wIOUPenalty	numeric(18,4)		
	)
	CREATE table #sChipB (		
		wCurrCode	 varchar(3),
		wChipB	 	 numeric(18,4)		
	)
	CREATE table #sChipI (		
		wCurrCode	 varchar(3),
		wChipI	 	 numeric(18,4)		
	)
	CREATE table #sAgentBal (		
		wCurrCode		varchar(3),
		wMthInterestAmt	numeric(18,4),
		wCapitalAmt		numeric(18,4),
		wHoldChipAmt	numeric(18,4)
	)
	CREATE table #sFreeze (	
		wCurrCode			varchar(3),
	---	wFreezeAmtTotal		numeric(18,4),
		wFreezeAmt			numeric(18,4)
		--wFreezeAmtUnderLine	numeric(18,4)
	)
	CREATE table #sRolling (		
		wCurrCode			varchar(3),
		wRoll				numeric(18,4),
		wRollA             numeric(18,4),  --2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type	
		wRollB             numeric(18,4)  -- 2018-05-29 OP#19300 	
	)
	CREATE table #sRollDnLvl (			
		wCurrCode			varchar(3),
		wRollDnLvl			numeric(18,4),
		wRollDnLvlA			numeric(18,4), -- 2018-05-29 OP#19300 
		wRollDnLvlB			numeric(18,4) --  2018-05-29 OP#19300 
	)
	CREATE table #sWinLoss (				
		wCurrCode			varchar(3),
		wWinLoss			numeric(18,4),
		wWinLossA			numeric(18,4), -- 2018-05-29 OP#19300 
		wWinLossB			numeric(18,4) --  2018-05-29 OP#19300 
	)		
	CREATE table #sWinLossDnLvl (				
		wCurrCode			varchar(3),
		wWinLossDnLvl		numeric(18,4),
		wWinLossDnLvlA		numeric(18,4), -- 2018-05-29 OP#19300 
		wWinLossDnLvlB		numeric(18,4)  -- 2018-05-29 OP#19300 
	)
	--Create table #sExp (
	--	wCurrCode	varchar(3),
	--	wExp		numeric(18,4)		
	--)
	--Create table #sDrink (
	--	wCurrCode		varchar(3),
	--	wDrinkShare		numeric(18,4),
	--	wDrinkNonShare	numeric(18,4)
	--)
	
	Create table #sRolling_Instant (
		wCurrCode varchar(3),
		wRoll		numeric(18,4),
		wRollA		numeric(18,4),--2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		wRollB		numeric(18,4) --2018-05-29  OP#19300 
	)
	Create table #sRollDnLvl_Instant (
		wCurrCode	varchar(3),
		wRollDnLvl  numeric(18,4),
		wRollDnLvlA  numeric(18,4), --2018-05-29  OP#19300 
		wRollDnLvlB  numeric(18,4)  --2018-05-29 OP#19300 
	)

	CREATE TABLE #sExcludeLineGrp (
		wCompNo		INT,
		wLineGrp	NVARCHAR(10)
	)
	
	--print '1' + cast(sysdatetime() as varchar)
	--------------------------------------------------------------------------------------------------------------------------------
	/*
	insert into #sIOU (wCurrCode, wIOU, wIOUOverdue)
	  SELECT wCurrCode,
				SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue FROM
		(
		SELECT 			
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	dbo.eIOUTran e WITH (NOLOCK) 
		LEFT JOIN 
			dbo.mCompany mc WITH (NOLOCK) on e.wCompNo = mc.wCompNo
        WHERE
			e.wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO')
        AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)

		-- Special IOU
		UNION ALL
		SELECT 			
        	e.wCurrCode as wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	dbo.eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			dbo.mCompany mc WITH (NOLOCK) on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') 
		AND 
			wType IN ('Y','F')
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)

		) as rn
		GROUP BY 
			wCurrCode
		
	--print '2' + cast(sysdatetime() as varchar)
	---------------------------------------------------------------------	
	insert into #sPenaltySettle (RowID, wSettleAmt)
	     Select 
				e.RowID,
				sum(r.wAmount) as wSettleAmt
			from 
				dbo.eIOUPenaltySettle r with (nolock)
			inner join 
				dbo.eIOUPenalty e with (nolock) on e.RowID =r.wPenaltyRID
			inner join 
				dbo.eIOUPenalty s with (nolock) on s.RowID =r.wSettleRID
			inner join
				dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn =s.wPeriodCodeIn
			where
				p.wYear+p.wMonth <=@sYearMth
				and e.wAgentCodeIn=@sAgentCodeIn
				and r.wMType ='IOU' 				
			group by
				e.RowID

	--print '3' + cast(sysdatetime() as varchar)
	------------------------------------------------------------------------
	insert into #sIOUPenalty (wCurrCode, wIOUPenalty)
	   SELECT 			
			ioup.wCurrCode,
			SUM(ISNULL(wCurPenalty,0) - ISNULL(s.wSettleAmt, 0)) AS wIOUPenalty
		FROM
    		eIOUPenalty ioup WITH (NOLOCK)
		INNER JOIN
			mSettlePeriod p on p.wPeriodCodeIn=ioup.wPeriodCodeIn
		LEFT JOIN 
			#sPenaltySettle s on s.RowID=ioup.RowID
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
			AND p.wYear+p.wMonth <=@sYearMth 
			AND	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0			
			AND	ioup.wDisable_Current = 0
			AND	ioup.wDisable_Permanent = 0
			AND	wActionType = ''
			AND wMType = 'IOU'
		GROUP BY
			ioup.wCurrCode
	*/

	-- Get ExcludeLineGrp
	INSERT INTO #sExcludeLineGrp
	(
	    wCompNo,
	    wLineGrp
	)
	SELECT 
		mclg.wCompNo, mclg.wLineGrp
	FROM dbo.mCompanyLineGrp mclg
	INNER JOIN dbo.mAgent ma
		ON ma.wLineGrp = mclg.wLineGrp
	WHERE 
		mclg.wExpireYearMth = ''
		AND mclg.wHaveCounter = 1
		AND ma.wAgentCodeIn = @pAgentCodeIn

	--print '4' + cast(sysdatetime() as varchar)
	-------------------------------------------------------------------------------------------
	insert into #sChipB (wCurrCode, wChipB)	
	SELECT	
			ct.wCurrCode
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wChipB	
		FROM
			dbo.eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		INNER JOIN
			dbo.mSettlePeriod p with (index(PK_Period), nolock) on p.wPeriodCodeIn =ct.wPeriodCodeIn
		LEFT JOIN #sExcludeLineGrp selg
			ON selg.wCompNo = ct.wCompNo
		WHERE 
			ct.wType = 'B'
			--and ct.wIsInternal='N'
			and ct.wAgentCodeIn =@sAgentCodeIn
			and p.wYear +p.wMonth <=@sYearMth
			AND selg.wCompNo IS NULL
		GROUP BY
			ct.wCurrCode

	--print '5' + cast(sysdatetime() as varchar)
	---------------------------------------------------
	insert into #sChipI (wCurrCode, wChipI)
		Select					
			ct.wCurrCode			
			,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0))	 AS wChipI
		FROM
			eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		INNER JOIN
			dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn =ct.wPeriodCodeIn
		LEFT JOIN #sExcludeLineGrp selg
			ON selg.wCompNo = ct.wCompNo
		WHERE
			wTranType = 'CS'
			AND wStatus = 'O'
			AND ct.wType = 'I'
			and ct.wAgentCodeIn =@sAgentCodeIn
			and p.wYear +p.wMonth <=@sYearMth 
			AND selg.wCompNo IS NULL
		GROUP BY
			ct.wCurrCode
	
	--print '6' + cast(sysdatetime() as varchar)
	------------------------------------------------------------------------------
		insert into #sAgentBal (wCurrCode, wMthInterestAmt, wCapitalAmt, wHoldChipAmt)
		SELECT				
				cap.wCurrCode,
				wMthInterestAmt = SUM(CASE WHEN cap.wType = 'M' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
				wCapitalAmt = SUM(CASE WHEN (cap.wType = 'S' OR cap.wType = 'C') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
				wHoldChipAmt = SUM(CASE WHEN cap.wType = 'H' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)			
			FROM
				dbo.eCapitalTran cap WITH (NOLOCK)
			inner join 
				dbo.mSettlePeriod p with (index(PK_Period), nolock) on p.wPeriodCodeIn=cap.wPeriodCodeIn
			LEFT JOIN #sExcludeLineGrp selg
				ON selg.wCompNo = cap.wCompNo
			where 
				p.wYear+p.wMonth<= @sYearMth 
				and cap.wAgentCodeIn =@sAgentCodeIn
				AND selg.wCompNo IS NULL
			GROUP BY
				cap.wCurrCode

	--print '7' + cast(sysdatetime() as varchar)
	----------------------------------------------------------------------------
	/*
		insert into #sFreeze(wCurrCode, wFreezeAmt)
		SELECT 						
			crf.wCurrCode,			
			wFreezeAmt = isnull(SUM(crf.wFreezeAmt - crf.wSettleAmt),0)			
		FROM 
			dbo.eCapitalTranFreezeDtl crf with (nolock)
		WHERE
			crf.wAgentCodeIn = @sAgentCodeIn
			and crf.wIOUAgentCodeIn=crf.wAgentCodeIn			
		group by 
			crf.wCurrCode
	*/
		--SELECT 						
		--	crf.wCurrCode,
		--	wFreezeAmtTotal=isnull(SUM(crf.wFreezeAmt - crf.wSettleAmt),0),
		--	wFreezeAmt = isnull(SUM((case when crf.wIOUAgentCodeIn=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0),
		--	wFreezeAmtUnderLine = isnull(SUM((case when crf.wIOUAgentCodeIn!=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0)
		--FROM 
		--	dbo.eCapitalTranFreezeDtl crf with (nolock)
		--WHERE
		--	crf.wAgentCodeIn = @sAgentCodeIn			
		--group by 
		--	crf.wCurrCode	

	--print '8' + cast(sysdatetime() as varchar)
	-------------------------------------------------------------
		insert into #sRolling ( wCurrCode, wRoll, wRollA, wRollB)  --2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		SELECT 			
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRoll,
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E')  THEN rtd.wRolling ELSE 0 END) AS wRollA ,  -- 2018-05-29 OP#19300
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('B','BE','BG')  THEN rtd.wRolling ELSE 0 END) AS wRollB  -- 2018-05-29 OP#19300
		--FROM
        --	mSettlePeriod s WITH (NOLOCK) 
		FROM
        	#sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
        	#sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
		WHERE 
        	rtd.wAgentCodeIn = @sAgentCodeIn 
		AND
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		AND 
			rtd.wSettleInstantTranNo =''
		GROUP BY
			rtd.wCurrCode--, CASE WHEN ISNULL(rt.wShowType,'') IN ('', 'BX', 'E') THEN  'A' WHEN ISNULL(rt.wShowType,'') IN ('BG','B','BE') THEN 'B' END

	--print '9' + cast(sysdatetime() as varchar)
	---------------------------------------------------------------------
	insert into #sRollDnLvl (wCurrCode, wRollDnLvl, wRollDnLvlA, wRollDnLvlB) -- 2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		SELECT 			
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRollDnLvl,
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E')  THEN rtd.wRolling ELSE 0 END) AS wRollDnLvlA ,  -- 2018-05-29 OP#19300
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('B','BE','BG')  THEN rtd.wRolling ELSE 0 END) AS wRollDnLvlB  -- 2018-05-29 OP#19300
    	--FROM
        ---	mSettlePeriod s WITH (NOLOCK) 
		FROM
        	#sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
        	#sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rtd.wAgentCodeIn = al.wAgentCodeIn			
		WHERE 
        	--s.wYear = @pYear AND s.wMonth = @pMonth
			rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		AND 
			rtd.wSettleInstantTranNo =''
		GROUP BY			
			rtd.wCurrCode
	
	--print '10' + cast(sysdatetime() as varchar)
	-- Win Loss
	-------------------------------------------------------------------
	/* --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
	insert into #sWinLoss ( wCurrCode, wWinLoss)
		SELECT 		
			ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
			SUM(winloss.wWinloss) AS wWinLossDnLvl
		FROM 
			eCustWinLossTran winloss WITH (NOLOCK)
		INNER JOIN 
			#sAllWinLossTran rt WITH (NOLOCK) ON rt.wTranNo = winloss.wRollTranNo  -- rd.wTranNo
		INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn =rt.wPeriodCodeIn 
		WHERE winloss.wStatus = 'C'
			--AND 
			--	wRealEndTime IS NOT NULL 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 				
				m.wYear +m.wMonth = @sYearMth 
			AND 
				rt.wAgentCodeIn= @sAgentCodeIn
		GROUP BY 
			winloss.wCurrCode
	*/
	INSERT INTO #sWinLoss ( wCurrCode, wWinLoss, --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據  
								wWinLossA, wWinLossB)  -- 2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	SELECT abrm.wCurrCode, SUM(abrm.wWinLossAPlay + abrm.wWinLossBPlay),
				SUM(abrm.wWinLossAPlay),SUM(abrm.wWinLossBPlay) -- 2018-05-29 OP#19300 
	FROM dbo.mAgentBalRollingMonth abrm WITH(NOLOCK)
	WHERE abrm.wAgentCodeIn = @sAgentCodeIn AND
		  abrm.wYearMth = @sYearMth
	GROUP BY abrm.wCurrCode



	/*
		SELECT		
			ISNULL(rt.wCurrCode, 'HKD') AS wCurrCode,
			sum(isnull(rt.wCustWinLoss,0)) as wWinLoss
		FROM
			dbo.eRollTran rt  WITH (NOLOCK)
		INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn =rt.wPeriodCodeIn  
		WHERE 
			m.wYear+m.wMonth=@sYearMth
			and ISNULL(rt.wShowType,'') in ('','BX','B','BG') 
			and rt.wAgentCodeIn= @sAgentCodeIn
			and rt.wStatus_Place ='C'
		GROUP BY 
			rt.wCurrCode 
	*/
	--print '11' + cast(sysdatetime() as varchar)
	-- Win Loss Down Line
	-----------------------------------------------------------
	/*--2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據 
	insert into #sWinLossDnLvl (wCurrCode, wWinLossDnLvl)
	SELECT 		
			ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
			SUM(winloss.wWinloss) AS wWinLossDnLvl
		FROM 
		--	mCustomer AS cust WITH (NOLOCK) 
		--INNER JOIN 
			eCustWinLossTran winloss WITH (NOLOCK)  --ON cust.RowID = winloss.wCustomerRid
		INNER JOIN 
			#sAllWinLossTran rt WITH (NOLOCK) ON rt.wTranNo = winloss.wRollTranNo  -- rd.wTranNo
		INNER JOIN 
			dbo.mSettlePeriod m with (index(PK_Period), nolock) ON m.wPeriodCodeIn =rt.wPeriodCodeIn 
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
		WHERE winloss.wStatus = 'C'
			--AND 
			--	wRealEndTime IS NOT NULL 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 				
				m.wYear +m.wMonth = @sYearMth 
		GROUP BY 
			winloss.wCurrCode
	*/
	INSERT INTO #sWinLossDnLvl (wCurrCode, wWinLossDnLvl,  --2018-03-01 OP#16195, [一熊API] 加返回好易投相關的數據  
								wWinLossDnLvlA, wWinLossDnLvlB) --2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	SELECT abrm.wCurrCode, SUM(abrm.wWinLossAPlay + abrm.wWinLossBPlay),
			 SUM(abrm.wWinLossAPlay), SUM(abrm.wWinLossBPlay)  --2018-05-29 OP#19300
	FROM dbo.mAgentBalRollingMonth abrm WITH(NOLOCK)
	INNER JOIN #subAgentCodeInRolling al ON abrm.wAgentCodeIn = al.wAgentCodeIn	
	WHERE abrm.wYearMth = @sYearMth
	GROUP BY abrm.wCurrCode
	
	--print '12' + cast(sysdatetime() as varchar)
	-- Expense
	-------------------------------------------------------------
	/*
	insert into #sExp (wCurrCode, wExp)		
		SELECT 
    		e.wCurCode,
			SUM((CASE WHEN e.wExpGroup = 'UO' AND e.wExpType ='E' THEN 1.25 ELSE 1 END) * e.wAmount) as wExp
		 FROM 
			dbo.mSettlePeriod s with (nolock)
		 INNER JOIN  
			dbo.eExpTran e with (nolock) on e.wPeriodCodeIn=s.wPeriodCodeIn
		 WHERE        		
				e.wAgentCodeIn = @pAgentCodeIn
			AND
        		s.wYear+s.wMonth=@sYearMth
			AND
				isnull(e.wDeductType, '') !='X' 			
        GROUP BY        	
			e.wCurCode
	*/

		/*
		Select wCurrCode, 
			   sum(wExpAmount) AS wExp,
			   sum(wCardExpAmountInt +wCardExpAmountExt) AS wExpUO	
		from #sDrinkList 
		group by wCurrCode 
		*/

	--print '13' + cast(sysdatetime() as varchar)
	-- Point
	--------------------------------------------------------------------
	
	/*
	insert into #sDrink (wCurrCode, wDrinkShare, wDrinkNonShare)
		select  
			wCurr,  sum(wDrinkShare), sum(wDrinkNonShare)
		FROM 
			dbo.eAgentCommDrinkDtl e with (nolock)
		WHERE 
			wAgentCodeIn = @sAgentCodeIn
			AND wYearMth = @sYearMth
		group by
			wCurr
	*/
		/*
		Select  wCurrCode, 				
				sum((case when RowID=0 then wNextFDShareNetAmt else 0 end)) as wDrinkShare,
				sum((case when RowID=1 then wNextFDNonShareNetAmt else 0 end)) as wDrinkNonShare				
		from #sDrinkList 
		group by wCurrCode 
		*/
	--print '14' + cast(sysdatetime() as varchar)
	-- Instatnt Rollling
	---------------------------------------------------------------------
	;WITH cteSettleTranInstant AS ( --2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			SELECT wType,wYearMth,wAgentCodeIn,wSettleTranNo 
				 FROM  dbo.eSettleTranInstant ins with (nolock)  
				WHERE ins.wType='NORMAL' AND wYearMth = @sYearMth	
				GROUP BY wType,	wYearMth, wAgentCodeIn,wSettleTranNo
		)
	insert into #sRolling_Instant (wCurrCode, wRoll,
										wRollA,wRollB) --2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		SELECT 			
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRoll,
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E')  THEN rtd.wRolling ELSE 0 END) AS wRollA ,  -- 2018-05-29 OP#19300
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('B','BE','BG')  THEN rtd.wRolling ELSE 0 END) AS wRollB  -- 2018-05-29 OP#19300
    	--FROM
        --	mSettlePeriod s WITH (NOLOCK) 
		FROM 
        	#sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN 
		    cteSettleTranInstant ins on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo  ----2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			--dbo.eSettleTranInstant ins with (nolock) on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo
		INNER JOIN
        	#sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
		WHERE 
        	rt.wAgentCodeIn = @sAgentCodeIn 
		AND
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
		AND 
			ins.wType='NORMAL'
		AND
			ins.wYearMth=@sYearMth		 
		GROUP BY
			rtd.wCurrCode
	
	--print '15' + cast(sysdatetime() as varchar)
	-- Instant Roll Down Line
	----------------------------------------------------
	;WITH cteSettleTranInstant AS ( --2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			SELECT wType,wYearMth,wAgentCodeIn,wSettleTranNo, wToAgentCodeIn
				 FROM  dbo.eSettleTranInstant ins with (nolock)  
				WHERE ins.wType='NORMAL' AND wYearMth = @sYearMth	
				GROUP BY wType,	wYearMth, wAgentCodeIn,wSettleTranNo, wToAgentCodeIn
		)
	insert into #sRollDnLvl_Instant (wCurrCode, wRollDnLvl,
									wRollDnLvlA,wRollDnLvlB) --2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
		SELECT 
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRollDnLvl,
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('','BX','E')  THEN rtd.wRolling ELSE 0 END) AS wRollDnLvlA ,  -- 2018-05-29 OP#19300
			SUM(CASE WHEN ISNULL(rt.wShowType,'') in ('B','BE','BG')  THEN rtd.wRolling ELSE 0 END) AS wRwRollDnLvlBollB  -- 2018-05-29 OP#19300
    	--FROM
        --	mSettlePeriod s WITH (NOLOCK) 
		FROM
        	#sAllRollTranDtl rtd WITH (NOLOCK)
		INNER JOIN
			 cteSettleTranInstant ins on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo  ----2018-08-24  eSettleTranInstant有重復的Record, 所以加上Group BY
			--dbo.eSettleTranInstant ins with (nolock) on ins.wAgentCodeIn=rtd.wAgentCodeIn and ins.wSettleTranNo=rtd.wSettleInstantTranNo
		INNER JOIN
        	#sAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
        INNER JOIN
        	#subAgentCodeInRolling al ON rtd.wAgentCodeIn = al.wAgentCodeIn
        LEFT JOIN
        	#subAgentCodeInRolling al2 ON ins.wToAgentCodeIn = al2.wAgentCodeIn
		WHERE 
        	rtd.wYear = @pYear AND rtd.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		AND 
			ins.wType='NORMAL'
		AND
			ins.wYearMth=@sYearMth
		AND 
			al2.wAgentCodeIn IS NULL AND ins.wToAgentCodeIn != @sAgentCodeIn
		GROUP BY
			rtd.wCurrCode

	--print '16' + cast(sysdatetime() as varchar)
	----2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--All
	INSERT INTO #sRtnList ( wAgentCodeIn,
	                        wCurrCode,
	                        wCurrCode_TT,
	                        wIOU,
	                        wIOUOverdue,
	                        wIOUPenalty,
	                        wChipB,
	                        wChipI,
	                        wMthInterestAmt,
	                        wCapitalAmt,
	                        wRoll,
	                        wRollDnLvl,
	                        wWinLoss,
	                        wWinLossDnLvl,
	                        wHoldChipAmt,
	                        wFreezeAmt,
	                        wRoll_Instant,
	                        wRollDnLvl_Instant,
	                        wType )
	SELECT  @pAgentCodeIn AS wAgentCodeIn,
			rn.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			ISNULL(wIOU, 0) AS wIOU,
			ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
			ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
			ISNULL(wChipB, 0) AS wChipB,
			ISNULL(wChipI, 0) AS wChipI,
			ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(wCapitalAmt, 0) AS wCapitalAmt,
			ISNULL(wRoll,0) AS wRoll,
			ISNULL(wRollDnLvl, 0) AS wRollDnLvl,
			--ISNULL(wDrinkShare,0) AS wDrinkShare,
			--ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			--ISNULL(wBonusPoint, 0) AS wBonusPoint,
			ISNULL(wWinLoss, 0) AS wWinLoss,
			ISNULL(wWinLossDnLvl, 0) AS wWinLossDnLvl,
			--ISNULL(wExp, 0) As wExp,
			ISNULL(wHoldChipAmt, 0) AS wHoldChipAmt,		
			--(ISNULL(wFreezeAmt,0) +  ISNULL(wFreezeAmtUnderLine,0)) AS wFreezeAmtTotal,			
			ISNULL(wFreezeAmt,0) AS wFreezeAmt,
			--ISNULL(wFreezeAmtUnderLine,0) AS wFreezeAmtUnderLine,
			ISNULL(wRoll_Ins * -1,0) AS wRoll_Instant,
			ISNULL(wRollDnLvl_Ins *-1, 0) AS wRollDnLvl_Instant,
			'All' AS wType  --2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	FROM
		(
		SELECT  cl.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, chipB.wChipB, chipI.wChipI, mab.wMthInterestAmt, mab.wCapitalAmt, 
				r.wRoll, rdlv.wRollDnLvl, wl.wWinLoss, wldlv.wWinLossDnLvl, 
				--cast(0 as numeric(18,4)) as wExp, 
				--cast(0 as numeric(18,4)) as wDrinkShare,  
				--cast(0 as numeric(18,4)) as wDrinkNonShare, 
				--cast(0 as numeric(18,4)) as wBonusPoint, 
				mab.wHoldChipAmt,			
				Freeze.wFreezeAmt,
				--Freeze.wFreezeAmtUnderLine,			
				rIns.wRoll as wRoll_Ins, rdlIns.wRollDnLvl as wRollDnLvl_Ins
		FROM 
			@sCurrLst cl 
			LEFT JOIN #sIOU AS i ON i.wCurrCode=cl.wCurrCode 
			LEFT JOIN #sIOUPenalty AS ip ON cl.wCurrCode = ip.wCurrCode
			LEFT JOIN #sAgentBal as mab ON  cl.wCurrCode = mab.wCurrCode
			LEFT JOIN #sRolling AS r ON  cl.wCurrCode = r.wCurrCode
			LEFT JOIN #sRollDnLvl AS rdlv ON cl.wCurrCode = rdlv.wCurrCode			
			LEFT JOIN #sWinLoss AS wl ON cl.wCurrCode = wl.wCurrCode
			LEFT JOIN #sWinLossDnLvl AS wldlv ON cl.wCurrCode = wldlv.wCurrCode			
			--LEFT JOIN #sExp AS e ON cl.wCurrCode = e.wCurrCode
			--LEFT JOIN #sDrink AS d ON cl.wCurrCode = d.wCurrCode
			LEFT JOIN #sChipB as chipB on chipB.wCurrCode=cl.wCurrCode
			LEFT JOIN #sChipI as chipI on chipI.wCurrCode=cl.wCurrCode
			LEFT JOIN #sFreeze as Freeze on Freeze.wCurrCode=cl.wCurrCode
			LEFT JOIN #sRolling_Instant AS rIns ON  cl.wCurrCode = rIns.wCurrCode	
			LEFT JOIN #sRollDnLvl_Instant AS rdlIns ON cl.wCurrCode = rdlIns.wCurrCode
		WHERE ISNULL(@pType,'') = 'All' OR ISNULL(@pType,'') = ''		
	) rn;

	--2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--A 數
	INSERT INTO #sRtnList  ( wAgentCodeIn,
	                        wCurrCode,
	                        wCurrCode_TT,
	                        wIOU,
	                        wIOUOverdue,
	                        wIOUPenalty,
	                        wChipB,
	                        wChipI,
	                        wMthInterestAmt,
	                        wCapitalAmt,
	                        wRoll,
	                        wRollDnLvl,
	                        wWinLoss,
	                        wWinLossDnLvl,
	                        wHoldChipAmt,
	                        wFreezeAmt,
	                        wRoll_Instant,
	                        wRollDnLvl_Instant,
	                        wType )
	SELECT  @pAgentCodeIn AS wAgentCodeIn,
			rn.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			ISNULL(wIOU, 0) AS wIOU,
			ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
			ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
			ISNULL(wChipB, 0) AS wChipB,
			ISNULL(wChipI, 0) AS wChipI,
			ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(wCapitalAmt, 0) AS wCapitalAmt,
			ISNULL(wRollA,0) AS wRoll,
			ISNULL(wRollDnLvlA, 0) AS wRollDnLvl,
			--ISNULL(wDrinkShare,0) AS wDrinkShare,
			--ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			--ISNULL(wBonusPoint, 0) AS wBonusPoint,
			ISNULL(wWinLossA, 0) AS wWinLoss,
			ISNULL(wWinLossDnLvlA, 0) AS wWinLossDnLvl,
			--ISNULL(wExp, 0) As wExp,
			ISNULL(wHoldChipAmt, 0) AS wHoldChipAmt,		
			--(ISNULL(wFreezeAmt,0) +  ISNULL(wFreezeAmtUnderLine,0)) AS wFreezeAmtTotal,			
			ISNULL(wFreezeAmt,0) AS wFreezeAmt,
			--ISNULL(wFreezeAmtUnderLine,0) AS wFreezeAmtUnderLine,
			ISNULL(wRoll_InsA * -1,0) AS wRoll_Instant,
			ISNULL(wRollDnLvl_InsA *-1, 0) AS wRollDnLvl_Instant,
			'A' AS wType  --A數  2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	FROM
		(
		SELECT  cl.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, chipB.wChipB, chipI.wChipI, mab.wMthInterestAmt, mab.wCapitalAmt, 
				r.wRollA, rdlv.wRollDnLvlA, wl.wWinLossA, wldlv.wWinLossDnLvlA, 
				--cast(0 as numeric(18,4)) as wExp, 
				--cast(0 as numeric(18,4)) as wDrinkShare,  
				--cast(0 as numeric(18,4)) as wDrinkNonShare, 
				--cast(0 as numeric(18,4)) as wBonusPoint, 
				mab.wHoldChipAmt,			
				Freeze.wFreezeAmt,
				--Freeze.wFreezeAmtUnderLine,			
				rIns.wRollA as wRoll_InsA, rdlIns.wRollDnLvlA as wRollDnLvl_InsA
		FROM 
			@sCurrLst cl 
			LEFT JOIN #sIOU AS i ON i.wCurrCode=cl.wCurrCode 
			LEFT JOIN #sIOUPenalty AS ip ON cl.wCurrCode = ip.wCurrCode
			LEFT JOIN #sAgentBal as mab ON  cl.wCurrCode = mab.wCurrCode
			LEFT JOIN #sRolling AS r ON  cl.wCurrCode = r.wCurrCode
			LEFT JOIN #sRollDnLvl AS rdlv ON cl.wCurrCode = rdlv.wCurrCode			
			LEFT JOIN #sWinLoss AS wl ON cl.wCurrCode = wl.wCurrCode
			LEFT JOIN #sWinLossDnLvl AS wldlv ON cl.wCurrCode = wldlv.wCurrCode			
			--LEFT JOIN #sExp AS e ON cl.wCurrCode = e.wCurrCode
			--LEFT JOIN #sDrink AS d ON cl.wCurrCode = d.wCurrCode
			LEFT JOIN #sChipB as chipB on chipB.wCurrCode=cl.wCurrCode
			LEFT JOIN #sChipI as chipI on chipI.wCurrCode=cl.wCurrCode
			LEFT JOIN #sFreeze as Freeze on Freeze.wCurrCode=cl.wCurrCode
			LEFT JOIN #sRolling_Instant AS rIns ON  cl.wCurrCode = rIns.wCurrCode	
			LEFT JOIN #sRollDnLvl_Instant AS rdlIns ON cl.wCurrCode = rdlIns.wCurrCode
		WHERE ISNULL(@pType,'') = 'A' OR (@pType IS NOT NULL AND @pType = '') --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)	
	) rn;


	--2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	--B 數 Type
	INSERT INTO #sRtnList  ( wAgentCodeIn,
	                        wCurrCode,
	                        wCurrCode_TT,
	                        wIOU,
	                        wIOUOverdue,
	                        wIOUPenalty,
	                        wChipB,
	                        wChipI,
	                        wMthInterestAmt,
	                        wCapitalAmt,
	                        wRoll,
	                        wRollDnLvl,
	                        wWinLoss,
	                        wWinLossDnLvl,
	                        wHoldChipAmt,
	                        wFreezeAmt,
	                        wRoll_Instant,
	                        wRollDnLvl_Instant,
	                        wType )
	SELECT  @pAgentCodeIn AS wAgentCodeIn,
			rn.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			ISNULL(wIOU, 0) AS wIOU,
			ISNULL(wIOUOverdue, 0) AS wIOUOverdue,
			ISNULL(wIOUPenalty, 0) AS wIOUPenalty,
			ISNULL(wChipB, 0) AS wChipB,
			ISNULL(wChipI, 0) AS wChipI,
			ISNULL(wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(wCapitalAmt, 0) AS wCapitalAmt,
			ISNULL(wRollB,0) AS wRoll,
			ISNULL(wRollDnLvlB, 0) AS wRollDnLvl,
			--ISNULL(wDrinkShare,0) AS wDrinkShare,
			--ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			--ISNULL(wBonusPoint, 0) AS wBonusPoint,
			ISNULL(wWinLossB, 0) AS wWinLoss,
			ISNULL(wWinLossDnLvlB, 0) AS wWinLossDnLvl,
			--ISNULL(wExp, 0) As wExp,
			ISNULL(wHoldChipAmt, 0) AS wHoldChipAmt,		
			--(ISNULL(wFreezeAmt,0) +  ISNULL(wFreezeAmtUnderLine,0)) AS wFreezeAmtTotal,			
			ISNULL(wFreezeAmt,0) AS wFreezeAmt,
			--ISNULL(wFreezeAmtUnderLine,0) AS wFreezeAmtUnderLine,
			ISNULL(wRoll_InsB * -1,0) AS wRoll_Instant,
			ISNULL(wRollDnLvl_InsB *-1, 0) AS wRollDnLvl_Instant,
			'B' AS wType  --2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
	FROM
		(
		SELECT  cl.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, chipB.wChipB, chipI.wChipI, mab.wMthInterestAmt, mab.wCapitalAmt, 
				r.wRollB, rdlv.wRollDnLvlB, wl.wWinLossB, wldlv.wWinLossDnLvlB, 
				--cast(0 as numeric(18,4)) as wExp, 
				--cast(0 as numeric(18,4)) as wDrinkShare,  
				--cast(0 as numeric(18,4)) as wDrinkNonShare, 
				--cast(0 as numeric(18,4)) as wBonusPoint, 
				mab.wHoldChipAmt,			
				Freeze.wFreezeAmt,
				--Freeze.wFreezeAmtUnderLine,			
				rIns.wRollB as wRoll_InsB, rdlIns.wRollDnLvlB as wRollDnLvl_InsB
		FROM 
			@sCurrLst cl 
			LEFT JOIN #sIOU AS i ON i.wCurrCode=cl.wCurrCode 
			LEFT JOIN #sIOUPenalty AS ip ON cl.wCurrCode = ip.wCurrCode
			LEFT JOIN #sAgentBal as mab ON  cl.wCurrCode = mab.wCurrCode
			LEFT JOIN #sRolling AS r ON  cl.wCurrCode = r.wCurrCode
			LEFT JOIN #sRollDnLvl AS rdlv ON cl.wCurrCode = rdlv.wCurrCode			
			LEFT JOIN #sWinLoss AS wl ON cl.wCurrCode = wl.wCurrCode
			LEFT JOIN #sWinLossDnLvl AS wldlv ON cl.wCurrCode = wldlv.wCurrCode			
			--LEFT JOIN #sExp AS e ON cl.wCurrCode = e.wCurrCode
			--LEFT JOIN #sDrink AS d ON cl.wCurrCode = d.wCurrCode
			LEFT JOIN #sChipB as chipB on chipB.wCurrCode=cl.wCurrCode
			LEFT JOIN #sChipI as chipI on chipI.wCurrCode=cl.wCurrCode
			LEFT JOIN #sFreeze as Freeze on Freeze.wCurrCode=cl.wCurrCode
			LEFT JOIN #sRolling_Instant AS rIns ON  cl.wCurrCode = rIns.wCurrCode	
			LEFT JOIN #sRollDnLvl_Instant AS rdlIns ON cl.wCurrCode = rdlIns.wCurrCode
		 WHERE ISNULL(@pType,'') = 'B' OR  (@pType IS NOT NULL AND @pType = '')	 --2018-06-25  @pType 1.沒Pass:  只出All  2.Pass"":  出All, A,  B 3.Pass什么出什么:  All,  出All,   A出A,  B出B)			
	) rn;


	SELECT *  FROM #sRtnList ;

	


	--print '17' + cast(sysdatetime() as varchar)

	--IF OBJECT_ID('tempdb..#sDrinkList') IS NOT NULL
	--	DROP TABLE #sDrinkList
	IF OBJECT_ID('tempdb..#sAgentCommAndPoint') IS NOT NULL
		DROP TABLE #sAgentCommAndPoint		
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling		
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU	
	IF OBJECT_ID('tempdb..#sPenaltySettle') IS NOT NULL
		DROP TABLE #sPenaltySettle	
	IF OBJECT_ID('tempdb..#sIOUPenalty') IS NOT NULL
		DROP TABLE 	#sIOUPenalty
	IF OBJECT_ID('tempdb..#sChipB') IS NOT NULL
		DROP TABLE 	#sChipB
	IF OBJECT_ID('tempdb..#sChipI') IS NOT NULL
		DROP TABLE 	#sChipI
	IF OBJECT_ID('tempdb..#sAgentBal') IS NOT NULL
		DROP TABLE 	#sAgentBal
	IF OBJECT_ID('tempdb..#sFreeze') IS NOT NULL
		DROP TABLE #sFreeze	
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
		DROP TABLE 	#sRolling
	IF OBJECT_ID('tempdb..#sRollDnLvl') IS NOT NULL
		DROP TABLE #sRollDnLvl
	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL
		DROP TABLE #sWinLoss
	IF OBJECT_ID('tempdb..#sWinLossDnLvl') IS NOT NULL
		DROP TABLE #sWinLossDnLvl
	--IF OBJECT_ID('tempdb..#sExp') IS NOT NULL
	--	DROP TABLE #sExp
	--IF OBJECT_ID('tempdb..#sDrink') IS NOT NULL
	--	DROP TABLE #sDrink
	IF OBJECT_ID('tempdb..#sRolling_Instant') IS NOT NULL
		DROP TABLE #sRolling_Instant
	IF OBJECT_ID('tempdb..#sRollDnLvl_Instant') IS NOT NULL
		DROP TABLE #sRollDnLvl_Instant
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
	IF OBJECT_ID('tempdb..#sAllWinLossTran') IS NOT NULL
		DROP TABLE #sAllWinLossTran
	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE  #sRtnList;
	IF OBJECT_ID('tempdb..#sExcludeLineGrp') IS NOT NULL
		DROP TABLE #sExcludeLineGrp
END


GO
