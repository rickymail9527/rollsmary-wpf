SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentCommByComp]
(
    -- refer from spqGetAgentCommDrink
    --account_A21
	/*
		exec apiGet.SUN_GetAgentCommByComp 0, '201301', '1000010180', '1000010180', '', 'mac01'
		exec apiGet.SUN_GetAgentCommByComp 0, '201301', '1000010180', '', '', 'mac01'
	*/
	@pCompNo int,
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
    @pDnAgentCodeIn varchar(14) = '', -- 如果有入下線, 就指定睇一個下線既數
	--@pIncludeExp nvarchar(1),
	--@pIncludeBFDrink nvarchar(1) = 'Y'
	@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;	
	SET TRANSACTION ISOLATION LEVEL Read UNCOMMITTED
 
 --   declare  @sCommRtnList table 
 --   (	
	--	wCompNo int,
	--	wCompCName NVARCHAR(20),
	--	wAgentCode nvarchar(20),
 --   	wAgentCodeIn varchar(14),
 --   	wComm NUMERIC(18,4) default 0,
 --   	wBFDrinkShare NUMERIC(18,4) default 0,
 --   	wBFDrinkNonShare NUMERIC(18,4) default 0,
 --   	wDrinkShare NUMERIC(18,4) default 0,
 --   	wDrinkNonShare NUMERIC(18,4) default 0,
 --   	wExpense NUMERIC(18,4) default 0,
 --   	wExpenseC NUMERIC(18,4) default 0
 --   );
	
	--SELECT * FROM @sCommRtnList
	
	  
	Create table #sRolling
    (
    	wCompNo int,
    	wAgentCodeIn varchar(14),
		wRollTypeCode varchar(5),
		wPlayType varchar(30),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wRolling NUMERIC(22,4) default 0
    );	  
    Create table #sRateList
    (
		wCompNo int,
    	wRollTypeCode varchar(5),
		wPlayType varchar(30),
		wChipCode varchar(10),
		wCurrCode varchar(3),
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,4) default 0,
		wDrinkRate NUMERIC(18,4) default 0
    );	    
 --   Create table #sBFDrinkList
 --   (
	--	wCompNo int,
	--	wAgentCodeIn varchar(14),
	--	wBFRid bigint,
	--	wBFDrinkShare NUMERIC(18,4) default 0,
	--	wBFDrinkNonShare NUMERIC(18,4) default 0,
	--	wDrinkGrp int
 --   );
    Create table #sCommRtnList 
    (	
		wCompNo int,
		wCompCName NVARCHAR(20),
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
    Create table #sCurrList 
    (	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)
    );
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2), @sDefaultMainCompNo int
    Declare @sPrvYearMth varchar(6), @sPrvMthEndExist varchar(1), @sLineGrp nvarchar(10)
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, '')

	--- Get Currency FxRate (default Setting & Period Setting)		
	declare @sDefaultCurr nvarchar(5)
	Set @sDefaultCurr = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')	
	Insert into #sCurrList
		EXEC dbo.spqGetCurrList '', @sDefaultCurr, @pYearMth, ''

	DECLARE @sAgentCode nvarchar(20) ,
			@sType NVARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCodeIn = @pDnAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pDnAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END


	--------------------------------------------------------------------------------------		
	-- Get Commission Rate 
	/***** Remark
		(Cannot call store procedure 3 time)
		eg. spqGetAgentSummary_AmountbyCage -> spqGetAgentCommDrink -> spqGetCommRate will return fail
	******/
	Insert into #sRateList
		Select * from fnGetCommRateList(@pCompNo, @pYearMth, @pAgentCodeIn, @pDnAgentCodeIn, @pLocationGrp, 'N')
		--exec spqGetCommRate @pCompNo, @pYearMth, @pAgentCodeIn, 'N'

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPlayType, wChipCode, wCurrCode, wShowType from arch.vwRollTran With (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPlayType, wChipCode, wCurrCode, wShowType from dbo.eRollTran With (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wCompNo, wCurrCode, wFxRateChip, wYear, wMonth from arch.vwRollTranDtl With (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCompNo, wCurrCode, wFxRateChip, wYear, wMonth from dbo.eRollTranDtl With (nolock)
	)
	Insert into #sRolling
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode,
				--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END) as wCurr,
				sum(
				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
					isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)
				else
					ISNULL(rr.wRollRatio,0)
				end) as wRoll 
			From  cteAllRollTranDtl rd  with (nolock) 
				inner join eSettleItemSetLevel ag  with (nolock) on ag.wLvlAgentCodeIn = @pAgentCodeIn 
				inner Join cteAllRollTran t  with (nolock) on t.wAgentCodeIn = ag.wAgentCodeIn and t.wTranNo =rd.wTranNo
				inner Join eRollTranDtlRatio rr  with (nolock) on rr.wReferRID = rd.RowID				
				inner join mCompany mc  with (nolock) on mc.wCompNo = rd.wCompNo 
			Where rd.wYear = @sYear And rd.wMonth = @sMonth
				   And ag.wEffectYearMth <= @pYearMth 
				   And (ag.wExpireYearMth='' or ag.wExpireYearMth>= @pYearMth)
				   AND ISNULL(t.wShowType,'') in ('','BX','E')
				   AND (rd.wCurrCode = @pCurrCode or @pCurrCode = '')
				   AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wPlayType,''), t.wChipCode, t.wCurrCode
				--(CASE WHEN t.wCardCode In ('R','RY') THEN 'CNY' ELSE 'HKD' END)
	----
	Delete #sRolling Where wRolling =0
    
    IF (@pDnAgentCodeIn != '') BEGIN
    	DELETE #sRateList WHERE wAgentCodeIn != @pDnAgentCodeIn
        DELETE #sRolling WHERE wAgentCodeIn != @pDnAgentCodeIn
    END
--select * from  #sRolling order by wCompNo, wRollTypeCode, wAgentCodeIn
--select wCompNo, wCurr, SUM(wRolling) from #sRolling Group by wCompNo, wCurr

	-- Commission List
	--IF ((SELECT Count(*) FROM dbo.fnGetManilaLocationGrp() fgmlg WHERE fgmlg.wLocationGrp = @pLocationGrp ) = 0) BEGIN --- 不是馬尼拉
	--	;With TmpCommList as (
	--		Select m.wCompNo, r.wCurrCode,
	--				round(sum((isnull(ra.wCommRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1)),0) as wComm,
	--				round(sum((CASE WHEN m.wDrinkGrp = 0 
	--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1) ELSE null END)),0) as wDrinkShare,
	--				round(sum((CASE WHEN m.wDrinkGrp = 1 
	--						THEN (isnull(ra.wDrinkRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1) ELSE null END)),0) as wDrinkNonShare
	--			From mCompany m
	--				Left join #sRolling r on r.wCompNo = m.wCompNo
	--				Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wRollTypeCode=r.wRollTypeCode And ra.wAgentCodeIn=r.wAgentCodeIn And ra.wCurrCode=r.wCurrCode
	--				Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
	--			Group by m.wCompNo, m.wDrinkGrp, ra.wLvlAgentCodeIn, r.wCurrCode
	--	)
	--	Insert into #sCommRtnList
	--		Select c.wCompNo,'', '', @pAgentCodeIn, 
	--				ISNULL(SUM(c.wComm),0) as wComm,
	--				0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
	--				SUM(c.wDrinkShare) as wDrinkShare, SUM(c.wDrinkNonShare) as wDrinkNonShare,
	--				0 as wExpense, 0 as wExpenseC
	--			From TmpCommList c
	--			Group by c.wCompNo
	--		UNION
 --          		Select 0 AS wCompNo,N'總計', '', @pAgentCodeIn, 
	--				SUM(c.wComm) as wComm,
	--				0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
	--				0 as wDrinkShare, 0 as wDrinkNonShare,
	--				0 as wExpense, 0 as wExpenseC
	--			From TmpCommList c  
	--END 
	--ELSE BEGIN
		;With TmpCommList as (
			Select m.wCompNo, r.wCurrCode,
					round(sum((isnull(ra.wCommRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1)),0) as wComm,
					round(sum((CASE WHEN m.wDrinkGrp = 0 
							THEN (isnull(ra.wDrinkRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1) ELSE null END)),0) as wDrinkShare,
					round(sum((CASE WHEN m.wDrinkGrp = 1 
							THEN (isnull(ra.wDrinkRate,0) * r.wRolling) / isnull(cu.wFxRateDivide,1) ELSE null END)),0) as wDrinkNonShare
				From mCompany m  with (nolock) 
					Left join #sRolling r on r.wCompNo = m.wCompNo
					Left Join #sRateList ra on ra.wCompNo=r.wCompNo And ra.wRollTypeCode=r.wRollTypeCode 
								--And r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurrCode=ra.wCurrCode
								AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR  r.wChipCode = ra.wChipCode ) AND (ra.wCurrCode = '' OR r.wCurrCode = ra.wCurrCode)
								And r.wAgentCodeIn=ra.wAgentCodeIn
					Left Join #sCurrList cu on cu.wCurr = r.wCurrCode
				Group by m.wCompNo, m.wDrinkGrp, ra.wLvlAgentCodeIn, r.wCurrCode
		)
		Insert into #sCommRtnList
			Select c.wCompNo,'', '', @pAgentCodeIn, 
					ISNULL(SUM(c.wComm),0) as wComm,
					0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
					SUM(c.wDrinkShare) as wDrinkShare, SUM(c.wDrinkNonShare) as wDrinkNonShare,
					0 as wExpense, 0 as wExpenseC
				From TmpCommList c 
				Group by c.wCompNo
			UNION
           		Select 0 AS wCompNo,N'總計', '', @pAgentCodeIn, 
					SUM(c.wComm) as wComm,
					0 as wBFDrinkShare , 0 as wBFDrinkNonShare,
					0 as wDrinkShare, 0 as wDrinkNonShare,
					0 as wExpense, 0 as wExpenseC
				From TmpCommList c
	--END
			  	
	---- BF Drink
	--IF (@pIncludeBFDrink = 'Y')
	--BEGIN		
	--	--- In ('V','P','Q','F')		
	--		--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		--	From mAgent Where wAgentCodeIn = @pAgentCodeIn
	--	Select @sLineGrp = g.wLineGrp 
	--		From mAgent m inner join 
	--			(select wLineGrp from dbo.fnSettleExcludeLineGrp('',@pYearMth)) g
	--		on g.wLineGrp=m.wLineGrp Where wAgentCodeIn = @pAgentCodeIn
	--	IF (@sLineGrp is null) begin
	--		Set @sLineGrp = '';
	--	end
	--	---
	--	Set @sPrvYearMth = Convert(nvarchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@pYearMth,4)+'/'+Right(@pYearMth,2)+'/01')), 112)
	--	IF (@pYearMth <='201206')
	--		SET @sPrvMthEndExist = 'Y'
	--	ELSE
	--		Select @sPrvMthEndExist=(CASE WHEN COUNT(*)>1 THEN 'Y' ELSE 'N' END) From eSettleTran 
	--			Where wYearMth=@sPrvYearMth And wSettleLineGrp = @sLineGrp	
	--	---
	--	IF (@sPrvMthEndExist = 'Y')
	--	BEGIN
	--		--- Get Transaction
	--		Insert into #sBFDrinkList
	--			Select e.wCompNo, e.wAgentCodeIn, e.RowID, 
	--				sum((CASE WHEN m.wDrinkGrp = 0 THEN isnull(e.wInAmt,0) ELSE 0 END)) as wBFDrinkShare,
	--				sum((CASE WHEN m.wDrinkGrp = 1 THEN isnull(e.wInAmt,0) ELSE 0 END)) as wBFDrinkNonShare,
	--				m.wDrinkGrp
	--			From mSettlePeriod s 
	--				inner join eBFTran e on s.wPeriodCodeIn = e.wPeriodCodeIn_Process 
	--				inner Join mCompany m on m.wCompNo = e.wCompNo
	--			Where wItemGrp = 'DRINK' And wActionType='' And e.wAgentCodeIn=@pAgentCodeIn
	--				And s.wYear + s.wMonth <= @pYearMth
	--				And e.wExpirePeriod >= @pYearMth
	--				--And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
	--			Group by e.wCompNo, e.wAgentCodeIn, e.RowID, m.wDrinkGrp
	--		--- Get Settlement
	--		Update bf Set wBFDrinkShare = wBFDrinkShare - wSettleShareAmt,
	--					  wBFDrinkNonShare = wBFDrinkNonShare - wSettleNonShareAmt	
	--			From #sBFDrinkList bf inner join 	
	--				(Select e.wBFRid, 
	--					SUM((CASE WHEN e.wDrinkGrp = 0 THEN isnull(b.wAmount,0) ELSE 0 END)) as wSettleShareAmt,
	--					SUM((CASE WHEN e.wDrinkGrp = 1 THEN isnull(b.wAmount,0) ELSE 0 END)) as wSettleNonShareAmt  
	--					From #sBFDrinkList e
	--					inner join eBFTranSettle b on b.wBFRID=e.wBFRid
	--					inner join eBFTran s on s.RowID = b.wSettleRID 
	--					inner join mSettlePeriod sp on sp.wPeriodCodeIn = s.wPeriodCodeIn_Process
	--				 Where s.wItemGrp = 'DRINK' And s.wActionType!='' And sp.wYear + sp.wMonth <= @pYearMth
	--				 Group by e.wBFRid) 
	--				 as bfs on bfs.wBFRid=bf.wBFRid	
	--		--- Add to Rtn List
	--			--Insert into #CommRtnList
	--			--	Select b.wCompNo, '', b.wAgentCodeIn, 0 as wRolling,
	--			--			b.wBFDrinkShare as wBFDrinkShare , b.wBFDrinkNonShare as wBFDrinkNonShare,
	--			--			0 as wDrinkShare, 0 as wDrinkNonShare, 0 as wExpense, 0 as wExpenseC
	--			--		From 
	--			--			(Select wCompNo, wAgentCodeIn, SUM(wBFDrinkShare)as wBFDrinkShare , 
	--			--				SUM(wBFDrinkNonShare) as wBFDrinkNonShare
	--			--			 From #BFDrinkList Group by wCompNo, wAgentCodeIn) as b
	--			--			 Left Join #CommRtnList c 					
	--			--			 on c.wCompNo = b.wCompNo And c.wAgentCodeIn = b.wAgentCodeIn				
	--			--		Where c.wAgentCodeIn is null	
	--		---
	--		Update c Set wBFDrinkShare = b.wBFDrinkShare, wBFDrinkNonShare = b.wBFDrinkNonShare
	--			From #sCommRtnList c
	--			inner join 
	--				(Select wCompNo, wAgentCodeIn, SUM(wBFDrinkShare)as wBFDrinkShare , 
	--					SUM(wBFDrinkNonShare) as wBFDrinkNonShare
	--				 From #sBFDrinkList Group by wCompNo, wAgentCodeIn) 
	--				 as b on b.wCompNo=c.wCompNo And b.wAgentCodeIn=c.wAgentCodeIn
	--	END
	--END

	---- Expense	
	--IF (@pIncludeExp = 'Y')
	--BEGIN		
	--	Update c set wAgentCode = m.wAgentCode, wExpense = isnull(t.wExpense,0), wExpenseC = isnull(t.wExpenseC,0)				
	--		From #sCommRtnList c 
	--		Left Join	
	--	    	(SELECT e.wCompNo, e.wAgentCodeIn, 
	--	    		SUM((CASE WHEN e.wExpGroup = '' THEN wAmount ELSE 0 END)) AS wExpense, 
	--				SUM((CASE WHEN e.wExpGroup = 'UO' THEN wAmount ELSE 0 END)) AS wExpenseC
	--	    		FROM mSettlePeriod s 
	--				inner Join eExpTran e on e.wPeriodCodeIn=s.wPeriodCodeIn
	--				Where s.wYear + s.wMonth = @pYearMth And e.wAgentCodeIn=@pAgentCodeIn
	--					  And (e.wExpGroup = '' or (e.wExpGroup ='UO' and wDeductType!='X'))
	--				Group by e.wCompNo, e.wAgentCodeIn
	--			 ) t
	--			on t.wCompNo = c.wCompNo And t.wAgentCodeIn = c.wAgentCodeIn
	--		Left Join mAgent m on m.wAgentCodeIn = c.wAgentCodeIn
	--END
	----

	UPDATE s SET s.wCompCName = m.wCName
	        FROM  #sCommRtnList s 
	  INNER JOIN  dbo.mCompany m with (nolock)
	          ON m.wCompNo = s.wCompNo where m.wStatus = 'A' and m.wNotForRolling = 0

	Select * from #sCommRtnList where wCompCName <> null or wCompCName <> ''
	        
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
		DROP TABLE #sRolling
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sCommRtnList') IS NOT NULL
		DROP TABLE #sCommRtnList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
END








GO
