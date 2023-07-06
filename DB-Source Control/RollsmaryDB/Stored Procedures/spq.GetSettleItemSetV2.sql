SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleItemSetV2]
(
/*
  版面: 月結->佣金設定表V2  (參考spq.GetSettleItemSet)
  注： Go Server有用到， 修改參數是要改Go Server
  2019-08-08 12:20:43 更新 佣金設定表加上APPS ***s***
  2020-04-15 OP#29498 佣金設定表V2,  eSettleItemSetV2 不再分wChipCode，wPlayType
  2020-05-07 過濾少個括號,加上,否則查詢有問題
*/
	/**************************************************************************************************************
	EXEC spq.GetSettleItemSetV2 @pCompNo=10, @pCageCodeIn='1000000001', @pYearMth='202004', @pRollTypeCode='C',  @pCurrCode='HKD', 
    @pType='', @pStatus='', @pAgentCodeIn='',   @pAgentSrcMode='',  @pAgentCName=N'', @pAgentEName=N'',  @pTel=N'', @pLang='',  @pOpenFrDate=NULL, 
    @pOpenToDate=NULL,  @pCommRate=-1, @pDrinkRate=-1,  @pRollingOnly='N',@pLineGrp=N'' 

	Caution: This process run  (Table mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSetV2)
	pType (I- Individual, D- Defaul)
	pStatus (O-Oustanding, C-Confirmed)
	@pAgentSrcMode (0-All, 1-Individual, 2-Introducer Only)
	***************************************************************************************************************/
    @pCompNo int,
	@pCageCodeIn VARCHAR(14),
    @pYearMth varchar(14),
    @pRollTypeCode varchar(5),
	--OP#29498 @pPlayTypeCode varchar(10) = null,
	--OP#29498 @pChipCode varchar(10) = NULL,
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

--for edmx---------------------------------------------------
	/*
	 DECLARE  @sSettleItemSetDtl table
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wPeriodCodeIn] [varchar](14) not null,
		--OP#29498 [wChipCode] [varchar](10) NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		--OP#29498 [wPlayTypeCode] [varchar](10)  NULL,
		[wType] [varchar](5)  NULL,
		[wAgentCodeIn] [varchar](14)  NULL,	
		wEnableAppsSetting varchar(1) NOT NULL,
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
		[wAgentCName] [nvarchar](50)  NULL,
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
		[wUpdDt_Drink] datetime2(7) not null,
		[wCnt] INT,
		[wRewardsCodeIn01] [VARCHAR](14) NULL,
		[wRewardsAgentCode01] [VARCHAR](20) NULL,
		[wRewardsCommRate01] NUMERIC(18,4) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,4) NULL
	);
	SELECT * FROM @sSettleItemSetDtl; return
	--*/

    create table #sSettleItemSetDtlTemp
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		--OP#29498 [wChipCode] [varchar](10)  NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		--OP#29498 [wPlayTypeCode] [varchar](30)  NULL,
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
		[wSettleCurrCode] [varchar](3)  NULL,
		[wRewardsCodeIn01] [VARCHAR](14) NULL,
		[wRewardsCode01] [VARCHAR](20) NULL,
	);
    create table #sSettleItemSetDtl
    (
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCageCodeIn] [varchar](14) NOT NULL,
		[wPeriodCodeIn] [varchar](14) not null,
		--OP#29498 [wChipCode] [varchar](10) NOT NULL,
		[wRollTypeCode] [varchar](10)  NOT NULL,
		--OP#29498 [wPlayTypeCode] [varchar](10)  NULL,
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
		[wAgentCName] [nvarchar](50)  NULL,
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
		[wUpdDt_Drink] datetime2(7) not NULL,
		[wRewardsCodeIn01] [VARCHAR](14) NULL,
		[wRewardsAgentCode01] [nvarchar](20) NULL,
		[wRewardsCommRate01] NUMERIC(18,4) NULL,
		[wRewardsDrinkRate01] NUMERIC(18,4) NULL
	);
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
/*OP#29498 create table #sBChipList
    (
		wLocationGrp	VARCHAR(15),
		wPlayType		VARCHAR(10),
		wChipCode		VARCHAR(10)
	)
	*/

    --------------------------------------------------------------------------------------
	Declare @sSrcAgentCName nvarchar(50), @sSrcAgentEName nvarchar(50), @sYearMth varchar(6)
	Declare @sOpenDateFrStr varchar(8), @sOpenDateToStr varchar(8), @sYear varchar(4), @sMonth varchar(2)
	Declare @sLocationGrp varchar(15), @sIsOverseaLocation nvarchar(1)
	---
	SET @sSrcAgentCName = (CASE WHEN @pAgentCName != '' THEN '%'+@pAgentCName+'%' ELSE '' END)
	SET @sSrcAgentEName = (CASE WHEN @pAgentEName != '' THEN '%'+@pAgentEName+'%' ELSE '' END)
	SET @sOpenDateFrStr = convert(nvarchar(8), @pOpenFrDate, 112)
	SET @sOpenDateToStr = convert(nvarchar(8), @pOpenToDate, 112)
	SET @sYearMth = @pYearMth
	SET @sYear = Left(@sYearMth,4);
	SET @sMonth = substring(@sYearMth,5,2);
	SET @pRollingOnly = (CASE WHEN @pType = 'D' THEN 'N' ELSE @pRollingOnly END)
	SET @sLocationGrp = (Select wLocationGrp From dbo.mCompany Where wCompNo = @pCompNo)
	SET @sIsOverseaLocation = dbo.fnIsOverseaLocation(null, @sLocationGrp)
	--------------------------------------------------------------------------------------
		--2019-08-05 20:36:29 佣金設定表加上APPS ***s***
	DECLARE @sNextCageYearMonth VARCHAR(6);
	SELECT @sNextCageYearMonth = [dbo].[fnGetNextCageYearMonth]();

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1),
				@sUseArchSettleItemSet VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	IF (@pType = 'I' And @pRollingOnly = 'Y')
	BEGIN
		-- Get Rolling Agent
		;WITH cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, --OP#29498 wPlayType, 
			wShowType, --OP#29498 wChipCode,
			wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, --OP#29498 wPlayType, 
			wShowType, --OP#29498 wChipCode, 
			wCurrCode from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteAllRollTranDtlRatio AS (
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
		    UNION ALL
		    SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK) WHERE @sUseArchRollTran = 'Y'
	     ), cteAgentList AS (
			SELECT 
				ma.wAgentCodeIn 
			FROM dbo.mAgent ma WITH (NOLOCK)
			Left Join @sLineGrpLst g 
				ON g.wLineGrp In (ma.wLineGrp, ma.wViewGrp)
			WHERE 
				((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		)
		Insert into #sAgentLstTemp
			SELECT
				DISTINCT
				t.wAgentCodeIn
			FROM cteAllRollTran t  WITH (NOLOCK)
			INNER JOIN cteAllRollTranDtl rd WITH (NOLOCK INDEX(PI_eRollTranDtl03))
				ON t.wTranNo = rd.wTranNo
			INNER JOIN cteAllRollTranDtlRatio rr
				ON rr.wReferRID = rd.RowID
			INNER JOIN cteAgentList ma WITH (NOLOCK)
				ON ma.wAgentCodeIn = rd.wAgentCodeIn
			INNER JOIN dbo.mCompany mc WITH (NOLOCK)
				ON mc.wCompNo = rd.wCompNo			
			Where 
				rd.wYear = @sYear 
				AND rd.wMonth = @sMonth 
				AND rr.wRollRatio !=0 
				And mc.wLocationGrp= @sLocationGrp
				And rr.wRollTypeCode = @pRollTypeCode
				AND ISNULL(t.wShowType,'') in ('','BX','E')
				--OP#29498 And (ISNULL(@pPlayTypeCode,'')='' or t.wPlayType = @pPlayTypeCode)		
				--OP#29498 AND (ISNULL(@pChipCode,'')='' OR t.wChipCode = @pChipCode)
				AND (ISNULL(@pCurrCode,'')='' OR t.wCurrCode = @pCurrCode)

		-- If Oversea, Get Expense Agent (have expense and no agent) 
		IF (@sIsOverseaLocation = 'Y') BEGIN
			;WITH cteAllExpTran AS (
				SELECT eet.wAgentCodeIn, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn, eet.wDeductType FROM dbo.eExpTran AS eet WITH (NOLOCK)
				UNION ALL
				SELECT vet.wAgentCodeIn, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn, vet.wDeductType FROM arch.vwExpTran AS vet WITH (NOLOCK) WHERE @sUseArchExpTran = 'Y'
			)
			Insert into #sAgentLstTemp
				Select 
					DISTINCT 
					e.wAgentCodeIn
				From dbo.mSettlePeriod s WITH (NOLOCK)
					inner Join cteAllExpTran e
						ON e.wCompNo = s.wCompNo And e.wCageCodeIn = s.wCageCodeIn And e.wPeriodCodeIn = s.wPeriodCodeIn
					inner Join dbo.mCompany c WITH (NOLOCK)
						ON c.wCompNo = e.wCompNo And c.wLocationGrp= @sLocationGrp
					Left Join #sAgentLstTemp at
						ON at.wAgentCodeIn = e.wAgentCodeIn
					Left Join dbo.mAgent a WITH (NOLOCK)
						ON a.wAgentCodeIn = e.wAgentCodeIn
					Left Join @sLineGrpLst g 
						ON g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where 
					s.wYear = @sYear 
					AND s.wMonth = @sMonth 
					AND isnull(e.wDeductType, '') !='X' 				
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And at.wAgentCodeIn is null
		END
		--
		SET @pAgentSrcMode = 1;			
	END
--Select 1, * From #sAgentLstTemp

	-- Get B Chip List
	/*OP#29498
	INSERT INTO #sBChipList ( wLocationGrp, wPlayType, wChipCode )
	SELECT DISTINCT mrc.wLocationGrp, mrc.wPlayType, mrc.wChipCode FROM dbo.mRollCombo mrc
		WHERE 
			mrc.wShowType IN ('B', 'BE')
			AND mrc.wLocationGrp IN ('philip01', 'philip02', 'viet01', 'camb01')
			AND (mrc.wLocationGrp <> 'camb01' OR (mrc.wChipCode <> 'HKDCNYT' AND mrc.wLocationGrp = 'camb01'))
			AND (mrc.wLocationGrp <> 'viet01' OR (mrc.wChipCode <> 'HKDCNYB' AND mrc.wLocationGrp = 'viet01'))
			AND mrc.wChipCode NOT IN ('EB', 'TB', 'EC', 'NEB')
			AND RIGHT(mrc.wChipCode, 1) <> 'A' */


	-----------------------------------------------------------------------------------------------------------------------
	-- Process Search Agent
	IF (@pAgentCodeIn != '' Or @pAgentCName != '' Or @pAgentEName != '' Or @pTel != '' Or @pLang != '' Or @pOpenFrDate is not null)
	BEGIN
		-- Find Filter Agent
		Insert into #sAgentLstSrcTemp 
			Select m.wAgentCodeIn From dbo.mAgent m WITH (NOLOCK)
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where m.wType In ('agent', 'SYS') And (@pType = 'D' Or ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))) 
						And (@pAgentCodeIn ='' Or (@pAgentCodeIn !='' And m.wAgentCodeIn = @pAgentCodeIn)) 
						And (@pAgentCName ='' Or (@pAgentCName !='' And m.wCName like '%'+@pAgentCName+'%')) 
						And (@pAgentEName ='' Or (@pAgentEName !='' And m.wEName like '%'+@pAgentEName+'%')) 
						And (@pTel ='' Or (@pTel !='' And m.wTel like '%'+@pTel+'%')) 
						And (@pLang ='' Or (@pLang !='' And (m.wLang1 = @pLang Or m.wLang2 = @pLang))) 
						And (@pOpenFrDate is null Or (@pOpenFrDate is not null And convert(nvarchar(8), m.wCreateDate, 112) between @sOpenDateFrStr and @sOpenDateToStr))		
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
			SET @pAgentSrcMode = 99;
			IF (@pType = 'I')
			BEGIN
				-- Get All SettleItemSet
				WITH cteAllSettleItemSet AS (
				    SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode, 
						wRollTypeCode, --OP#29498 wPlayType, 
						wType, wAgentCodeIn , wCompCodeIn, 
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
						wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
						wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
				    FROM dbo.eSettleItemSetV2 AS esis WITH (NOLOCK)
				    UNION ALL
				    SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode, 
						wRollTypeCode, --OP#29498 wPlayType, 
						wType, wAgentCodeIn , wCompCodeIn, 
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
						wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
						wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
				    FROM arch.vwSettleItemSetV2 AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
				)
				Insert into #sSettleItemSetDtlTemp
					Select s.RowID, s.wCompNo, s.wCageCodeIn, --OP#29498 s.wChipCode, 
							s.wRollTypeCode, --OP#29498 s.wPlayType, 
							s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
							s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
							s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, 
							s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
							'' as wAgentCode01,'','','','','','','','','','','','' as wAgentCode10, 
							s.wCurrCode,s.wFxRate, s.wSettleCurrCode, s.wRewardsCodeIn01,'' AS wRewardsCode01
						From cteAllSettleItemSet s
						INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = s.wCompNo
						Left Join dbo.mAgent m WITH (NOLOCK)
							ON m.wAgentCodeIn = s.wAgentCodeIn
						Left Join @sLineGrpLst g 
							ON g.wLineGrp In (m.wLineGrp, m.wViewGrp)
						/*OP#29498 LEFT JOIN #sBChipList sbcl
							ON sbcl.wPlayType = ISNULL(s.wPlayType, '')
							AND sbcl.wChipCode = s.wChipCode
							AND sbcl.wLocationGrp = mc.wLocationGrp */
						Where s.wCompNo = @pCompNo AND s.wCageCodeIn = @pCageCodeIn And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
							   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
							  --OP#29498 And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)	
							  --OP#29498  AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
							   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
							   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
							   And (s.wType ='D' or (@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
							   And (m.wStatus = 'A')
							  --OP#29498 AND sbcl.wChipCode IS NULL
			END
			ELSE
			BEGIN
				-- Get All SettleItemSet
				WITH cteAllSettleItemSet AS (
				    SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode, 
						wRollTypeCode, --OP#29498 wPlayType, 
						wType, wAgentCodeIn , wCompCodeIn, 
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
						wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
						wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
				    FROM dbo.eSettleItemSetV2 AS esis WITH (NOLOCK)
				    UNION ALL
				    SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode, 
						wRollTypeCode, --OP#29498 wPlayType, 
						wType, wAgentCodeIn , wCompCodeIn, 
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
						wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
						wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
				    FROM arch.vwSettleItemSetV2 AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
				)
				Insert into #sSettleItemSetDtlTemp
					Select s.RowID, s.wCompNo, s.wCageCodeIn, --OP#29498 s.wChipCode, 
							s.wRollTypeCode, --OP#29498 s.wPlayType, 
							s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
							s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
							s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10,
							s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
							'' as wAgentCode01,'','','','','','','','','','','', '' as wAgentCode10, 
							s.wCurrCode,s.wFxRate, s.wSettleCurrCode, s.wRewardsCodeIn01,'' AS wRewardsCode01
						From cteAllSettleItemSet s
						INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = s.wCompNo
						/*OP#29498 LEFT JOIN #sBChipList sbcl
							ON sbcl.wPlayType = ISNULL(s.wPlayType, '')
							AND sbcl.wChipCode = s.wChipCode
							AND sbcl.wLocationGrp = mc.wLocationGrp */
						Where s.wCompNo = @pCompNo AND s.wCageCodeIn = @pCageCodeIn And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
							   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
							   --OP#29498 And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)		
							   --OP#29498 AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
							   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
							   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
							   --OP#29498 AND sbcl.wChipCode IS NULL
			END
		END
	END	
--Select 2, @pAgentSrcMode, * From #sAgentLstTemp
	----------------------------------------------------------------------------------------------------------
	IF (@pAgentSrcMode = 0)
	Begin
		-- Find Below Line
		Insert into #sAgentLstAllTemp
			Select distinct t.wAgentCodeIn
			From
			(
				Select sd.wAgentCodeIn from #sAgentLstTemp t inner join dbo.eSettleItemSetLevel sd on t.wAgentCodeIn=sd.wLvlAgentCodeIn
				Where sd.wType = 'AGENT' And sd.wEffectYearMth <= @sYearMth And (sd.wExpireYearMth='' or sd.wExpireYearMth>= @sYearMth)	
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
		WITH cteAllSettleItemSet AS (
		  SELECT wAgentCodeIn, wIntroducerCodeIn01, wCompNo, wCageCodeIn, wEffectYearMth, wExpireYearMth,
		  wRollTypeCode, --OP#29498 wPlayType, wChipCode, 
		  wCurrCode FROM dbo.eSettleItemSetV2 AS esis WITH (NOLOCK)
		  UNION ALL
		  SELECT wAgentCodeIn, wIntroducerCodeIn01, wCompNo, wCageCodeIn, wEffectYearMth, wExpireYearMth,
		  wRollTypeCode, --OP#29498  wPlayType, wChipCode, 
		  wCurrCode FROM arch.vwSettleItemSetV2 AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
	     )
		Insert into #sAgentLstAllTemp
			Select s.wAgentCodeIn 
			From #sAgentLstTemp t 
			inner join cteAllSettleItemSet s
			ON t.wAgentCodeIn = s.wIntroducerCodeIn01
			Where s.wCompNo = @pCompNo AND s.wCageCodeIn = @pCageCodeIn And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
			   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
			   --OP#29498 And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)			
			   --OP#29498  AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
			   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)	
	End
--Select @pAgentSrcMode
--Select 3, * from #sAgentLstAllTemp
	----------------------------------------------------------------------------------------------------------	
	---- Get SetteItemSet Setting & Agent Info
	IF (@pAgentSrcMode != 99)
	BEGIN
		---- eSettletItemSet
		WITH cteAllSettleItemSet AS (
			 SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode, wPlayType, 
			 	wRollTypeCode,  wType, wAgentCodeIn , wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
				wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
			 FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT RowID, wCompNo, wCageCodeIn, --OP#29498 wChipCode,  wPlayType, 
			 	wRollTypeCode, wType, wAgentCodeIn , wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
				wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
			 FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		Insert into #sSettleItemSetDtlTemp
			Select s.RowID, s.wCompNo, s.wCageCodeIn, --OP#29498  s.wChipCode, s.wPlayType,  
					s.wRollTypeCode, s.wType, s.wAgentCodeIn , s.wCompCodeIn, 
					s.wAgentCodeIn01, s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, 
					s.wAgentCodeIn08, s.wAgentCodeIn09, s.wAgentCodeIn10, 
					s.wIntroducerCodeIn01, s.wIntroducerCodeIn02, '' as wAgentCode, 
					'' as wAgentCode01,'','','','','','','','','','','', '' as wAgentCode10, 
					s.wCurrCode,s.wFxRate, s.wSettleCurrCode, s.wRewardsCodeIn01,'' AS wRewardsCode01
				From #sAgentLstAllTemp t 
				INNER JOIN cteAllSettleItemSet s
					ON t.wAgentCodeIn = s.wAgentCodeIn
				INNER JOIN dbo.mCompany mc
					ON mc.wCompNo = s.wCompNo
				/*OP#29498 LEFT JOIN #sBChipList sbcl
					ON sbcl.wPlayType = ISNULL(s.wPlayType, '')
					AND sbcl.wChipCode = s.wChipCode
					AND sbcl.wLocationGrp = mc.wLocationGrp */
				Where s.wCompNo = @pCompNo AND s.wCageCodeIn = @pCageCodeIn And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
				   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
				   --OP#29498  And (@pPlayTypeCode is null or @pPlayTypeCode = '' or s.wPlayType = @pPlayTypeCode)	
				   --OP#29498  AND (@pChipCode IS NULL OR @pChipCode = '' OR s.wChipCode = @pChipCode)
				   AND (@pCurrCode IS NULL OR @pCurrCode = '' OR s.wCurrCode = @pCurrCode)
				   --OP#29498  AND sbcl.wChipCode IS NULL

	END
--Select 4, * from #sSettleItemSetDtlTemp	
	---- Get Agent Name
	Update s Set s.wAgentCode = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
	Update s Set s.wAgentCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn01
	Update s Set s.wAgentCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn02
	Update s Set s.wAgentCode03 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn03
	Update s Set s.wAgentCode04 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn04
	Update s Set s.wAgentCode05 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn05
	Update s Set s.wAgentCode06 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn06
	Update s Set s.wAgentCode07 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn07
	Update s Set s.wAgentCode08 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn08
	Update s Set s.wAgentCode09 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn09
	Update s Set s.wAgentCode10 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn10
	Update s Set s.wIntroducerCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wIntroducerCodeIn01
	Update s Set s.wIntroducerCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wIntroducerCodeIn02	
	Update s Set s.wRewardsCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
		From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wRewardsCodeIn01	
	Update s Set s.wAgentCode_Display = m.wAgentCode_Display From #sSettleItemSetDtlTemp s inner Join dbo.mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
--Select * from #sSettleItemSetDtlTemp
	----------------------------------------------------------------------------------------------------------
	-- Get Record base on Period
	;WITH cteAllSettleItemSet AS (
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, --OP#29498  wPlayType, wChipCode, 
	   			wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02, wDrinkToCashRate, wDrinkToCashRate_Share
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, 
			     wAgentLevel05, wAgentLevel06, wAgentLevel07,
			     wAgentLevel08, wAgentLevel09, wAgentLevel10, wDrinkToCashRate_Share, 
				wFxRate, wSettleCurrCode, wRemark, wUpdBy, wUpdDt, wUpdBy_Drink, wUpdDt_Drink, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
	   FROM dbo.eSettleItemSetV2 AS esis
	   UNION ALL
	   SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,--OP#29498 wPlayType, wChipCode, 
	   			wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
				wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
				wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
				wCommRate08, wCommRate09, wCommRate10, 
				wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
				wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				wIntroDrinkRate01, wIntroDrinkRate02, wDrinkToCashRate, wDrinkToCashRate_Share
				wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn,
				wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, 
			     wAgentLevel05, wAgentLevel06, wAgentLevel07,
			     wAgentLevel08, wAgentLevel09, wAgentLevel10, wDrinkToCashRate_Share, 
				wFxRate, wSettleCurrCode, wRemark, wUpdBy, wUpdDt, wUpdBy_Drink, wUpdDt_Drink, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
	   FROM arch.vwSettleItemSetV2 AS vsis
     )
	Insert into #sSettleItemSetDtl
	Select sis.RowID, sis.wCompNo, sis.wCageCodeIn, sis.wPeriodCodeIn, --OP#29498 sis.wChipCode, sis.wPlayType, 
			sis.wRollTypeCode,  sis.wType, sis.wAgentCodeIn, sis.wCompCodeIn, 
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
				isnull(sis.wCommRate08, 0)+ isnull(sis.wCommRate09, 0)+ isnull(sis.wCommRate10, 0)+ sis.wIntroCommRate01+ sis.wIntroCommRate02 + sis.wRewardsCommRate01) as wCommRateTot, 
			(sis.wCompDrinkRate+ sis.wDrinkRate01+ sis.wDrinkRate02+ sis.wDrinkRate03+ sis.wDrinkRate04+ sis.wDrinkRate05+ sis.wDrinkRate06+ isnull(sis.wDrinkRate07, 0)+ 
				isnull(sis.wDrinkRate08, 0)+ isnull(sis.wDrinkRate09, 0)+ isnull(sis.wDrinkRate10, 0)+ sis.wIntroDrinkRate01+ sis.wIntroDrinkRate02 + sis.wRewardsDrinkRate01) as wDrinkRateTot,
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
			sis.wLineGrp, sd.wAgentCode_Display,sis.wCurrCode,sis.wFxRate, isnull(sis.wSettleCurrCode,''), ISNULL(u.wCName,'') as wUpdCName, sis.wRemark
			, sis.wItemSetCodeIn, sis.wSettleType, sis.wUpdBy, sis.wUpdDt, sis.wUpdBy_Drink, sis.wUpdDt_Drink,  
			sis.wRewardsCodeIn01, sd.wRewardsCode01 AS wRewardsAgentCode01, sis.wRewardsCommRate01, sis.wRewardsDrinkRate01
		From #sSettleItemSetDtlTemp sd 
		Left Join cteAllSettleItemSet sis
			ON sis.RowID = sd.RowID		
		Left Join dbo.mUsr u WITH (NOLOCK)
			ON u.RowID = sis.wUpdBy
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sis.wAgentCodeIn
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
			--2020-05-07 過濾少個括號,加上,否則查詢有問題
			AND (ma.RowID IS NULL OR (ma.wStatus <> 'T')) --原SP跟UAT不同， 可以上UAT， 這個修改唔出T左的Agent(問過原作者Nick) 2020-04-17_10:09:10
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
	--2019-08-05 20:36:29 佣金設定表加上APPS ***s***
	WITH cteIsAPPS AS (
		SELECT sisd.wAgentCodeIn,IIF((@sYear + @sMonth)< @sNextCageYearMonth,ISNULL(apsm.EnableAppsSetting,'N'),aps.EnableAppsSetting) AS wEnableAppsSetting
		FROM #sSettleItemSetDtl sisd
		INNER JOIN RollsMary.dbo.mAgent ma ON sisd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN SUNERP.dbo.AgentProfileSet aps ON aps.AgentCodeIn = ma.wUpLvlAgentCodeIn
		LEFT JOIN SUNERP.dbo.AgentProfileSetMonth apsm ON apsm.AgentCodeIn = ma.wUpLvlAgentCodeIn AND apsm.CageYear = @sYear AND apsm.CageMonth = @sMonth --今个月(包括今個月)之前的用歷史記錄，沒有用N
		WHERE @pRollTypeCode IN('CI','S','C')
		GROUP BY sisd.wAgentCodeIn,IIF((@sYear + @sMonth)< @sNextCageYearMonth,ISNULL(apsm.EnableAppsSetting,'N'),aps.EnableAppsSetting)
	), cteData
	AS
	(
		Select RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, --OP#29498 wChipCode,  wPlayTypeCode,
			wRollTypeCode, wType, ssis.wAgentCodeIn,
			wEnableAppsSetting = ISNULL(apps.wEnableAppsSetting,'N'), wCompCodeIn, 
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
			, wItemSetCodeIn, wSettleType, wUpdBy, wUpdDt, wUpdBy_Drink, wUpdDt_Drink, wRewardsCodeIn01, wRewardsAgentCode01, wRewardsCommRate01, wRewardsDrinkRate01
		From #sSettleItemSetDtl ssis
		LEFT JOIN  cteIsAPPS apps ON apps.wAgentCodeIn = ssis.wAgentCodeIn
	),cteCnt
	AS(
		SELECT COUNT(cteData.RowID) AS wCnt
		FROM cteData
	)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.RowID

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
	--OP#29498 IF OBJECT_ID('tempdb..#sBChipList') IS NOT NULL
	--	DROP TABLE #sBChipList

END
GO
