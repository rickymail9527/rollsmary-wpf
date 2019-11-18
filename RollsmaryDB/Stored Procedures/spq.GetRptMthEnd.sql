SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMthEnd]
(	
	/*
		版面: 出糧下線細數表
	*/
	/*
		exec spqGetMthEndRpt 0, '201211', '1000010180', '', 'H', 'Y'
		exec spqGetMthEndRpt 0, '201211', '1000010180', '', 'H', 'N'
		exec spqGetMthEndRpt 0, '201209', '1000010038', '', 'D', 'N'
		exec spqGetMthEndRpt 0, '201212', '', '', 'D', 'Y'
		exec spqGetMthEndRpt 0, '201504', 'mac01', '', 'D', 'Y'
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTranType varchar(1),
	@pIsSHRMode nvarchar(1) = 'N', -- Only Enable SHR mode in report
	@pLocationGrp varchar(15) = '',
	@pTryRunMode	NVARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	SET NOCOUNT ON
/* For edmx 
	DECLARE @sMthEndLst Table
		(
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(50),
		wDnAgentCode nvarchar(20),
		wDnAgentCName nvarchar(30),
		wAgentCode_Display nvarchar(30),
		wDnAgentCode_Display nvarchar(30),
		wCompNo int,
		wCageCodeIn nvarchar(14),
		wAgentCodeIn varchar(14) default '',
		wDnAgentCodeIn varchar(14) default '',
		wTableType varchar(10),
		wPlayType varchar(30) ,
		wChipCode varchar(10),
		wShowType varchar(3) ,
		wCustType char(1) ,
		wCurrCode varchar(3) default '',    	
		wC_Roll NUMERIC(18,4) default 0, 	
		wC_Comm NUMERIC(18,4) default 0,
		wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(18,4) default 0,  	
		wS_Comm NUMERIC(18,4) default 0,
		wS_Drink NUMERIC(18,4) default 0,
		wI_Roll NUMERIC(18,4) default 0,    	 	
		wI_Comm NUMERIC(18,4) default 0,
		wI_Drink NUMERIC(18,4) default 0,
		wCI_Roll NUMERIC(18,4) default 0,    	
		wCI_Comm NUMERIC(18,4) default 0,
		wCI_Drink NUMERIC(18,4) default 0,
		wMI_Roll NUMERIC(18,4) default 0,    	
		wMI_Comm NUMERIC(18,4) default 0,
		wMI_Drink NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,  
		wBFExp NUMERIC(18,4) default 0,
		wBFExpDeduct NUMERIC(18,4) default 0,
		wPenaltyDeduct NUMERIC(18,4) default 0,    	
		wPenalty NUMERIC(18,4) default 0,
		wBFPenalty NUMERIC(18,4) default 0,
		wCurTotComm NUMERIC(18,4) default 0,
		wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkTotRemain NUMERIC(18,4),
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,	
		wDrinkPeriod NUMERIC(18,4) default 0,	
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkGrp int,
		wSettleLevel int,
		wTranType varchar(3), --H: header, --D: Detail,
		wPlayTypeName nvarchar(30) 
    );	   
	Select * from @sMthEndLst;return;
--*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
    CREATE Table #sMthEndLst 
    (
		wRowId bigint,
    	wCompNo int,
		wCageCodeIn varchar(14),
    	wAgentCodeIn varchar(14) default '',
    	wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
    	wAgentCName nvarchar(50),
    	wDnAgentCodeIn varchar(14) default '',
    	wDnAgentCode nvarchar(20),
    	wDnAgentCode_Display nvarchar(30),
		wDnAgentCName nvarchar(30),
		wTableType varchar(10),
		wPlayType varchar(10) ,
		wChipCode varchar(10),
		wShowType varchar(3) ,
		wCustType char(1) ,
    	wCurrCode varchar(3) default '',    	
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,4) default 0,
    	wC_DrinkRate NUMERIC(18,4) default 0,   	
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,4) default 0,
    	wS_DrinkRate NUMERIC(18,4) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,4) default 0,
    	wI_DrinkRate NUMERIC(18,4) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	wCI_Roll NUMERIC(22,4) default 0,    	
		wCI_CommRate NUMERIC(18,4) default 0,
    	wCI_DrinkRate NUMERIC(18,4) default 0, 
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		wMI_Roll NUMERIC(22,4) default 0,    	
		wMI_CommRate NUMERIC(18,4) default 0,
    	wMI_DrinkRate NUMERIC(18,4) default 0, 
    	wMI_Comm NUMERIC(18,4) default 0,
    	wMI_Drink NUMERIC(18,4) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFExp NUMERIC(18,4) default 0,
        wBFExpDeduct NUMERIC(18,4) default 0,
        wBFPenalty NUMERIC(18,4) default 0,
        wPenaltyDeduct NUMERIC(18,4) default 0,    	
        wPenalty NUMERIC(18,4) default 0,
    	wCurTotComm NUMERIC(18,4) default 0,
    	wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkTotRemain NUMERIC(18,4),
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkPeriod NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,		
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkGrp int,
		wSettleLevel int,
		wTranType varchar(3) --H: header, --D: Detail,
		unique clustered (wAgentCodeIn, wCompNo, wCageCodeIn, wRowId)
    );	   
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2)
    Declare @sAgentCode nvarchar(20), @sAgentCName nvarchar(30)
	Declare @sIsOversea varchar(2)
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);		
	Select @sAgentCode=wAgentCode, @sAgentCName=wCName From mAgent Where wAgentCodeIn=@pAgentCodeIn;
	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * from @sLineGrpLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
	END
	--ONLY run SHR on report
	IF (ISNULL(@pIsSHRMode, 'N') = 'Y' and @sSHRInterfaceOn = 'Y')
	BEGIN
		Insert into #sTmpLevelList
			Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, ag.wShareLevel, 0 as wLevel
			From dbo.fnGetLevelListWithFilter(null, @pYearMth, 'N', 'N', '', @pAgentCodeIn, '0', @pIsSHRMode) vs 
				Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn as wAgentCodeIn, @pAgentCodeIn as wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	END
    --------------------------------------------------------------------------------------		
    -- Insert Commission Record To Variable Table
	IF (@pTryRunMode = 'Y') BEGIN
		;With cteAllSettleTranDtl_TryRun AS (
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wTableType, wPlayType, wChipCode, wShowType, wCustType,
				wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink,
				wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff,
				wDrinkGrp, wSettleLevel, wTranType, wYearMth, wSettleLineGrp, wLocationGrp
				FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
				UNION ALL
				SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wTableType, wPlayType, wChipCode, wShowType, wCustType,
				wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink,
				wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff,
				wDrinkGrp, wSettleLevel, wTranType, wYearMth, wSettleLineGrp, wLocationGrp
				FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		)
		Insert into #sMthEndLst
			Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn, e.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
				e.wTableType,e.wPlayType,e.wChipCode,e.wShowType,wCustType, e.wCurrCode, 
				(CASE WHEN @pTranType='D' THEN e.wC_Roll ELSE e.wC_Roll END) AS wC_Roll, e.wC_CommRate, e.wC_DrinkRate, e.wC_Comm, e.wC_Drink, 
				(CASE WHEN @pTranType='D' THEN e.wS_Roll ELSE e.wS_Roll END), e.wS_CommRate, e.wS_DrinkRate, e.wS_Comm, e.wS_Drink, 
				(CASE WHEN @pTranType='D' THEN e.wI_Roll ELSE e.wI_Roll END), e.wI_CommRate, e.wI_DrinkRate, e.wI_Comm, e.wI_Drink, 
				(CASE WHEN @pTranType='D' THEN e.wCI_Roll ELSE e.wCI_Roll END), e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_Comm, e.wCI_Drink, 
				(CASE WHEN @pTranType='D' THEN ISNULL(e.wMI_Roll, 0) ELSE ISNULL(e.wMI_Roll, 0) END), ISNULL(e.wMI_CommRate, 0) AS wMI_CommRate, ISNULL(e.wMI_DrinkRate, 0) AS wMI_DrinkRate, ISNULL(e.wMI_Comm, 0) AS wMI_Comm, ISNULL(e.wMI_Drink, 0) AS wMI_Drink, 
			    e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, e.wCurTotComm, 
				e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
				e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff,
				e.wDrinkGrp, e.wSettleLevel, e.wTranType
			From cteAllSettleTranDtl_TryRun e
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
			Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where e.wYearMth=@pYearMth 
				And (@pTranType = '' Or e.wTranType = @pTranType)
				--And (@pAgentCodeIn ='' or e.wAgentCodeIn = @pAgentCodeIn) 
				And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And e.wSettleLineGrp = @pLineGrp
				And	(@pLocationGrp = '' OR @pLocationGrp = 'All' or e.wLocationGrp = @pLocationGrp)
	END 
	ELSE BEGIN
	;WITH cteAllSettleTranDtl AS (
		SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wTableType, wPlayType, wChipCode, wShowType, wCustType,
				wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink,
				wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff,
				wDrinkGrp, wSettleLevel, wTranType, wYearMth, wSettleLineGrp, wLocationGrp 
				FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wTableType, wPlayType, wChipCode, wShowType, wCustType,
				wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink,
				wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink,
				wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct,
				wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff,
				wDrinkGrp, wSettleLevel, wTranType, wYearMth, wSettleLineGrp, wLocationGrp 
				FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	)
	  Insert into #sMthEndLst
		Select e.RowId, e.wSettleCompNo, e.wSettleCageCodeIn, e.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, e.wDnAgentCodeIn, m1.wAgentCode, m1.wAgentCode_Display, m1.wCName,
			e.wTableType,e.wPlayType,e.wChipCode,e.wShowType,wCustType, e.wCurrCode, 
			(CASE WHEN @pTranType='D' THEN e.wC_Roll ELSE e.wC_Roll END) AS wC_Roll, e.wC_CommRate, e.wC_DrinkRate, e.wC_Comm, e.wC_Drink, 
			(CASE WHEN @pTranType='D' THEN e.wS_Roll ELSE e.wS_Roll END), e.wS_CommRate, e.wS_DrinkRate, e.wS_Comm, e.wS_Drink, 
			(CASE WHEN @pTranType='D' THEN e.wI_Roll ELSE e.wI_Roll END), e.wI_CommRate, e.wI_DrinkRate, e.wI_Comm, e.wI_Drink, 
			(CASE WHEN @pTranType='D' THEN e.wCI_Roll ELSE e.wCI_Roll END), e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_Comm, e.wCI_Drink, 
			(CASE WHEN @pTranType='D' THEN ISNULL(e.wMI_Roll, 0) ELSE ISNULL(e.wMI_Roll, 0) END), ISNULL(e.wMI_CommRate, 0) AS wMI_CommRate, ISNULL(e.wMI_DrinkRate, 0) AS wMI_DrinkRate, ISNULL(e.wMI_Comm, 0) AS wMI_Comm, ISNULL(e.wMI_Drink, 0) AS wMI_Drink, 
			e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenalty as wBFPenalty, e.wPenaltyDeduct, 0 as wPenalty, e.wCurTotComm, 
			e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card, e.wDrinkRemain, 0 as wDrinkTotRemain, e.wDrinkToNextMonth, 0 as wDrinkPeriod, 
			e.wDrinkToCash, e.wExpRemain, e.wCommission, e.wCommissionCutoff,
			e.wDrinkGrp, e.wSettleLevel, e.wTranType
		From cteAllSettleTranDtl e
		Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
		Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
		Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where e.wYearMth=@pYearMth 
			And (@pTranType = '' Or e.wTranType = @pTranType)
			--And (@pAgentCodeIn ='' or e.wAgentCodeIn = @pAgentCodeIn) 
			And (@pAgentCodeIn ='' or e.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) )
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And e.wSettleLineGrp = @pLineGrp
			And	(@pLocationGrp = '' OR @pLocationGrp = 'All' or e.wLocationGrp = @pLocationGrp)
	END 
--select * from @sMthEndLst Order by wAgentCodeIn, wCompNo, wDnAgentCodeIn			
	---------------------------------------------------------------------------------
	;With cteTotDrinkRemain as (
		Select e.wDrinkGrp, max(c.wSortSeq) as wSortSeq, sum(e.wDrinkRemain) as wDrinkRemain 
			From #sMthEndLst e 
			inner join mCompany c on c.wCompNo = e.wCompNo  
			inner join mCage cg on cg.wCageCodeIn = e.wCageCodeIn
			Group by e.wDrinkGrp
	)
	Update s Set wDrinkTotRemain = dr.wDrinkRemain
		From #sMthEndLst s 
			inner join mCompany c on c.wCompNo = s.wCompNo  
			inner join mCage cg on cg.wCageCodeIn = s.wCageCodeIn
			Left join cteTotDrinkRemain dr on dr.wDrinkGrp = s.wDrinkGrp And dr.wSortSeq = c.wSortSeq
    ---------------------------------------------------------------------------------
    -- Return Result
    IF (@pTranType = 'D')
    BEGIN
		Select c.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCompCName,
				c.wCName + (CASE WHEN e.wCurrCode='CNY' THEN '*' WHEN @sIsOversea='Y' And e.wCurrCode='HKD' THEN '#' ELSE '' END) as wCageCName,
				e.wAgentCode, e.wAgentCName,
				e.wDnAgentCode, e.wDnAgentCName,
				e.wAgentCode_Display as wAgentCode_Display,
				e.wDnAgentCode_Display as wDnAgentCode_Display,
				e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wDnAgentCodeIn, 
				e.wTableType,e.wPlayType,e.wChipCode,e.wShowType,wCustType, e.wCurrCode, 
				e.wC_Roll, e.wC_Comm , e.wC_Drink ,
				e.wS_Roll , e.wS_Comm , e.wS_Drink , 
				e.wI_Roll , e.wI_Comm , e.wI_Drink , 
				e.wCI_Roll , e.wCI_Comm , e.wCI_Drink , 
				e.wMI_Roll , e.wMI_Comm , e.wMI_Drink , 
				e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
				e.wCurTotComm , e.wCurTotDrink ,e.wCurTotExp , e.wCurTotExp_Card, e.wDrinkRemain , e.wDrinkTotRemain, e.wDrinkToNextMonth , 
				e.wDrinkToCash, e.wDrinkPeriod , e.wExpRemain , e.wCommission , wCommissionCutoff, 
				e.wDrinkGrp, e.wSettleLevel, e.wTranType as wTranType,
				ml.wTitle as wPlayTypeName
		From mCompany c
		inner join mCage cg on cg.wCompNo = c.wCompNo
		INNER Join #sMthEndLst e on c.wCompNo = e.wCompNo And cg.wCageCodeIn = e.wCageCodeIn
		LEFT JOIN mLookup ml on e.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
		Where 
    		c.wStatus ='A' 
		Order by e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
	END
    ELSE
    BEGIN
		Select c.wCName as wCompCName, c.wCName as wCageCName,
				e.wAgentCode, e.wAgentCName,
				e.wDnAgentCode, e.wDnAgentCName,
				e.wAgentCode_Display as wAgentCode_Display,
				e.wDnAgentCode_Display as wDnAgentCode_Display,
				c.wCompNo, '' AS wCageCodeIn, e.wAgentCodeIn, e.wDnAgentCodeIn, 
				e.wTableType,e.wPlayType,e.wChipCode,e.wShowType,wCustType, e.wCurrCode, 
				e.wC_Roll, e.wC_Comm , e.wC_Drink ,
				e.wS_Roll , e.wS_Comm , e.wS_Drink , 
				e.wI_Roll , e.wI_Comm , e.wI_Drink , 
				e.wCI_Roll , e.wCI_Comm , e.wCI_Drink , 
				e.wMI_Roll , e.wMI_Comm , e.wMI_Drink , 
				e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
				ISNULL(e.wCurTotComm,0) AS wCurTotComm , ISNULL(e.wCurTotDrink,0) AS wCurTotDrink ,e.wCurTotExp , e.wCurTotExp_Card, e.wDrinkRemain , e.wDrinkTotRemain, e.wDrinkToNextMonth , 
				ISNULL(e.wDrinkToCash,0) AS wDrinkToCash, e.wDrinkPeriod , e.wExpRemain , e.wCommission , wCommissionCutoff, 
				e.wDrinkGrp, e.wSettleLevel, isnull(e.wTranType, @pTranType) as wTranType,
				ml.wTitle as wPlayTypeName
		From mCompany c
		INNER JOIN mCage cg on cg.wCompNo = c.wCompNo
		Left Join #sMthEndLst e on c.wCompNo = e.wCompNo	
		LEFT JOIN mLookup ml on e.wPlayType = ml.wCode  and ml.wType = 'PLAYTYPE'
		Where 
    		c.wStatus ='A' And e.wAgentCodeIn is not null
		Order by e.wAgentCode, e.wDnAgentCode, c.wDrinkGrp, c.wSortSeq
    END
	---------------------------------------------------------------------------------		

	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst
	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END
GO
