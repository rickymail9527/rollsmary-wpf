SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBFExpenseWithCurrCode]
	/*
	    查數易-->積分概況-->前累積分專用  根據GetBFExpense修改而來
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201604', '4000029818', 'DRINK', 'Y','Y','philip','PHP'	-- A
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201604', '4000029818', 'DRINK', 'Y','Y','macau','HKD'	-- A
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201604', '4000029818', 'DRINK', 'Y','Y','macau','','HKD',0	-- A
		
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201302', '1000010016', 'BFEXP', 'N','N',''	-- A
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201610', '1000010180', 'BFEXP', 'N','N',''	-- AA1
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201302', '1000010180', 'DRINK', 'N','N',''	-- AA1		
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201302', '1000010180', 'DRINK', 'Y','N',''	-- AA1	
		exec [spq].[GetBFExpenseWithCurrCode] 0, '201302', '1000010237', 'DRINK', 'Y','N',''	-- AA8		
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
    @pYearMth varchar(6),
    @pAgentCodeIn varchar(14),
    @pItemGrp nvarchar(15),
	@pExcludeCurMthEnd_InstSettle as varchar(1) = 'N', -- Exclude Current Month End And Instant Settle Amount
	-- 查數易, 'Y' - if Search Agent is level 1, 'N' if Check Agent > level 1
	@pIsSHRMode as varchar(1) = 'N',
	@pLocationGrp nvarchar(15)='',
	@pCurrCode varchar(3)='',
	@pDrinkGrp int=0

AS
BEGIN
	SET NOCOUNT ON;	
	Declare @sYear nvarchar(4), @sMonth nvarchar(2)
	Set @sYear = LEFT(@pYearMth,4);
	Set @sMonth = SUBSTRING(@pYearMth, 5,2);
	
	
	/*
	-- For edmx
	select e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCurrCode,
		e.wInAmt as wAmount, e.wRemark, e.wPeriodCodeIn, e.wActionType, e.wItemGrp,
		e.wUpdBy, e.wUpdDt, e.wCurDateTime as wFmDate, e.wCurDateTime as wToDate, e.wTotSetAmt, e.wExpirePeriod,
		isnull(s.wSettleAmt,0) as wSettleAmt, isnull(s.wSettleAmt_CurMthEnd_Inst,0) as wSettleAmt_CurMthEnd_Inst,
		(e.wInAmt - wOutAmt - isnull(s.wSettleAmt,0)) as wOutstandAmt, 
		c.wCName as wCompCName, c.wEName as wCompEName, 
		cg.wCName as wCageCName, cg.wEName as wCompEName,
		c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName,
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp,
		(sp.wYear + sp.wMonth) as wYearMth, spg.wEndDate,
        a.wAgentCode_Display,
		cast(null as nvarchar(500)) as wRemark_Instant
	From eBFTran e
	Left Join mCompany c on c.wCompNo = e.wCompNo
	Left Join mCage cg on cg.wCageCodeIn = e.wCageCodeIn
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
	Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = e.wPeriodCodeIn_Process
	Left Join mSettlePeriod spg on spg.wCompNo = e.wCompNo And spg.wYear = '2013' And spg.wMonth = '02'
	Left Join mUsr p on p.RowId = e.wUpdBy 
	Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn --And upper(wType)='AGENT'
	Left Join	
		(Select ts.wBFRID, Sum(ts.wAmount) as wSettleAmt, Sum((CASE WHEN s.wYear + s.wMonth = '201302' 
					And (isnull(t.wSettleTranNo,'') != '' Or isnull(t.wSettleInstantTranNo,'') !='') THEN ts.wAmount ELSE 0 END)) as wSettleAmt_CurMthEnd_Inst
			From mSettlePeriod s 
			Left Join eBFTran t on t.wCompNo = s.wCompNo And t.wPeriodCodeIn_Process=s.wPeriodCodeIn
			Left Join eBFTranSettle ts on ts.wSettleRId =t.RowID 
		  Where (s.wYear < '2013' Or (s.wYear = '2013' And s.wMonth <='02'))
				And t.wAgentCodeIn In ('1000010180')
		  Group by ts.wBFRID) as s on s.wBFRID = e.RowID
	Where e.wItemGrp = '' And e.wActionType=''
		And (sp1.wYear < '2013' Or (sp1.wYear = '2013' And sp1.wMonth <='02'))
		And e.wAgentCodeIn In ('1000010180') 		
		And (e.wStatus = 'O' Or (e.wStatus = 'C' And e.wLastSettleDate >= spg.wEndDate) 
				Or ( isnull(s.wSettleAmt_CurMthEnd_Inst,0)<>0))
		And (e.wExpirePeriod ='' or e.wExpirePeriod >= '201302')
	RETURN 
	*/




	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(18)
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' AND @pIsSHRMode = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			Select wAgentCodeIn	
			From dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N','',@pAgentCodeIn, '0','Y')
	END
	ELSE BEGIN
		Insert into #sTmpLevelList Select @pAgentCodeIn	
	END
    ----------------------------------------------------------------------------
	-- 即出 Details Desciption

	Create table #sTranInstantLst (
		wBFRID bigint null,
		wDesc nvarchar(500) null
	);
	Create table #sTranInstantDtlLst (
		wBFRID bigint null,
		wCurDateTime datetime,
		wDesc nvarchar(100) null
	);

	WITH cteAllBFTran AS
     (
	   SELECT RowID, wPeriodCodeIn, wPeriodCodeIn_Process, wCompNo, wCageCodeIn, wAgentCodeIn, wSettleTranNo, wSettleInstantTranNo,
	   wItemGrp, wActionType, wStatus, wLastSettleDate, wExpirePeriod 
	   FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wPeriodCodeIn, wPeriodCodeIn_Process, wCompNo, wCageCodeIn, wAgentCodeIn, wSettleTranNo, wSettleInstantTranNo,
	   wItemGrp, wActionType, wStatus, wLastSettleDate, wExpirePeriod  
	   FROM arch.vwBFTran AS vbt WITH (NOLOCK)
     ),
	cteAllBFTranSettle AS (
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts
	   UNION ALL
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts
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
				and b.RowID in (Select e.RowID From cteAllBFTran e
									Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
									Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = e.wPeriodCodeIn_Process
									Left Join mSettlePeriod spg on spg.wCompNo = e.wCompNo And spg.wCageCodeIn = e.wCageCodeIn
										And spg.wYear = @sYear And spg.wMonth = @sMonth
									Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn --And upper(wType)='AGENT'
									Left Join	
										(Select ts.wBFRID, Sum(ts.wAmount) as wSettleAmt, Sum((CASE WHEN s.wYear + s.wMonth = @pYearMth 
													And (isnull(t.wSettleTranNo,'') != '' Or isnull(t.wSettleInstantTranNo,'') !='') 
																	THEN ts.wAmount ELSE 0 END)) as wSettleAmt_CurMthEnd_Inst
											From mSettlePeriod s 
											Left Join cteAllBFTran t on t.wCompNo = s.wCompNo And t.wCageCodeIn = s.wCageCodeIn
												And t.wPeriodCodeIn_Process=s.wPeriodCodeIn
											Left Join cteAllBFTranSettle ts on ts.wSettleRId =t.RowID 
										  Where (s.wYear < @sYear Or (s.wYear = @sYear And s.wMonth <=@sMonth))
												And t.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
										  Group by ts.wBFRID) as s on s.wBFRID = e.RowID
									Where e.wItemGrp = @pItemGrp And e.wActionType=''
											And (sp1.wYear < @sYear Or (sp1.wYear = @sYear And sp1.wMonth <=@sMonth))
											And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
											And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
											And	(@pCageCodeIn = '' Or e.wCageCodeIn = @pCageCodeIn)
											And (e.wStatus = 'O' Or (e.wStatus = 'C' And e.wLastSettleDate >= spg.wEndDate) 
													Or (@pExcludeCurMthEnd_InstSettle='Y' And isnull(s.wSettleAmt_CurMthEnd_Inst,0)<>0))
											And (e.wExpirePeriod ='' or e.wExpirePeriod >= @pYearMth)
									)
		
			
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


	--------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Remark: Need to show the record if the 'C' at @pYearMth (e.wLastSettleDate >= spg.wEndDate)
	;WITH cteAllBFTran AS
     (
	   SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wAgentCodeIn, wCurrCode, wInAmt, wRemark, 
	   wPeriodCodeIn, wActionType, wItemGrp, wUpdBy, wUpdDt, wTotSetAmt, wExpirePeriod, wOutAmt, wPeriodCodeIn_Process, 
	   wSettleTranNo, wSettleInstantTranNo, wStatus, wLastSettleDate 
	   FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wAgentCodeIn, wCurrCode, wInAmt, wRemark, 
	   wPeriodCodeIn, wActionType, wItemGrp, wUpdBy, wUpdDt, wTotSetAmt, wExpirePeriod, wOutAmt, wPeriodCodeIn_Process, 
	   wSettleTranNo, wSettleInstantTranNo, wStatus, wLastSettleDate 
	   FROM arch.vwBFTran AS vbt WITH (NOLOCK)
     ),
	cteAllBFTranSettle AS (
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts WITH (nolock)
	   UNION ALL
	   SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts WITH (nolock)
	)
	select e.RowID, e.wCompNo, e.wCageCodeIn, e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCurrCode,
		e.wInAmt as wAmount, e.wRemark, e.wPeriodCodeIn, e.wActionType, e.wItemGrp,
		e.wUpdBy, e.wUpdDt, e.wCurDateTime as wFmDate, e.wCurDateTime as wToDate, e.wTotSetAmt, e.wExpirePeriod,
		isnull(s.wSettleAmt,0) as wSettleAmt, isnull(s.wSettleAmt_CurMthEnd_Inst,0) as wSettleAmt_CurMthEnd_Inst,
		(e.wInAmt - wOutAmt - isnull(s.wSettleAmt,0)) as wOutstandAmt, 
		c.wCName as wCompCName, c.wEName as wCompEName, cg.wCName as wCageCName, cg.wEName as wCageEName,
		 c.wSortSeq as wCompSeq, p.wCName as wUpdCName, p.wName as wUpdEName,
		a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp,
		(sp.wYear + sp.wMonth) as wYearMth, spg.wEndDate,
        a.wAgentCode_Display,
		ip.wDesc as wRemark_Instant,c.wLocation
	From cteAllBFTran e
	Left Join mCompany c on c.wCompNo = e.wCompNo
	Left Join mCage cg on cg.wCageCodeIn = e.wCageCodeIn
	Left Join mSettlePeriod sp on sp.wPeriodCodeIn = e.wPeriodCodeIn
	Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = e.wPeriodCodeIn_Process
	Left Join mSettlePeriod spg on spg.wCompNo = e.wCompNo And spg.wCageCodeIn = e.wCageCodeIn 
		 And spg.wYear = @sYear And spg.wMonth = @sMonth
	Left Join mUsr p on p.RowId = e.wUpdBy 
	Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn --And upper(wType)='AGENT'
	Left Join	
		(Select ts.wBFRID, Sum(ts.wAmount) as wSettleAmt, Sum((CASE WHEN s.wYear + s.wMonth = @pYearMth 
					And (isnull(t.wSettleTranNo,'') != '' Or isnull(t.wSettleInstantTranNo,'') !='') THEN ts.wAmount ELSE 0 END)) as wSettleAmt_CurMthEnd_Inst
			From mSettlePeriod s 
			Left Join cteAllBFTran t on t.wCompNo = s.wCompNo And t.wCageCodeIn = s.wCageCodeIn And t.wPeriodCodeIn_Process=s.wPeriodCodeIn
			Left Join cteAllBFTranSettle ts on ts.wSettleRId =t.RowID 
		  Where (s.wYear < @sYear Or (s.wYear = @sYear And s.wMonth <=@sMonth))
				And t.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
		  Group by ts.wBFRID) as s on s.wBFRID = e.RowID
	Left Join #sTranInstantLst ip  on ip.wBFRID =e.RowID 
	Where e.wItemGrp = @pItemGrp And e.wActionType=''
		And (sp1.wYear < @sYear Or (sp1.wYear = @sYear And sp1.wMonth <=@sMonth))
		And e.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList) 
		And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
		And (@pCageCodeIn = '' Or e.wCageCodeIn = @pCageCodeIn)
		And (e.wStatus = 'O' Or (e.wStatus = 'C' And e.wLastSettleDate >= spg.wEndDate) 
				Or (@pExcludeCurMthEnd_InstSettle='Y' And isnull(s.wSettleAmt_CurMthEnd_Inst,0)<>0))
		And (e.wExpirePeriod ='' or e.wExpirePeriod >= @pYearMth)
		
		AND (@pLocationGrp= ''  or ((@pLocationGrp = 'philip' AND c.wLocationGrp IN('philip01','philip02')) OR (@pLocationGrp <> 'philip' AND c.wLocationGrp = @pLocationGrp)))--菲律賓特殊處理,傳philip獲取philip01和philip02
		AND (@pCurrCode= ''  or E.wCurrCode = @pCurrCode)
		AND (c.wDrinkGrp=@pDrinkGrp)
		
	IF OBJECT_ID('tempdb..#sTranInstantLst') IS NOT NULL
		DROP TABLE #sTranInstantLst
	IF OBJECT_ID('tempdb..#sTranInstantDtlLst') IS NOT NULL
		DROP TABLE #sTranInstantDtlLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

END
GO
