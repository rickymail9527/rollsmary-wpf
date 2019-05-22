SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetFoodDrinkBalByDrinkGrp]
(
	/*
		exec spqGetFoodDrinkBalByDrinkGrp '1000010317', 10,'201410','mac01'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 0,'201405','mac01'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 10,'201405'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 0,'201406', 'philip01'
		exec spqGetFoodDrinkBalByDrinkGrp '2300029886', 10,'201410'

		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 0,'201406', 'mac01'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCompNo AS INT,
	@pYearMth AS VARCHAR(6) ='',
	@pLocationGrp	AS VARCHAR(15) = ''
	
)
AS
BEGIN
	SET NOCOUNT ON

    -- Clone for VS get DataStructure ------
    DECLARE @sRtnLst TABLE
    (
    	RowID			INT,
		--wCompNo			int,
  --      wCageCodeIn		NVARCHAR(20),
  --      wAgentCodeIn	NVARCHAR(20),
  --      wCompCName		NVARCHAR(30),
  --      wCageCName		NVARCHAR(30),
        wExpAmount		NUMERIC(18,4) DEFAULT 0, -- 消費
		wCardExpAmountInt	NUMERIC(18,4) DEFAULT 0, -- 卡消費內
		wCardExpAmountExt	NUMERIC(18,4) DEFAULT 0, -- 卡消費外
		wBFExpAmount	NUMERIC(18,4) DEFAULT 0, -- 欠前
		wBFDrinkAmount	NUMERIC(18,4) DEFAULT 0, -- 食津累數
		wDrinkShareAmount NUMERIC(18,4) DEFAULT 0, -- 津貼 共用
		wDrinkNonShareAmount NUMERIC(18,4) DEFAULT 0, -- 津貼 不共用
		wBonusPoints		NUMERIC (18,4) DEFAULT 0, -- 贈送積分
		wCommAmount		NUMERIC(18,4) DEFAULT 0 -- 佣金
		--wDrinkGrp		int
	);

	--SELECT * FROM @sRtnLst;
    -- End ---------------------------------------

    CREATE TABLE #RtnList 
    (
    	RowID			INT,
		--wCompNo			int,
  --      wCageCodeIn		NVARCHAR(20),
  --      wAgentCodeIn	NVARCHAR(20),
  --      wCompCName		NVARCHAR(30),
  --      wCageCName		NVARCHAR(30),
        wExpAmount		NUMERIC(18,4) DEFAULT 0, -- 消費
		wCardExpAmountInt	NUMERIC(18,4) DEFAULT 0, -- 卡消費內
		wCardExpAmountExt	NUMERIC(18,4) DEFAULT 0, -- 卡消費外
		wBFExpAmount	NUMERIC(18,4) DEFAULT 0, -- 欠前
		wBFDrinkAmount	NUMERIC(18,4) DEFAULT 0, -- 食津累數
		wDrinkShareAmount NUMERIC(18,4) DEFAULT 0, -- 津貼 共用
		wDrinkNonShareAmount NUMERIC(18,4) DEFAULT 0, -- 津貼 不共用
		wCommAmount		NUMERIC(18,4) DEFAULT 0, -- 佣金
		--wDrinkGrp		int
	);

	/*
	CREATE TABLE #TempList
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
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYear varChar(4);
	Declare @sMonth varChar(2);
	Declare @sYearMth varchar(6);
	Declare @sCutOffDate datetime;
	Declare @sLineGrp nvarchar(10)

	-- testing
	--Select @sYear = wYear, @sMonth = wMonth From mSettlePeriod Where wCompNo = @pCompNo And wStartDateTime <= GetDate() And wEndDateTime >= GetDate();
	select @sYearMth = max(s.wYear+s.wMonth) from eCompShift cs inner join mSettlePeriod s on s.wCompNo=cs.wCompNo And cs.wDate between s.wStartDate and s.wEndDate where wComplete=0;

	IF @pYearMth !='' BEGIN
		SET	@sYearMth = @pYearMth
	END 
	SET @sYear = SUBSTRING(@sYearMth, 1, 4);
	SET @sMonth = SUBSTRING(@sYearMth, 5, 2);
	--SET @sYear = '2013';
	--SET @sMonth = '02';

	--SET @sYear = SUBSTRING(convert(nvarchar(11),getDate(),112), 1, 4);
	--SET @sMonth = SUBSTRING(convert(nvarchar(11),getDate(),112), 5, 2);
	--SET @sYearMth = @sYear + @sMonth;
    PRINT @sYearMth;
	Set @sCutOffDate = CONVERT(date, Getdate());

	--SELECT @sYear, @sMonth; return;
	-- exec spqGetFoodDrinkBalByDrinkGrp '1000010317'

	Select @sLineGrp = g.wLineGrp 
		From mAgent m
			inner join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where wAgentCodeIn = @pAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	END
	--------------------------------------------------------------------------------------------------------------------------------
	--Insert into #TempList
		--EXEC spqGetAgentCommDrink 0, @sYearMth, @pAgentCodeIn, '', 'Y', 'Y', 'Y', '', @pLocationGrp;
		-- EXEC spqGetAgentCommDrink 0, '201302', '1000010180', '', 'Y', 'Y', 'Y', '', '';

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
		SELECT 
			eacdd.RowID,
			eacdd.wCompNo,
			eacdd.wAgentCodeIn,
			eacdd.wDnAgentCodeIn,
			eacdd.wRollTypeCode,
			eacdd.wTableType,
			eacdd.wPlayType,
			eacdd.wChipCode,
			eacdd.wCurr,
			eacdd.wCustType,
			eacdd.wCurrCodeLocal,
			eacdd.wFxRateCurrToLocal,
			eacdd.wFxRateDivideCurrToLocal,
			eacdd.wCommRate,
			eacdd.wDrinkRate,
			eacdd.wRollingOrg,
			eacdd.wCommOrg,
			eacdd.wDrinkShareOrg,
			eacdd.wDrinkNonShareOrg,
			eacdd.wRolling,
			eacdd.wComm,
			eacdd.wDrinkShare,
			eacdd.wDrinkNonShare,
			eacdd.wDrinkGrp,
			eacdd.wIsBonus, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
			eacdd.wBonusType, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
			eacdd.wCondition, -- KEEP
			eacdd.wRollTranNo,
			eacdd.wSettleCurrCode,
			eacdd.wFxRateCurrToHKD,
			eacdd.wFxRateDivideCurrToHKD,
			eacdd.wCommDeductPriority,
			eacdd.wIsLocalCapital, -- for oversea
			eacdd.wShowType
		FROM eAgentCommDrinkDtl eacdd
		INNER JOIN dbo.mCompany mc ON mc.wCompNo = eacdd.wCompNo
		WHERE wAgentCodeIn = @pAgentCodeIn 
			AND wYearMth = @sYearMth
			AND (@pLocationGrp = '' or mc.wLocationGrp = @pLocationGrp)


		--SELECT tmp.*, m.wDrinkGrp from #TempList AS tmp inner join mCompany AS m on tmp.wCompNo=m.wCompNo WHERE (@pLocationGrp = '' or m.wLocationGrp = @pLocationGrp);
		
	--select * from #CommList;return;
	--------------------------------------------------------------------------------------------------------------------------------
	/*
	;With TmpAllIOUTran as (
		Select --e.wCompNo,
			c.wDrinkGrp,
			sum(isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0)) as wAmount,
			   sum((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN 
    				isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount
			From eIOUTran e
			inner join mCompany c on c.wCompNo=e.wCompNo
		WHERE
        	e.wTranType IN ('SO','IO','CIO') 	
			And e.wStatus = 'O'
			--And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
			And e.wAgentCodeIn = @pAgentCodeIn
		Group by --e.wCompNo
			c.wDrinkGrp
		Union all
		Select --e.wCompNo,
				c.wDrinkgrp, 
				sum(isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0)) as wAmount,
			   sum((CASE WHEN DateAdd(d, e.wCreditDay-1, Convert(date, e.wCurDateTime)) < @sCutOffDate THEN 
    				isnull(e.wAmount,0) - isnull(e.wTotSetAmt,0) ELSE 0 END)) as wIOUExpireAmount
			From eSpecialIOUTran e
			inner join mCompany c on c.wCompNo=e.wCompNo
		WHERE
			e.wType In ('F','Y')
			And e.wTranType IN ('SO','IO','CIO','TSO') 	
			And e.wStatus = 'O'
			--And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
			And e.wAgentCodeIn = @pAgentCodeIn
		Group by --e.wCompNo
			c.wDrinkGrp
	)
	*/
	INSERT INTO
    	#RtnList	
	SELECT
		comp.wDrinkGrp as RowID,
    	--ROW_NUMBER() OVER (ORDER BY  comp.wSortSeq) AS RowID,
        --comp.wCompNo, cage.wCageCodeIn as wCageCodeIn,
        --@pAgentCodeIn AS wAgentCodeIn,
    	--comp.wCName AS wCompCName,
    	--cage.wCName AS wCageCName,
        isnull(exp.wAmount, 0) AS wExpAmount,
        isnull(exp.wCardAmountInt, 0) AS wCardExpAmountInt,
        isnull(exp.wCardAmountExt * 1.25, 0) AS wCardExpAmountExt,
		isnull(bfExp.wBFExpAmount, 0) as wBFExpAmount,
		isnull(bfdrink.wBFDrinkAmount, 0) as wBFDrinkAmount, 
		isnull(dks.wDrink_Share, 0) as wDrink_Share,
		isnull(dks.wDrink_NonShare, 0) as wDrink_NonShare,
		isnull(comm.wComm, 0) as wComm
		
    FROM
    	mCompany comp inner join mCage cage on comp.wCompNo = cage.wCompNo 
    LEFT JOIN
-- Get Expense ('' - 食飛)
    	(SELECT 
    		--tmp.wCompNo, 
			c.wDrinkGrp,
			SUM(CASE WHEN wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount,
			SUM(CASE WHEN wExpGroup = 'UO' AND wExpType ='I' THEN tmp.wAmount ELSE 0 END) AS wCardAmountInt,
            SUM(CASE WHEN wExpGroup = 'UO' AND wExpType ='E' THEN tmp.wAmount ELSE 0 END) AS wCardAmountExt
		 FROM mSettlePeriod s 
			inner Join eExpTran tmp on tmp.wPeriodCodeIn=s.wPeriodCodeIn
			inner Join mCompany c on tmp.wCompNo=c.wCompNo
			left join mAgentCard mac on tmp.wCardCodeIn = mac.wCardCodeIn and tmp.wAgentCodeIn = mac.wAgentCodeIn
		 WHERE
        		--wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
				tmp.wAgentCodeIn = @pAgentCodeIn
			AND
        		s.wYear=@sYear And s.wMonth=@sMonth
			AND
				isnull(tmp.wDeductType, '') !='X' 
			--AND 
				--mac.wType != 9--不包括預付卡
			AND
				(@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
        GROUP BY
        	--tmp.wCompNo
			c.wDrinkGrp
        ) AS exp ON --exp.wCompNo = comp.wCompNo 
					exp.wDrinkGrp = comp.wDrinkGrp
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)
	Left Join
    	(SELECT
			--tmp.wCompNo, 
			c.wDrinkGrp,
			SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM mSettlePeriod s 
			inner Join eBFTran tmp on tmp.wPeriodCodeIn_Process=s.wPeriodCodeIn
			inner Join mCompany c on tmp.wCompNo=c.wCompNo
        WHERE
        	--wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
			wAgentCodeIn = @pAgentCodeIn
			And wItemGrp = 'BFEXP'
			AND s.wYear + s.wMonth <= @sYear + @sMonth
			AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)

			--AND NOT (tmp.wActionType = 'ADJ' And (isnull(tmp.wSettleTranNo,'') <>'' Or isnull(tmp.wSettleInstantTranNo,'') <>'') And s.wYear + s.wMonth = @sYear + @sMonth) 
        GROUP BY 
        	--tmp.wCompNo 
			c.wDrinkGrp
        ) AS bfExp ON --bfExp.wCompNo  = comp.wCompNo 
						bfExp.wDrinkGrp  = comp.wDrinkGrp

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process)
	-- When @sPrvMthEndExist ='Y', 先顯示
	LEft Join
		(Select 
			--e.wCompNo,
			c.wDrinkGrp,
			SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) as wBFDrinkAmount
			From mSettlePeriod s 
			inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			inner Join mCompany c on e.wCompNo=c.wCompNo
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From eBFTranSettle b 
						inner join eBFTran e on e.RowID=b.wSettleRID
						inner join mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
					Where e.wItemGrp = 'DRINK' And e.wActionType!='' 
						--And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
						AND wAgentCodeIn = @pAgentCodeIn
						AND s.wYear + s.wMonth <= @sYear + @sMonth 
						-- Add this to filter all deduct which is create at current month monthend and instant settle,
						-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
						AND NOT (e.wActionType = 'ADJ' And s.wYear + s.wMonth = @sYear + @sMonth
									And (isnull(e.wSettleTranNo,'')<>''))
					Group by b.wBFRID, e.wAgentCodeIn) as bfs 
				on bfs.wBFRID=e.RowID And bfs.wAgentCodeIn=e.wAgentCodeIn
			Where wItemGrp = 'DRINK' And wActionType='' 
				--And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
				And e.wAgentCodeIn = @pAgentCodeIn
				And s.wYear + s.wMonth <= @sYear + @sMonth 
				And (e.wExpirePeriod = '' Or e.wExpirePeriod >= @sYear + @sMonth)
				AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
			Group by --e.wCompNo			
					c.wDrinkGrp
		 ) as bfDrink on --bfDrink.wCompNo = comp.wCompNo 
						bfDrink.wDrinkGrp=comp.wDrinkGrp
-- Get Drink (Share)
	Left Join
		(Select 
			--wCompNo, 
			wDrinkGrp, isnull(sum(wDrinkShare), 0) as wDrink_Share, isnull(sum(wDrinkNonShare), 0) as wDrink_NonShare
		 From #CommList tmp
		 Group by --wCompNo
			wDrinkGrp
		) as dks on --dks.wCompNo = comp.wCompNo
					dks.wDrinkGrp =comp.wDrinkGrp
---- Get Drink (Not Share)
--	Left Join
--		(Select  
--			--wCompNo, 
--			wDrinkGrp, isnull(sum(wDrinkNonShare), 0) as wDrink_NonShare
--		 From #CommList
--		 Group by --wCompNo
--					wDrinkGrp
--		) as dkns on --dkns.wCompNo = comp.wCompNo
--				dks.wDrinkGrp =comp.wDrinkGrp
-- Get Comm
	Left Join
		(Select  
			--wCompNo, 
			wDrinkGrp, isnull(sum(wComm), 0) as wComm
		 From #CommList
		 Group by --wCompNo
			wDrinkGrp
		) as comm on --comm.wCompNo = comp.wCompNo
					comm.wDrinkGrp = comp.wDrinkGrp
	where comp.wStatus <> 'T'
	AND (@pLocationGrp = '' or comp.wLocationGrp = @pLocationGrp)
	--Order by comp.wSortSeq;

  --  --------------------------------------------------------------------------------------------------------------
  --  INSERT INTO
  --  	#RtnList
  --  SELECT
  --  	0,
		--0 as wCompNo,
  --      0 AS wCageCodeIn,
  --      @pAgentCodeIn AS wAgentCodeIn,
  --  	'總計' AS wCompCName,
  --  	'總計' AS wCageCName,
  --      SUM(wExpAmount) AS wExpAmount,
  --      SUM(wCardExpAmountInt) AS wCardExpAmountInt,
  --      SUM(wCardExpAmountExt) AS wCardExpAmountExt,
		--SUM(wBFExpAmount) as wBFExpAmount,
		--SUM(wBFDrinkAmount) as wBFDrinkAmount,
		--SUM(wDrinkShareAmount) AS wDrinkShareAmount,
		--SUM(wDrinkNonShareAmount) AS wDrinkNonShareAmount,
		--SUM(wCommAmount) AS wCommAmount,
		---1 as wDrinkGrp
  --  FROM
  --  	#RtnList
    --------------------------------------------------------------------------------------------------------------
	--Bonus Points
	Declare @sBonusPoints NUMERIC (18,4) = 0

	SELECT @sBonusPoints = SUM(wPoints)
	FROM vwBonusPoints WHERE wAgentCodeIn = @pAgentCodeIn and wYearMth = @sYearMth and (@pLocationGrp = '' or @pLocationGrp = 'mac01')


    SELECT distinct *, CASE WHEN RowID = 0 THEN ISNULL(@sBonusPoints,0) ELSE 0 END AS wBonusPoints FROM #RtnList ORDER BY RowID

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#TempList') IS NOT NULL
		DROP TABLE #TempList
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList
END





GO
