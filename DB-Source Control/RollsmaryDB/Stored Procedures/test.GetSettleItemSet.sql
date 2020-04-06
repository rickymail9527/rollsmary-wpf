SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSettleItemSet]
(
	/**************************************************************************************************************
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'LIVE', 'I', '', '2100029568', 0, '', '' ,'' , '', null, null, -1, -1, 'N', ''
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 15, '15_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 31, '31_201405_00', 'C', 'I', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 30, '10_201410_00', 'C', 'LIVE', 'D', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''

	exec [test].[GetSettleItemSet] 30, '30_201605_00', 'C', '', null, 'PHP', 'D', '', '', '0', '', '', '', '', null, null, -1, -1, 'N', ''
	Caution: This process run  (Table mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet)
	pType (I- Individual, D- Defaul)
	pStatus (O-Oustanding, C-Confirmed)
	@pAgentSrcMode (0-All, 1-Individual, 2-Introducer Only)
	***************************************************************************************************************/
    @pCompNo int,
    @pPeriodCodeIn varchar(14),
    @pRollTypeCode varchar(5),
	@pPlayTypeCode varchar(10) = null,
	@pChipCode varchar(10) = NULL,
	@pCurrCode varchar(3) = NULL,
    @pType varchar(5),		 -- D -default, I -Individual 
    @pStatus varchar(10),
    @pAgentCodeIn varchar(14) = '',
    @pAgentSrcMode varchar(2) = '',
    @pAgentCName nvarchar(30) = '',
    @pAgentEName nvarchar(40) = '',    
    @pTel nvarchar(30) = '',
    @pLang varchar(5) = '',
    @pOpenFrDate datetime = null,
    @pOpenToDate datetime = null,
    @pCommRate NUMERIC(18,4) = -1,
    @pDrinkRate NUMERIC(18,4) = -1,
    @pRollingOnly varchar(1), 
    @pLineGrp nvarchar(10)
)
AS
BEGIN

	SET NOCOUNT ON;	
	create table #sAgentLstTemp
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY
    );
    create table #sAgentLstAllTemp
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY 
    );
    create table #sAgentLstSrcTemp
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY
    );
	--DECLARE @sAgentLst Table 
 --   (
 --   	wAgentCodeIn varchar(14) PRIMARY KEY,
 --   	wAgentCode nvarchar(20),
 --   	wCName nvarchar(30),
 --   	wEName nvarchar(40)
 --   );



--for edmx---------------------------------------------------
	-- DECLARE  @sSettleItemSetDtl table
 --   (
	--	[RowID] [bigint] NOT NULL,
	--	[wCompNo] [int] NOT NULL,
	--	[wPeriodCodeIn] [varchar](14) not null,
	--	[wChipCode] [varchar](10) NOT NULL,
	--	[wPlayTypeCode] [varchar](30)  NULL,
	--	[wRollTypeCode] [varchar](10)  NOT NULL,
	--	[wType] [varchar](5)  NULL,
	--	[wAgentCodeIn] [varchar](14)  NULL,		
	--	[wCompCodeIn] [varchar](14)  NULL,
	--	[wAgentCodeIn01] [varchar](14)  NULL,
	--	[wAgentCodeIn02] [varchar](14)  NULL,
	--	[wAgentCodeIn03] [varchar](14)  NULL,
	--	[wAgentCodeIn04] [varchar](14)  NULL,
	--	[wAgentCodeIn05] [varchar](14)  NULL,
	--	[wAgentCodeIn06] [varchar](14)  NULL,
	--	[wAgentCodeIn07] [varchar](14)  NULL,
	--	[wAgentCodeIn08] [varchar](14)  NULL,
	--	[wAgentCodeIn09] [varchar](14)  NULL,
	--	[wAgentCodeIn10] [varchar](14)  NULL,
	--	[wIntroducerCodeIn01] [varchar](14)  NULL,
	--	[wIntroducerCodeIn02] [varchar](14)  NULL,
	--	[wCompCommRate] NUMERIC(18,4) NULL,
	--	[wCommRate] NUMERIC(18,4) NULL,
	--	[wCommRate01] NUMERIC(18,4) NULL,
	--	[wCommRate02] NUMERIC(18,4) NULL,
	--	[wCommRate03] NUMERIC(18,4) NULL,
	--	[wCommRate04] NUMERIC(18,4) NULL,
	--	[wCommRate05] NUMERIC(18,4) NULL,
	--	[wCommRate06] NUMERIC(18,4) NULL,
	--	[wCommRate07] NUMERIC(18,4) NULL,
	--	[wCommRate08] NUMERIC(18,4) NULL,
	--	[wCommRate09] NUMERIC(18,4) NULL,
	--	[wCommRate10] NUMERIC(18,4) NULL,
	--	[wIntroCommRate01] NUMERIC(18,4) NULL,
	--	[wIntroCommRate02] NUMERIC(18,4) NULL,
	--	[wCompDrinkRate] NUMERIC(18,4) NULL,
	--	[wDrinkRate] NUMERIC(18,4) NULL,
	--	[wDrinkRate01] NUMERIC(18,4) NULL,
	--	[wDrinkRate02] NUMERIC(18,4) NULL,
	--	[wDrinkRate03] NUMERIC(18,4) NULL,
	--	[wDrinkRate04] NUMERIC(18,4) NULL,
	--	[wDrinkRate05] NUMERIC(18,4) NULL,
	--	[wDrinkRate06] NUMERIC(18,4) NULL,
	--	[wDrinkRate07] NUMERIC(18,4) NULL,
	--	[wDrinkRate08] NUMERIC(18,4) NULL,
	--	[wDrinkRate09] NUMERIC(18,4) NULL,
	--	[wDrinkRate10] NUMERIC(18,4) NULL,
	--	[wIntroDrinkRate01] NUMERIC(18,4) NULL,
	--	[wIntroDrinkRate02] NUMERIC(18,4) NULL,
	--	[wDrinkToCashRate] NUMERIC(18,4) NULL,
	--	[wDrinkToCashRate_Share] NUMERIC(18,4) NULL,
	--	[wStatus] [varchar](10)  NULL,	
	--	[wConfirm] [int] NULL,
	--	[wCommRateTot] NUMERIC(18,4) NULL,
	--	[wDrinkRateTot] NUMERIC(18,4) NULL,
	--	[wAgentCode] [nvarchar](20)  NULL,
	--	[wAgentCode00] [nvarchar](20)  NULL,
	--	[wAgentCode01] [nvarchar](20)  NULL,
	--	[wAgentCode02] [nvarchar](20)  NULL,
	--	[wAgentCode03] [nvarchar](20)  NULL,
	--	[wAgentCode04] [nvarchar](20)  NULL,
	--	[wAgentCode05] [nvarchar](20)  NULL,
	--	[wAgentCode06] [nvarchar](20)  NULL,
	--	[wAgentCode07] [nvarchar](20)  NULL,
	--	[wAgentCode08] [nvarchar](20)  NULL,
	--	[wAgentCode09] [nvarchar](20)  NULL,
	--	[wAgentCode10] [nvarchar](20)  NULL,
	--	[wIntroAgentCode01] [nvarchar](20)  NULL,
	--	[wIntroAgentCode02] [nvarchar](20)  NULL,
	--	[wAgentLevel01] [int] NULL,
	--	[wAgentLevel02] [int] NULL,
	--	[wAgentLevel03] [int] NULL,
	--	[wAgentLevel04] [int] NULL,
	--	[wAgentLevel05] [int] NULL,
	--	[wAgentLevel06] [int] NULL,
	--	[wAgentLevel07] [int] NULL,
	--	[wAgentLevel08] [int] NULL,
	--	[wAgentLevel09] [int] NULL,
	--	[wAgentLevel10] [int] NULL,
	--	[wLineGrp] [nvarchar](10)  NULL,
	--	[wAgentCode_Display] [nvarchar](40)  NULL,
	--	[wCurrCode] [varchar](3)  NULL,
	--	[wFxRate] NUMERIC(18,4) NULL,		--- this is FxRate to HKD
	--	[wSettleCurrCode] [varchar](3)  NULL,
	--	[wUpdCName] [nvarchar](30)  NULL,
	--	[wRemark] [nvarchar](100) NULL,
	--	[wItemSetCodeIn] [varchar](14) not null,
	--	[wSettleType] [varchar](10) NOT NULL,
	--	[wUpdBy] bigint not null,
	--	[wUpdDt] datetime2(7) not null,
	--	[wUpdBy_Drink] bigint not null,
	--	[wUpdDt_Drink] datetime2(7) not null  
	--);
	--SELECT * FROM @sSettleItemSetDtl; return

    create table #sSettleItemSetDtlTemp
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wChipCode] [varchar](10)  NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		[wPlayTypeCode] [varchar](30)  NULL,
		[wType] [varchar](5)  NULL,
		[wAgentCodeIn] [varchar](14)  NULL,		
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wAgentCode] [nvarchar](20)  NULL,
		[wAgentCode01] [nvarchar](20)  NULL,
		[wAgentCode02] [nvarchar](20)  NULL,
		[wAgentCode03] [nvarchar](20)  NULL,
		[wAgentCode04] [nvarchar](20)  NULL,
		[wAgentCode05] [nvarchar](20)  NULL,
		[wAgentCode06] [nvarchar](20)  NULL,
		[wAgentCode07] [nvarchar](20)  NULL,
		[wAgentCode08] [nvarchar](20)  NULL,
		[wAgentCode09] [nvarchar](20)  NULL,
		[wAgentCode10] [nvarchar](20)  NULL,
		[wIntroducerCode01] [nvarchar](20)  NULL,
		[wIntroducerCode02] [nvarchar](20)  NULL,
		[wAgentCode_Display] [nvarchar](40)  NULL,
		[wCurrCode] [varchar](3)  NULL,
		[wFxRate] NUMERIC(18,4) NULL,
		[wSettleCurrCode] [varchar](3)  NULL
	);
    create table #sSettleItemSetDtl
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wPeriodCodeIn] [varchar](14) not null,
		[wChipCode] [varchar](10) NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		[wPlayTypeCode] [varchar](10)  NULL,
		[wType] [varchar](5)  NULL,
		[wAgentCodeIn] [varchar](14)  NULL,		
		[wCompCodeIn] [varchar](14)  NULL,
		[wAgentCodeIn01] [varchar](14)  NULL,
		[wAgentCodeIn02] [varchar](14)  NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wCompCommRate] NUMERIC(18,4) NULL,
		[wCommRate] NUMERIC(18,4) NULL,
		[wCommRate01] NUMERIC(18,4) NULL,
		[wCommRate02] NUMERIC(18,4) NULL,
		[wCommRate03] NUMERIC(18,4) NULL,
		[wCommRate04] NUMERIC(18,4) NULL,
		[wCommRate05] NUMERIC(18,4) NULL,
		[wCommRate06] NUMERIC(18,4) NULL,
		[wCommRate07] NUMERIC(18,4) NULL,
		[wCommRate08] NUMERIC(18,4) NULL,
		[wCommRate09] NUMERIC(18,4) NULL,
		[wCommRate10] NUMERIC(18,4) NULL,
		[wIntroCommRate01] NUMERIC(18,4) NULL,
		[wIntroCommRate02] NUMERIC(18,4) NULL,
		[wCompDrinkRate] NUMERIC(18,4) NULL,
		[wDrinkRate] NUMERIC(18,4) NULL,
		[wDrinkRate01] NUMERIC(18,4) NULL,
		[wDrinkRate02] NUMERIC(18,4) NULL,
		[wDrinkRate03] NUMERIC(18,4) NULL,
		[wDrinkRate04] NUMERIC(18,4) NULL,
		[wDrinkRate05] NUMERIC(18,4) NULL,
		[wDrinkRate06] NUMERIC(18,4) NULL,
		[wDrinkRate07] NUMERIC(18,4) NULL,
		[wDrinkRate08] NUMERIC(18,4) NULL,
		[wDrinkRate09] NUMERIC(18,4) NULL,
		[wDrinkRate10] NUMERIC(18,4) NULL,
		[wIntroDrinkRate01] NUMERIC(18,4) NULL,
		[wIntroDrinkRate02] NUMERIC(18,4) NULL,
		[wDrinkToCashRate] NUMERIC(18,4) NULL,
		[wDrinkToCashRate_Share] NUMERIC(18,4) NULL,
		[wStatus] [varchar](10)  NULL,	
		[wConfirm] [int] NULL,
		[wCommRateTot] NUMERIC(18,4) NULL,
		[wDrinkRateTot] NUMERIC(18,4) NULL,
		[wAgentCode] [nvarchar](20)  NULL,
		[wAgentCName] [nvarchar](30)  NULL,
		[wAgentCode00] [nvarchar](20)  NULL,
		[wAgentCode01] [nvarchar](20)  NULL,
		[wAgentCode02] [nvarchar](20)  NULL,
		[wAgentCode03] [nvarchar](20)  NULL,
		[wAgentCode04] [nvarchar](20)  NULL,
		[wAgentCode05] [nvarchar](20)  NULL,
		[wAgentCode06] [nvarchar](20)  NULL,
		[wAgentCode07] [nvarchar](20)  NULL,
		[wAgentCode08] [nvarchar](20)  NULL,
		[wAgentCode09] [nvarchar](20)  NULL,
		[wAgentCode10] [nvarchar](20)  NULL,
		[wIntroAgentCode01] [nvarchar](20)  NULL,
		[wIntroAgentCode02] [nvarchar](20)  NULL,
		[wAgentLevel01] [int] NULL,
		[wAgentLevel02] [int] NULL,
		[wAgentLevel03] [int] NULL,
		[wAgentLevel04] [int] NULL,
		[wAgentLevel05] [int] NULL,
		[wAgentLevel06] [int] NULL,
		[wAgentLevel07] [int] NULL,
		[wAgentLevel08] [int] NULL,
		[wAgentLevel09] [int] NULL,
		[wAgentLevel10] [int] NULL,
		[wLineGrp] [nvarchar](10)  NULL,
		[wAgentCode_Display] [nvarchar](40)  NULL,
		[wCurrCode] [varchar](3)  NULL,
		[wFxRate] NUMERIC(18,4) NULL,		--- this is FxRate to HKD
		[wSettleCurrCode] [varchar](3)  NULL,
		[wUpdCName] [nvarchar](30)  NULL,
		[wRemark] [nvarchar](100) NULL,
		[wItemSetCodeIn] [varchar](14) not null,
		[wSettleType] [varchar](10) NOT NULL,
		[wUpdBy] bigint not null,
		[wUpdDt] datetime2(7) not null,
		[wUpdBy_Drink] bigint not null,
		[wUpdDt_Drink] datetime2(7) not null 
	);
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );

    --------------------------------------------------------------------------------------
	Declare @sSrcAgentCName nvarchar(50), @sSrcAgentEName nvarchar(50), @sYearMth varchar(6)
	Declare @sOpenDateFrStr varchar(8), @sOpenDateToStr varchar(8), @sYear varchar(4), @sMonth varchar(2)
	Declare @sLocationGrp varchar(15), @sIsOverseaLocation nvarchar(1)
	--Declare @sDefaultMainCompNo int, @sIsMainCompNo nvarchar(1)
	---
	SET @sSrcAgentCName = (CASE WHEN @pAgentCName != '' THEN '%'+@pAgentCName+'%' ELSE '' END)
	SET @sSrcAgentEName = (CASE WHEN @pAgentEName != '' THEN '%'+@pAgentEName+'%' ELSE '' END)
	SET @sOpenDateFrStr = convert(nvarchar(8), @pOpenFrDate, 112)
	SET @sOpenDateToStr = convert(nvarchar(8), @pOpenToDate, 112)
	SET @sYearMth = dbo.fnGetPeriodCodeInYearMth(@pPeriodCodeIn, 'N', 'N');
	SET @sYear = Left(@sYearMth,4);
	SET @sMonth = substring(@sYearMth,5,2);
	SET @pRollingOnly = (CASE WHEN @pType = 'D' THEN 'N' ELSE @pRollingOnly END)
	SET @sLocationGrp = (Select wLocationGrp From mCompany Where wCompNo = @pCompNo)
	SET @sIsOverseaLocation = dbo.fnIsOverseaLocation(null, @sLocationGrp)
	--SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	--SET @sIsMainCompNo = (CASE WHEN @sDefaultMainCompNo = @pCompNo THEN 'Y' ELSE 'N' END)
	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * from @sLineGrpLst
	--------------------------------------------------------------------------------------
	-- Get Rolling Agent Only
	IF (@pType = 'I' And @pRollingOnly = 'Y')
	BEGIN
		-- Get Rolling Agent
		Insert into #sAgentLstTemp
			Select distinct t.wAgentCodeIn
				From mSettlePeriod s
					Left Join eRollTranDtl rd on rd.wCompNo = s.wCompNo And rd.wPeriodCodeIn = s.wPeriodCodeIn 
					Left Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
					Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID						
					Left Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					inner Join mCompany c on c.wCompNo = t.wCompNo And c.wLocationGrp= @sLocationGrp
				Where s.wYear = @sYear And s.wMonth = @sMonth And rr.wRollRatio !=0 
						And (@pRollTypeCode = 'A' or rr.wRollTypeCode = @pRollTypeCode)
					And rd.wPeriodCodeIn is not null And t.wAgentCodeIn is not null And rr.wReferRID is not null				  
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					AND ISNULL(t.wShowType,'') in ('','BX')
		-- If Oversea, Get Expense Agent (have expense and no agent) 
		IF (@sIsOverseaLocation = 'Y') BEGIN
			Insert into #sAgentLstTemp
				Select distinct e.wAgentCodeIn
					From mSettlePeriod s
						inner Join eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
						inner Join mCompany c on c.wCompNo = e.wCompNo And c.wLocationGrp= @sLocationGrp
						Left Join #sAgentLstTemp at on at.wAgentCodeIn = e.wAgentCodeIn
						Left Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
						Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where s.wYear = @sYear And s.wMonth = @sMonth And isnull(e.wDeductType, '') !='X' 				
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And at.wAgentCodeIn is null
		END
		--
		SET @pAgentSrcMode = 1;			
	END
--Select 1, * From #sAgentLstTemp
	-----------------------------------------------------------------------------------------------------------------------
	-- Process Search Agent
	IF (@pAgentCodeIn != '' Or @pAgentCName != '' Or @pAgentEName != '' Or @pTel != '' Or @pLang != '' Or @pOpenFrDate is not null)
	BEGIN
		-- Find Filter Agent
		Insert into #sAgentLstSrcTemp 
			Select wAgentCodeIn From mAgent m
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where wType In ('agent', 'SYS') And (@pType = 'D' Or ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))) 
						And (@pAgentCodeIn ='' Or (@pAgentCodeIn !='' And wAgentCodeIn = @pAgentCodeIn)) 
						And (@pAgentCName ='' Or (@pAgentCName !='' And wCName like '%'+@pAgentCName+'%')) 
						And (@pAgentEName ='' Or (@pAgentEName !='' And wEName like '%'+@pAgentEName+'%')) 
						And (@pTel ='' Or (@pTel !='' And wTel like '%'+@pTel+'%')) 
						And (@pLang ='' Or (@pLang !='' And (wLang1 = @pLang Or wLang2 = @pLang))) 
						And (@pOpenFrDate is null Or (@pOpenFrDate is not null And convert(nvarchar(8), wCreateDate, 112) between @sOpenDateFrStr and @sOpenDateToStr))		
						And (m.wStatus = 'A')
		--
		IF (@pRollingOnly = 'Y')		 	
		BEGIN
			-- Search Agent Result with Rolling
			Delete t From #sAgentLstTemp t Left Join #sAgentLstSrcTemp st 
				on t.wAgentCodeIn = st.wAgentCodeIn 
				Where st.wAgentCodeIn is null
			SET @pAgentSrcMode = 1;
		END		
		ELSE
		BEGIN
			-- Search Agent Result
			Insert into #sAgentLstTemp Select wAgentCodeIn From #sAgentLstSrcTemp
		END
	END
	ELSE
	BEGIN
		IF (@pRollingOnly = 'N')
		BEGIN
			SELECT '123', @pType
			SET @pAgentSrcMode = 99;
			IF (@pType = 'I')
			BEGIN
				-- Get All SettleItemSet
				Insert into #sSettleItemSetDtlTemp
					Select s.RowID, s.wCompNo, s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
							s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
							s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, 
							s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
							'' as wAgentCode01,'','','','','','','','','','','','' as wAgentCode10, 
							s.wCurrCode,s.wFxRate, s.wSettleCurrCode
						From eSettleItemSet s
						Left Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
						Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
						Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
							   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
							   And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)	
							   AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
							   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
							   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
							   And (s.wType ='D' or (@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
							   And (m.wStatus = 'A')
			END
			ELSE
			BEGIN
				Select s.RowID, s.wCompNo, s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
							s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
							s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10,
							s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
							'' as wAgentCode01,'','','','','','','','','','','', '' as wAgentCode10, 
							s.wCurrCode,s.wFxRate, s.wSettleCurrCode
						From eSettleItemSet s
						Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
							   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
							   And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)		
							   AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
							   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
							   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))

				-- Get All SettleItemSet
				Insert into #sSettleItemSetDtlTemp
					Select s.RowID, s.wCompNo, s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
							s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
							s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10,
							s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
							'' as wAgentCode01,'','','','','','','','','','','', '' as wAgentCode10, 
							s.wCurrCode,s.wFxRate, s.wSettleCurrCode
						From eSettleItemSet s
						Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
							   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
							   And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)		
							   AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
							   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
							   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
			END
		END
	END	
--Select 2, @pAgentSrcMode, * From #sAgentLstTemp
	----------------------------------------------------------------------------------------------------------
	IF (@pAgentSrcMode = 0)
	Begin
		-- Find Below Line
		WITH cteAllSettleItemSetLevel AS (
			 SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType FROM dbo.eSettleItemSetLevel AS esisl
			 UNION ALL
			 SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType FROM arch.vwSettleItemSetLevel AS vsisl
		)
		Insert into #sAgentLstAllTemp
			Select distinct t.wAgentCodeIn
			From
			(
				Select sd.wAgentCodeIn from #sAgentLstTemp t inner join cteAllSettleItemSetLevel sd on t.wAgentCodeIn=sd.wLvlAgentCodeIn
				Where wType = 'AGENT' And wEffectYearMth <= @sYearMth And (wExpireYearMth='' or wExpireYearMth>= @sYearMth)	
			) t
	End
	ELSE IF (@pAgentSrcMode = 1)
	Begin		
		 --Find Filter Agent Only
		 Insert into #sAgentLstAllTemp
				Select distinct wAgentCodeIn From #sAgentLstTemp
	End
	ELSE IF (@pAgentSrcMode = 2)
	Begin
		-- Find Introducer1 Only
		Insert into #sAgentLstAllTemp
			Select s.wAgentCodeIn 
			From #sAgentLstTemp t 
			inner join eSettleItemSet s on t.wAgentCodeIn = s.wIntroducerCodeIn01
			Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
			   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
			   And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)			
			   AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
			   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
		-- Find Introducer2 Only
			--Insert into @#sAgentLstAllTemp
			--	Select s.wAgentCodeIn
			--	From #sAgentLstTemp t 
			--	inner join eSettleItemSet s on t.wAgentCodeIn = s.wIntroducerCodeIn02
			--	Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
			--	   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)	
			--	   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))		
	End
--Select @pAgentSrcMode
--Select 3, * from #sAgentLstAllTemp
	----------------------------------------------------------------------------------------------------------	
	---- Get SetteItemSet Setting & Agent Info
	IF (@pAgentSrcMode != 99)
	BEGIN
		---- eSettletItemSet
		Insert into #sSettleItemSetDtlTemp
			Select s.RowID, s.wCompNo, s.wChipCode, s.wRollTypeCode, s.wPlayType, s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
					s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
					s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, 
					s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
					'' as wAgentCode01,'','','','','','','','','','','', '' as wAgentCode10, 
					s.wCurrCode,s.wFxRate, s.wSettleCurrCode
				From #sAgentLstAllTemp t 
				inner join eSettleItemSet s on t.wAgentCodeIn = s.wAgentCodeIn
				Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
				   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
				   And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)	
				   AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
				   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)

	END
--Select 4, * from #sSettleItemSetDtlTemp	
	---- Get Agent Name
	Update s Set wAgentCode = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
	Update s Set wAgentCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn01
	Update s Set wAgentCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn02
	Update s Set wAgentCode03 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn03
	Update s Set wAgentCode04 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn04
	Update s Set wAgentCode05 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn05
	Update s Set wAgentCode06 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn06
	Update s Set wAgentCode07 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn07
	Update s Set wAgentCode08 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn08
	Update s Set wAgentCode09 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn09
	Update s Set wAgentCode10 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn10
	Update s Set wIntroducerCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wIntroducerCodeIn01
	Update s Set wIntroducerCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wIntroducerCodeIn02	
	Update s Set wAgentCode_Display = m.wAgentCode_Display From #sSettleItemSetDtlTemp s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
--Select * from #sSettleItemSetDtlTemp
	----------------------------------------------------------------------------------------------------------
	-- Get Record base on Period
	Insert into #sSettleItemSetDtl
	Select sis.RowID, sis.wCompNo, sis.wPeriodCodeIn, sis.wChipCode, sis.wRollTypeCode, sis.wPlayType, sis.wType, sis.wAgentCodeIn, sis.wCompCodeIn, 
			sis.wAgentCodeIn01, sis.wAgentCodeIn02, sis.wAgentCodeIn03, sis.wAgentCodeIn04, sis.wAgentCodeIn05, sis.wAgentCodeIn06, 
			sis.wAgentCodeIn07, sis.wAgentCodeIn08, sis.wAgentCodeIn09, sis.wAgentCodeIn10, 
			sis.wIntroducerCodeIn01, sis.wIntroducerCodeIn02, sis.wCompCommRate, 0 as wCommRate, 
			sis.wCommRate01, sis.wCommRate02, sis.wCommRate03, sis.wCommRate04, sis.wCommRate05, sis.wCommRate06, isnull(sis.wCommRate07, 0), 
			isnull(sis.wCommRate08, 0), isnull(sis.wCommRate09, 0), isnull(sis.wCommRate10, 0),
			sis.wIntroCommRate01, sis.wIntroCommRate02, sis.wCompDrinkRate, 0 as wDrinkRate, 
			sis.wDrinkRate01, sis.wDrinkRate02, sis.wDrinkRate03, sis.wDrinkRate04, sis.wDrinkRate05, sis.wDrinkRate06, isnull(sis.wDrinkRate07, 0), 
			isnull(sis.wDrinkRate08, 0), isnull(sis.wDrinkRate09, 0), isnull(sis.wDrinkRate10, 0),
			sis.wIntroDrinkRate01, sis.wIntroDrinkRate02, sis.wDrinkToCashRate, sis.wDrinkToCashRate_Share, sis.wStatus, 0 as wConfirm,
			(sis.wCompCommRate+ sis.wCommRate01+ sis.wCommRate02+ sis.wCommRate03+ sis.wCommRate04+ sis.wCommRate05+ sis.wCommRate06+ isnull(sis.wCommRate07, 0)+ 
				isnull(sis.wCommRate08, 0)+ isnull(sis.wCommRate09, 0)+ isnull(sis.wCommRate10, 0)+ sis.wIntroCommRate01+ sis.wIntroCommRate02) as wCommRateTot, 
			(sis.wCompDrinkRate+ sis.wDrinkRate01+ sis.wDrinkRate02+ sis.wDrinkRate03+ sis.wDrinkRate04+ sis.wDrinkRate05+ sis.wDrinkRate06+ isnull(sis.wDrinkRate07, 0)+ 
				isnull(sis.wDrinkRate08, 0)+ isnull(sis.wDrinkRate09, 0)+ isnull(sis.wDrinkRate10, 0)+ sis.wIntroDrinkRate01+ sis.wIntroDrinkRate02) as wDrinkRateTot,
			'' as wAgentCName , '' as wAgentEName,
			sd.wAgentCode as wAgentCode00, sd.wAgentCode01 as wAgentCode01, sd.wAgentCode02 as wAgentCode02, 
			sd.wAgentCode03 as wAgentCode03, sd.wAgentCode04 as wAgentCode04, sd.wAgentCode05 as wAgentCode05, 
			sd.wAgentCode06 as wAgentCode06, sd.wAgentCode07 as wAgentCode07, sd.wAgentCode08 as wAgentCode08, 
			sd.wAgentCode09 as wAgentCode09, sd.wAgentCode10 as wAgentCode10, 
			sd.wIntroducerCode01 as wIntroAgentCode01,
			sd.wIntroducerCode02 as wIntroAgentCode02,
			sis.wAgentLevel01, sis.wAgentLevel02, sis.wAgentLevel03, sis.wAgentLevel04, 
			sis.wAgentLevel05, sis.wAgentLevel06, sis.wAgentLevel07,
			sis.wAgentLevel08, sis.wAgentLevel09, sis.wAgentLevel10,
			sis.wLineGrp, sd.wAgentCode_Display,sis.wCurrCode,sis.wFxRate, isnull(sis.wSettleCurrCode,''), u.wCName as wUpdCName, sis.wRemark
			, sis.wItemSetCodeIn, sis.wSettleType, sis.wUpdBy, sis.wUpdDt, sis.wUpdBy_Drink, sis.wUpdDt_Drink
		From #sSettleItemSetDtlTemp sd
			Left Join eSettleItemSet sis on sis.RowID = sd.RowID		
			Left Join mUsr u on u.RowID = sis.wUpdBy
		Where sd.wAgentCodeIn is not null 
			And (@pType ='' Or (@pType !='' And sis.wType = @pType))
			And (@pStatus ='' Or (@pStatus !='' And sis.wStatus = @pStatus))
			And (@pCommRate = -1 or (@pCommRate !=-1 And (sis.wCompCommRate = @pCommRate Or sis.wCommRate01 = @pCommRate Or sis.wCommRate02 = @pCommRate Or
				 sis.wCommRate03 = @pCommRate Or sis.wCommRate04 = @pCommRate Or sis.wCommRate05 = @pCommRate Or sis.wCommRate06 = @pCommRate Or
				 sis.wCommRate07 = @pCommRate Or sis.wCommRate08 = @pCommRate Or sis.wCommRate09 = @pCommRate Or sis.wCommRate10 = @pCommRate Or 
				 sis.wIntroCommRate01 = @pCommRate Or sis.wIntroCommRate02 = @pCommRate)))
			And (@pDrinkRate = -1 or (@pDrinkRate !=-1 And (sis.wCompDrinkRate = @pDrinkRate Or sis.wDrinkRate01 = @pDrinkRate Or sis.wDrinkRate02 = @pDrinkRate Or
				 sis.wDrinkRate03 = @pDrinkRate Or sis.wDrinkRate04 = @pDrinkRate Or sis.wDrinkRate05 = @pDrinkRate Or sis.wDrinkRate06 = @pDrinkRate Or
				 sis.wDrinkRate07 = @pDrinkRate Or sis.wDrinkRate08 = @pDrinkRate Or sis.wDrinkRate09 = @pDrinkRate Or sis.wDrinkRate10 = @pDrinkRate Or 
				 sis.wIntroDrinkRate01 = @pDrinkRate Or sis.wIntroDrinkRate02 = @pDrinkRate)))	
	----------------------------------------------------------------------------------------------------------
	IF (@pType ='I')
	BEGIN
		--- Display group of company (eg. Group A Company, Group B Company.....)
		Update #sSettleItemSetDtl set wAgentCode00=wAgentCode01
		--- Show Commission at first line and hidden Column wAgentCodeIn10
		Update #sSettleItemSetDtl set wAgentCode=wAgentCode10,
				wCommRate = wCommRate10, wDrinkRate = wDrinkRate10
	END
	ELSE IF (@pType = 'D')
	BEGIN
		Update #sSettleItemSetDtl set wAgentCode=wAgentCode10,
				wCommRate = wCommRate10, wDrinkRate = wDrinkRate10
	END;
	----------------------------------------------------------------------------------------------------------
	WITH cteData
	AS
	(
		Select RowID, wCompNo, wPeriodCodeIn, wChipCode, wRollTypeCode, wPlayTypeCode, wType, wAgentCodeIn, wCompCodeIn, 
			wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
			wIntroducerCodeIn01, wIntroducerCodeIn02, wCompCommRate, wCommRate, 
			wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
			wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, wDrinkRate, 
			wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
			wIntroDrinkRate01, wIntroDrinkRate02, wDrinkToCashRate, wDrinkToCashRate_Share, wStatus, wConfirm, wCommRateTot, wDrinkRateTot,
			wAgentCode, wAgentCode00, 
			wAgentCode01, wAgentCode02, wAgentCode03, wAgentCode04, wAgentCode05, wAgentCode06, wAgentCode07, wAgentCode08, wAgentCode09, wAgentCode10, 
			wIntroAgentCode01, wIntroAgentCode02, 
			wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
			wLineGrp, wAgentCode_Display,
			wCurrCode, wFxRate, wSettleCurrCode, wUpdCName, wRemark
			, wItemSetCodeIn, wSettleType, wUpdBy, wUpdDt, wUpdBy_Drink, wUpdDt_Drink
		From #sSettleItemSetDtl
	),cteCnt
	AS(
		SELECT COUNT(RowID) AS wCnt
		FROM cteData
	)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY RowID

	IF OBJECT_ID('tempdb..#sAgentLstTemp') IS NOT NULL
		DROP TABLE #sAgentLstTemp
	IF OBJECT_ID('tempdb..#sAgentLstAllTemp') IS NOT NULL
		DROP TABLE #sAgentLstAllTemp
	IF OBJECT_ID('tempdb..#sAgentLstSrcTemp') IS NOT NULL
		DROP TABLE #sAgentLstSrcTemp
	IF OBJECT_ID('tempdb..#sSettleItemSetDtlTemp') IS NOT NULL
		DROP TABLE #sSettleItemSetDtlTemp
	IF OBJECT_ID('tempdb..#sSettleItemSetDtl') IS NOT NULL
		DROP TABLE #sSettleItemSetDtl

END
GO
