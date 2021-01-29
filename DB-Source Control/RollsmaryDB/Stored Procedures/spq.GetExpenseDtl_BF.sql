SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseDtl_BF]
	/*
	    查數易-->積分概況-->積分詳細(前累)
		前累電投積分: @pPointType = 'TELEBET_POINT', 
					 @pItemGrp = 'DRINK', 
					 @pExpGroup = ''

		前累積分:	 @pPointType = 'NORMAL', 
					 @pItemGrp = 'DRINK', 
					 @pExpGroup = ''

		月息積分:	 @pPointType = 'MTHINT_POINT', 
					 @pItemGrp = 'DRINK', 
					 @pExpGroup = ''

		前累欠費:	 @pPointType = '', 
					 @pItemGrp = 'BFEXP', 
					 @pExpGroup =''

		前累卡欠費:	 @pPointType = '', 
					 @pItemGrp = '', 
					 @pExpGroup ='UO'

		永利(通用)積分:	 @pPointType = 'WYNN_POINT', 
						 @pItemGrp = 'DRINK', 
						 @pExpGroup = ''

		永利(不通用)積分: @pPointType = 'WYNN_NONSHARE_POINT', 
						 @pItemGrp = 'DRINK', 
						 @pExpGroup = ''


		
		e.g. 前累積分
		exec [spq].[GetExpenseDtl_BF] '201601' , '1000010180', '', 'BFEXP','', 0 ,'PHP', 'philip'

		exec [spq].[GetExpenseDtl_BF] '202009' , '10000000015857', 'TRIP_POINT', 'DRINK','', 0 ,'', ''

		--2019-12-04 fixed live會出現wCageCodeIn=1000000002,wPeriodCodeIn='10_201909_001'的case,對不上，直接信wPeriodCodeIn先
		--2020-06-17 Fix前累欠費詳情查詢不應該顯示前累卡欠費的Record
		
	*/
	
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pPointType nvarchar(30),
	@pItemGrp nvarchar(10),
	@pExpGroup nvarchar(10),
	@pDrinkGrp INT = 0, --通用 = 0, 不通用 = 1
	@pCurrCode varchar(3)='',
	@pLocationGrp nvarchar(15)=''

	
AS
BEGIN
	--DECLARE @RESULT TABLE(
	--	RowID bigINT,
	--	wYearMth varchar(6), --週期
	--	wCompCName nvarchar(30), --公司
	--	wCageCName	Nvarchar(30),
	--	wAmount decimal (18,4), --金額
	--	wSettleAmt_CurMthEnd_Inst decimal (18,4), --本月月結/即出扣除
	--	wOutstandAmt decimal (18,4), --餘額
	--	wRemark nvarchar(1000), --備註
	--	wExpirePeriod varchar(6), --限期
	--	wDesc nvarchar(1000)
	--)
	--Select * from @RESULT

	SET NOCOUNT ON;	

	Declare @sYear nvarchar(4), @sMonth nvarchar(2)
	Set @sYear = LEFT(@pYearMth,4);
	Set @sMonth = SUBSTRING(@pYearMth, 5,2);

	-------------------------------------------------------------------------
	Create table #sTranInstantLst (
		wBFRID bigint null,
		wDesc nvarchar(500) null
	);
	Create table #sTranInstantDtlLst (
		wBFRID bigint null,
		wCurDateTime datetime,
		wDesc nvarchar(100) null
	);

	Create Table #Result 
	(
		RowID bigINT,
		wYearMth varchar(6), --週期
		wCompCName nvarchar(30), --公司
		wCageCName nvarchar(30),
		wAmount decimal (18,4), --金額
		wSettleAmt_CurMthEnd_Inst decimal (18,4), --本月月結/即出扣除
		wOutstandAmt decimal (18,4), --餘額
		wRemark nvarchar(1000), --備註
		wExpirePeriod varchar(6), --限期,
		wCurDateTime Datetime 
	);
		
	-------------------------------------------------------------------------
	WITH cteAllBFTranSettle AS (
	   SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
	   UNION ALL
	   SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
     ),
	cteAllBFTran AS (
	   SELECT ebt.RowID, ebt.wOutAmt, ebt.wRemark, ebt.wExpirePeriod, ebt.wCurDateTime, ebt.wInAmt, ebt.wCompNo, ebt.wCageCodeIn, ebt.wPeriodCodeIn, ebt.wPeriodCodeIn_Process,
	   ebt.wAgentCodeIn, ebt.wActionType, ebt.wPointType, ebt.wItemGrp, ebt.wExpGroup, ebt.wCurrCode, ebt.wStatus, ebt.wLastSettleDate, ebt.wSettleTranNo, ebt.wSettleInstantTranNo 
	   FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT vbt.RowID, vbt.wOutAmt, vbt.wRemark, vbt.wExpirePeriod, vbt.wCurDateTime, vbt.wInAmt, vbt.wCompNo, vbt.wCageCodeIn, vbt.wPeriodCodeIn, vbt.wPeriodCodeIn_Process,
	   vbt.wAgentCodeIn, vbt.wActionType, vbt.wPointType, vbt.wItemGrp, vbt.wExpGroup, vbt.wCurrCode, vbt.wStatus, vbt.wLastSettleDate, vbt.wSettleTranNo, vbt.wSettleInstantTranNo 
	   FROM arch.vwBFTran AS vbt
	)
	Insert Into #Result 
	Select CR.RowID, CR.wYearMth, CR.wCompCName, CR.wCageCName, CR.wAmount, isnull(BF.wSettleAmt_CurMthEnd_Inst,0),
		(CR.wAmount - CR.wOutAmt - isnull(BF.wSettleAmt,0)), CR.wRemark, CR.wExpirePeriod, CR.wCurDateTime
	From 
	(
		Select BFT.RowID, (SP.wYear + SP.wMonth) as wYearMth, CP.wCName as wCompCName, cg.wCName as wCageCName,
		 BFT.wInAmt as wAmount,BFT.wRemark, BFT.wExpirePeriod, BFT.wOutAmt, BFT.wCurDateTime
		From cteAllBFTran BFT
		LEFT JOIN dbo.mCompany CP ON
		BFT.wCompNo = CP.wCompNo
		LEFT JOIN dbo.mCage cg
		ON cg.wCageCodeIn = BFT.wCageCodeIn
		LEFT JOIN dbo.mSettlePeriod SP 
		ON SP.wPeriodCodeIn = BFT.wPeriodCodeIn
		LEFT JOIN dbo.mSettlePeriod SP1
		ON SP1.wPeriodCodeIn = BFT.wPeriodCodeIn_Process
		Left Join dbo.mSettlePeriod SPG 
		ON SPG.wCompNo = BFT.wCompNo And SPG.wCageCodeIn = BFT.wCageCodeIn 
		And SPG.wYear = @sYear And SPG.wMonth = @sMonth
		Where BFT.wAgentCodeIn = @pAgentCodeIn 
		And BFT.wActionType=''
		--And ((BFT.wActionType='') 
		--		OR (BFT.wActionType ='ADJ' AND @pPointType = 'NORMAL' AND @pItemGrp ='DRINK' AND @pExpGroup ='')) --前累積分 display in and out amount
		AND (BFT.wPointType = @pPointType or @pPointType = '')
		AND (BFT.wItemGrp = @pItemGrp OR @pItemGrp = '')
		--AND (ISNULL(BFT.wExpGroup,'') = @pExpGroup OR  @pExpGroup = '')
		AND ((ISNULL(BFT.wExpGroup,'') = @pExpGroup OR ( @pItemGrp <>'BFEXP' AND  @pExpGroup = '')))
		AND (BFT.wExpirePeriod = '' OR BFT.wExpirePeriod >= @pYearMth)
		AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
									OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
		AND (@pCurrCode= '' or BFT.wCurrCode = @pCurrCode)
		--AND (CP.wDrinkGrp = @pDrinkGrp) --R#56188，OP#25439, 查數易-->積分概況popup data Filter修改, original branch:尊華會
		AND (SP1.wYear < @sYear Or (SP1.wYear = @sYear And SP1.wMonth <=@sMonth))
		And (BFT.wStatus = 'O' Or (BFT.wStatus = 'C' And BFT.wLastSettleDate >= SPG.wStartDate)) 
				--Or (@pExcludeCurMthEnd_InstSettle='Y' And isnull(s.wSettleAmt_CurMthEnd_Inst,0)<>0))
		And (BFT.wExpirePeriod ='' or BFT.wExpirePeriod >= @pYearMth)
	) as CR
	Left JOIN
	(
		Select BTS.wBFRID, Sum(BTS.wAmount) as wSettleAmt, Sum((CASE WHEN SP.wYear + SP.wMonth = @pYearMth 
						And (isnull(BT.wSettleTranNo,'') != '' Or isnull(BT.wSettleInstantTranNo,'') !='') 
							THEN BTS.wAmount ELSE 0 END)) as wSettleAmt_CurMthEnd_Inst
		From dbo.mSettlePeriod SP 
		Left Join cteAllBFTran BT 
		--on BT.wCompNo = SP.wCompNo And BT.wCageCodeIn = SP.wCageCodeIn --fixed live會出現wCageCodeIn=1000000002,wPeriodCodeIn='10_201909_001'的case,對不上，直接信wPeriodCodeIn先
		on BT.wPeriodCodeIn_Process = SP.wPeriodCodeIn
		Left Join cteAllBFTranSettle BTS 
		on BTS.wSettleRID =BT.RowID 
		Where (SP.wYear < @sYear Or (SP.wYear = @sYear And SP.wMonth <=@sMonth))
		And BT.wAgentCodeIn = @pAgentCodeIn
		Group by BTS.wBFRID
	) as BF
	ON CR.RowID = BF.wBFRID
	
	--select * from #Result
----------------------------------------------------------------------------
--前累積分 display out amount
	--select * from #Result
	IF @pPointType IN ('NORMAL','TELEBET_POINT','MTHINT_POINT', 'WYNN_POINT', 'WYNN_NONSHARE_POINT') AND @pItemGrp ='DRINK' AND @pExpGroup ='' --2018-02-10 R#42343,OP#11093 Feature修改前累積分扣即出消費後積分概況的顯示, 其實就是加上前累積分 和 月息積分 扣除記錄的顯示
	BEGIN
		----------------------------------------------Begin 2018-06-25,OP#19668修改之前-----------------------------------------------
		--WITH cteAllBFTran AS (
		--	 SELECT ebt.RowID, ebt.wOutAmt, ebt.wRemark, ebt.wExpirePeriod, ebt.wCurDateTime, ebt.wInAmt, ebt.wCompNo, ebt.wCageCodeIn, ebt.wPeriodCodeIn, ebt.wPeriodCodeIn_Process,
		--	 ebt.wAgentCodeIn, ebt.wActionType, ebt.wItemGrp, ebt.wExpGroup, ebt.wCurrCode, ebt.wStatus, ebt.wLastSettleDate 
		--	 FROM dbo.eBFTran AS ebt
		--	 UNION ALL
		--	 SELECT vbt.RowID, vbt.wOutAmt, vbt.wRemark, vbt.wExpirePeriod, vbt.wCurDateTime, vbt.wInAmt, vbt.wCompNo, vbt.wCageCodeIn, vbt.wPeriodCodeIn, vbt.wPeriodCodeIn_Process,
		--	 vbt.wAgentCodeIn, vbt.wActionType, vbt.wItemGrp, vbt.wExpGroup, vbt.wCurrCode, vbt.wStatus, vbt.wLastSettleDate 
		--	 FROM arch.vwBFTran AS vbt
		--),
		--cteBFOut
		--AS (
		--	Select BFT.RowID, (SP.wYear + SP.wMonth) as wYearMth, CP.wCName as wCompCName, 
		--	 cg.wCName as wCageCName, BFT.wOutAmt * -1 as wAmount,
		--	 0 AS wSettleAmt_CurMthEnd_Inst, 0 AS wOutstandAmt, BFT.wRemark, BFT.wExpirePeriod, 
		--		(SP1.wYear + SP1.wMonth) as wYearMthRef, BFT.wCurDateTime
		--	From cteAllBFTran BFT
		--	LEFT JOIN dbo.mCompany CP ON
		--	BFT.wCompNo = CP.wCompNo
		--	LEFT JOIN dbo.mCage cg ON 
		--	cg.wCageCodeIn = BFT.wCageCodeIn
		--	LEFT JOIN dbo.mSettlePeriod SP 
		--	ON SP.wPeriodCodeIn = BFT.wPeriodCodeIn
		--	LEFT JOIN dbo.mSettlePeriod SP1
		--	ON SP1.wPeriodCodeIn = BFT.wPeriodCodeIn_Process
		--	LEFT JOIN dbo.mSettlePeriod SPG 
		--	on SPG.wCompNo = BFT.wCompNo And SPG.wCageCodeIn = BFT.wCageCodeIn AND SPG.wYear = @sYear And SPG.wMonth = @sMonth
		--	Where BFT.wAgentCodeIn = @pAgentCodeIn 
		--	And BFT.wActionType ='ADJ'
		--	--AND BFT.wPointType = @pPointType 
		--	AND BFT.wItemGrp = @pItemGrp
		--	AND ISNULL(BFT.wExpGroup,'') = @pExpGroup
		--	AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
		--								OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
		--	AND (@pCurrCode= '' or BFT.wCurrCode = @pCurrCode)
		--	AND CP.wDrinkGrp = @pDrinkGrp
		--	And (BFT.wStatus = 'O' Or (BFT.wStatus = 'C' And BFT.wLastSettleDate >= SPG.wEndDate)) 	
		--),
		--cteAllBFTranSettle AS (
		--  SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
		--  UNION ALL
		--  SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
	 --    )
		--Insert Into #Result
		--SELECT bfo.RowID, bfo.wYearMth, bfo.wCompCName, bfo.wCageCName, bfs.wAmount * -1, bfo.wSettleAmt_CurMthEnd_Inst, 
		--	bfo.wOutstandAmt, bfo.wRemark, bfo.wExpirePeriod , bfo.wCurDateTime
		--FROM cteBFOut bfo
		--INNER JOIN cteAllBFTranSettle bfs
		--ON bfs.wSettleRID = bfo.RowID
		--INNER JOIN #Result r
		--ON r.RowID = bfs.wBFR
		----------------------------------------------End 2018-06-25,OP#19668修改之前-----------------------------------------------

		----------------------------------------------Begin 2018-06-25,OP#19668新修改---------------------------------------------------------------------------------------
		--戶口AA1有積分如下：(2018-06-25,OP#19668,扣減積分顯示負數問題，修改如下例子)
		--table:eBFTran
		--RowID     wInAmt    wOutAmt     wSettleAmt
		--1          100        0          0				1月份加的積分
		--2          200        0          0				2月份加的積分


		--3月份第一次扣積分250 （RowID 為1的扣100， RowID為2的扣150），數據流程如下：

		--table:eBFTran
		--RowID     wInAmt    wOutAmt     wSettleAmt
		--1          100        0          100
		--2          200        0          150
		--3          0          250        0  

		--table:eBFTranSettle
		--RowID     wSettleRID     wBFRID    wAmount
		--1001	     3              1       100
		--1002       3              2       150


		--3月份第二次  “月結/即出積分” 積分 20

		--RowID     wInAmt    wOutAmt     wSettleAmt
		--1          100        0          100
		--2          200        0          170
		--3          0          250        0  
		--4          0          20         0 

		--table:eBFTranSettle
		--RowID     wSettleRID     wBFRID    wAmount
		--1001	     3              1       100
		--1002       3              2       150
		--1003	     3              2       20

		--這個時候popup顯示 RowID為2的記錄時，顯示如下：(應為不確定RowID為1的有沒有顯示)
		--週期     公司    金額     本月月結/即出扣除     餘額 
		--201803   星際    -150        0                  0 
		--201803   星際    - 20        0                  0 
		--201803   星際     200        20                 30
		WITH cteAllBFTran AS (
			 SELECT ebt.RowID, ebt.wOutAmt, ebt.wRemark, ebt.wExpirePeriod, ebt.wCurDateTime, ebt.wInAmt, ebt.wCompNo, ebt.wCageCodeIn, ebt.wPeriodCodeIn, ebt.wPeriodCodeIn_Process,
			 ebt.wAgentCodeIn, ebt.wActionType, ebt.wItemGrp, ebt.wExpGroup, ebt.wCurrCode, ebt.wStatus, ebt.wLastSettleDate 
			 FROM dbo.eBFTran AS ebt
			 UNION ALL
			 SELECT vbt.RowID, vbt.wOutAmt, vbt.wRemark, vbt.wExpirePeriod, vbt.wCurDateTime, vbt.wInAmt, vbt.wCompNo, vbt.wCageCodeIn, vbt.wPeriodCodeIn, vbt.wPeriodCodeIn_Process,
			 vbt.wAgentCodeIn, vbt.wActionType, vbt.wItemGrp, vbt.wExpGroup, vbt.wCurrCode, vbt.wStatus, vbt.wLastSettleDate 
			 FROM arch.vwBFTran AS vbt
		),
		cteAllBFTranSettle AS (
		  SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
		  UNION ALL
		  SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
	    )
		INSERT INTO #Result
		SELECT bft.RowID, (sp.wYear + sp.wMonth) AS wYearMth,cp.wCName AS wCompCName,cg.wCName AS wCageCName,
			   (bfs.wAmount * -1) AS wAmount,0 AS wSettleAmt_CurMthEnd_Ins, 0 AS wOutstandAmt, bft.wRemark, 
			   bft.wExpirePeriod, bft.wCurDateTime
		FROM #Result r
		INNER JOIN cteAllBFTranSettle bfs ON r.RowID = bfs.wBFRID
		INNER JOIN cteAllBFTran bft ON bft.RowID = bfs.wSettleRID --2018-06-25,OP#19668,扣減積分顯示負數問題,暫時不需要考慮扣除積分是哪個時間扣的，只要是上面的積分需要顯示，就show對應的扣除積分
		LEFT JOIN dbo.mCompany cp ON bft.wCompNo = cp.wCompNo
		LEFT JOIN dbo.mCage cg ON cg.wCageCodeIn = bft.wCageCodeIn
		LEFT JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = bft.wPeriodCodeIn_Process AND sp.wCompNo = bft.wCompNo And sp.wCageCodeIn = bft.wCageCodeIn
		WHERE (sp.wYear < @sYear Or (sp.wYear = @sYear And sp.wMonth <= @sMonth)) AND --這裡是為了和上面扣的積分記錄保持一致
			  bft.wAgentCodeIn = @pAgentCodeIn

		----------------------------------------------End 2018-06-25,OP#19668新修改---------------------------------------------------------------------------------------
	END
----------------------------------------------------------------------------
-- 即出 Details Desciption
	   ;WITH cteAllBFTranSettle AS (
			 SELECT ebts.wBFRID, ebts.wAmount, ebts.wSettleRID, ebts.wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts with (nolock) 
			 UNION ALL
			 SELECT vbts.wBFRID, vbts.wAmount, vbts.wSettleRID, vbts.wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts with (nolock) 
		   ),
		   cteAllBFTran AS (
			 SELECT ebt.RowID FROM dbo.eBFTran AS ebt
			 UNION ALL
			 SELECT vbt.RowID FROM arch.vwBFTran AS vbt
		),
		cteAllSettleTranInstant AS (
			SELECT RowID, wCurDateTime, wSettleTranNo FROM dbo.eSettleTranInstant AS esti WITH (nolock)
			UNION ALL
			SELECT RowID, wCurDateTime, wSettleTranNo FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
		)
	   Insert into #sTranInstantDtlLst (wBFRID , wCurDateTime, wDesc)
		SELECT bfs.wBFRID , i.wCurDateTime,
			(replace(convert(nvarchar(16), i.wCurDateTime, 120), '-','/') + 
					' ('+ dbo.FormatNumber (bfs.wAmount ,1,1) +')' ) as wDesc
		FROM cteAllBFTran b
		left join cteAllBFTranSettle bfs on bfs.wBFRID = b.RowID 
		left join cteAllSettleTranInstant i on i.wSettleTranNo=bfs.wSettleInstantTranNo
		where isnull(bfs.wSettleInstantTranNo,'') <>'' 
				and b.RowID in (Select RowID From #Result)
		
		declare @cuRowId bigint, @cuDesc nvarchar(100)
		declare @pvRowID bigint, @cuRemark nvarchar(500)
		declare @sFirst int
		set @sFirst =1
		
		DECLARE cuTran CURSOR local static read_only		
		FOR 
			SELECT wBFRID, wDesc from #sTranInstantDtlLst order by wBFRID, wCurDateTime
	
		OPEN cuTran
		FETCH NEXT FROM cuTran INTO @cuRowId, @cuDesc
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			if @sFirst =1 begin
				set @pvRowID=@cuRowId
				set @sFirst=0
				set @cuRemark=''
			end
			if @cuRowId <> @pvRowID begin
				insert into #sTranInstantLst (wBFRID , wDesc )
					select @pvRowID, @cuRemark 

				set @pvRowID = @cuRowId
				set @cuRemark=''
			end
			set @cuRemark = @cuRemark + (case when @cuRemark<>'' then ','+char(13) else '' end) + @cuDesc 						
			FETCH NEXT FROM cuTran INTO  @cuRowId, @cuDesc
			if (@@FETCH_STATUS != 0) begin
				insert into #sTranInstantLst (wBFRID , wDesc )
					select @pvRowID, @cuRemark 
			end
		END
		CLOSE cuTran
		DEALLOCATE cuTran
----------------------------------------------------------------------------
	
	Select RT.wYearMth, RT.wCompCName, RT.wCageCName, RT.wAmount, RT.wSettleAmt_CurMthEnd_Inst, RT.wOutstandAmt, RT.wRemark,
		RT.wExpirePeriod, ISNULL(IP.wDesc, '') AS wDesc
	FROM #Result RT
	LEFT JOIN #sTranInstantLst IP  on IP.wBFRID = RT.RowID 
	ORDER BY RT.wCurDateTime DESC

	IF OBJECT_ID('tempdb..#sTranInstantLst') IS NOT NULL
		DROP TABLE #sTranInstantLst
	IF OBJECT_ID('tempdb..#sTranInstantDtlLst') IS NOT NULL
		DROP TABLE #sTranInstantDtlLst
	IF OBJECT_ID('tempdb..#Result') IS NOT NULL
		DROP TABLE #Result

END
GO
