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
		
		e.g. 前累積分
		exec [spq].[GetExpenseDtl_BF] '201601' , '1000010180', '', 'BFEXP','', 0 ,'PHP', 'philip'
		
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
	)
	-------------------------------------------------------------------------
	Insert Into #Result 
	Select CR.RowID, CR.wYearMth, CR.wCompCName, CR.wCageCName, CR.wAmount, isnull(BF.wSettleAmt_CurMthEnd_Inst,0),
		(CR.wAmount - CR.wOutAmt - isnull(BF.wSettleAmt,0)), CR.wRemark, CR.wExpirePeriod, cr.wCurDateTime
	From 
	(
		Select BFT.RowID, (sp.wYear + sp.wMonth) as wYearMth, CP.wCName as wCompCName, CG.wCName as wCageCName,
		 BFT.wInAmt as wAmount,BFT.wRemark, BFT.wExpirePeriod, BFT.wOutAmt, BFT.wCurDateTime
		From eBFTran BFT
		LEFT JOIN mCompany CP ON
		BFT.wCompNo = CP.wCompNo
		LEFT JOIN mCage cg
		ON cg.wCageCodeIn = bft.wCageCodeIn
		LEFT JOIN mSettlePeriod SP 
		ON SP.wPeriodCodeIn = BFT.wPeriodCodeIn
		LEFT JOIN mSettlePeriod SP1
		ON SP1.wPeriodCodeIn = BFT.wPeriodCodeIn_Process
		Left Join mSettlePeriod SPG 
		ON spg.wCompNo = BFT.wCompNo And spg.wCageCodeIn = BFT.wCageCodeIn 
		And spg.wYear = @sYear And spg.wMonth = @sMonth
		Where BFT.wAgentCodeIn = @pAgentCodeIn 
		And BFT.wActionType=''
		--And ((BFT.wActionType='') 
		--		OR (BFT.wActionType ='ADJ' AND @pPointType = 'NORMAL' AND @pItemGrp ='DRINK' AND @pExpGroup ='')) --前累積分 display in and out amount
		AND (BFT.wPointType = @pPointType or @pPointType = '')
		AND (BFT.wItemGrp = @pItemGrp OR @pItemGrp = '')
		AND (ISNULL(BFT.wExpGroup,'') = @pExpGroup OR  @pExpGroup = '')
		AND (BFT.wExpirePeriod = '' OR BFT.wExpirePeriod >= @pYearMth)
		AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
									OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
		AND (@pCurrCode= '' or BFT.wCurrCode = @pCurrCode)
		AND CP.wDrinkGrp = @pDrinkGrp
		AND (SP1.wYear < @sYear Or (SP1.wYear = @sYear And SP1.wMonth <=@sMonth))
		And (BFT.wStatus = 'O' Or (BFT.wStatus = 'C' And BFT.wLastSettleDate >= SPG.wEndDate)) 
				--Or (@pExcludeCurMthEnd_InstSettle='Y' And isnull(s.wSettleAmt_CurMthEnd_Inst,0)<>0))
		And (BFT.wExpirePeriod ='' or BFT.wExpirePeriod >= @pYearMth)
	) as CR
	Left JOIN
	(
		Select BTS.wBFRID, Sum(BTS.wAmount) as wSettleAmt, Sum((CASE WHEN SP.wYear + SP.wMonth = @pYearMth 
						And (isnull(BT.wSettleTranNo,'') != '' Or isnull(BT.wSettleInstantTranNo,'') !='') 
							THEN BTS.wAmount ELSE 0 END)) as wSettleAmt_CurMthEnd_Inst
		From mSettlePeriod SP 
		Left Join eBFTran BT 
		on BT.wCompNo = SP.wCompNo And BT.wCageCodeIn = SP.wCageCodeIn
		AND BT.wPeriodCodeIn_Process = SP.wPeriodCodeIn
		Left Join eBFTranSettle BTS 
		on BTS.wSettleRId =BT.RowID 
		Where (SP.wYear < @sYear Or (SP.wYear = @sYear And SP.wMonth <=@sMonth))
		And BT.wAgentCodeIn = @pAgentCodeIn
		Group by BTS.wBFRID
	) as BF
	ON CR.RowID = BF.wBFRID
	
	--select * from #Result
----------------------------------------------------------------------------
--前累積分 display out amount
	--select * from #Result
	IF @pPointType = 'NORMAL' AND @pItemGrp ='DRINK' AND @pExpGroup =''
	BEGIN
		WITH cteBFOut
		AS (
			Select BFT.RowID, (sp.wYear + sp.wMonth) as wYearMth, CP.wCName as wCompCName, 
			 cg.wCName as wCageCName, BFT.wOutAmt * -1 as wAmount,
			 0 AS wSettleAmt_CurMthEnd_Inst, 0 AS wOutstandAmt, BFT.wRemark, BFT.wExpirePeriod, 
				(sp1.wYear + sp1.wMonth) as wYearMthRef, BFT.wCurDateTime
			From eBFTran BFT
			LEFT JOIN mCompany CP ON
			BFT.wCompNo = CP.wCompNo
			LEFT JOIN mCage cg ON 
			cg.wCageCodeIn = BFT.wCageCodeIn
			LEFT JOIN mSettlePeriod SP 
			ON SP.wPeriodCodeIn = BFT.wPeriodCodeIn
			LEFT JOIN mSettlePeriod SP1
			ON SP1.wPeriodCodeIn = BFT.wPeriodCodeIn_Process
			LEFT JOIN mSettlePeriod SPG 
			on spg.wCompNo = BFT.wCompNo And spg.wCageCodeIn = BFT.wCageCodeIn AND spg.wYear = @sYear And spg.wMonth = @sMonth
			Where BFT.wAgentCodeIn = @pAgentCodeIn 
			And BFT.wActionType ='ADJ'
			--AND BFT.wPointType = @pPointType 
			AND BFT.wItemGrp = @pItemGrp
			AND ISNULL(BFT.wExpGroup,'') = @pExpGroup
			AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND CP.wLocationGrp IN('philip01','philip02')) 
										OR (@pLocationGrp <> 'philip' AND CP.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
			AND (@pCurrCode= '' or BFT.wCurrCode = @pCurrCode)
			AND CP.wDrinkGrp = @pDrinkGrp
			And (BFT.wStatus = 'O' Or (BFT.wStatus = 'C' And BFT.wLastSettleDate >= SPG.wEndDate)) 	
		)
		Insert Into #Result
		SELECT bfo.RowID, bfo.wYearMth, bfo.wCompCName, bfo.wCageCName, bfo.wAmount, bfo.wSettleAmt_CurMthEnd_Inst,
			bfo.wOutstandAmt, bfo.wRemark, bfo.wExpirePeriod , bfo.wCurDateTime
		FROM cteBFOut bfo
		INNER JOIN eBFTranSettle bfs
		ON bfs.wSettleRID = bfo.RowID
		INNER JOIN #Result r
		ON r.RowID = bfs.wBFRID
		
	END
----------------------------------------------------------------------------
-- 即出 Details Desciption
Insert into #sTranInstantDtlLst (wBFRID , wCurDateTime, wDesc)
		SELECT bfs.wBFRID , i.wCurDateTime,
			(replace(convert(nvarchar(16), i.wCurDateTime, 120), '-','/') + 
					' ('+ dbo.FormatNumber (bfs.wAmount ,1,1) +')' ) as wDesc
		FROM eBFTran b
		left join eBFTranSettle bfs on bfs.wBFRID = b.RowID 
		left join eSettleTranInstant i on i.wSettleTranNo=bfs.wSettleInstantTranNo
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