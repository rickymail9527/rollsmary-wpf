SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [test].[spqGetAgentSummary_AmountByCageCurrCode]
(
	/*		
		exec spqGetAgentSummary_AmountByCage '1000010016', '2013', '02', '', 'Y'	-- A
		exec spqGetAgentSummary_AmountByCage '1000010180', '2013', '02', '', 'Y'	-- AA1
	*/
	@pAgentCodeIn AS VARCHAR(20),
	@pYear AS VARCHAR(4),
	@pMonth AS VARCHAR(2),
	@pCardCodeIn AS nvarchar(10),
    @pShowCommDrink AS	VARCHAR(1) = 'N',
	@pLocation AS NVARCHAR(15) = '',
	@pCurrCode AS NVARCHAR(5) = 'HKD',
	@pShowCountry AS NVARCHAR(1) ='N' 
)
AS
BEGIN
	SET NOCOUNT ON

    -- Jay: Clone for VS get DataStructure ------
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCompNo				int,
        wCageCodeIn			NVARCHAR(20),
        wAgentCodeIn		NVARCHAR(20),
        wCompCName			NVARCHAR(30),
        wCageCName			NVARCHAR(30),
        wIOUAmount			NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount	NUMERIC (18,4) DEFAULT 0,
        wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
        wRollingAmount		NUMERIC (22,4) DEFAULT 0,
        wExpAmount			NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO		NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount		NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount		NUMERIC (18,4) DEFAULT 0,
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		wCommAmount			NUMERIC (18,4) DEFAULT 0
	);
    -- End ---------------------------------------

    CREATE TABLE #RtnList 
    (
    	RowID			BIGINT,
		wCompNo			int,
        wCageCodeIn		NVARCHAR(20),
        wAgentCodeIn	NVARCHAR(20),
        wCompCName		NVARCHAR(30),
        wCageCName		NVARCHAR(30),
        wIOUAmount		NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount NUMERIC (18,4) DEFAULT 0,
        wIAmount		NUMERIC (18,4) DEFAULT 0,
        wBAmount		NUMERIC (18,4) DEFAULT 0,
        wRollingAmount	NUMERIC (22,4) DEFAULT 0,
        wExpAmount		NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO	NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount	NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkShareAmount NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		wCommAmount		NUMERIC (18,4) DEFAULT 0
	);
	CREATE TABLE #CommList 
    (	
		wCompNo int,    	
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(18),
    	wComm NUMERIC (18,4) default 0,
    	wBFDrinkShare NUMERIC (18,4) default 0,
    	wBFDrinkNonShare NUMERIC (18,4) default 0,
    	wDrinkShare NUMERIC (18,4) default 0,
    	wDrinkNonShare NUMERIC (18,4) default 0,
    	wExpense NUMERIC (18,4) default 0,
    	wExpenseC NUMERIC (18,4) default 0
    );
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- SHR_MODE ----------------------------------------------------------------	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(18)
    )

    Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	    
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @pShowCommDrink = 'N';
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sShowIOU varchar(1),  @sShowIOU_DnLv varchar(1), @sShowDeposit varchar(1), @sShowDepositCard varchar(1), @sShowRoll varchar(1), @sShowRoll_DnLv varchar(1)
	Declare @sShowExp varchar(1), @sShowComm varchar(1), @sShowDrink varchar(1), @sYearMth varchar(6)
	Declare @sPrvYearMth nvarchar(6), @sPrvMthEndExist nvarchar(1), @sLineGrp nvarchar(10)
	Declare @sCutOffDate Datetime
	--
	SET @sYearMth = @pYear + @pMonth;
	--- In ('V','P','Q','F')		
		--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
		--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	Select @sLineGrp = g.wLineGrp 
		From mAgent m inner join 
			(select wLineGrp from dbo.fnSettleExcludeLineGrp('',@sYearMth, '')) g
		on g.wLineGrp=m.wLineGrp Where wAgentCodeIn = @pAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	end		
	-- If CardCodeIn is not empty, check which info can show
	Select @sShowIOU = 'Y', @sShowIOU_DnLv = 'Y', @sShowDeposit = 'Y', @sShowDepositCard = 'Y', @sShowRoll = 'Y', @sShowRoll_DnLv = 'Y', @sShowExp = 'Y', @sShowComm = 'Y', @sShowDrink = 'Y';
	IF (@pCardCodeIn != '')
	BEGIN
		Select @sShowIOU = wShowIOU, @sShowIOU_DnLv = wShowIOU_DnLv, @sShowDeposit = wShowDeposit, @sShowDepositCard = wShowDepositCard, @sShowRoll = wShowRoll, @sShowRoll_DnLv = wShowRoll_DnLv,
			   @sShowExp = wShowExp, @sShowComm = wShowComm, @sShowDrink = wShowDrink
			From mAgentCard Where wCardCodeIn = @pCardCodeIn
	END
	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	Set @sPrvYearMth = Convert(nvarchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@sYearMth,4)+'/'+Right(@sYearMth,2)+'/01')), 112)
	IF (@sYearMth <='201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN	
		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>0 THEN 'Y' ELSE 'N' END) From eSettleTran 
			Where wYearMth=@sPrvYearMth And wSettleLineGrp = @sLineGrp
		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V' SET @sPrvMthEndExist = 'Y'
	END
	-- Get Current Date of Shift
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	Set @sCutOffDate = CONVERT(date, Getdate())
	--------------------------------------------------------------------------------------------------------------------------------
	IF @pShowCommDrink = 'Y'
    BEGIN
	Insert into #CommList
		EXEC spqGetAgentCommDrink 0, @sYearMth, @pAgentCodeIn, '', 'N', 'N', '';
    END
--select * from #CommList;return;
	--------------------------------------------------------------------------------------------------------------------------------
    PRINT @sShowRoll;
	;With TmpAllIOUTran as (
		Select e.wCompNo, sum(isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0)) as wAmount,
			   sum((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN 
    				isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount
			From eIOUTran e        	
		WHERE
        	e.wTranType IN ('SO','IO','CIO') 
			AND @sShowIOU = 'Y'			
			And e.wStatus = 'O'
			And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
		Group by e.wCompNo
		Union all
		Select e.wCompNo, sum(isnull(e.wAmountHKD,0) - isnull(e.wTotSetAmt,0)) as wAmount,
			   sum((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN 
    				isnull(e.wAmountHKD,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount
			From eSpecialIOUTran e        	
		WHERE
			e.wTranType IN ('SO','IO','CIO','TSO','CWO') 
			And e.wType In ('F','Y')
			And @sShowIOU = 'Y'			
			And e.wStatus = 'O'
			And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
			And @sSHRInterfaceOn = 'Y'
		Group by e.wCompNo
	)
	INSERT INTO
    	#RtnList	
	SELECT
    	ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        comp.wCompNo, cage.wCageCodeIn as wCageCodeIn,
        @pAgentCodeIn AS wAgentCodeIn,
    	comp.wCName AS wCompCName,
    	cage.wCName AS wCageCName,        
        iou.wAmount AS wIOUAmount,
        iou.wIOUExpireAmount AS wIOUExpireAmount,
        chip.wIAmount as wIAmount,
		chipb.wBAmount as wBAmount,
        rolling.wAmount AS wRollingAmount,
        exp.wAmount AS wExpAmount,
        exp.wUOAmount AS wExpAmountUO,
		bfExp.wBFExpAmount as wBFExpAmount,
		bfdrink.wBFDrinkAmount as wBFDrinkAmount, 
		dks.wDrink_Share as wDrink_Share,
		dkns.wDrink_NonShare as wDrink_NonShare,
		comm.wComm as wComm
    FROM
    	mCompany comp inner join mCage cage on comp.wCompNo = cage.wCompNo 
    LEFT JOIN
-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
    	(SELECT wCompNo, SUM(wAmount) AS wAmount, SUM(wIOUExpireAmount) as wIOUExpireAmount
        FROM
        	TmpAllIOUTran
        GROUP BY
        	wCompNo 
        ) AS iou ON iou.wCompNo = comp.wCompNo 
    LEFT JOIN
-- Get Deposit (I)
    	(SELECT wCompNo,
            SUM(isnull(wCashChip,0) + isnull(wNNChip,0) - 
				isnull(wTotSetAmt_Cash,0) - isnull(wTotSetAmt_NN,0)) AS wIAmount
        FROM
        	eChipTran
        WHERE
        	wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
        AND
        	wTranType = 'CS'
        AND
        	wStatus = 'O'
		AND
			(@sShowDeposit = 'Y' And wType = 'I') 
        GROUP BY
        	wCompNo 
        ) AS chip ON chip.wCompNo =comp.wCompNo 
    LEFT JOIN
-- Get Deposit (B)
    	(SELECT wCompNo,
            SUM((CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END) * 
				(isnull(wCashChip,0) + isnull(wNNChip,0))) AS wBAmount
        FROM
        	eChipTran
        WHERE
        	wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
		AND
			(@sShowDepositCard = 'Y' And wType = 'B')
        GROUP BY
        	wCompNo 
        ) AS chipb ON chipb.wCompNo =comp.wCompNo 
    LEFT JOIN
-- Get Rolling
    	(Select rd.wCompNo , sum(rd.wRolling) as wAmount 
    			From mSettlePeriod s 
				inner Join eRollTranDtl rd on rd.wPeriodCodeIn=s.wPeriodCodeIn
				inner Join eRollTran t on t.wTranNo=rd.wTranNo				
			Where t.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
				And s.wYear=@pYear And s.wMonth=@pMonth And @sShowRoll = 'Y'
				AND ISNULL(t.wShowType,'') in ('','BX')
			Group by rd.wCompNo 
		) AS rolling ON rolling.wCompNo  = comp.wCompNo 
    LEFT JOIN
-- Get Expense ('' - 食飛)
    	(SELECT 
    		tmp.wCompNo, SUM(CASE WHEN wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount,
            SUM(CASE WHEN wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
		 FROM mSettlePeriod s 
			inner Join eExpTran tmp on tmp.wPeriodCodeIn=s.wPeriodCodeIn
		 WHERE
        		wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
			AND
        		s.wYear=@pYear And s.wMonth=@pMonth
			--AND
			--	(wExpGroup = '' OR wExpGroup = 'UO')
			AND
				@sShowExp = 'Y'
        GROUP BY
        	tmp.wCompNo  
        ) AS exp ON exp.wCompNo = comp.wCompNo 
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	Left Join
    	(SELECT
			tmp.wCompNo, SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM mSettlePeriod s 
			inner Join eBFTran tmp on tmp.wPeriodCodeIn_Process=s.wPeriodCodeIn
        WHERE
        	wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList) 
			And wItemGrp = 'BFEXP'
        	--And SUBSTRING(tmp.wPeriodCodeIn, 4,6) <= @pYear+@pMonth
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND NOT (tmp.wActionType = 'ADJ' And s.wYear + s.wMonth = @pYear + @pMonth
						And (isnull(tmp.wSettleTranNo,'') <>'')) 
		--AND
		--	wExpGroup = 'BFEXP'
		AND
			@sShowExp = 'Y'
        GROUP BY
        	tmp.wCompNo 
        ) AS bfExp ON bfExp.wCompNo  = comp.wCompNo 

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	-- When @sPrvMthEndExist ='Y', 先顯示  -- So will not show when 未月結, 但又到左下一個月 (eg. 31號-5號)
	LEft Join
		(Select e.wCompNo, SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) as wBFDrinkAmount
			From mSettlePeriod s 
			inner join eBFTran e on e.wPeriodCodeIn_Process = s.wPeriodCodeIn 
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From eBFTranSettle b 
						inner join eBFTran e on e.RowID=b.wSettleRID
						inner join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
					Where e.wItemGrp = 'DRINK' And e.wActionType!='' 
						And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList) 
						AND s.wYear + s.wMonth <= @pYear + @pMonth 
						-- Add this to filter all deduct which is create at current month monthend and instant settle,
						-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
						AND NOT (e.wActionType = 'ADJ' And s.wYear + s.wMonth = @pYear + @pMonth
									And (isnull(e.wSettleTranNo,'')<>''))
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' 
				And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
				And s.wYear + s.wMonth <= @pYear + @pMonth 
				And (e.wExpirePeriod = '' Or e.wExpirePeriod >= @pYear + @pMonth)
				And @sPrvMthEndExist = 'Y'	
			Group by e.wCompNo
		 ) as bfDrink on bfDrink.wCompNo = comp.wCompNo 
-- Get Drink (Share)
	Left Join
		(Select wCompNo, sum(wDrinkShare) as wDrink_Share
		 From #CommList
		 Group by wCompNo
		) as dks on dks.wCompNo = comp.wCompNo
-- Get Drink (Not Share)
	Left Join
		(Select wCompNo, sum(wDrinkNonShare) as wDrink_NonShare
		 From #CommList
		 Group by wCompNo
		) as dkns on dkns.wCompNo = comp.wCompNo
-- Get Comm
	Left Join
		(Select wCompNo, sum(wComm) as wComm
		 From #CommList
		 Group by wCompNo
		) as comm on comm.wCompNo = comp.wCompNo
	where comp.wStatus <> 'T'		
	Order by comp.wSortSeq;
    --------------------------------------------------------------------------------------------------------------
    INSERT INTO
    	#RtnList
    SELECT
    	0,
		0 as wCompNo,
        0 AS wCageCodeIn,
        @pAgentCodeIn AS wAgentCodeIn,
    	'總計' AS wCompCName,
    	'總計' AS wCageCName,        
        SUM(wIOUAmount) AS wIOUAmount,
        SUM(wIOUExpireAmount) AS wIOUExpireAmount,
        SUM(wIAmount), SUM(wBAmount),
        SUM(wRollingAmount) AS wRollingAmount,
        SUM(wExpAmount) AS wExpAmount,
        SUM(wExpAmountUO) AS wExpAmountUO,
		SUM(wBFExpAmount) as wBFExpAmount,
		SUM(wBFDrinkAmount) as wBFDrinkAmount,
		SUM(wDrinkShareAmount) AS wDrinkShareAmount,
		SUM(wDrinkNonShareAmount) AS wDrinkNonShareAmount,
		SUM(wCommAmount) AS wCommAmount
    FROM
    	#RtnList
    --------------------------------------------------------------------------------------------------------------

    SELECT rl.* FROM #RtnList rl ORDER BY RowId

    --SELECT * FROM @sRtnLst

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spqGetAgentSummary_IOUStatus]    Script Date: 10/23/2012 23:05:59 ******/
SET ANSI_NULLS ON





GO
