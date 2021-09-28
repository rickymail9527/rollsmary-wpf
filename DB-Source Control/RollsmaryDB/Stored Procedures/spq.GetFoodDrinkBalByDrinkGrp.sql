SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFoodDrinkBalByDrinkGrp]
(
	/*
		exec spqGetFoodDrinkBalByDrinkGrp '1000010317', 10,'201410','mac01'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 0,'201405','mac01'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 10,'201405'
		exec spqGetFoodDrinkBalByDrinkGrp '1000010180', 0,'201405', 'aust01'
		exec spqGetFoodDrinkBalByDrinkGrp '2300029886', 10,'201410'

		exec [spq].[GetFoodDrinkBalByDrinkGrp] '1000010180',0,'201405','mac01'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCompNo AS INT,
	--@pCageCodeIn AS VARCHAR(14),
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

	CREATE TABLE #TempList
    (	
		wCompNo int,    
		--wCageCodeIn varchar(14),
    	wAgentCode varchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0
    );

	CREATE TABLE #CommList
    (	
		wCompNo int,    	
		--wCageCodeIn varchar(14),
    	wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
    	wComm NUMERIC(18,4) default 0,
    	wBFDrinkShare NUMERIC(18,4) default 0,
    	wBFDrinkNonShare NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,
    	wExpense NUMERIC(18,4) default 0,
    	wExpenseC NUMERIC(18,4) default 0,
		wDrinkGrp int
    );
	--------------------------------------------------------------------------------------------------------------------------------
	Declare @sYear varChar(4);
	Declare @sMonth varChar(2);
	Declare @sYearMth varchar(6);
	Declare @sCutOffDate datetime;
	Declare @sLineGrp nvarchar(10)

	-- testing
	select @sYearMth = max(s.wYear+s.wMonth) from dbo.eCompShift cs 
	inner join dbo.mSettlePeriod s on s.wCompNo=cs.wCompNo AND s.wCageCodeIn = cs.wCageCodeIn
	 And cs.wDate between s.wStartDate and s.wEndDate where cs.wComplete=0;

	IF @pYearMth !='' BEGIN
		SET	@sYearMth = @pYearMth
	END 
	SET @sYear = SUBSTRING(@sYearMth, 1, 4);
	SET @sMonth = SUBSTRING(@sYearMth, 5, 2);

    PRINT @sYearMth;
	Set @sCutOffDate = CONVERT(date, Getdate());

	Select @sLineGrp = g.wLineGrp 
		From dbo.mAgent m
			inner join (select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '')) g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where m.wAgentCodeIn = @pAgentCodeIn
	IF (@sLineGrp is null) begin
		Set @sLineGrp = '';
	END
	--------------------------------------------------------------------------------------------------------------------------------
	Insert into #TempList
		EXEC dbo.spqGetAgentCommDrink 0, @sYearMth, @pAgentCodeIn, '', 'Y', 'Y', 'Y', '', '';

	Insert into #CommList
		SELECT tmp.*, m.wDrinkGrp from #TempList AS tmp 
		inner join dbo.mCompany AS m 
		on tmp.wCompNo=m.wCompNo 
		--inner join mCage AS cg
		--ON tmp.wCageCodeIn = cg.wCageCodeIn
		WHERE (@pLocationGrp = '' or m.wLocationGrp = @pLocationGrp);
		
    --DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = @pYearMth ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;
							
	;WITH cteAllBFTran AS (
	   SELECT RowID, wInAmt, wOutAmt, wPeriodCodeIn_Process, wCompNo, wAgentCodeIn, wItemGrp, wActionType, wSettleTranNo,
	   wExpirePeriod
	   FROM dbo.eBFTran AS ebt with (nolock) 
	   UNION ALL
	   SELECT RowID, wInAmt, wOutAmt, wPeriodCodeIn_Process, wCompNo, wAgentCodeIn, wItemGrp, wActionType, wSettleTranNo,
	   wExpirePeriod 
	   FROM arch.vwBFTran AS vbt with (nolock) 
    ),
    cteAllBFTranSettle AS (
	   SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
	   UNION ALL
	   SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
     ),
	cteAllExpTran AS (
		  SELECT eet.wExpGroup, eet.wAmount, eet.wExpType, eet.wPeriodCodeIn, eet.wCompNo, eet.wCardCodeIn, eet.wAgentCodeIn, eet.wDeductType FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT vet.wExpGroup, vet.wAmount, vet.wExpType, vet.wPeriodCodeIn, vet.wCompNo, vet.wCardCodeIn, vet.wAgentCodeIn, vet.wDeductType FROM arch.vwExpTran AS vet WHERE @sUseArcheExpTran = 'Y'
	)
	INSERT INTO
    	#RtnList	
	SELECT
		comp.wDrinkGrp as RowID,
        isnull(e.wAmount, 0) AS wExpAmount,
        isnull(e.wCardAmountInt, 0) AS wCardExpAmountInt,
        isnull(e.wCardAmountExt * 1.25, 0) AS wCardExpAmountExt,
		isnull(bfExp.wBFExpAmount, 0) as wBFExpAmount,
		isnull(bfDrink.wBFDrinkAmount, 0) as wBFDrinkAmount, 
		dks.wDrink_Share as wDrink_Share,
		dks.wDrink_NonShare as wDrink_NonShare,
		comm.wComm as wComm
		
    FROM
    	dbo.mCompany comp inner join dbo.mCage cage on comp.wCompNo = cage.wCompNo 
    LEFT JOIN
-- Get Expense ('' - 食飛)
    	(SELECT 
			c.wDrinkGrp,
			SUM(CASE WHEN tmp.wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount,
			SUM(CASE WHEN tmp.wExpGroup = 'UO' AND tmp.wExpType ='I' THEN tmp.wAmount ELSE 0 END) AS wCardAmountInt,
            SUM(CASE WHEN tmp.wExpGroup = 'UO' AND tmp.wExpType ='E' THEN tmp.wAmount ELSE 0 END) AS wCardAmountExt
		 FROM dbo.mSettlePeriod s 
			inner Join cteAllExpTran tmp on tmp.wPeriodCodeIn=s.wPeriodCodeIn
			inner Join dbo.mCompany c on tmp.wCompNo=c.wCompNo
			--inner Join mCage cg on tmp.wCageCodeIn = cg.wCageCodeIn
			left join dbo.mAgentCard mac on tmp.wCardCodeIn = mac.wCardCodeIn and tmp.wAgentCodeIn = mac.wAgentCodeIn
		 WHERE tmp.wAgentCodeIn = @pAgentCodeIn
			AND s.wYear=@sYear And s.wMonth=@sMonth
			AND isnull(tmp.wDeductType, '') !='X' 
			--AND 
				--mac.wType != 9--不包括預付卡
			AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
        GROUP BY
			c.wDrinkGrp
        ) AS e ON e.wDrinkGrp = comp.wDrinkGrp
-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process)
	Left Join
    	(SELECT
			c.wDrinkGrp,
			SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM dbo.mSettlePeriod s 
			inner Join cteAllBFTran tmp on tmp.wPeriodCodeIn_Process=s.wPeriodCodeIn
			inner Join dbo.mCompany c on tmp.wCompNo=c.wCompNo
			--inner Join mCage cg  on tmp.wCageCodeIn = cg.wCageCodeIn
        WHERE tmp.wAgentCodeIn = @pAgentCodeIn
			And tmp.wItemGrp = 'BFEXP'
			AND s.wYear + s.wMonth <= @sYear + @sMonth
			AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
			--AND NOT (tmp.wActionType = 'ADJ' And (isnull(tmp.wSettleTranNo,'') <>'' Or isnull(tmp.wSettleInstantTranNo,'') <>'') And s.wYear + s.wMonth = @sYear + @sMonth) 
        GROUP BY c.wDrinkGrp
        ) AS bfExp ON bfExp.wDrinkGrp  = comp.wDrinkGrp

-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process)
	-- When @sPrvMthEndExist ='Y', 先顯示
	LEft Join
		(Select 
			--e.wCompNo,
			c.wDrinkGrp,
			SUM(e.wInAmt - isnull(bfs.wSettleAmt,0)) as wBFDrinkAmount
			From dbo.mSettlePeriod s 
			inner join cteAllBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			inner Join dbo.mCompany c on e.wCompNo=c.wCompNo
			--inner join mCage cg on e.wCageCodeIn = cg.wCageCodeIn
			Left join 
				(Select b.wBFRID, e.wAgentCodeIn as wAgentCodeIn, SUM(b.wAmount) as wSettleAmt 
					From cteAllBFTranSettle b 
						inner join cteAllBFTran e on e.RowID=b.wSettleRID
						inner join dbo.mSettlePeriod s on s.wPeriodCodeIn = e.wPeriodCodeIn_Process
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
			Where e.wItemGrp = 'DRINK' And e.wActionType='' 
				--And e.wAgentCodeIn In (Select wAgentCodeIn from #sTmpLevelList)
				And e.wAgentCodeIn = @pAgentCodeIn
				And s.wYear + s.wMonth <= @sYear + @sMonth 
				And (e.wExpirePeriod = '' Or e.wExpirePeriod >= @sYear + @sMonth)
				AND (@pLocationGrp = '' or c.wLocationGrp = @pLocationGrp)
			Group by c.wDrinkGrp
		 ) as bfDrink on bfDrink.wDrinkGrp=comp.wDrinkGrp
-- Get Drink (Share)
	Left Join
		(Select 
			--wCompNo, 
			tmp.wDrinkGrp, isnull(sum(tmp.wDrinkShare), 0) as wDrink_Share, isnull(sum(tmp.wDrinkNonShare), 0) as wDrink_NonShare
		 From #CommList tmp
		 Group by --wCompNo
			tmp.wDrinkGrp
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
			wDrinkGrp, isnull(sum(wComm), 0) as wComm
		 From #CommList
		 Group by wDrinkGrp
		) as comm on comm.wDrinkGrp = comp.wDrinkGrp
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
	FROM dbo.vwBonusPoints WHERE wAgentCodeIn = @pAgentCodeIn and wYearMth = @sYearMth and (@pLocationGrp = '' or @pLocationGrp = 'mac01')


    SELECT distinct *, CASE WHEN RowID = 0 THEN ISNULL(@sBonusPoints,0) ELSE NULL END AS wBonusPoints FROM #RtnList ORDER BY RowID

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
	IF OBJECT_ID('tempdb..#TempList') IS NOT NULL
		DROP TABLE #TempList
	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList
END


GO
