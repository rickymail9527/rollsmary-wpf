SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[UO_GetAgentSummary]
(	
	/*
	Uo Apps 2015, 
	1.1   Get Agent Summary
	列出戶口概況
	-- exec [apiGet].[UO_GetAgentSummary] '1000055962'
	-- exec [apiGet].[UO_GetAgentSummary] '1000010180'
	 exec [apiGet].[UO_GetAgentSummary] '1000010180','201510'
	 exec [apiGet].[UO_GetAgentSummary] '1000010180','201410'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6)=''
	--@pLocationGrp varchar(15),
	--@pLocation	  AS VARCHAR(50) = 'macau'	
)
AS
BEGIN

	SET NOCOUNT ON

	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
 --   	wAgentCodeIn			VARCHAR(14),						-- 戶口
	--	wCurrCode				VARCHAR(3),							-- 貨幣
	--	wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate Type
 --       wIOU					NUMERIC(18,4) default 0,			-- IOU
	--	wIOUOverdue				NUMERIC(18,4) default 0,			-- 過期IOU
 --       wIOUPenalty				NUMERIC(18,4) default 0,			-- 罰息
	--	wChipB					NUMERIC(18,4) default 0,			-- 存卡
	--	wChipI					NUMERIC(18,4) default 0,			-- 存單
	--	wMthInterestAmt			NUMERIC(18,4) default 0,			-- 月息單
	--	wCapitalAmt				NUMERIC(18,4) default 0,			-- 股本存款
	--	wComm					NUMERIC(18,4) default 0,			-- 佣金
	--	wRoll					NUMERIC(22,4) default 0,			-- 轉碼(自己)
	--	wRollDnLvl				NUMERIC(22,4) default 0,			-- 下線轉碼(不包括自己)
	--	wDrinkShare				NUMERIC(18,4) default 0,			-- 食津(共用)
	--	wDrinkNonShare			NUMERIC(18,4) default 0,			-- 食津(不共用)
	--	wBonusPoint				NUMERIC(18,4) default 0,			-- 積分
	--	wWinLoss				NUMERIC(22,4) default 0,			-- 上下數(自己)
	--	wWinLossDnLvl			NUMERIC(22,4) default 0,			-- 下線上下數(不包括自己)
	--	wExp					NUMERIC(18,4) default 0,			-- 消費	
	--	wHoldChipAmt			NUMERIC(18,4) default 0,			-- 凍結存款
	--	wFreezeAmtTotal			NUMERIC(18,4) default 0,			-- 凍結貸款(自己+下線)
	--	wFreezeAmt				NUMERIC(18,4) default 0,			-- 凍結貸款(自己)
	--	wFreezeAmtUnderLine		NUMERIC(18,4) default 0				-- 凍結貸款(下線不包括自己)
	--);
	--select * from @sRtnLst
	--return

    DECLARE
    	@sAgentCodeIn varchar(14)

	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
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
	declare @sRtnList as TABLE
	(
		wAgentCodeIn	varchar(14),
		wCurrCode		varchar(3),
		wIOU			numeric(18,4),
		wIOUOverdue		numeric(18,4),
		wIOUPenalty		numeric(18,4),
		wChipB			numeric(18,4),
		wChipI			numeric(18,4),
		wMthInterestAmt	numeric(18,4),
		wCapitalAmt		numeric(18,4),
		wComm			numeric(18,4),
		wRoll			numeric(22,4),
		wRollDnLvl		numeric(22,4),
		wDrinkShare		numeric(18,4),
		wDrinkNonShare	numeric(18,4),
		wBonusPoint		numeric(18,4),
		wWinLoss		numeric(18,4),
		wWinLossDnLvl	numeric(18,4),
		wExp			numeric(18,4)
	)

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
	Create TABLE #sAgentCommAndPoint (		
		wCurrCodeCName	nvarchar(40),
		wCurrCode		varchar(3),
		wTotCommOrg		numeric(18,4) default(0),
		wTotDrinkShareOrg	numeric(18,4) default(0), 
		wTotDrinkNonShareOrg	numeric(18,4) default(0),
		wPaidComm numeric(18,4) default(0)
	)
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

	--INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

	-- Get avaiable curr lst from current active company
	INSERT INTO @sCurrLst Select DISTINCT item from RollsMary.dbo.fnSplit((SELECT stuff( (SELECT ','+ m.wCurrCodeAvailable 
               FROM RollsMary.dbo.mCompany m
               FOR XML PATH(''), TYPE).value('.', 'varchar(max)')
			,1,1,'')), ',') Order by item

	-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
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
	
	--SET @sYearMth = '201509';
	--set @pYear = '2015'
	--set @pMonth = '09'

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM RollsMary.dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn FROM RollsMary.dbo.mAgent ma WITH (NOLOCK) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	if isnull(@sAgentCode,'')=''		-- Return No Record
	begin
		SELECT * FROM @sRtnList		
		RETURN 
	END

	--print @sYearMth + ' ' + @pYear + ' ' + @pMonth

	Select @sLineGrp = g.wLineGrp 
		From RollsMary.dbo.mAgent m WITH (NOLOCK)
		inner join 
			(select wLineGrp from RollsMary.dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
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
		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>0 THEN 'Y' ELSE 'N' END) From RollsMary.dbo.eSettleTran WITH (NOLOCK)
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

	------------------------------------------------------------------------
	declare @sLocationGrp varchar(15), @sCurrCode varchar(3)
	DECLARE cur1 CURSOR LOCAL FOR
		SELECT wLocationGrp , wCurrCode   
		FROM RollsMary.dbo.mCompany WITH (nolock) 
		WHERE wStatus='A' 
		GROUP BY wLocationGrp , wCurrCode 
	OPEN cur1
	FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	WHILE @@FETCH_STATUS = 0
	BEGIN	
		insert into #sDrinkList (RowID,	wExpAmount,	wCardExpAmountInt,	wCardExpAmountExt,	wBFExpAmount, wBFDrinkAmount,	
									wDrinkShareAmount,	wDrinkNonShareAmount,	wCommAmount, wBonusPoints)
				exec RollsMary.dbo.spqGetFoodDrinkBalByDrinkGrp @sAgentCodeIn, 0, @sYearMth, @sLocationGrp

			update s  set s.wCurrCode=@sCurrCode 
				from #sDrinkList s where isnull(wCurrCode,'') =''
		FETCH NEXT FROM cur1 INTO @sLocationGrp, @sCurrCode
	END
	CLOSE cur1
	DEALLOCATE cur1	
	-- Share Point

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
	---------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------------------------------------
    -- 下線戶口 --------------------------------------------------------------------------------------------------------------------
	--SELECT * INTO #subAgentCodeInIOU FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N')
    SELECT * INTO #subAgentCodeInRolling FROM RollsMary.dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'Y', '', @sAgentCodeIn, 0, 'N')

	delete from #subAgentCodeInRolling where wAgentCodeIn=@pAgentCodeIn

	--
	-- Get Comm and Point
	insert into #sAgentCommAndPoint (wCurrCodeCName, wCurrCode,	wTotCommOrg, wTotDrinkShareOrg, wTotDrinkNonShareOrg, wPaidComm)
		exec RollsMary.spq.GetAgentPointAndCommByYearMth @pAgentCodeIn, @sYearMth		
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)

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

	;With cteIOU AS
	(
    	SELECT wAgentCodeIn, wCurrCode,
				SUM(wIOU) as wIOU, SUM(wIOUOverdue) AS wIOUOverdue FROM
		(
		SELECT 
			e.wAgentCodeIn AS wAgentCodeIn,
        	e.wCurrCode AS wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	RollsMary.dbo.eIOUTran e WITH (NOLOCK) 
		LEFT JOIN 
			RollsMary.dbo.mCompany mc WITH (NOLOCK) on e.wCompNo = mc.wCompNo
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
		--and isnull(e.wBadDebt, 'N') = 'N'
		-- Special IOU
		UNION ALL
		SELECT 
			e.wAgentCodeIn as wAgentCodeIn,
        	e.wCurrCode as wCurrCode,
			isnull(wAmount,0) - isnull(wTotSetAmt,0) AS wIOU,
			(CASE WHEN DateAdd(d, wCreditDay-1, Convert(date,ISNULL(wCheckOutDateTime,wCurDateTime))) < @sCutOffDate THEN 
    					isnull(wAmount,0) - isnull(wTotSetAmt,0) ELSE 0 END) as wIOUOverdue
        FROM
        	RollsMary.dbo.eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			RollsMary.dbo.mCompany mc WITH (NOLOCK) on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') 
		AND 
			wType IN ('Y','F')
       -- AND
       -- 	wCheckOutDateTime IS NOT NULL
        --AND
        --	e.wStatus = 'O'
		AND Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate
		AND (
			(
				e.wStatus = 'O'
				OR convert(DATE, e.wLastSettleDate) > @sCutOffDate
				)			
			)
		--and isnull(e.wBadDebt, 'N') = 'N'
		) as rn
		GROUP BY wAgentCodeIn, wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------            
    -- Get IOU Penalty
	 ctePenaltySettle as (
			Select 
				e.RowID,
				sum(r.wAmount) as wSettleAmt
			from 
				RollsMary.dbo.eIOUPenaltySettle r with (nolock)
			inner join 
				RollsMary.dbo.eIOUPenalty e with (nolock) on e.RowID =r.wPenaltyRID
			inner join 
				RollsMary.dbo.eIOUPenalty s with (nolock) on s.RowID =r.wSettleRID
			inner join
				RollsMary..mSettlePeriod p with (nolock) on p.wPeriodCodeIn =s.wPeriodCodeIn
			where
				p.wYear+p.wMonth <=@sYearMth
				and e.wAgentCodeIn=@sAgentCodeIn
				and r.wMType ='IOU' 				
			group by
				e.RowID
	 ),
	 cteIOUPenalty AS (
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			--SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
			SUM(ISNULL(wCurPenalty,0) - ISNULL(s.wSettleAmt, 0)) AS wIOUPenalty
		FROM
    		RollsMary.dbo.eIOUPenalty ioup WITH (NOLOCK)
		INNER JOIN
			RollsMary.dbo.mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn=ioup.wPeriodCodeIn
		LEFT JOIN 
			ctePenaltySettle s on s.RowID=ioup.RowID
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
			AND p.wYear+p.wMonth <=@sYearMth 
			AND	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
			--AND	ioup.wStatus = 'O'
			AND	ioup.wDisable_Current = 0
			AND	ioup.wDisable_Permanent = 0
			AND	wActionType = ''
			AND wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	),
    /*cteIOUPenalty AS
	(
		SELECT 
			ioup.wAgentCodeIn,
			ioup.wCurrCode,
			SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) AS wIOUPenalty
		FROM
    		eIOUPenalty ioup WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on ioup.wCompNo = mc.wCompNo
		WHERE
    		wAgentCodeIn = @sAgentCodeIn
		AND
    		iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0
		AND
    		ioup.wStatus = 'O'
		AND
    		ioup.wDisable_Current = 0
		AND
    		ioup.wDisable_Permanent = 0
		AND
    		wActionType = ''
		AND 
			wMType = 'IOU'
		GROUP BY
			ioup.wAgentCodeIn, ioup.wCurrCode
	),
	*/
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Deposit (B)
	cteChipB AS (
		SELECT
			ct.wAgentCodeIn			
			,ct.wCurrCode
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wChipB	
		FROM
			RollsMary.dbo.eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		INNER JOIN
			RollsMary.dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn =ct.wPeriodCodeIn
		WHERE 
			ct.wType = 'B'
			--and ct.wIsInternal='N'
			and ct.wAgentCodeIn =@sAgentCodeIn
			and p.wYear +p.wMonth <=@sYearMth						
		GROUP BY
			ct.wAgentCodeIn, ct.wCurrCode
	), 
	-- Get Deposit (I)
	cteChipI AS (
		Select			
			ct.wAgentCodeIn
			,ct.wCurrCode			
			,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0))	 AS wChipI
		FROM
			RollsMary.dbo.eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		INNER JOIN
			RollsMary.dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn =ct.wPeriodCodeIn
		WHERE
			wTranType = 'CS'
			AND wStatus = 'O'
			AND ct.wType = 'I'
			and ct.wAgentCodeIn =@sAgentCodeIn
			and p.wYear +p.wMonth <=@sYearMth 
		GROUP BY
			ct.wAgentCodeIn, ct.wCurrCode

		/*SELECT
			ct.wAgentCodeIn
			,ct.wCurrCode 
			,SUM(CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END * ct.wCashChip) AS wChipI	
		FROM
			eChipTran ct WITH (INDEX(PI_eChipTran08), NOLOCK)
		INNER JOIN
			dbo.mSettlePeriod p with (nolock) on p.wPeriodCodeIn =ct.wPeriodCodeIn
		WHERE
			ct.wType = 'I'
			and ct.wAgentCodeIn =@sAgentCodeIn
			and p.wYear +p.wMonth <=@sYearMth 
		GROUP BY
			ct.wAgentCodeIn, ct.wCurrCode
			*/
	),
	-- GET MONTHLY INTEREST, Capital, Hold Chip
    cteAgentBal AS (
		/*SELECT 
        	wAgentCodeIn, 
			mab.wCurrCode,
         --   SUM(wStoreCashChip) AS wChipB, 
		--	SUM(wStoreChip) AS wChipI, 
            SUM(wMthInterestAmt) AS wMthInterestAmt,
			SUM(wCapitalAmt) AS wCapitalAmt,
			SUM(wHoldChipAmt) AS wHoldChipAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
        INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
		LEFt JOIN
			(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp on mab.wCurrCode = cp.wCurr
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
        GROUP BY 
        	wAgentCodeIn, mab.wCurrCode
		*/
		SELECT
			cap.wAgentCodeIn, 
			cap.wCurrCode,
			--wFreezeAmt = SUM(CASE WHEN cap.wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wMthInterestAmt = SUM(CASE WHEN cap.wType = 'M' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
            wCapitalAmt = SUM(CASE WHEN (cap.wType = 'S') THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END),
		    wHoldChipAmt = SUM(CASE WHEN cap.wType = 'H' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)			
		FROM
			RollsMary.dbo.eCapitalTran cap WITH (NOLOCK)
		inner join 
			RollsMary.dbo.mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn=cap.wPeriodCodeIn
		where 
			p.wYear+p.wMonth<= @sYearMth 
			and cap.wAgentCodeIn =@sAgentCodeIn
		GROUP BY
			cap.wAgentCodeIn, cap.wCurrCode
	
    )
	, cteFreeze as (
		SELECT 						
			crf.wCurrCode,
			wFreezeAmtTotal=isnull(SUM(crf.wFreezeAmt - crf.wSettleAmt),0),
			wFreezeAmt = isnull(SUM((case when crf.wIOUAgentCodeIn=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0),
			wFreezeAmtUnderLine = isnull(SUM((case when crf.wIOUAgentCodeIn!=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0)
		FROM 
			RollsMary.dbo.eCapitalTranFreezeDtl crf with (nolock)
		WHERE
			crf.wAgentCodeIn = @sAgentCodeIn			
		group by 
			crf.wCurrCode	
	)
	/*,
	 cteAgentDnLvlBal AS (
		SELECT			
			cap.wCurrCode,
			wFreezeAmtUnderLine = SUM(CASE WHEN cap.wType = 'F' THEN CASE WHEN cap.wTranType='CS' THEN 1 ELSE -1 END * cap.wAmount ELSE 0 END)            
		FROM
			dbo.eCapitalTran cap WITH (NOLOCK)
		inner join 
			dbo.mSettlePeriod p WITH (NOLOCK) on p.wPeriodCodeIn=cap.wPeriodCodeIn
		inner join 
			#subAgentCodeInRolling ag on ag.wAgentCodeIn=cap.wAgentCodeIn
		where 
			p.wYear+p.wMonth<= @sYearMth 			
		GROUP BY
			cap.wCurrCode
    )
	*/
	,
	cteCommNet AS (
		Select 
			@pAgentCodeIn as wAgentCodeIn,
			wCurrCode,	
			wTotCommOrg as wComm
		from 
			#sAgentCommAndPoint
		/*
		select 
			e.wAgentCodeIn,
			e.wCurrCode,
			sum(e.wComm) as wComm 
		from 
			eSettleTranDtlSum_TryRun e 
		left join 
			(Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')) cp on e.wCurrCode = cp.wCurr
		where 
			wAgentCodeIn= @sAgentCodeIn
			and substring(wSettleTranNo ,4,6)=@sYearMth 
			and wTranType='H_Paid'
		group by 
			wAgentCodeIn, wCurrCode
			*/
    ),
	---
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get Rolling

	cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCustWinLoss, wCurrCode, wPeriodCodeIn, wStatus_Place from RollsMary.arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCustWinLoss, wCurrCode, wPeriodCodeIn, wStatus_Place from RollsMary.dbo.eRollTran WITH (nolock)
	), 
	cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wRolling, wCurrCode, wPeriodCodeIn from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wRolling, wCurrCode, wPeriodCodeIn from RollsMary.dbo.eRollTranDtl WITH (nolock)
	),
	cteRolling AS
	(
		SELECT 
			rt.wAgentCodeIn,
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRoll
    	FROM
        	RollsMary.dbo.mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	cteAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wPeriodCodeIn=s.wPeriodCodeIn
		INNER JOIN
        	cteAllRollTran rt WITH (NOLOCK) ON rt.wTranNo=rtd.wTranNo
		WHERE 
        	rt.wAgentCodeIn = @sAgentCodeIn 
		AND
        	s.wYear = @pYear AND s.wMonth = @pMonth
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		GROUP BY
			rt.wAgentCodeIn, rtd.wCurrCode
	),
	-- Get Rolling down lv
	cteRollDnLvl AS (
    	SELECT 
			rt.wAgentCodeIn,
			rtd.wCurrCode,
			sum(rtd.wRolling) AS wRollDnLvl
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
		--AND
		--	rt.wAgentCodeIn = @sAgentCodeIn
		AND 
			ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
		GROUP BY
			rt.wAgentCodeIn, rtd.wCurrCode
	),
	cteRollDnLvlHdr AS (
		Select wCurrCode ,
			   sum(wRollDnLvl) as wRollDnLvl
		from cteRollDnLvl
		group by wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get WinLoss
	cteWinLoss as (
		SELECT	rt.wAgentCodeIn, 
				ISNULL(rt.wCurrCode, 'HKD') AS wCurrCode,
				sum(rt.wCustWinLoss) as wWinLoss
		FROM 
			cteAllRollTran rt  WITH (NOLOCK)
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =rt.wPeriodCodeIn  
		WHERE 
				m.wYear+m.wMonth=@sYearMth
				and ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
				and rt.wAgentCodeIn= @sAgentCodeIn
				and rt.wStatus_Place ='C'
		GROUP BY 
				rt.wAgentCodeIn, rt.wCurrCode 
		/*
		SELECT 		
			cust.wAgentCodeIn As wAgentCodeIn,
			ISNULL(winloss.wCurrCode, 'HKD') AS wCurrCode,
			SUM(winloss.wWinloss) AS wWinLoss
		FROM 
			mCustomer AS cust
		INNER JOIN 
			eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
		--INNER JOIN 
		--	eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
		INNER JOIN 
			eRollTran rt  WITH (NOLOCK) ON rt.wTranNo =winloss.wRollTranNo   -- rd.wTranNo
		INNER JOIN 
			mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =rt.wPeriodCodeIn 
		WHERE winloss.wStatus = 'C'
			AND 
				wRealEndTime IS NOT NULL
			AND 
				rt.wAgentCodeIn = @sAgentCodeIn 
				--rd.wAgentCodeIn = @sAgentCodeIn 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX') 
			AND 
				m.wYear + m.wMonth = @sYearMth
				--rd.wYear + rd.wMonth = @sYearMth
		GROUP BY 
			cust.wAgentCodeIn, winloss.wCurrCode
	  */
	),
	 ctePitTranCapitalAmt
    AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	ctePitTranLevelAmt 
	AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
        ),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptc.PitTranRID =pt.RowID
		WHERE pt.RecStatus <>'D'
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get WinLoss downLv
	cteWinLossDnLvl as (
		SELECT 		
			ISNULL(cr.AgentCodeIn, ma.wAgentCodeIn) As wAgentCodeIn,
			ISNULL(pt.CurrCode, 'HKD') AS wCurrCode,
			SUM(ptsy.Winloss) AS wWinLossDnLvl
		FROM 
			dbo.Customer  cust WITH (NOLOCK)
			INNER JOIN dbo.CustomerRelate cr ON cr.CustomerRID=cust.RowID 
			INNER JOIN dbo.PitTran pt ON pt.RowID= cr.CustomerRID
			LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
			--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
			LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')		
			INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		--	RollsMary.dbo.mCustomer AS cust WITH (NOLOCK)		
	--	INNER JOIN 
	--		RollsMary.dbo.eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
	--	INNER JOIN 
	--		eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
		INNER JOIN 
			cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = pt.RollTranNo  -- rd.wTranNo
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn =rt.wPeriodCodeIn 
        INNER JOIN
        	#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
		WHERE pt.RecStatus <> 'D'
			AND 
				pt.CheckOutDT IS NOT NULL
		--	AND 
				--rd.wAgentCodeIn = @sAgentCodeIn 
		--		rt.wAgentCodeIn = @sAgentCodeIn 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE') 
			AND 
				--rd.wYear + rd.wMonth = @sYearMth
				m.wYear +m.wMonth = @sYearMth 
		GROUP BY 
			ISNULL(cr.AgentCodeIn, ma.wAgentCodeIn), pt.CurrCode
	),
	cteWinLossDnLvlHdr as (
		Select wCurrCode,
			sum(wWinLossDnLvl) as wWinLossDnLvl
		from cteWinLossDnLvl
		group by wCurrCode
	),
	--------------------------------------------------------------------------------------------------------------------------------    
	-- Get Expense
	cteExp AS
	(
    	/*
		SELECT 
			et.wAgentCodeIn,
			et.wCurCode AS wCurrCode,
    		SUM(CASE WHEN wExpGroup = '' THEN et.wAmount ELSE 0 END) AS wExp,
            SUM(CASE WHEN wExpGroup = 'UO' THEN et.wAmount ELSE 0 END) AS wExpUO
		FROM 
         	mSettlePeriod s 
		INNER JOIN
        	eExpTran et ON et.wPeriodCodeIn=s.wPeriodCodeIn
		WHERE
			wAgentCodeIn = @sAgentCodeIn
		AND
        	s.wYear=@pYear AND s.wMonth=@pMonth
		AND
			(wExpGroup = '' OR wExpGroup = 'UO')
		GROUP BY
			et.wAgentCodeIn, et.wCurCode
		*/
		Select @sAgentCodeIn as wAgentCodeIn, 
				wCurrCode, 
			   sum(wExpAmount) AS wExp,
			   sum(wCardExpAmountInt +wCardExpAmountExt) AS wExpUO	
		from #sDrinkList 
		group by wCurrCode 
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Drink (Share), Drink (Not Share)
	cteDrink AS
	(
		/*SELECT 
			com.wAgentCodeIn,
			cp.wCurr AS wCurrCode,
        	SUM(CASE WHEN c.wDrinkGrp = 0 THEN isnull(wDrinkShare,0) + isnull(wBFDrinkShare,0) - 
				isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END) AS wDrinkShare,
            SUM(CASE WHEN c.wDrinkGrp = 1 THEN isnull(wDrinkNonShare,0) + isnull(wBFDrinkNonShare,0) - 
				isnull(wExpense,0) - isnull(wExpenseC,0) ELSE 0 END) AS wDrinkNonShare,
            SUM(isnull(wComm,0)) AS wComm
		FROM 
        	#CommList com
        LEFT JOIN
        	mCompany c ON com.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr
		GROUP BY com.wAgentCodeIn, cp.wCurr
		*/
		Select @sAgentCodeIn as wAgentCodeIn,  wCurrCode, 
				--sum((case when RowID=0 then wNextFDShareAmt else 0 end)) as wDrinkShare,
				--sum((case when RowID=1 then wNextFDNonShareAmt else 0 end)) as wDrinkNonShare,
				--sum(wCommAmount) as wComm	
				sum((case when RowID=0 then wNextFDShareNetAmt else 0 end)) as wDrinkShare,
				sum((case when RowID=1 then wNextFDNonShareNetAmt else 0 end)) as wDrinkNonShare,
				sum(wCommNetAmt) as wComm	
		from #sDrinkList 
		group by wCurrCode 
	),
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Bonus Points
	cteBonusPoint AS
	(
		SELECT bp.wAgentCodeIn, 
			   cp.wCurr AS wCurrCode,
			   SUM(wPoints) AS wBonusPoint
		FROM RollsMary.dbo.vwBonusPoints bp
        LEFT JOIN
        	RollsMary.dbo.mCompany c WITH (NOLOCK) ON bp.wCompNo = c.wCompNo
		LEFT JOIN
        	(Select * from RollsMary.dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr
		WHERE wAgentCodeIn = @sAgentCodeIn
			AND wYearMth = @sPrvYearMth
		GROUP BY bp.wAgentCodeIn, cp.wCurr
	)
	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Freeze IOU
	/*
	cteFreezeIOU AS (
		/*SELECT
			wAgentCodeIn = al.wLvlAgentCodeIn,
			ab.wCurrCode, 
			wFreezeAmtTotal=isnull(SUM(ab.wFreezeAmt),0),
			wFreezeAmt=isnull(SUM(CASE WHEN ab.wAgentCodeIn = al.wLvlAgentCodeIn THEN ab.wFreezeAmt END),0),
			wFreezeAmtUnderLine=isnull(SUM(CASE WHEN ab.wAgentCodeIn != al.wLvlAgentCodeIn THEN ab.wFreezeAmt END),0)	   
		FROM 
			dbo.mAgentBal ab
		INNER JOIN
			dbo.mAgentLevel al ON ab.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN
			dbo.fnGetCurrList('', 'HKD', '', '', '') cur ON ab.wCurrCode = cur.wCurr
		WHERE
			al.wLvlAgentCodeIn = @pAgentCodeIn
		AND
			al.wExpireYearMth = ''
		group by al.wLvlAgentCodeIn, ab.wCurrCode
		*/
		/*
		SELECT 			
			crf.wAgentCodeIn,
			crf.wCurrCode,
			wFreezeAmtTotal=isnull(SUM(crf.wFreezeAmt - crf.wSettleAmt),0),
			wFreezeAmt = isnull(SUM((case when crf.wIOUAgentCodeIn=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0),
			wFreezeAmtUnderLine = isnull(SUM((case when crf.wIOUAgentCodeIn!=crf.wAgentCodeIn then (crf.wFreezeAmt - crf.wSettleAmt) else 0 end)),0)
		FROM 
			dbo.eCapitalTranFreezeDtl crf	
		WHERE
			crf.wAgentCodeIn = @pAgentCodeIn			
		group by 
			crf.wAgentCodeIn, crf.wCurrCode			
		*/		
		SELECT 	
			crf.wAgentCodeIn,
			crf.wCurrCode,
			wFreezeAmtTotal=SUM(crf.wFreezeAmt),
			wFreezeAmt = SUM((case when crf.wIOUAgentCodeIn=crf.wAgentCodeIn then crf.wFreezeAmt else 0 end)),
			wFreezeAmtUnderLine = SUM((case when crf.wIOUAgentCodeIn!=crf.wAgentCodeIn then crf.wFreezeAmt else 0 end))
		FROM 
			dbo.eCapitalTranFreezeDtl crf with (nolock)
		where 
			wAgentCodeIn = @sAgentCodeIn
			and wStartDate <=@sCutOffDate
			and wOrgDate <=@sCutOffDate 
			and (wEndDate > @sCutOffDate or wEndDate is null)
		group by 
			crf.wAgentCodeIn, crf.wCurrCode	

	)
	*/
	--------------------------------------------------------------------------------------------------------------------------------
	-- exec uoa.spqGetUoAgentSummary_V2 '1000010180'
	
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
			ISNULL(wComm, 0) AS wComm,
			ISNULL(wRoll,0) AS wRoll,
			ISNULL(wRollDnLvl, 0) AS wRollDnLvl,
			ISNULL(wDrinkShare,0) AS wDrinkShare,
			ISNULL(wDrinkNonShare,0) AS wDrinkNonShare,
			ISNULL(wBonusPoint, 0) AS wBonusPoint,
			ISNULL(wWinLoss, 0) AS wWinLoss,
			ISNULL(wWinLossDnLvl, 0) AS wWinLossDnLvl,
			ISNULL(wExp, 0)+ISNULL(wExpUO, 0) As wExp,
			ISNULL(wHoldChipAmt, 0) AS wHoldChipAmt,
			--ISNULL(wFreezeAmtTotal,0) AS wFreezeAmtTotal,
			(ISNULL(wFreezeAmt,0) +  ISNULL(wFreezeAmtUnderLine,0)) AS wFreezeAmtTotal,			
			ISNULL(wFreezeAmt,0) AS wFreezeAmt,
			ISNULL(wFreezeAmtUnderLine,0) AS wFreezeAmtUnderLine
	FROM
		(
	SELECT  cl.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, chipB.wChipB, chipI.wChipI, mab.wMthInterestAmt, mab.wCapitalAmt, 
			r.wRoll, rdlv.wRollDnLvl, wl.wWinLoss, wldlv.wWinLossDnLvl, e.wExp, e.wExpUO, d.wDrinkShare, d.wDrinkNonShare, commNet.wComm, bp.wBonusPoint, mab.wHoldChipAmt,
			--mab.wFreezeAmt, 
			Freeze.wFreezeAmt,
			Freeze.wFreezeAmtUnderLine
			--agdnbal.wFreezeAmtUnderLine
	FROM 
		@sCurrLst cl 
		LEFT JOIN cteIOU AS i ON i.wCurrCode=cl.wCurrCode 
		LEFT JOIN cteIOUPenalty AS ip ON cl.wCurrCode = ip.wCurrCode
		LEFT JOIN cteAgentBal as mab ON  cl.wCurrCode = mab.wCurrCode
		LEFT JOIN cteRolling AS r ON  cl.wCurrCode = r.wCurrCode
		--LEFT JOIN cteRollDnLvl AS rdlv ON cl.wCurrCode = rdlv.wCurrCode
		LEFT JOIN cteRollDnLvlHdr AS rdlv ON cl.wCurrCode = rdlv.wCurrCode
		LEFT JOIN cteWinLoss AS wl ON cl.wCurrCode = wl.wCurrCode
		--LEFT JOIN cteWinLossDnLvl AS wldlv ON cl.wCurrCode = wldlv.wCurrCode
		LEFT JOIN cteWinLossDnLvlHdr AS wldlv ON cl.wCurrCode = wldlv.wCurrCode
		LEFT JOIN cteExp AS e ON cl.wCurrCode = e.wCurrCode
		LEFT JOIN cteDrink AS d ON cl.wCurrCode = d.wCurrCode
		LEFT JOIN cteBonusPoint AS bp ON cl.wCurrCode = bp.wCurrCode
		--LEFT JOIN cteFreezeIOU as freeze on freeze.wCurrCode =cl.wCurrCode
		--LEFT JOIN cteAgentDnLvlBal as agDnBal on agDnBal.wCurrCode=cl.wCurrCode
		LEFT JOIN cteCommNet AS commNet on commNet.wCurrCode =cl.wCurrCode 
		LEFT JOIN cteChipB as chipB on chipB.wCurrCode=cl.wCurrCode
		LEFT JOIN cteChipI as chipI on chipI.wCurrCode=cl.wCurrCode
		LEFT JOIN cteFreeze as Freeze on Freeze.wCurrCode=cl.wCurrCode
	) rn
	

	 
	--(
	--SELECT i.wAgentCodeIn, i.wCurrCode, i.wIOU, i.wIOUOverdue, ip.wIOUPenalty, mab.wChipB, mab.wMthInterestAmt,
	--		r.wRoll, rdlv.wRollDnLvl, wl.wWinLoss, wldlv.wWinLossDnLvl, e.wExp, d.wDrinkShare, d.wDrinkNonShare, d.wComm, bp.wBonusPoint
	--FROM 
	--	cteIOU AS i 
	--	LEFT JOIN cteIOUPenalty AS ip ON i.wAgentCodeIn = ip.wAgentCodeIn and i.wCurrCode = ip.wCurrCode
	--	LEFT JOIN cteAgentBal as mab ON mab.wAgentCodeIn = i.wAgentCodeIn and i.wCurrCode = mab.wCurrCode
	--	LEFT JOIN cteRolling AS r ON i.wAgentCodeIn = r.wAgentCodeIn and i.wCurrCode = r.wCurrCode
	--	LEFT JOIN cteRollDnLvl AS rdlv ON i.wAgentCodeIn = rdlv.wAgentCodeIn and i.wCurrCode = rdlv.wCurrCode
	--	LEFT JOIN cteWinLoss AS wl ON i.wAgentCodeIn = wl.wAgentCodeIn and i.wCurrCode = wl.wCurrCode
	--	LEFT JOIN cteWinLossDnLvl AS wldlv ON i.wAgentCodeIn = wldlv.wAgentCodeIn and i.wCurrCode = wldlv.wCurrCode
	--	LEFT JOIN cteExp AS e ON i.wAgentCodeIn = e.wAgentCodeIn and i.wCurrCode = e.wCurrCode
	--	LEFT JOIN cteDrink AS d ON i.wAgentCodeIn = d.wAgentCodeIn and i.wCurrCode = d.wCurrCode
	--	LEFT JOIN cteBonusPoint AS bp ON i.wAgentCodeIn = bp.wAgentCodeIn and i.wCurrCode = bp.wCurrCode
	--) rn
	--RIGHT JOIN
	--	@sCurrLst cl ON rn.wCurrCode = cl.wCurrCode
	
	--IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
	--	DROP TABLE #CommList
	IF OBJECT_ID('tempdb..#sDrinkList') IS NOT NULL
		DROP TABLE #sDrinkList
	IF OBJECT_ID('tempdb..#sAgentCommAndPoint') IS NOT NULL
		DROP TABLE #sAgentCommAndPoint		
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling		
	
END
/*
    -- Get IOU Under (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
	  	SELECT 
        	--@sSubIOUAmount = SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
			@sSubIOUAmount = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
							--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eIOUTran e WITH (NOLOCK)
        INNER JOIN
        	#subAgentCodeInIOU al ON e.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
	        e.wAgentCodein != @sAgentCodeIn 
        AND
        	wTranType IN ('SO','IO','CIO')
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

    -- Get Sub IOU Penalty
    SELECT 
    	--@sSubIOUPenalty = SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
		@sSubIOUPenalty = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(ISNULL(wCurPenaltyHKD,0) - ISNULL(wTotSettleAmtHKD,0))
							--ELSE  SUM(ISNULL(wCurPenalty,0) - ISNULL(wTotSettleAmt,0)) END
    FROM
    	eIOUPenalty ioup WITH (NOLOCK)
    INNER JOIN
    	#subAgentCodeInIOU al ON iouP.wAgentCodeIn = al.wAgentCodeIn 
	LEFT JOIN 
			mCompany mc on ioup.wCompNo = mc.wCompNo
    WHERE
		ioup.wAgentCodein != @sAgentCodeIn 
	AND
    	ioup.wStatus = 'O'
    AND
    	wActionType = ''
    AND
    	iouP.wDisable_Current = 0 AND iouP.wDisable_Permanent = 0   
	AND 
		wMType = 'IOU'		     
  --  AND 
		--(@pLocation = '' or wLocation = @pLocation)
		--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
	--AND 
	--	(@pCurrCode = '' OR iouP.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get IOU Y (營運數)
    	SELECT 
        	@sSpIOUAmount_Y = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0))
								--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='Y'
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)

	-- Get IOU F (海外數)
    	SELECT 
        	@sSpIOUAmount_F = 0 --CASE WHEN (@pCurrCode = '' OR @pCurrCode = 'HKD') THEN SUM(isnull(wAmountHKD,0) - isnull(wTotSetAmtHKD,0)) 
							--ELSE SUM(isnull(wAmount,0) - isnull(wTotSetAmt,0)) END
        FROM
        	eSpecialIOUTran e WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
        WHERE
			wAgentCodeIn = @sAgentCodeIn
        AND
        	wCheckOutDateTime IS NOT NULL
        AND
        	wTranType IN ('SO','IO','CIO') And wType ='F'
        AND
        	e.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR e.wCurrCode = @pCurrCode)
            
	-- Get Sub SP IOU (下線營運數, 下線海外數)
   		SELECT 
       		@sSpSubIOUAmountY = SUM(CASE WHEN wType = 'Y' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END),
       		@sSpSubIOUAmountF = SUM(CASE WHEN wType = 'F' THEN (ISNULL(wAmount, 0) - ISNULL(wTotSetAmt, 0)) * wFxRate END)
		FROM
			eSpecialIOUTran siou WITH (NOLOCK)
		INNER JOIN
			#subAgentCodeInIOU al ON siou.wAgentCodeIn = al.wAgentCodeIn
		LEFT JOIN 
			mCompany mc on siou.wCompNo = mc.wCompNo
		WHERE
			siou.wType In ('F','Y')
        AND
        	wCheckOutDateTime IS NOT NULL
		AND
			siou.wAgentCodein != @sAgentCodeIn 
		AND
			RIGHT(wTranType, 1) = 'O'
		AND
			siou.wStatus = 'O'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR siou.wCurrCode = @pCurrCode)

	--------------------------------------------------------------------------------------------------------------------------------
	-- Get Deposit (I)
    	SELECT
            --@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0)) 
			@sIAmount = SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0) *  ISNULL(cp.wFxRate, 1)) 
        FROM
        	eChipTran c WITH (NOLOCK)
		LEFT JOIN 
			mCompany mc on c.wCompNo = mc.wCompNo
		LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON c.wCurrCode = cp.wCurr 
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
        AND
        	wTranType = 'CS'
        AND
        	c.wStatus = 'O'
		AND
			wType = 'I'
		--AND 
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp) 
		--AND 
		--	(@pCurrCode = '' OR cp.wCurr = @pCurrCode)


     
	--------------------------------------------------------------------------------------------------------------------------------       
	-- GET MONTHLY INTEREST
    ;WITH cteAgentBal AS (
		SELECT 
        	wAgentCodeIn, 
            SUM(wStoreCashChip * cp.wFxRate) AS wStoreCashChip, 
            SUM(wMthInterestAmt * cp.wFxRate) AS wMthInterestAmt,
			SUM(wCapitalAmt * cp.wFxRate) AS wCapitalAmt,
            SUM(wYellowAmt * cp.wFxRate) AS wYellowAmt
		FROM
        	mAgentBal mab WITH (NOLOCK)
        INNER JOIN 
			mCompany mc ON mab.wCompNo = mc.wCompNo
		LEFt JOIN
			(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp on mab.wCurrCode = cp.wCurr
        WHERE
        	wAgentCodeIn = @sAgentCodeIn
		--AND
			--wCurrCode = (SELECT TOP 1 wCurrCode FROM mCompany WHERE wLocation = @pLocation)
			--(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)  
		--AND 
		--	(@pCurrCode = '' OR mab.wCurrCode = @pCurrCode)
        GROUP BY 
        	wAgentCodeIn
    )
    
    	SELECT
        	@sMthInterestAmount = wMthInterestAmt
        FROM
        	cteAgentBal ab
		WHERE
        	ab.wAgentCodeIn = @sAgentCodeIn
	
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)
    	SELECT
			@sBFExpAmount = SUM(CASE WHEN c.wDrinkGrp = 0 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END),
            @sBFExpWynnAmount = SUM(CASE WHEN c.wDrinkGrp = 1 THEN (bft.wInAmt - bft.wOutAmt) * bft.wFxRate ELSE 0 END) 
		FROM 
        	mSettlePeriod s WITH (NOLOCK) 
		INNER JOIN
        	eBFTran bft WITH (NOLOCK) ON bft.wPeriodCodeIn_Process=s.wPeriodCodeIn
        LEFT JOIN
        	mCompany c WITH (NOLOCK) ON bft.wCompNo = c.wCompNo
        WHERE
        	wAgentCodeIn = @sAgentCodeIn 
        AND 
        	wItemGrp = 'BFEXP'
		AND 
        	s.wYear + s.wMonth <= @pYear + @pMonth
		AND 
        	NOT (bft.wActionType = 'ADJ' And bft.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth) 
		--AND
		--	(@pLocation = '' or wLocation = @pLocation)
			--(@pLocationGrp = '' or wLocation = @pLocationGrp)
		--AND 
		--	(@pCurrCode = '' OR bft.wCurrCode = @pCurrCode)

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process)
	-- When @sPrvMthEndExist ='Y', 先顯示
   
		Select 
        @sBFDrinkAmount = SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) 
			From mSettlePeriod s 
			inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From eBFTranSettle b 
						inner join eBFTran e on e.RowID=b.wSettleRID
						inner join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
					Where e.wItemGrp = 'DRINK' And e.wActionType!='' And e.wAgentCodeIn=@sAgentCodeIn 
						AND s.wYear + s.wMonth <= @pYear + @pMonth 
						AND NOT (e.wActionType = 'ADJ' And e.wSettleTranNo <>'' And s.wYear + s.wMonth = @pYear + @pMonth)
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' And e.wAgentCodeIn=@sAgentCodeIn
				And s.wYear + s.wMonth <= @pYear + @pMonth 
				And e.wExpirePeriod >= @pYear + @pMonth
				And @sPrvMthEndExist = 'Y'
*/


    --------------------------------------------------------------------------------------------------------------

  --  SELECT 
  --  	wAgentCode,
  --      wAgentCodeIn,
		--wTotalIouAmount = ISNULL(@sIOUAmount,0) + ISNULL(@sSubIOUAmount,0) + 
  --      				  ISNULL(@sSpIOUAmount_Y,0) + ISNULL(@sSpSubIOUAmountY,0) +
  --                        ISNULL(@sSpIOUAmount_F,0) + ISNULL(@sSpSubIOUAmountF,0),
  --      ISNULL(@sIOUAmount,0) AS wIOUAmount,
		--ISNULL(@sSubIOUAmount,0) AS wSubIOUAmount,
  --      ISNULL(@sIOUPenalty,0) AS wIOUPenalty,
		--ISNULL(@sSubIOUPenalty,0) AS wSubIOUPenalty,
		--ISNULL(@sSpIOUAmount_Y,0) AS wSpIOUAmount_Y,
  --      ISNULL(@sSpSubIOUAmountY,0) AS wSpSubIOUAmountY,
  --      ISNULL(@sSpIOUAmount_F,0) AS wSpIOUAmount_F,
  --      ISNULL(@sSpSubIOUAmountF,0) AS wSpSubIOUAmountF,
  --      ISNULL(@sIAmount,0) AS wIAmount,
  --      ISNULL(@sBAmount,0) AS wBAmount,
  --      ISNULL(@sMthInterestAmount, 0) AS wMthInterestAmount,
  --      ISNULL(@sRollingAmount,0) AS wRollingAmount,
  --      ISNULL(@sRollingAmountLine, 0) AS wRollingAmountLine,
  --      ISNULL(@sExpAmount,0) AS wExpAmount, -- Didn't Cal
  --      ISNULL(@sExpAmountUO,0) AS wExpAmountUO, -- Didn't Cal
		--ISNULL(@sBFExpAmount,0) AS wBFExpAmount,
		--ISNULL(@sBFDrinkAmount,0) AS wBFDrinkAmount, -- Didn't Cal
		--ISNULL(@sDrinkShareAmount,0) - ISNULL(@sBFExpAmount, 0) AS wDrinkShareAmount,
		--ISNULL(@sDrinkNonShareAmount,0) - ISNULL(@sBFExpWynnAmount,0) AS wDrinkNonShareAmount,
		--ISNULL(@sCommAmount,0) AS wCommAmount
  --  FROM
  --  	mAgent WITH (NOLOCK)
  --  WHERE
  --  	wAgentCodeIn = @sAgentCodeIn








GO
