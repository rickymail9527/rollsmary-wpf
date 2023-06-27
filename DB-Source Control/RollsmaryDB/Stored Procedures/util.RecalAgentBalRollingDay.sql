SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalAgentBalRollingDay] (
    --EXEC util.RecalAgentBalRollingDay '2100043168', '2017-11-10', '2017-11-10', 0, '', 'Y', 'N'

	--2019-09-19 OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
	--2019-12-11 OP#34846, 加參數 @pCallAccountTypeJson  用於 Call 會籍升降級
    @pAgentCodeIn VARCHAR(14) = '',
    @pFmDate	   DATE		= NULL,
    @pToDate	   DATE		= NULL,
    @pCompNo	   INT		= 0,
    @pCageCodeIn  VARCHAR(14) = '',
    @pPreview	   VARCHAR	= 'Y',
    @pUpdate	   VARCHAR	= 'N',
	@pCallAccountTypeJson NVARCHAR(MAX) = ''  -- Call 會籍升降級參數
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTelebetTran VARCHAR(1),
				@sUseArchPlaceShift VARCHAR(1),
				@sUseArchTelebetTranInfo_EasyBet VARCHAR(1),
				@sCurrDT DATETIME2 = dbo.fnUTC8Now();

		SET @sTable = 'eTelebetTran';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

		SET @sTable = 'eTelebetTranInfo_EasyBet';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTelebetTranInfo_EasyBet OUTPUT;	--varchar(1)

		SET @sTable = 'ePlaceShift';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchPlaceShift OUTPUT;	--varchar(1)

    CREATE TABLE #sAgentBalRollingDay (
		wDate					    DATE		    NOT NULL,
		wAgentCodeIn			    VARCHAR(14)    NOT NULL,
		wCompNo				    INT		    NOT NULL,
		wCageCodeIn				    VARCHAR(14)    NOT NULL,
		wCurrCode				    VARCHAR(3)	    NOT NULL,
		wYearMth				    VARCHAR(6)	    NOT NULL,
		wRollingAPlay			    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wRollingKeyAPlay			    NUMERIC(22, 4) NOT NULL,
		wRollingKeyAPlayHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingClosedAPlay		    NUMERIC(22, 4) NOT NULL,
		wRollingClosedAPlayHKD	    NUMERIC(22, 4) NOT NULL,
		wTelAPlay				    NUMERIC(22, 4) NOT NULL,
		wTelAPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wTelAPlay_WithoutInstant	NUMERIC(22, 4) NOT NULL,
		wTelAPlayHKD_WithoutInstant NUMERIC(22, 4) NOT NULL,
		wRollingInstantSettledAPlay NUMERIC(22, 4) NOT NULL,
		wRollingInstantSettledAPlayHKD NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeC		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeS		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeI		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCI		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMI		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeSHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeIHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCIHKD	    NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMIHKD	    NUMERIC(22, 4) NOT NULL,
		wRollingBPlay			    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wRollingKeyBPlay			    NUMERIC(22, 4) NOT NULL,
		wRollingKeyBPlayHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingClosedBPlay		    NUMERIC(22, 4) NOT NULL,
		wRollingClosedBPlayHKD	    NUMERIC(22, 4) NOT NULL,
		wTelBPlay				    NUMERIC(22, 4) NOT NULL,
		wTelBPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wTelBPlay_WithoutInstant NUMERIC(22, 4) NOT NULL,
		wTelBPlayHKD_WithoutInstant NUMERIC(22, 4) NOT NULL,
		wRollingInstantSettledBPlay    NUMERIC(22, 4) NOT NULL,
		wRollingInstantSettledBPlayHKD NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeC		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeS		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeI		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCI		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMI		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeSHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeIHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCIHKD	    NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMIHKD	    NUMERIC(22, 4) NOT NULL,
		wForeignTran			    NUMERIC(22, 4) NOT NULL,
		wForeignTranHKD			    NUMERIC(22, 4) NOT NULL,
		wWinLossAPlay			    NUMERIC(22, 4) NOT NULL,
		wWinLossAPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wWinLossTelAPlay			    NUMERIC(22, 4) NOT NULL,
		wWinLossTelAPlayHKD		    NUMERIC(22, 4) NOT NULL,
		wWinLossBPlay			    NUMERIC(22, 4) NOT NULL,
		wWinLossBPlayHKD			    NUMERIC(22, 4) NOT NULL,
		wWinLossTelBPlay			    NUMERIC(22, 4) NOT NULL,
		wWinLossTelBPlayHKD		    NUMERIC(22, 4) NOT NULL,
		wWinLossForeign			    NUMERIC(22, 4) NOT NULL,
		wWinLossForeignHKD		    NUMERIC(22, 4) NOT NULL,
		wRollingAPlay_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeC_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeS_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeSHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeCIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingAPlayTypeMIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlay_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeC_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeS_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMI_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeSHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeCIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wRollingBPlayTypeMIHKD_WithoutInstant      NUMERIC(22, 4) NOT NULL,
		wEasyBetAPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetAPlayHKD      NUMERIC(22, 4) NOT NULL,
		wEasyBetBPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetBPlayHKD      NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledAPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledAPlayHKD      NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledBPlay      NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledBPlayHKD      NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledAPlay_WithoutInstant    NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledAPlayHKD_WithoutInstant NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledBPlay_WithoutInstant    NUMERIC(22, 4) NOT NULL,
		wEasyBetSettledBPlayHKD_WithoutInstant NUMERIC(22, 4) NOT NULL,
		wRollingSecretPlay    NUMERIC(22, 4) NOT NULL,
		wRollingSecretPlayHKD NUMERIC(22, 4) NOT NULL,
		wProgramRollingAPlay NUMERIC(22, 4) NOT NULL,
		wProgramRollingAPlayHKD NUMERIC(22, 4) NOT NULL,
		wProgramRollingBPlay NUMERIC(22, 4) NOT NULL,
		wProgramRollingBPlayHKD NUMERIC(22, 4) NOT NULL,
		wWinLossProgramAPlay NUMERIC(22, 4) NOT NULL,
		wWinLossProgramAPlayHKD NUMERIC(22, 4) NOT NULL,
		--wIsHiddenPlay CHAR(1) = 'N'--#OP44927,保密玩
		wRollingHiddenPlay    NUMERIC(22, 4) NOT NULL,--#OP44927,保密玩
		wRollingHiddenPlayHKD NUMERIC(22, 4) NOT NULL,--#OP44927,保密玩
        wRollingAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingKeyAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingKeyAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingClosedAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingClosedAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingInstantSettledAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingInstantSettledAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingKeyBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingKeyBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingClosedBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        --wRollingClosedBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingInstantSettledBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingInstantSettledBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlay_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeC_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeS_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeCI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeMI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlay_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeC_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeS_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeCI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeMI_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wProgramRollingAPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wProgramRollingAPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wProgramRollingBPlay_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wProgramRollingBPlayHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wWinLoss_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wWinLossHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wWinLossProgram_HiddenPlay NUMERIC(22, 4) NOT NULL,
        wWinLossProgramHKD_HiddenPlay NUMERIC(22, 4) NOT NULL,
    );
    -----------------------------------------------
    -- Create Tmp Table
    SELECT TOP 1
	   rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling,
	   rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wRollTranBal, rtd.wIOURefNo,
	   rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, rtd.wIsMthInterestRoll,
	   rtd.wIsLocalCapital, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD, rtd.wTelbSessionID, rtd.wRollSource, rtd.wGuid
    INTO #tmpRollTranDtl
    FROM dbo.eRollTranDtl rtd WITH (NOLOCK)
    WHERE 1 <> 1;
    SELECT TOP 1
	   r.RowID, r.wCompNo, r.wCageCodeIn, r.wTranNo, r.wDate, r.wShift, r.wInDateTime, r.wOutDateTime, r.wCounter, r.wRollCount, r.wChipCode, r.wAgentCodeIn,
	   r.wCurrCode, r.wCardCode, r.wRolling, r.wRollingKey, r.wCustWinLoss, r.wStatus, r.wStatus_Place, r.wStatus_SMS, r.wPeriodCodeIn, r.wUpdBy, r.wUpdDt,
	   r.wAgentStaffName, r.wSettleInstantTranNo, r.wIsOperateTran, r.wIsGrpFirst, r.wIsCageFirst, r.wFxRate, r.wIsPotentialAgent, r.wPotentialFollowUpBy,
	   r.wPotentialFollowUpDt, r.wTableType, r.wRefNoOperate, r.wRefNoForeign, r.wRefNoBPlay, r.wShowType, r.wTelbSessionID, r.wCustType, r.wPlayType,
	   r.wIsSCGunner, r.wPointSettleType, r.wTableCheckOutAmt, r.wTips, r.wWinLoss, r.wGuid, r.wIsHiddenPlay
    INTO #tmpRollTran
    FROM dbo.eRollTran r WITH (NOLOCK)
    WHERE 1 <> 1;

    IF (	 @pAgentCodeIn != ''
		 AND @pFmDate IS NOT NULL
		 AND @pToDate IS NOT NULL
		 AND @pCompNo != 0
		 AND @pCageCodeIn != ''
	  )
    BEGIN
	   WITH cteAllRollTranDtl AS
	   (
		  SELECT
			 ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType,
			 ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal,
			 ertd.wIOURefNo, ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wAgentCodeIn, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate,
			 ertd.wIsMthInterestRoll, ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid
		  FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
		  WHERE ertd.wCompNo = @pCompNo
			   AND ertd.wCageCodeIn = @pCageCodeIn
			   AND (ertd.wAgentCodeIn = @pAgentCodeIn)
			   AND (   ertd.wDate >= @pFmDate
					 AND ertd.wDate <= @pToDate
				  )
		  UNION ALL
		  SELECT
			 vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wDate, vrtd.wShift, vrtd.wPeriodCodeIn, vrtd.wRollDateTime, vrtd.wCashType,
			 vrtd.wRolling, vrtd.wDailyBal, vrtd.wMthBal, vrtd.wRemark, vrtd.wSetType, vrtd.wUpdBy, vrtd.wUpdDt, vrtd.wPrtPage, vrtd.wPrtRow, vrtd.wRollTranBal,
			 vrtd.wIOURefNo, vrtd.wSettleInstantTranNo, vrtd.wYear, vrtd.wMonth, vrtd.wAgentCodeIn, vrtd.wCageDailyBal, vrtd.wCageMthBal, vrtd.wCurrCode, vrtd.wFxRate,
			 vrtd.wIsMthInterestRoll, vrtd.wIsLocalCapital, vrtd.wAuthBy, vrtd.wFxRateChip, vrtd.wRollingHKD, vrtd.wTelbSessionID, vrtd.wRollSource, vrtd.wGuid
		  FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
		  WHERE vrtd.wCompNo = @pCompNo
			   AND vrtd.wCageCodeIn = @pCageCodeIn
			   AND (vrtd.wAgentCodeIn = @pAgentCodeIn)
			   AND (   vrtd.wDate >= @pFmDate
					 AND vrtd.wDate <= @pToDate
				  )
	   )
	   INSERT INTO #tmpRollTranDtl SELECT * FROM cteAllRollTranDtl rtd;
    --WHERE rtd.wCompNo = @pCompNo
    --  AND rtd.wCageCodeIn = @pCageCodeIn
    --  AND (rtd.wAgentCodeIn = @pAgentCodeIn)
    --  AND (	  rtd.wDate >= @pFmDate
    --  AND rtd.wDate <= @pToDate
    --  );
    END;
    ELSE
    BEGIN
	   WITH cteAllRollTranDtl AS
	   (
		  SELECT
			 ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wSeqNo, ertd.wDate, ertd.wShift, ertd.wPeriodCodeIn, ertd.wRollDateTime, ertd.wCashType,
			 ertd.wRolling, ertd.wDailyBal, ertd.wMthBal, ertd.wRemark, ertd.wSetType, ertd.wUpdBy, ertd.wUpdDt, ertd.wPrtPage, ertd.wPrtRow, ertd.wRollTranBal,
			 ertd.wIOURefNo, ertd.wSettleInstantTranNo, ertd.wYear, ertd.wMonth, ertd.wAgentCodeIn, ertd.wCageDailyBal, ertd.wCageMthBal, ertd.wCurrCode, ertd.wFxRate,
			 ertd.wIsMthInterestRoll, ertd.wIsLocalCapital, ertd.wAuthBy, ertd.wFxRateChip, ertd.wRollingHKD, ertd.wTelbSessionID, ertd.wRollSource, ertd.wGuid
		  FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
		  WHERE (	@pCompNo = 0
				  OR ertd.wCompNo = @pCompNo
			   )
			   AND (   @pCageCodeIn = ''
					 OR ertd.wCageCodeIn = @pCageCodeIn
				  )
			   AND (   @pAgentCodeIn = ''
					 OR ertd.wAgentCodeIn = @pAgentCodeIn
				  )
			   AND ((	ISNULL(@pFmDate, '') = ''
					  OR ertd.wDate >= @pFmDate
				   )
				   AND (   ISNULL(@pToDate, '') = ''
						 OR ertd.wDate <= @pToDate
				   )
				  )
		  UNION ALL
		  SELECT
			 vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wSeqNo, vrtd.wDate, vrtd.wShift, vrtd.wPeriodCodeIn, vrtd.wRollDateTime, vrtd.wCashType,
			 vrtd.wRolling, vrtd.wDailyBal, vrtd.wMthBal, vrtd.wRemark, vrtd.wSetType, vrtd.wUpdBy, vrtd.wUpdDt, vrtd.wPrtPage, vrtd.wPrtRow, vrtd.wRollTranBal,
			 vrtd.wIOURefNo, vrtd.wSettleInstantTranNo, vrtd.wYear, vrtd.wMonth, vrtd.wAgentCodeIn, vrtd.wCageDailyBal, vrtd.wCageMthBal, vrtd.wCurrCode, vrtd.wFxRate,
			 vrtd.wIsMthInterestRoll, vrtd.wIsLocalCapital, vrtd.wAuthBy, vrtd.wFxRateChip, vrtd.wRollingHKD, vrtd.wTelbSessionID, vrtd.wRollSource, vrtd.wGuid
		  FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
		  WHERE (	@pCompNo = 0
				  OR vrtd.wCompNo = @pCompNo
			   )
			   AND (   @pCageCodeIn = ''
					 OR vrtd.wCageCodeIn = @pCageCodeIn
				  )
			   AND (   @pAgentCodeIn = ''
					 OR vrtd.wAgentCodeIn = @pAgentCodeIn
				  )
			   AND ((	ISNULL(@pFmDate, '') = ''
					  OR vrtd.wDate >= @pFmDate
				   )
				   AND (   ISNULL(@pToDate, '') = ''
						 OR vrtd.wDate <= @pToDate
				   )
				  )
	   )
	   INSERT INTO #tmpRollTranDtl SELECT * FROM cteAllRollTranDtl rtd;
	--    SELECT * FROM #tmpRollTranDtl --testing
    --WHERE (   @pCompNo = 0
    --  OR rtd.wCompNo = @pCompNo
    --  )
    --  AND (	  @pCageCodeIn = ''
    --  OR rtd.wCageCodeIn = @pCageCodeIn
    --  )
    --  AND (	  @pAgentCodeIn = ''
    --  OR rtd.wAgentCodeIn = @pAgentCodeIn
    --  )
    --  AND ((   ISNULL(@pFmDate, '') = ''
    --   OR rtd.wDate >= @pFmDate
    --   )
    --   AND (	  ISNULL(@pToDate, '') = ''
    --	  OR rtd.wDate <= @pToDate
    --   )
    --  );
    END

	-------------------------------------------------------------
	--OP#15685 殺數報表 - 好e投沒能正常反映上下數
	--取得需計算月份及其貨幣匯率
	CREATE TABLE #tmpShowYear(
		wRowID	INT,
		wYearMth  VARCHAR(6)
	);

	WITH cteDateRange AS (
	SELECT 0 AS RowID, DATEADD(DAY, 1, EOMONTH(ISNULL(@pFmDate, '2001-01-01'), -1)) AS dt
	UNION ALL
	SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, s.dt) <= ISNULL(@pToDate, @sCurrDT)
	)
	INSERT INTO #tmpShowYear (wRowID, wYearMth)
	SELECT cteDateRange.RowID, CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00'+CONVERT(VARCHAR(2),MONTH(cteDateRange.dt)),2) AS wYearMTH
	FROM cteDateRange 
	OPTION (maxrecursion 0)
	;

	CREATE TABLE #tmpCurrRate(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6)
	);

	INSERT INTO #tmpCurrRate
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct SY.wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1, #tmpShowYear SY
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode

	CREATE TABLE #TelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)
	INSERT INTO #TelebetTranAPlayBEX
	( AdmissionID )
	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
		AND (
			@pAgentCodeIn = ''
			OR tt.AgentCodeIn = @pAgentCodeIn
			)


	CREATE TABLE #sTelebetSessionBPlay
	(
		wSessionID BIGINT,
		wBPlayRatio NUMERIC(18,4)
	)

	--取出相關的好易投紀錄及其B數率以確定該紀錄為A/B數:
	;WITH cteAllBPlayTran AS
	(
		SELECT wRefNo, RowID FROM dbo.eBPlayTran AS ebpt
		UNION ALL
		SELECT wRefNo, RowID FROM arch.vwBPlayTran AS vbpt
	),  cteAllBPlayTranAgent AS 
	(
		SELECT wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
		UNION ALL
		SELECT wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
	),cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wSessionID, wRatio FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSessionID, wRatio  FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArchTelebetTran = 'Y'
	), cteBPlayRatio AS
	(
		SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
		cteAllBPlayTranAgent bpta
		GROUP BY bpta.wBPlayTranRID
	), cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wYearMth, wDate, wCompNo, wCageCodeIn
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArchTelebetTranInfo_EasyBet = 'Y'
	), cteTelebetTranDtlBPlay AS (
		SELECT wTelebetTranRid, MAX(wBPlayRefNo) AS wBPlayRefNo
		FROM cteAllTelebetTranDtl ettd
		WHERE ettd.wType = 'FUND_IN' 
		Group by wTelebetTranRid
	)
	INSERT INTO #sTelebetSessionBPlay (wSessionID,wBPlayRatio)
	SELECT ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio) AS wBplayRaito
	FROM cteAllTelebetTranInfo_EasyBet ettieb
	INNER JOIN cteAllTelebetTran ett ON ett.wSessionID = ettieb.wSessionID
	INNER JOIN cteTelebetTranDtlBPlay ettd ON ettd.wTelebetTranRid = ett.RowID
	LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = ettd.wBPlayRefNo
	LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
	WHERE (   @pAgentCodeIn = ''
			   OR ett.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ettieb.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ettieb.wDate <= @pToDate
			    )
			   )
		    AND (	  @pCompNo = 0
				  OR ettieb.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ettieb.wCageCodeIn = @pCageCodeIn
			   )
			AND ettieb.wType = 'DAY_END_SETTLE'
	Group by ettieb.wSessionID, ISNULL(bpta.wRatio, ett.wRatio)
    --SELECT *
    --INTO #tmpRollTranDtl
    --FROM dbo.eRollTranDtl rtd WITH (NOLOCK)
    --WHERE (@pAgentCodeIn = '' OR rtd.wAgentCodeIn = @pAgentCodeIn) AND ((ISNULL(@pFmDate, '') = '' OR rtd.wDate >= @pFmDate) AND (ISNULL(@pToDate, '') = '' OR rtd.wDate <= @pToDate));

    -----------------------------------------------

	CREATE TABLE #sPitTranWinLoss (
		PitTranRID		BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		PitDate			DATE,
		PitYear			VARCHAR(4),
		PitMonth		VARCHAR(2),
		RollTranNo		VARCHAR(14),
		CurrCode		VARCHAR(3),
		FxRate			NUMERIC(9,6),
		WinLoss			NUMERIC(18, 4)
	)

	;WITH cteTmpPitTranRoll AS (
	SELECT 
		ROW_NUMBER() OVER(PARTITION BY ptr.PitTranRID, ptr.PitDate ORDER BY ptr.CrtTimestamp DESC) AS RowNum, 
		ptr.PitTranRID, 
		pt.CompNo, 
		pt.CageCodeIn, 
		ptr.PitDate, 
		ptr.PitYear, 
		ptr.PitMonth, 
		pt.RollTranNo, 
		pt.CurrCode, 
		pt.FxRate, 
		ptr.WinLoss 
	FROM sunerp.dbo.PitTranRoll ptr
	INNER JOIN SUNERP.dbo.PitTran pt
		ON pt.RowID = ptr.PitTranRID
	LEFT JOIN SUNERP.dbo.TelebetTran tt
		ON tt.AdmissionID = pt.AdmissionID
	WHERE 
		(pt.AgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND pt.RecStatus <> 'D'
		AND tt.AdmissionID IS NULL -- 因為未Import 全部場面數 暫時exclude E 城的場面記錄
		AND (	  @pCompNo = 0
				  OR pt.CompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR pt.CageCodeIn = @pCageCodeIn
			   )
		AND
		((   ISNULL(@pFmDate, '') = ''
				   OR ptr.PitDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ptr.PitDate <= @pToDate
			    )
			   )
	)
	INSERT INTO #sPitTranWinLoss
	(
	    PitTranRID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth,
	    RollTranNo,
	    CurrCode,
	    FxRate,
	    WinLoss
	)
	SELECT 
        pr.PitTranRID,
        pr.CompNo,
        pr.CageCodeIn,
        pr.PitDate,
        pr.PitYear,
        pr.PitMonth,
        pr.RollTranNo,
        pr.CurrCode,
        pr.FxRate,
        pr.WinLoss 
	FROM cteTmpPitTranRoll pr 
	WHERE pr.RowNum = 1
	
	;WITH cteAllRollTran AS
    (
	   SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
	   wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID, ert.wIsHiddenPlay AS wIsHiddenPlay
	   FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   LEFT JOIN #TelebetTranAPlayBEX ttapb
			ON wTelbSessionID = ttapb.AdmissionID
	   UNION ALL
	   SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wProgramCentreRID, vrt.wIsHiddenPlay AS wIsHiddenPlay FROM arch.vwRollTran AS vrt WITH (NOLOCK)
    ),
    cteAllRollTranDtlRatio AS (
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   UNION ALL
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
    ),
    cteAllForeignTranDtl AS (
	   SELECT wAgentCodeIn, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRolling, wWinLoss, wGameSite, wPeriodCodeIn, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurrCode FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wDate, wCurDateTime, wCompNo, wCageCodeIn, wRolling, wWinLoss, wGameSite, wPeriodCodeIn, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurrCode FROM arch.vwForeignTranDtl AS vftd WITH (NOLOCK)
    ),    
    cteAllBPlayTran AS (
	   SELECT wDate, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wTelbSessionID, wPeriodCodeIn, wStatus, ISNULL(wIsSecretPlay, 'N') AS wIsSecretPlay 
	   FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
	   LEFT JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti --不包括E城B單
			ON ttpti.PlayType = 'BPLAY'
			AND ebpt.wRefNo = ttpti.RefNo
	   WHERE ttpti.RowID IS NULL
	   UNION ALL
	   SELECT wDate, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wTelbSessionID, wPeriodCodeIn, wStatus, ISNULL(wIsSecretPlay, 'N') AS wIsSecretPlay FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
    ),	
	    cteRollTranDtlRatio AS
    (
	   SELECT
		  rtdI.wAgentCodeIn,
		  rtdI.wDate,
		  rtdI.wCompNo,
		  rt.wCurrCode,
		  rtdI.wCageCodeIn,
		  wYearMth = rtdI.wYear + rtdI.wMonth,
		  wRollingAPlayTypeC = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeS = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeCI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeMI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeCHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeSHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeCIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeMIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingBPlayTypeC = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingBPlayTypeS = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingBPlayTypeI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingBPlayTypeCI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingBPlayTypeMI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingBPlayTypeCHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingBPlayTypeSHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingBPlayTypeIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingBPlayTypeCIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingBPlayTypeMIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeC_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeS_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeCI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeMI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeCHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeSHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeCIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeMIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeC_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeS_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeCI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeMI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeCHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeSHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeCIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeMIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  rt.wIsHiddenPlay
	   FROM #tmpRollTranDtl AS rtdI
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr WITH (NOLOCK) ON rtdI.RowID = ertdr.wReferRID
	   INNER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON rtdI.wTranNo = rt.wTranNo
	   --WHERE (@pCompNo = 0 OR rtdI.wCompNo = @pCompNo) AND (@pCageCodeIn = '' OR rtdI.wCageCodeIn = @pCageCodeIn)
	   GROUP BY rtdI.wAgentCodeIn,
			  rtdI.wDate,
			  rtdI.wCompNo,
			  rt.wCurrCode,
			  rtdI.wCageCodeIn,
			  rtdI.wYear + rtdI.wMonth,
			  rt.wIsHiddenPlay
    ),
	    cteForeignTran AS
    (
	   SELECT
		  eftd.wAgentCodeIn,
		  eftd.wDate,
		  eftd.wCompNo,
		  eftd.wCustCurrCode AS wCurrCode, --海外點用wCustCurrCode
		  eftd.wCageCodeIn,
		  wYearMth = msp.wYear + msp.wMonth,
		  wForeignTran = SUM(eftd.wRolling),
		  wForeignTranHKD = SUM(eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv)),
		  wWinLoss = SUM(eftd.wWinLoss),
		  wWinLossHKD = SUM(eftd.wWinLoss * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv))
	   FROM cteAllForeignTranDtl AS eftd WITH (NOLOCK)
	   INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK) ON eftd.wGameSite = mfgs.wGameSiteCode
	   INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wCompNo = 95 AND eftd.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	   LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	   LEFT JOIN dbo.mCurrencyPeriod mcp2 ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
	   --LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = eftd.wCustCurrCode AND curr.wYearMth = (msp.wYear + msp.wMonth) --R#43824,OP#16255 Report : 業績報表海外數計算logic修改
	   WHERE (   @pAgentCodeIn = ''
			   OR eftd.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR eftd.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR eftd.wDate <= @pToDate
			    )
			   )
		    AND (	  @pCompNo = 0
				  OR eftd.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR eftd.wCageCodeIn = @pCageCodeIn
			   )
		    AND eftd.wStatusForeign NOT IN ('4', '9')
	   GROUP BY msp.wYear + msp.wMonth,
                eftd.wAgentCodeIn,
                eftd.wDate,
                eftd.wCompNo,
                eftd.wCustCurrCode,
                eftd.wCageCodeIn
    ),
	    cteRollTran AS
    (
	   SELECT
		  rtdI.wDate,
		  rtdI.wAgentCodeIn,
		  rtdI.wCompNo,
		  rtdI.wCageCodeIn,
		  rt.wCurrCode,
		  wYearMth = rtdI.wYear + rtdI.wMonth,
		  ----overall hiddenPlay--OP#44927,保密玩
		  wRollingHiddenPlay = ISNULL(SUM(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingHiddenPlayHKD = ISNULL(SUM(CASE WHEN  rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),

		  wRollingAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingKeyAPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingKeyAPlayHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingClosedAPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingClosedAPlayHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  ----hiddenPlay of APlay--OP#44927,保密玩
		  wRollingAPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingAPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingKeyAPlay_HiddenPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingKeyAPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingClosedAPlay_HiddenPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingClosedAPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),

		  --wTelAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  --wTelAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wTelAPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
									 CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END,
									 CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('E') AND tt.TelbTranVer = 1 THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling) ELSE 0 END
									)
								), 0),
		  wTelAPlayHKD = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
										CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END,
										CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('E') AND tt.TelbTranVer = 1 THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END
										)
									), 0),
		  wTelAPlay_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
													CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END,
													CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('E') AND tt.TelbTranVer = 1 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling) ELSE 0 END
												   )
											   ), 0),
		  wTelAPlayHKD_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
												       CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX')  AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END,
													   CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('E') AND tt.TelbTranVer = 1 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END
													  )
												  ), 0),

		  wRollingInstantSettledAPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledAPlayHKD = ISNULL(SUM(   CASE
												    WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
													    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
												    ELSE 0
											    END
											), 0
										 ),
		  --hiddenPlay of instantSettleAplay--OP#44927,保密玩
		  wRollingInstantSettledAPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledAPlayHKD_HiddenPlay = ISNULL(SUM(   CASE
												    WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
													    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
												    ELSE 0
											    END
											), 0
										 ),

		  wRollingAPlayTypeC = ISNULL(MAX(crtdr.wRollingAPlayTypeC), 0),
		  wRollingAPlayTypeS = ISNULL(MAX(crtdr.wRollingAPlayTypeS), 0),
		  wRollingAPlayTypeI = ISNULL(MAX(crtdr.wRollingAPlayTypeI), 0),
		  wRollingAPlayTypeCI = ISNULL(MAX(crtdr.wRollingAPlayTypeCI), 0),
		  wRollingAPlayTypeMI = ISNULL(MAX(crtdr.wRollingAPlayTypeMI), 0),
		  wRollingAPlayTypeCHKD = ISNULL(MAX(crtdr.wRollingAPlayTypeCHKD), 0),
		  wRollingAPlayTypeSHKD = ISNULL(MAX(crtdr.wRollingAPlayTypeSHKD), 0),
		  wRollingAPlayTypeIHKD = ISNULL(MAX(crtdr.wRollingAPlayTypeIHKD), 0),
		  wRollingAPlayTypeCIHKD = ISNULL(MAX(crtdr.wRollingAPlayTypeCIHKD), 0),
		  wRollingAPlayTypeMIHKD = ISNULL(MAX(crtdr.wRollingAPlayTypeMIHKD), 0),
		  -- Easy Bet
		  wRollingEasyBetSettledAPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
													   CASE WHEN ISNULL(rt.wShowType, '') IN ('E') THEN rtdI.wRolling ELSE 0 END,
													   CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 THEN rtdI.wRolling ELSE 0 END
													  )
												  ), 0),
		  wRollingEasyBetSettledAPlayHKD = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
														  CASE WHEN ISNULL(rt.wShowType, '') IN ('E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
														  CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
														  )
													 ), 0),
		  wRollingEasyBetSettledBPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
													   CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') THEN rtdI.wRolling ELSE 0 END,
													   CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 THEN rtdI.wRolling ELSE 0 END
													  )
												  ), 0),
		  wRollingEasyBetSettledBPlayHKD = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
														  CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
														  CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
														 )
													 ), 0),
		  wRollingEasyBetSettledAPlay_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
																	  CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling ELSE 0 END,
																	  CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling ELSE 0 END
																	 )
																 ), 0),
		  wRollingEasyBetSettledAPlayHKD_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
																		 CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
																		 CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
																		)
																	), 0),
		  wRollingEasyBetSettledBPlay_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
																	  CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling ELSE 0 END,
																	  CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling ELSE 0 END
																	 )
																 ), 0),
		  wRollingEasyBetSettledBPlayHKD_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
																		 CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
																		 CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
																		)
																	), 0),
		  ---- hidden play of Easy Bet--OP#44927,保密玩
		  --wRollingEasyBetSettledAPlay_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END,
    --                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END
    --                                                            )
    --                                                        ), 0),
		  --wRollingEasyBetSettledAPlayHKD_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
    --                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
    --                                                                )
    --                                                            ), 0),
		  --wRollingEasyBetSettledBPlay_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END,
    --                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END
    --                                                            )
    --                                                        ), 0),
		  --wRollingEasyBetSettledBPlayHKD_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
    --                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
    --                                                                )
    --                                                            ), 0),
		  --wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END,
    --                                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END
    --                                                                            )
    --                                                                        ), 0),
		  --wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('E') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
    --                                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BEX', 'E') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
    --                                                                                )
    --                                                                            ), 0),
		  --wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END,
    --                                                                            CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END
    --                                                                            )
    --                                                                        ), 0),
		  --wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
    --                                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END,
    --                                                                                CASE WHEN ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 2 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END
    --                                                                                )
    --                                                                            ), 0),

		  wRollingBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingKeyBPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingKeyBPlayHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingClosedBPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingClosedBPlayHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  ----hiddenplay of BPlay--OP#44927,保密玩
		  --wRollingBPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  --wRollingBPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  --wRollingKeyBPlay_HiddenPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  --wRollingKeyBPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  --wRollingClosedBPlay_HiddenPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  --wRollingClosedBPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),

		  --wTelBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  --wTelBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wTelBPlay = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30', 
									 CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END, 
									 CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 1 THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling) ELSE 0 END
									)
								), 0),
		  wTelBPlayHKD = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30', 
										CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END, 
										CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 1 THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END
									   )
								   ), 0),
		  wTelBPlay_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
													CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG')  AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END,
													CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 1 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling) ELSE 0 END
													)
												), 0),
		  wTelBPlayHKD_WithoutInstant = ISNULL(SUM(IIF(rtdI.wDate <= '2019-03-30',
													   CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG')  AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END,
													   CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('BE') AND tt.TelbTranVer = 1 AND ISNULL(rtdI.wSettleInstantTranNo, '')='' THEN IIF(tt.AdmissionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END
													  )
												  ), 0),
		  wRollingInstantSettledBPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledBPlayHKD = ISNULL(SUM(   CASE
												    WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
													    AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
												    ELSE 0
											    END
											), 0
										 ),
		  --hiddenPlay of InstantSettled--OP#44927,保密玩
		  wRollingInstantSettledBPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledBPlayHKD_HiddenPlay = ISNULL(SUM(   CASE
															WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
																AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
															ELSE 0
														END
													), 0
												 ),
		  wRollingBPlayTypeC = ISNULL(MAX(crtdr.wRollingBPlayTypeC), 0),
		  wRollingBPlayTypeS = ISNULL(MAX(crtdr.wRollingBPlayTypeS), 0),
		  wRollingBPlayTypeI = ISNULL(MAX(crtdr.wRollingBPlayTypeI), 0),
		  wRollingBPlayTypeCI = ISNULL(MAX(crtdr.wRollingBPlayTypeCI), 0),
		  wRollingBPlayTypeMI = ISNULL(MAX(crtdr.wRollingBPlayTypeMI), 0),
		  wRollingBPlayTypeCHKD = ISNULL(MAX(crtdr.wRollingBPlayTypeCHKD), 0),
		  wRollingBPlayTypeSHKD = ISNULL(MAX(crtdr.wRollingBPlayTypeSHKD), 0),
		  wRollingBPlayTypeIHKD = ISNULL(MAX(crtdr.wRollingBPlayTypeIHKD), 0),
		  wRollingBPlayTypeCIHKD = ISNULL(MAX(crtdr.wRollingBPlayTypeCIHKD), 0),
		  wRollingBPlayTypeMIHKD = ISNULL(MAX(crtdr.wRollingBPlayTypeMIHKD), 0),
		  wRollingAPlay_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling) ELSE 0 END), 0),
		  wRollingAPlayHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
          wRollingAPlayTypeC_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeC_WithoutInstant), 0),
		  wRollingAPlayTypeS_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeS_WithoutInstant), 0),
		  wRollingAPlayTypeI_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeI_WithoutInstant), 0),
		  wRollingAPlayTypeCI_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeCI_WithoutInstant), 0),
		  wRollingAPlayTypeMI_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeMI_WithoutInstant), 0),
		  wRollingAPlayTypeCHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeCHKD_WithoutInstant), 0),
		  wRollingAPlayTypeSHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeSHKD_WithoutInstant), 0),
		  wRollingAPlayTypeIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeIHKD_WithoutInstant), 0),
		  wRollingAPlayTypeCIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeCIHKD_WithoutInstant), 0),
		  wRollingAPlayTypeMIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingAPlayTypeMIHKD_WithoutInstant), 0),
		  wRollingBPlay_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling) ELSE 0 END), 0),
		  wRollingBPlayHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
          wRollingBPlayTypeC_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeC_WithoutInstant), 0),
		  wRollingBPlayTypeS_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeS_WithoutInstant), 0),
		  wRollingBPlayTypeI_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeI_WithoutInstant), 0),
		  wRollingBPlayTypeCI_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeCI_WithoutInstant), 0),
		  wRollingBPlayTypeMI_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeMI_WithoutInstant), 0),
		  wRollingBPlayTypeCHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeCHKD_WithoutInstant), 0),
		  wRollingBPlayTypeSHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeSHKD_WithoutInstant), 0),
		  wRollingBPlayTypeIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeIHKD_WithoutInstant), 0),
		  wRollingBPlayTypeCIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeCIHKD_WithoutInstant), 0),
		  wRollingBPlayTypeMIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeMIHKD_WithoutInstant), 0),
		  --HiddenPlay of withoutInstant--OP#44927,保密玩
		  wRollingAPlay_WithoutInstant_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling) ELSE 0 END), 0),
		  wRollingAPlayHKD_WithoutInstant_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
          wRollingAPlayTypeC_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeC_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeS_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeS_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeI_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeCI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeCI_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeMI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeMI_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeCHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeSHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeIHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeCIHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingAPlayTypeMIHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlay_WithoutInstant_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling) ELSE 0 END), 0),
		  wRollingBPlayHKD_WithoutInstant_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
          wRollingBPlayTypeC_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeC_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeS_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeS_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeI_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeCI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeCI_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeMI_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeMI_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeCHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeSHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeIHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeCIHKD_WithoutInstant ELSE 0 END), 0),
		  wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay = ISNULL(MAX(CASE WHEN rt.wIsHiddenPlay = 'Y' THEN crtdr.wRollingBPlayTypeMIHKD_WithoutInstant ELSE 0 END), 0),

		  wRollingSecretPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('BX') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingSecretPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('BX') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wProgramRollingAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wProgramRollingAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wProgramRollingBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wProgramRollingBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  --hiddenPlay of Program--OP#44927,保密玩
		  wProgramRollingAPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wProgramRollingAPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wProgramRollingBPlay_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling ELSE 0 END), 0),
		  wProgramRollingBPlayHKD_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wProgramCentreRID, 0) <> 0 AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND rt.wIsHiddenPlay = 'Y' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0)
	   FROM #tmpRollTranDtl AS rtdI
	   INNER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON rtdI.wTranNo = rt.wTranNo
	   LEFT JOIN cteRollTranDtlRatio AS crtdr ON rtdI.wDate = crtdr.wDate
										AND rtdI.wAgentCodeIn = crtdr.wAgentCodeIn
										AND rtdI.wCompNo = crtdr.wCompNo
										AND rt.wCurrCode = crtdr.wCurrCode
										AND rtdI.wCageCodeIn = crtdr.wCageCodeIn
										AND rtdI.wYear + rtdI.wMonth = crtdr.wYearMth
										AND rt.wIsHiddenPlay = crtdr.wIsHiddenPlay
		--電投
		LEFT JOIN mCustomerTelebetLog mctl ON mctl.wType = 'CUSTLOG'
			AND mctl.wRollingStatus <> 9
			AND mctl.wSessionID = rt.wTelbSessionID
		-- E城
		LEFT JOIN SUNERP.dbo.TelebetTran tt
			ON tt.AdmissionID = rt.wTelbSessionID
	   --WHERE (@pCompNo = 0 OR rtdI.wCompNo = @pCompNo) AND (@pCageCodeIn = '' OR rtdI.wCageCodeIn = @pCageCodeIn)
	   GROUP BY rtdI.wAgentCodeIn,
			  rtdI.wDate,
			  rtdI.wCompNo,
			  rt.wCurrCode,
			  rtdI.wCageCodeIn,
			  rtdI.wYear + rtdI.wMonth
    ),
		cteRollEasyBet AS (
		SELECT 
			ettieb.wDate,
			ett.wAgentCodeIn,
			ettieb.wCompNo,
			ettieb.wCageCodeIn,
			ett.wCurrCode,
			ettieb.wYearMth,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) = 0 THEN ettieb.wRolling ELSE 0 END) AS wEasyBetAPlay,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) > 0 THEN ettieb.wRolling ELSE 0 END) AS wEasyBetBPlay,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) = 0 THEN ettieb.wRolling * curr.wFxRate ELSE 0 END) AS wEasyBetAPlayHKD,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) > 0 THEN ettieb.wRolling * curr.wFxRate ELSE 0 END) AS wEasyBetBPlayHKD
		FROM dbo.eTelebetTranInfo_EasyBet ettieb
		INNER JOIN dbo.eTelebetTran ett On ett.wSessionID = ettieb.wSessionID
		LEFT JOIN #tmpCurrRate curr
			ON ett.wCurrCode = curr.wCurrCode AND curr.wYearMth = ettieb.wYearMth
		LEFT JOIN #sTelebetSessionBPlay tsb ON tsb.wSessionID = ettieb.wSessionID
		WHERE (   @pAgentCodeIn = ''
			   OR ett.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ettieb.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ettieb.wDate <= @pToDate
			    )
			   )
		    AND (	  @pCompNo = 0
				  OR ettieb.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ettieb.wCageCodeIn = @pCageCodeIn
			   )
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			  ettieb.wDate,
			  ettieb.wCompNo,
			  ett.wCurrCode,
			  ettieb.wCageCodeIn,
			  ettieb.wYearMth
	),
		cteRollECityEasyBet AS (
			SELECT 
				ttds.PitDate AS wDate,
				tt.AgentCodeIn AS wAgentCodeIn,
				ttds.CompNo AS wCompNo,
				ttds.CageCodeIn AS wCageCodeIn,
				tt.CurrCode AS wCurrCode,
				ttds.PitYear+ttds.PitMonth AS wYearMth,
				SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio = 0 OR ttapb.AdmissionID IS NOT NULL) THEN ttds.Rolling ELSE 0 END) AS wECityTeleBetAPlayRollingSum,
				SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio > 0 AND ttapb.AdmissionID IS NULL) THEN ttds.Rolling ELSE 0 END) AS wECityTeleBetBPlayRollingSum,
				SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio = 0 OR ttapb.AdmissionID IS NOT NULL) THEN ttds.Rolling * curr.wFxRate ELSE 0 END) AS wECityTeleBetAPlayRollingSumHKD,
				SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio > 0 AND ttapb.AdmissionID IS NULL) THEN ttds.Rolling * curr.wFxRate ELSE 0 END) AS wECityTeleBetBPlayRollingSumHKD,
				SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio = 0 THEN ttds.Rolling ELSE 0 END) AS wECityEasyBetAPlayRollingSum,
				SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio > 0 THEN ttds.Rolling ELSE 0 END) AS wECityEasyBetBPlayRollingSum,
				SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio = 0 THEN ttds.Rolling * curr.wFxRate ELSE 0 END) AS wECityEasyBetAPlayRollingSumHKD,
				SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio > 0 THEN ttds.Rolling * curr.wFxRate ELSE 0 END) AS wECityEasyBetBPlayRollingSumHKD
			FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
			INNER JOIN SUNERP.dbo.TelebetTran tt
				ON tt.AdmissionID = ttds.AdmissionID
			LEFT JOIN #TelebetTranAPlayBEX ttapb
				ON ttapb.AdmissionID = tt.AdmissionID
			LEFT JOIN #tmpCurrRate curr
				ON tt.CurrCode = curr.wCurrCode
					AND curr.wYearMth = tt.PitYear+tt.PitMonth
			WHERE (
					@pAgentCodeIn = ''
					OR tt.AgentCodeIn = @pAgentCodeIn
					)
				AND (
					(
						ISNULL(@pFmDate, '') = ''
						OR ttds.PitDate >= @pFmDate
						)
					AND (
						ISNULL(@pToDate, '') = ''
						OR ttds.PitDate <= @pToDate
						)
					)
				AND (
					@pCompNo = 0
					OR ttds.CompNo = @pCompNo
					)
				AND (
					@pCageCodeIn = ''
					OR ttds.CageCodeIn = @pCageCodeIn
					)
			GROUP BY 
				ttds.PitDate,
				tt.AgentCodeIn,
				ttds.CompNo,
				ttds.CageCodeIn,
				tt.CurrCode,
				ttds.PitYear+ttds.PitMonth
	),
	    cteWinLossAPlay AS
    (
	   SELECT
		  ecwlt.PitDate AS wDate,
		  ert.wAgentCodeIn,
		  ecwlt.CompNo AS wCompNo,
		  ecwlt.CageCodeIn AS wCageCodeIn,
		  CASE WHEN ISNULL(ecwlt.CurrCode, '') = '' THEN 'HKD' ELSE ecwlt.CurrCode END AS wCurrCode,
		  wYearMth = msp.wYear + msp.wMonth,
		  wWinLoss = SUM(ecwlt.WinLoss),
		  wWinLossHKD = SUM(ecwlt.WinLoss * ISNULL(ecwlt.FxRate, 1)),
		  wWinLossTel = ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' THEN ecwlt.WinLoss ELSE 0 END), 0),
		  wWinLossTelHKD = ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' THEN ecwlt.WinLoss * ISNULL(ecwlt.FxRate, 1)ELSE 0 END), 0),
		  wWinLossProgram = ISNULL(SUM(CASE WHEN ISNULL(ert.wProgramCentreRID, '') <> '' THEN ecwlt.WinLoss ELSE 0 END), 0),
		  wWinLossProgramHKD = ISNULL(SUM(CASE WHEN ISNULL(ert.wProgramCentreRID, '') <> '' THEN ecwlt.WinLoss * ISNULL(ecwlt.FxRate, 1)ELSE 0 END), 0),
		  ---- hiddenPlay of winLossAplay--OP#44927,保密玩
		  wWinLoss_HiddenPlay = SUM(CASE WHEN ert.wIsHiddenPlay = 'Y' THEN ecwlt.WinLoss ELSE 0 END),
		  wWinLossHKD_HiddenPlay = SUM(CASE WHEN ert.wIsHiddenPlay = 'Y' THEN ecwlt.WinLoss * ISNULL(ecwlt.FxRate, 1) ELSE 0 END),
		  wWinLossProgram_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(ert.wProgramCentreRID, '') <> '' AND ert.wIsHiddenPlay = 'Y' THEN ecwlt.WinLoss ELSE 0 END), 0),
		  wWinLossProgramHKD_HiddenPlay = ISNULL(SUM(CASE WHEN ISNULL(ert.wProgramCentreRID, '') <> '' AND ert.wIsHiddenPlay = 'Y' THEN ecwlt.WinLoss * ISNULL(ecwlt.FxRate, 1)ELSE 0 END), 0)
	   FROM #sPitTranWinLoss AS ecwlt WITH (NOLOCK)
	   INNER JOIN cteAllRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.RollTranNo	   
	   INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON ecwlt.CompNo = msp.wCompNo
												 AND ecwlt.CageCodeIn = msp.wCageCodeIn
												 AND ecwlt.PitYear = msp.wYear
												 AND ecwlt.PitMonth = msp.wMonth
	   WHERE (   @pAgentCodeIn = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  @pCompNo = 0
				  OR ecwlt.CompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ecwlt.CageCodeIn = @pCageCodeIn
			   )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ecwlt.PitDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ecwlt.PitDate <= @pToDate
			    )
			   )
		    AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'BEX', 'E')
	   GROUP BY ert.wAgentCodeIn,
			  ecwlt.PitDate,
			  ecwlt.CompNo,
			  CASE WHEN ISNULL(ecwlt.CurrCode, '') = '' THEN 'HKD' ELSE ecwlt.CurrCode END,
			  ecwlt.CageCodeIn,
			  msp.wYear + msp.wMonth
    ),
	    cteWinLossBPlay AS
    (
	   SELECT
		  ebpt.wDate,
		  ebpt.wAgentCodeIn,
		  ebpt.wCompNo,
		  ebpt.wCageCodeIn,
		  ebpt.wCurrCode,
		  wYearMth = msp.wYear + msp.wMonth,
		  wWinLoss = SUM(CASE WHEN ebpt.wIsSecretPlay = 'N' THEN ebpt.wWinLoss ELSE 0 END),
		  wWinLossHKD = SUM(CASE WHEN ebpt.wIsSecretPlay = 'N' THEN ebpt.wWinLoss * ISNULL(mcp.wFxRate, 1) ELSE 0 END),
		  wWinLossTel = ISNULL(SUM(CASE WHEN ISNULL(ebpt.wTelbSessionID, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = 'N' THEN ebpt.wWinLoss ELSE 0 END ELSE 0 END), 0),
		  wWinLossTelHKD = ISNULL(SUM(CASE WHEN ISNULL(ebpt.wTelbSessionID, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = 'N' THEN ebpt.wWinLoss * ISNULL(mcp.wFxRate, 1) ELSE 0 END ELSE 0 END), 0),
		  wWinLoss_BX = SUM(CASE WHEN ebpt.wIsSecretPlay = 'Y' THEN ebpt.wWinLoss ELSE 0 END),
		  wWinLossHKD_BX = SUM(CASE WHEN ebpt.wIsSecretPlay = 'Y' THEN ebpt.wWinLoss * ISNULL(mcp.wFxRate, 1) ELSE 0 END),
		  wWinLossTel_BX = ISNULL(SUM(CASE WHEN ISNULL(ebpt.wTelbSessionID, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = 'Y' THEN ebpt.wWinLoss ELSE 0 END ELSE 0 END), 0),
		  wWinLossTelHKD_BX = ISNULL(SUM(CASE WHEN ISNULL(ebpt.wTelbSessionID, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = 'Y' THEN ebpt.wWinLoss * ISNULL(mcp.wFxRate, 1) ELSE 0 END ELSE 0 END), 0)
	   FROM cteAllBPlayTran AS ebpt WITH (NOLOCK)
	   INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wPeriodCodeIn = ebpt.wPeriodCodeIn
	   LEFT JOIN dbo.mCurrencyPeriod AS mcp WITH (NOLOCK) ON mcp.wCurrCode = ebpt.wCurrCode
												  AND mcp.wDate = ebpt.wDate
												  AND mcp.wType = 'DATE'
												  AND mcp.wToCurrCode = 'HKD'
	   WHERE (   @pAgentCodeIn = ''
			   OR ebpt.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  @pCompNo = 0
				  OR ebpt.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ebpt.wCageCodeIn = @pCageCodeIn
			   )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ebpt.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ebpt.wDate <= @pToDate
			    )
			   )
		    AND ebpt.wStatus = '4'
	   GROUP BY ebpt.wAgentCodeIn,
			  ebpt.wDate,
			  ebpt.wCompNo,
			  ebpt.wCurrCode,
			  ebpt.wCageCodeIn,
			  msp.wYear + msp.wMonth
    ),	    
		cteWinLossEasyBet AS
	(
		SELECT 
			ettieb.wDate,
			ett.wAgentCodeIn,
			ettieb.wCompNo,
			ettieb.wCageCodeIn,
			ett.wCurrCode,
			ettieb.wYearMth,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) = 0 THEN ettieb.wWinLoss ELSE 0 END) AS wEasyBetAPlayWinLossSum,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) > 0 THEN ettieb.wWinLoss ELSE 0 END) AS wEasyBetBPlayWinLossSum,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) = 0 THEN ettieb.wWinLoss * curr.wFxRate ELSE 0 END) AS wEasyBetAPlayWinLossSumHKD,
			SUM(CASE WHEN ISNULL(tsb.wBPlayRatio, 0) > 0 THEN ettieb.wWinLoss * curr.wFxRate ELSE 0 END) AS wEasyBetBPlayWinLossSumHKD
		FROM dbo.eTelebetTranInfo_EasyBet ettieb 
		INNER JOIN dbo.eTelebetTran ett On ett.wSessionID = ettieb.wSessionID
		LEFT JOIN #tmpCurrRate curr
			ON ett.wCurrCode = curr.wCurrCode AND curr.wYearMth = ettieb.wYearMth
		LEFT JOIN #sTelebetSessionBPlay tsb ON tsb.wSessionID = ettieb.wSessionID
		WHERE (   @pAgentCodeIn = ''
			   OR ett.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ettieb.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ettieb.wDate <= @pToDate
			    )
			   )
		    AND (	  @pCompNo = 0
				  OR ettieb.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ettieb.wCageCodeIn = @pCageCodeIn
			   )
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			  ettieb.wDate,
			  ettieb.wCompNo,
			  ett.wCurrCode,
			  ettieb.wCageCodeIn,
			  ettieb.wYearMth
	),
		cteWinLossECity AS
	(
		SELECT 
			ttds.PitDate AS wDate,
			tt.AgentCodeIn AS wAgentCodeIn,
			ttds.CompNo AS wCompNo,
			ttds.CageCodeIn AS wCageCodeIn,
			tt.CurrCode AS wCurrCode,
			ttds.PitYear+ttds.PitMonth AS wYearMth,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio = 0 OR ttapb.AdmissionID IS NOT NULL) THEN ttds.WinLoss ELSE 0 END) AS wECityTeleBetAPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio > 0 AND ttapb.AdmissionID IS NULL) THEN ttds.WinLoss ELSE 0 END) AS wECityTeleBetBPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio = 0 OR ttapb.AdmissionID IS NOT NULL) THEN ttds.WinLoss * curr.wFxRate ELSE 0 END) AS wECityTeleBetAPlayWinLossSumHKD,
			SUM(CASE WHEN tt.TelbTranVer = 1 AND (tt.Ratio > 0 AND ttapb.AdmissionID IS NULL) THEN ttds.WinLoss * curr.wFxRate ELSE 0 END) AS wECityTeleBetBPlayWinLossSumHKD,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio = 0 THEN ttds.WinLoss ELSE 0 END) AS wECityEasyBetAPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio > 0 THEN ttds.WinLoss ELSE 0 END) AS wECityEasyBetBPlayWinLossSum,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio = 0 THEN ttds.WinLoss * curr.wFxRate ELSE 0 END) AS wECityEasyBetAPlayWinLossSumHKD,
			SUM(CASE WHEN tt.TelbTranVer = 2 AND tt.Ratio > 0 THEN ttds.WinLoss * curr.wFxRate ELSE 0 END) AS wECityEasyBetBPlayWinLossSumHKD
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds
		INNER JOIN SUNERP.dbo.TelebetTran tt
			ON tt.AdmissionID = ttds.AdmissionID
		LEFT JOIN #TelebetTranAPlayBEX ttapb
			ON ttapb.AdmissionID = tt.AdmissionID
		LEFT JOIN #tmpCurrRate curr
			ON tt.CurrCode = curr.wCurrCode
				AND curr.wYearMth = tt.PitYear+tt.PitMonth
		WHERE (
				@pAgentCodeIn = ''
				OR tt.AgentCodeIn = @pAgentCodeIn
				)
			AND (
				(
					ISNULL(@pFmDate, '') = ''
					OR ttds.PitDate >= @pFmDate
					)
				AND (
					ISNULL(@pToDate, '') = ''
					OR ttds.PitDate <= @pToDate
					)
				)
			AND (
				@pCompNo = 0
				OR ttds.CompNo = @pCompNo
				)
			AND (
				@pCageCodeIn = ''
				OR ttds.CageCodeIn = @pCageCodeIn
				)
		GROUP BY 
			ttds.PitDate,
			tt.AgentCodeIn,
			ttds.CompNo,
			ttds.CageCodeIn,
			tt.CurrCode,
			ttds.PitYear+ttds.PitMonth

	),
	    cteKey AS
    (
	   SELECT DISTINCT
		  k.wDate,
		  k.wAgentCodeIn,
		  k.wCompNo,
		  k.wCageCodeIn,
		  k.wCurrCode,
		  k.wYearMth
	   FROM
	   (	  
		  SELECT
			 cteRollTran.wDate,
			 cteRollTran.wAgentCodeIn,
			 cteRollTran.wCompNo,
			 cteRollTran.wCageCodeIn,
			 cteRollTran.wCurrCode,
			 cteRollTran.wYearMth
		  FROM cteRollTran
		  UNION ALL
		  SELECT
			 cteRollEasyBet.wDate,
			 cteRollEasyBet.wAgentCodeIn,
			 cteRollEasyBet.wCompNo,
			 cteRollEasyBet.wCageCodeIn,
			 cteRollEasyBet.wCurrCode,
			 cteRollEasyBet.wYearMth
		  FROM cteRollEasyBet
		  UNION ALL
		  SELECT
			 cteWinLossAPlay.wDate,
			 cteWinLossAPlay.wAgentCodeIn,
			 cteWinLossAPlay.wCompNo,
			 cteWinLossAPlay.wCageCodeIn,
			 cteWinLossAPlay.wCurrCode,
			 cteWinLossAPlay.wYearMth
		  FROM cteWinLossAPlay
		  UNION ALL
		  SELECT
			 cteWinLossBPlay.wDate,
			 cteWinLossBPlay.wAgentCodeIn,
			 cteWinLossBPlay.wCompNo,
			 cteWinLossBPlay.wCageCodeIn,
			 cteWinLossBPlay.wCurrCode,
			 cteWinLossBPlay.wYearMth
		  FROM cteWinLossBPlay		  
		  UNION ALL
		  SELECT
			 cteForeignTran.wDate,
			 cteForeignTran.wAgentCodeIn,
			 cteForeignTran.wCompNo,
			 cteForeignTran.wCageCodeIn,
			 cteForeignTran.wCurrCode,
			 cteForeignTran.wYearMth
		  FROM cteForeignTran
		  UNION ALL
		  SELECT
			 cteWinLossEasyBet.wDate,
			 cteWinLossEasyBet.wAgentCodeIn,
			 cteWinLossEasyBet.wCompNo,
			 cteWinLossEasyBet.wCageCodeIn,
			 cteWinLossEasyBet.wCurrCode,
			 cteWinLossEasyBet.wYearMth
		  FROM cteWinLossEasyBet
		  UNION ALL
		  SELECT
			 cteWinLossECity.wDate,
			 cteWinLossECity.wAgentCodeIn,
			 cteWinLossECity.wCompNo,
			 cteWinLossECity.wCageCodeIn,
			 cteWinLossECity.wCurrCode,
			 cteWinLossECity.wYearMth
		  FROM cteWinLossECity
		  UNION ALL
		  SELECT
			 cteRollECityEasyBet.wDate,
			 cteRollECityEasyBet.wAgentCodeIn,
			 cteRollECityEasyBet.wCompNo,
			 cteRollECityEasyBet.wCageCodeIn,
			 cteRollECityEasyBet.wCurrCode,
			 cteRollECityEasyBet.wYearMth
		  FROM cteRollECityEasyBet
		  
	   ) AS k
    )
    INSERT INTO #sAgentBalRollingDay
            ( wDate ,
              wAgentCodeIn ,
              wCompNo ,
              wCageCodeIn ,
              wCurrCode ,
              wYearMth ,
              wRollingAPlay ,
              wRollingAPlayHKD ,
              wRollingKeyAPlay ,
              wRollingKeyAPlayHKD ,
              wRollingClosedAPlay ,
              wRollingClosedAPlayHKD ,
              wTelAPlay ,
              wTelAPlayHKD ,
              wTelAPlay_WithoutInstant ,
              wTelAPlayHKD_WithoutInstant ,
              wRollingInstantSettledAPlay ,
              wRollingInstantSettledAPlayHKD ,
              wRollingAPlayTypeC ,
              wRollingAPlayTypeS ,
              wRollingAPlayTypeI ,
              wRollingAPlayTypeCI ,
              wRollingAPlayTypeMI ,
              wRollingAPlayTypeCHKD ,
              wRollingAPlayTypeSHKD ,
              wRollingAPlayTypeIHKD ,
              wRollingAPlayTypeCIHKD ,
              wRollingAPlayTypeMIHKD ,
              wRollingBPlay ,
              wRollingBPlayHKD ,
              wRollingKeyBPlay ,
              wRollingKeyBPlayHKD ,
              wRollingClosedBPlay ,
              wRollingClosedBPlayHKD ,
              wTelBPlay ,
              wTelBPlayHKD ,
              wTelBPlay_WithoutInstant ,
              wTelBPlayHKD_WithoutInstant ,
              wRollingInstantSettledBPlay ,
              wRollingInstantSettledBPlayHKD ,
              wRollingBPlayTypeC ,
              wRollingBPlayTypeS ,
              wRollingBPlayTypeI ,
              wRollingBPlayTypeCI ,
              wRollingBPlayTypeMI ,
              wRollingBPlayTypeCHKD ,
              wRollingBPlayTypeSHKD ,
              wRollingBPlayTypeIHKD ,
              wRollingBPlayTypeCIHKD ,
              wRollingBPlayTypeMIHKD ,
              wForeignTran ,
              wForeignTranHKD ,
              wWinLossAPlay ,
              wWinLossAPlayHKD ,
              wWinLossTelAPlay ,
              wWinLossTelAPlayHKD ,
              wWinLossBPlay ,
              wWinLossBPlayHKD ,
              wWinLossTelBPlay ,
              wWinLossTelBPlayHKD ,
              wWinLossForeign ,
              wWinLossForeignHKD ,
              wRollingAPlay_WithoutInstant ,
              wRollingAPlayHKD_WithoutInstant ,
              wRollingAPlayTypeC_WithoutInstant ,
              wRollingAPlayTypeS_WithoutInstant ,
              wRollingAPlayTypeI_WithoutInstant ,
              wRollingAPlayTypeCI_WithoutInstant ,
              wRollingAPlayTypeMI_WithoutInstant ,
              wRollingAPlayTypeCHKD_WithoutInstant ,
              wRollingAPlayTypeSHKD_WithoutInstant ,
              wRollingAPlayTypeIHKD_WithoutInstant ,
              wRollingAPlayTypeCIHKD_WithoutInstant ,
              wRollingAPlayTypeMIHKD_WithoutInstant ,
              wRollingBPlay_WithoutInstant ,
              wRollingBPlayHKD_WithoutInstant ,
              wRollingBPlayTypeC_WithoutInstant ,
              wRollingBPlayTypeS_WithoutInstant ,
              wRollingBPlayTypeI_WithoutInstant ,
              wRollingBPlayTypeCI_WithoutInstant ,
              wRollingBPlayTypeMI_WithoutInstant ,
              wRollingBPlayTypeCHKD_WithoutInstant ,
              wRollingBPlayTypeSHKD_WithoutInstant ,
              wRollingBPlayTypeIHKD_WithoutInstant ,
              wRollingBPlayTypeCIHKD_WithoutInstant ,
              wRollingBPlayTypeMIHKD_WithoutInstant ,
              wEasyBetAPlay ,
              wEasyBetAPlayHKD ,
              wEasyBetBPlay ,
              wEasyBetBPlayHKD ,
              wEasyBetSettledAPlay ,
              wEasyBetSettledAPlayHKD ,
              wEasyBetSettledBPlay ,
              wEasyBetSettledBPlayHKD ,
              wEasyBetSettledAPlay_WithoutInstant ,
              wEasyBetSettledAPlayHKD_WithoutInstant ,
              wEasyBetSettledBPlay_WithoutInstant ,
              wEasyBetSettledBPlayHKD_WithoutInstant,
			  wRollingSecretPlay,
			  wRollingSecretPlayHKD,
			  wProgramRollingAPlay,
			  wProgramRollingAPlayHKD,
			  wProgramRollingBPlay,
			  wProgramRollingBPlayHKD,
			  wWinLossProgramAPlay,
			  wWinLossProgramAPlayHKD,
			  --hiddenPlay
			  wRollingHiddenPlay,
			  wRollingHiddenPlayHKD,
			  wRollingAPlay_HiddenPlay,
              wRollingAPlayHKD_HiddenPlay,
              wRollingKeyAPlay_HiddenPlay,
              wRollingKeyAPlayHKD_HiddenPlay,
              wRollingClosedAPlay_HiddenPlay,
              wRollingClosedAPlayHKD_HiddenPlay,
              wRollingInstantSettledAPlay_HiddenPlay,
              wRollingInstantSettledAPlayHKD_HiddenPlay,
              --wRollingEasyBetSettledAPlay_HiddenPlay,
              --wRollingEasyBetSettledAPlayHKD_HiddenPlay,
              --wRollingEasyBetSettledBPlay_HiddenPlay,
              --wRollingEasyBetSettledBPlayHKD_HiddenPlay,
              --wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay,
              --wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay,
              --wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay,
              --wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay,
              --wRollingBPlay_HiddenPlay,
              --wRollingBPlayHKD_HiddenPlay,
              --wRollingKeyBPlay_HiddenPlay,
              --wRollingKeyBPlayHKD_HiddenPlay,
              --wRollingClosedBPlay_HiddenPlay,
              --wRollingClosedBPlayHKD_HiddenPlay,
              wRollingInstantSettledBPlay_HiddenPlay,
              wRollingInstantSettledBPlayHKD_HiddenPlay,
              wRollingAPlay_WithoutInstant_HiddenPlay,
              wRollingAPlayHKD_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeC_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeS_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeI_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeCI_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeMI_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay,
              wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay,
              wRollingBPlay_WithoutInstant_HiddenPlay,
              wRollingBPlayHKD_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeC_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeS_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeI_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeCI_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeMI_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay,
              wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay,
              wProgramRollingAPlay_HiddenPlay,
              wProgramRollingAPlayHKD_HiddenPlay,
              wProgramRollingBPlay_HiddenPlay,
              wProgramRollingBPlayHKD_HiddenPlay,
              wWinLoss_HiddenPlay,
              wWinLossHKD_HiddenPlay,
              wWinLossProgram_HiddenPlay,
              wWinLossProgramHKD_HiddenPlay
            )    
    SELECT
	   ck.wDate,
	   ck.wAgentCodeIn,
	   ck.wCompNo,
	   ck.wCageCodeIn,
	   ck.wCurrCode,
	   wYearMth = ISNULL(ck.wYearMth, ''),
	   wRollingAPlay = ISNULL(crt.wRollingAPlay, 0),
	   wRollingAPlayHKD = ISNULL(crt.wRollingAPlayHKD, 0),
	   wRollingKeyAPlay = ISNULL(crt.wRollingKeyAPlay, 0),
	   wRollingKeyAPlayHKD = ISNULL(crt.wRollingKeyAPlayHKD, 0),
	   wRollingClosedAPlay = ISNULL(crt.wRollingClosedAPlay, 0),
	   wRollingClosedAPlayHKD = ISNULL(crt.wRollingClosedAPlayHKD, 0),
	   wTelAPlay = ISNULL(crt.wTelAPlay, 0),
	   wTelAPlayHKD = ISNULL(crt.wTelAPlayHKD, 0),
	   wTelAPlay_WithoutInstant = ISNULL(crt.wTelAPlay_WithoutInstant, 0),
	   wTelAPlayHKD_WithoutInstant = ISNULL(crt.wTelAPlayHKD_WithoutInstant, 0),
	   wRollingInstantSettledAPlay = ISNULL(crt.wRollingInstantSettledAPlay, 0),
	   wRollingInstantSettledAPlayHKD = ISNULL(crt.wRollingInstantSettledAPlayHKD, 0),
	   wRollingAPlayTypeC = ISNULL(crt.wRollingAPlayTypeC, 0),
	   wRollingAPlayTypeS = ISNULL(crt.wRollingAPlayTypeS, 0),
	   wRollingAPlayTypeI = ISNULL(crt.wRollingAPlayTypeI, 0),
	   wRollingAPlayTypeCI = ISNULL(crt.wRollingAPlayTypeCI, 0),
	   wRollingAPlayTypeMI = ISNULL(crt.wRollingAPlayTypeMI, 0),
	   wRollingAPlayTypeCHKD = ISNULL(crt.wRollingAPlayTypeCHKD, 0),
	   wRollingAPlayTypeSHKD = ISNULL(crt.wRollingAPlayTypeSHKD, 0),
	   wRollingAPlayTypeIHKD = ISNULL(crt.wRollingAPlayTypeIHKD, 0),
	   wRollingAPlayTypeCIHKD = ISNULL(crt.wRollingAPlayTypeCIHKD, 0),
	   wRollingAPlayTypeMIHKD = ISNULL(crt.wRollingAPlayTypeMIHKD, 0),
	   wRollingBPlay = ISNULL(crt.wRollingBPlay, 0),
	   wRollingBPlayHKD = ISNULL(crt.wRollingBPlayHKD, 0),
	   wRollingKeyBPlay = ISNULL(crt.wRollingKeyBPlay, 0),
	   wRollingKeyBPlayHKD = ISNULL(crt.wRollingKeyBPlayHKD, 0),
	   wRollingClosedBPlay = ISNULL(crt.wRollingClosedBPlay, 0),
	   wRollingClosedBPlayHKD = ISNULL(crt.wRollingClosedBPlayHKD, 0),
	   wTelBPlay = ISNULL(crt.wTelBPlay, 0),
	   wTelBPlayHKD = ISNULL(crt.wTelBPlayHKD, 0),
	   wTelBPlay_WithoutInstant = ISNULL(crt.wTelBPlay_WithoutInstant, 0),
	   wTelBPlayHKD_WithoutInstant = ISNULL(crt.wTelBPlayHKD_WithoutInstant, 0),
	   wRollingInstantSettledBPlay = ISNULL(crt.wRollingInstantSettledBPlay, 0),
	   wRollingInstantSettledBPlayHKD = ISNULL(crt.wRollingInstantSettledBPlayHKD, 0),
	   wRollingBPlayTypeC = ISNULL(crt.wRollingBPlayTypeC, 0),
	   wRollingBPlayTypeS = ISNULL(crt.wRollingBPlayTypeS, 0),
	   wRollingBPlayTypeI = ISNULL(crt.wRollingBPlayTypeI, 0),
	   wRollingBPlayTypeCI = ISNULL(crt.wRollingBPlayTypeCI, 0),
	   wRollingBPlayTypeMI = ISNULL(crt.wRollingBPlayTypeMI, 0),
	   wRollingBPlayTypeCHKD = ISNULL(crt.wRollingBPlayTypeCHKD, 0),
	   wRollingBPlayTypeSHKD = ISNULL(crt.wRollingBPlayTypeSHKD, 0),
	   wRollingBPlayTypeIHKD = ISNULL(crt.wRollingBPlayTypeIHKD, 0),
	   wRollingBPlayTypeCIHKD = ISNULL(crt.wRollingBPlayTypeCIHKD, 0),
	   wRollingBPlayTypeMIHKD = ISNULL(crt.wRollingBPlayTypeMIHKD, 0),
	   wForeignTran = ISNULL(cft.wForeignTran, 0),
	   wForeignTranHKD = ISNULL(cft.wForeignTranHKD, 0),
	   --wWinLossAPlay = ISNULL(cwla.wWinLoss, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSum,0) + ISNULL(cwlb.wWinLoss_BX, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSum,0), --OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
	   --wWinLossAPlayHKD = ISNULL(cwla.wWinLossHKD, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSumHKD,0) + ISNULL(cwlb.wWinLossHKD_BX, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSumHKD,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSumHKD,0), --OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
	   --wWinLossTelAPlay = ISNULL(cwla.wWinLossTel, 0) + ISNULL(cwlb.wWinLossTel_BX, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0), --OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
	   --wWinLossTelAPlayHKD = ISNULL(cwla.wWinLossTelHKD, 0) + ISNULL(cwlb.wWinLossTelHKD_BX, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSumHKD,0), --OP#33576, A數上下數中場面數已經包B數偷食部分，不需要再加了
	   wWinLossAPlay = ISNULL(cwla.wWinLoss, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSum,0),
	   wWinLossAPlayHKD = ISNULL(cwla.wWinLossHKD, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSumHKD,0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSumHKD,0) + ISNULL(cwlec.wECityEasyBetAPlayWinLossSumHKD,0),
	   wWinLossTelAPlay = ISNULL(cwla.wWinLossTel, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSum,0),
	   wWinLossTelAPlayHKD = ISNULL(cwla.wWinLossTelHKD, 0) + ISNULL(cwlec.wECityTeleBetAPlayWinLossSumHKD,0),
	   wWinLossBPlay = ISNULL(cwlb.wWinLoss, 0) + ISNULL(cwle.wEasyBetBPlayWinLossSum,0) + ISNULL(cwlec.wECityTeleBetBPlayWinLossSum,0) + ISNULL(cwlec.wECityEasyBetBPlayWinLossSum,0),
	   wWinLossBPlayHKD = ISNULL(cwlb.wWinLossHKD, 0) + ISNULL(cwle.wEasyBetBPlayWinLossSumHKD,0) + ISNULL(cwlec.wECityTeleBetBPlayWinLossSumHKD,0) + ISNULL(cwlec.wECityEasyBetBPlayWinLossSumHKD,0),
	   wWinLossTelBPlay = ISNULL(cwlb.wWinLossTel, 0) + ISNULL(cwlec.wECityTeleBetBPlayWinLossSum,0),
	   wWinLossTelBPlayHKD = ISNULL(cwlb.wWinLossTelHKD, 0) + ISNULL(cwlec.wECityTeleBetBPlayWinLossSumHKD,0),
	   wWinLossForeign = ISNULL(cft.wWinLoss, 0),
	   wWinLossForeignHKD = ISNULL(cft.wWinLossHKD, 0),
	   wRollingAPlay_WithoutInstant = ISNULL(crt.wRollingAPlay_WithoutInstant, 0),
	   wRollingAPlayHKD_WithoutInstant = ISNULL(crt.wRollingAPlayHKD_WithoutInstant, 0),
       wRollingAPlayTypeC_WithoutInstant = ISNULL(crt.wRollingAPlayTypeC_WithoutInstant, 0),
	   wRollingAPlayTypeS_WithoutInstant = ISNULL(crt.wRollingAPlayTypeS_WithoutInstant, 0),
	   wRollingAPlayTypeI_WithoutInstant = ISNULL(crt.wRollingAPlayTypeI_WithoutInstant, 0),
	   wRollingAPlayTypeCI_WithoutInstant = ISNULL(crt.wRollingAPlayTypeCI_WithoutInstant, 0),
	   wRollingAPlayTypeMI_WithoutInstant = ISNULL(crt.wRollingAPlayTypeMI_WithoutInstant, 0),
	   wRollingAPlayTypeCHKD_WithoutInstant = ISNULL(crt.wRollingAPlayTypeCHKD_WithoutInstant, 0),
	   wRollingAPlayTypeSHKD_WithoutInstant = ISNULL(crt.wRollingAPlayTypeSHKD_WithoutInstant, 0),
	   wRollingAPlayTypeIHKD_WithoutInstant = ISNULL(crt.wRollingAPlayTypeIHKD_WithoutInstant, 0),
	   wRollingAPlayTypeCIHKD_WithoutInstant = ISNULL(crt.wRollingAPlayTypeCIHKD_WithoutInstant, 0),
	   wRollingAPlayTypeMIHKD_WithoutInstant = ISNULL(crt.wRollingAPlayTypeMIHKD_WithoutInstant, 0),
       wRollingBPlay_WithoutInstant = ISNULL(crt.wRollingBPlay_WithoutInstant, 0),
	   wRollingBPlayHKD_WithoutInstant = ISNULL(crt.wRollingBPlayHKD_WithoutInstant, 0),
       wRollingBPlayTypeC_WithoutInstant = ISNULL(crt.wRollingBPlayTypeC_WithoutInstant, 0),
	   wRollingBPlayTypeS_WithoutInstant = ISNULL(crt.wRollingBPlayTypeS_WithoutInstant, 0),
	   wRollingBPlayTypeI_WithoutInstant = ISNULL(crt.wRollingBPlayTypeI_WithoutInstant, 0),
	   wRollingBPlayTypeCI_WithoutInstant = ISNULL(crt.wRollingBPlayTypeCI_WithoutInstant, 0),
	   wRollingBPlayTypeMI_WithoutInstant = ISNULL(crt.wRollingBPlayTypeMI_WithoutInstant, 0),
	   wRollingBPlayTypeCHKD_WithoutInstant = ISNULL(crt.wRollingBPlayTypeCHKD_WithoutInstant, 0),
	   wRollingBPlayTypeSHKD_WithoutInstant = ISNULL(crt.wRollingBPlayTypeSHKD_WithoutInstant, 0),
	   wRollingBPlayTypeIHKD_WithoutInstant = ISNULL(crt.wRollingBPlayTypeIHKD_WithoutInstant, 0),
	   wRollingBPlayTypeCIHKD_WithoutInstant = ISNULL(crt.wRollingBPlayTypeCIHKD_WithoutInstant, 0),
	   wRollingBPlayTypeMIHKD_WithoutInstant = ISNULL(crt.wRollingBPlayTypeMIHKD_WithoutInstant, 0),
	   wEasyBetAPlay = ISNULL(creb.wEasyBetAPlay, 0) + ISNULL(crecec.wECityTeleBetAPlayRollingSum, 0),
	   wEasyBetAPlayHKD = ISNULL(creb.wEasyBetAPlayHKD, 0) + ISNULL(crecec.wECityTeleBetAPlayRollingSumHKD, 0),
       wEasyBetBPlay = ISNULL(creb.wEasyBetBPlay, 0) + ISNULL(crecec.wECityTeleBetBPlayRollingSum, 0),
	   wEasyBetBPlayHKD = ISNULL(creb.wEasyBetBPlayHKD, 0) + ISNULL(crecec.wECityTeleBetBPlayRollingSumHKD, 0),
	   wEasyBetSettledAPlay = ISNULL(crt.wRollingEasyBetSettledAPlay, 0),
	   wEasyBetSettledAPlayHKD = ISNULL(crt.wRollingEasyBetSettledAPlayHKD, 0),
       wEasyBetSettledBPlay = ISNULL(crt.wRollingEasyBetSettledBPlay, 0),
	   wEasyBetSettledBPlayHKD = ISNULL(crt.wRollingEasyBetSettledBPlayHKD, 0),
	   wEasyBetSettledAPlay_WithoutInstant = ISNULL(crt.wRollingEasyBetSettledAPlay_WithoutInstant, 0),
	   wEasyBetSettledAPlayHKD_WithoutInstant = ISNULL(crt.wRollingEasyBetSettledAPlayHKD_WithoutInstant, 0),
       wEasyBetSettledBPlay_WithoutInstant = ISNULL(crt.wRollingEasyBetSettledBPlay_WithoutInstant, 0),
	   wEasyBetSettledBPlayHKD_WithoutInstant = ISNULL(crt.wRollingEasyBetSettledBPlayHKD_WithoutInstant, 0),
	   wRollingSecretPlay = ISNULL(crt.wRollingSecretPlay, 0),
	   wRollingSecretPlayHKD = ISNULL(crt.wRollingSecretPlayHKD, 0),
	   wProgramRollingAPlay = ISNULL(crt.wProgramRollingAPlay, 0),
	   wProgramRollingAPlayHKD = ISNULL(crt.wProgramRollingAPlayHKD, 0),
	   wProgramRollingBPlay = ISNULL(crt.wProgramRollingBPlay, 0),
	   wProgramRollingBPlayHKD = ISNULL(crt.wProgramRollingBPlayHKD, 0),
	   wWinLossProgramAPlay = ISNULL(cwla.wWinLossProgram, 0),
	   wWinLossProgramAPlayHKD = ISNULL(cwla.wWinLossProgramHKD, 0),
	   --hiddenPlay
	   wRollingHiddenPlay = ISNULL(crt.wRollingHiddenPlay, 0),
	   wRollingHiddenPlayHKD = ISNULL(crt.wRollingHiddenPlayHKD, 0),
       wRollingAPlay_HiddenPlay = ISNULL(crt.wRollingAPlay_HiddenPlay, 0),
       wRollingAPlayHKD_HiddenPlay = ISNULL(crt.wRollingAPlayHKD_HiddenPlay, 0),
       wRollingKeyAPlay_HiddenPlay = ISNULL(crt.wRollingKeyAPlay_HiddenPlay, 0),
       wRollingKeyAPlayHKD_HiddenPlay = ISNULL(crt.wRollingKeyAPlayHKD_HiddenPlay, 0),
       wRollingClosedAPlay_HiddenPlay = ISNULL(crt.wRollingClosedAPlay_HiddenPlay, 0),
       wRollingClosedAPlayHKD_HiddenPlay = ISNULL(crt.wRollingClosedAPlayHKD_HiddenPlay, 0),
       wRollingInstantSettledAPlay_HiddenPlay = ISNULL(crt.wRollingInstantSettledAPlay_HiddenPlay, 0),
       wRollingInstantSettledAPlayHKD_HiddenPlay = ISNULL(crt.wRollingInstantSettledAPlayHKD_HiddenPlay, 0),
       --wRollingEasyBetSettledAPlay_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledAPlay_HiddenPlay, 0),
       --wRollingEasyBetSettledAPlayHKD_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledAPlayHKD_HiddenPlay, 0),
       --wRollingEasyBetSettledBPlay_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledBPlay_HiddenPlay, 0),
       --wRollingEasyBetSettledBPlayHKD_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledBPlayHKD_HiddenPlay, 0),
       --wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay, 0),
       --wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay, 0),
       --wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay, 0),
       --wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay, 0),
       --wRollingBPlay_HiddenPlay = ISNULL(crt.wRollingBPlay_HiddenPlay, 0),
       --wRollingBPlayHKD_HiddenPlay = ISNULL(crt.wRollingBPlayHKD_HiddenPlay, 0),
       --wRollingKeyBPlay_HiddenPlay = ISNULL(crt.wRollingKeyBPlay_HiddenPlay, 0),
       --wRollingKeyBPlayHKD_HiddenPlay = ISNULL(crt.wRollingKeyBPlayHKD_HiddenPlay, 0),
       --wRollingClosedBPlay_HiddenPlay = ISNULL(crt.wRollingClosedBPlay_HiddenPlay, 0),
       --wRollingClosedBPlayHKD_HiddenPlay = ISNULL(crt.wRollingClosedBPlayHKD_HiddenPlay, 0),
       wRollingInstantSettledBPlay_HiddenPlay = ISNULL(crt.wRollingInstantSettledBPlay_HiddenPlay, 0),
       wRollingInstantSettledBPlayHKD_HiddenPlay = ISNULL(crt.wRollingInstantSettledBPlayHKD_HiddenPlay, 0),
       wRollingAPlay_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlay_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayHKD_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeC_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeC_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeS_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeS_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeI_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeCI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeCI_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeMI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeMI_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay, 0),
       wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlay_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlay_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeC_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeC_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeS_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeS_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeI_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeCI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeCI_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeMI_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeMI_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay, 0),
       wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay = ISNULL(crt.wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay, 0),
       wProgramRollingAPlay_HiddenPlay = ISNULL(crt.wProgramRollingAPlay_HiddenPlay, 0),
       wProgramRollingAPlayHKD_HiddenPlay = ISNULL(crt.wProgramRollingAPlayHKD_HiddenPlay, 0),
       wProgramRollingBPlay_HiddenPlay = ISNULL(crt.wProgramRollingBPlay_HiddenPlay, 0),
       wProgramRollingBPlayHKD_HiddenPlay = ISNULL(crt.wProgramRollingBPlayHKD_HiddenPlay, 0),
       wWinLoss_HiddenPlay = ISNULL(cwla.wWinLoss_HiddenPlay, 0),
       wWinLossHKD_HiddenPlay = ISNULL(cwla.wWinLossHKD_HiddenPlay, 0),
       wWinLossProgram_HiddenPlay = ISNULL(cwla.wWinLossProgram_HiddenPlay, 0),
       wWinLossProgramHKD_HiddenPlay = ISNULL(cwla.wWinLossProgramHKD_HiddenPlay, 0)
    FROM cteKey ck
    LEFT JOIN cteRollTran AS crt ON crt.wAgentCodeIn = ck.wAgentCodeIn
							 AND crt.wCageCodeIn = ck.wCageCodeIn
							 AND crt.wCompNo = ck.wCompNo
							 AND crt.wCurrCode = ck.wCurrCode
							 AND crt.wDate = ck.wDate
							 AND crt.wYearMth = ck.wYearMth
	LEFT JOIN cteRollEasyBet AS creb ON creb.wAgentCodeIn = ck.wAgentCodeIn
							 AND creb.wCageCodeIn = ck.wCageCodeIn
							 AND creb.wCompNo = ck.wCompNo
							 AND creb.wCurrCode = ck.wCurrCode
							 AND creb.wDate = ck.wDate
							 AND creb.wYearMth = ck.wYearMth
    LEFT JOIN cteWinLossAPlay cwla ON cwla.wAgentCodeIn = ck.wAgentCodeIn
							   AND cwla.wCageCodeIn = ck.wCageCodeIn
							   AND cwla.wCompNo = ck.wCompNo
							   AND cwla.wCurrCode = ck.wCurrCode
							   AND cwla.wDate = ck.wDate
							   AND cwla.wYearMth = ck.wYearMth
    LEFT JOIN cteWinLossBPlay cwlb ON cwlb.wAgentCodeIn = ck.wAgentCodeIn
							   AND cwlb.wCageCodeIn = ck.wCageCodeIn
							   AND cwlb.wCompNo = ck.wCompNo
							   AND cwlb.wCurrCode = ck.wCurrCode
							   AND cwlb.wDate = ck.wDate
							   AND cwlb.wYearMth = ck.wYearMth
    LEFT JOIN cteForeignTran AS cft ON ck.wDate = cft.wDate
							    AND ck.wAgentCodeIn = cft.wAgentCodeIn
							    AND ck.wCompNo = cft.wCompNo
							    AND ck.wCurrCode = cft.wCurrCode
							    AND ck.wCageCodeIn = cft.wCageCodeIn
							    AND ck.wYearMth = cft.wYearMth
	LEFT JOIN cteWinLossEasyBet AS cwle ON ck.wDate = cwle.wDate
							    AND ck.wAgentCodeIn = cwle.wAgentCodeIn
							    AND ck.wCompNo = cwle.wCompNo
							    AND ck.wCurrCode = cwle.wCurrCode
							    AND ck.wCageCodeIn = cwle.wCageCodeIn
							    AND ck.wYearMth = cwle.wYearMth
	LEFT JOIN cteWinLossECity AS cwlec ON ck.wDate = cwlec.wDate
							    AND ck.wAgentCodeIn = cwlec.wAgentCodeIn
							    AND ck.wCompNo = cwlec.wCompNo
							    AND ck.wCurrCode = cwlec.wCurrCode
							    AND ck.wCageCodeIn = cwlec.wCageCodeIn
							    AND ck.wYearMth = cwlec.wYearMth
	LEFT JOIN cteRollECityEasyBet AS crecec ON ck.wDate = crecec.wDate
							    AND ck.wAgentCodeIn = crecec.wAgentCodeIn
							    AND ck.wCompNo = crecec.wCompNo
							    AND ck.wCurrCode = crecec.wCurrCode
							    AND ck.wCageCodeIn = crecec.wCageCodeIn
							    AND ck.wYearMth = crecec.wYearMth
	;
    SELECT
	   mabrd.wDate,
	   mabrd.wAgentCodeIn,
	   mabrd.wCompNo,
	   mabrd.wCageCodeIn,
	   mabrd.wCurrCode,
	   mabrd.wYearMth,
	   mabrd.wRollingAPlay,
	   mabrd.wRollingAPlayHKD,
	   mabrd.wRollingKeyAPlay,
	   mabrd.wRollingKeyAPlayHKD,
	   mabrd.wRollingClosedAPlay,
	   mabrd.wRollingClosedAPlayHKD,
	   mabrd.wTelAPlay,
	   mabrd.wTelAPlayHKD,
	   mabrd.wTelAPlay_WithoutInstant,
	   mabrd.wTelAPlayHKD_WithoutInstant,
	   mabrd.wRollingInstantSettledAPlay,
	   mabrd.wRollingInstantSettledAPlayHKD,
	   mabrd.wRollingAPlayTypeC,
	   mabrd.wRollingAPlayTypeS,
	   mabrd.wRollingAPlayTypeI,
	   mabrd.wRollingAPlayTypeCI,
	   mabrd.wRollingAPlayTypeMI,
	   mabrd.wRollingAPlayTypeCHKD,
	   mabrd.wRollingAPlayTypeSHKD,
	   mabrd.wRollingAPlayTypeIHKD,
	   mabrd.wRollingAPlayTypeCIHKD,
	   mabrd.wRollingAPlayTypeMIHKD,
	   mabrd.wRollingBPlay,
	   mabrd.wRollingBPlayHKD,
	   mabrd.wRollingKeyBPlay,
	   mabrd.wRollingKeyBPlayHKD,
	   mabrd.wRollingClosedBPlay,
	   mabrd.wRollingClosedBPlayHKD,
	   mabrd.wTelBPlay,
	   mabrd.wTelBPlayHKD,
	   mabrd.wTelBPlay_WithoutInstant,
	   mabrd.wTelBPlayHKD_WithoutInstant,
	   mabrd.wRollingInstantSettledBPlay,
	   mabrd.wRollingInstantSettledBPlayHKD,
	   mabrd.wRollingBPlayTypeC,
	   mabrd.wRollingBPlayTypeS,
	   mabrd.wRollingBPlayTypeI,
	   mabrd.wRollingBPlayTypeCI,
	   mabrd.wRollingBPlayTypeMI,
	   mabrd.wRollingBPlayTypeCHKD,
	   mabrd.wRollingBPlayTypeSHKD,
	   mabrd.wRollingBPlayTypeIHKD,
	   mabrd.wRollingBPlayTypeCIHKD,
	   mabrd.wRollingBPlayTypeMIHKD,
	   mabrd.wForeignTran,
	   mabrd.wForeignTranHKD,
	   mabrd.wWinLossAPlay,
	   mabrd.wWinLossAPlayHKD,
	   mabrd.wWinLossTelAPlay,
	   mabrd.wWinLossTelAPlayHKD,
	   mabrd.wWinLossBPlay,
	   mabrd.wWinLossBPlayHKD,
	   mabrd.wWinLossTelBPlay,
	   mabrd.wWinLossTelBPlayHKD,
	   mabrd.wWinLossForeign,
	   mabrd.wWinLossForeignHKD,
	   mabrd.wRollingAPlay_WithoutInstant,
	   mabrd.wRollingAPlayHKD_WithoutInstant,
       mabrd.wRollingAPlayTypeC_WithoutInstant,
	   mabrd.wRollingAPlayTypeS_WithoutInstant,
	   mabrd.wRollingAPlayTypeI_WithoutInstant,
	   mabrd.wRollingAPlayTypeCI_WithoutInstant,
	   mabrd.wRollingAPlayTypeMI_WithoutInstant,
	   mabrd.wRollingAPlayTypeCHKD_WithoutInstant,
	   mabrd.wRollingAPlayTypeSHKD_WithoutInstant,
	   mabrd.wRollingAPlayTypeIHKD_WithoutInstant,
	   mabrd.wRollingAPlayTypeCIHKD_WithoutInstant,
	   mabrd.wRollingAPlayTypeMIHKD_WithoutInstant,
       mabrd.wRollingBPlay_WithoutInstant,
	   mabrd.wRollingBPlayHKD_WithoutInstant,
       mabrd.wRollingBPlayTypeC_WithoutInstant,
	   mabrd.wRollingBPlayTypeS_WithoutInstant,
	   mabrd.wRollingBPlayTypeI_WithoutInstant,
	   mabrd.wRollingBPlayTypeCI_WithoutInstant,
	   mabrd.wRollingBPlayTypeMI_WithoutInstant,
	   mabrd.wRollingBPlayTypeCHKD_WithoutInstant,
	   mabrd.wRollingBPlayTypeSHKD_WithoutInstant,
	   mabrd.wRollingBPlayTypeIHKD_WithoutInstant,
	   mabrd.wRollingBPlayTypeCIHKD_WithoutInstant,
	   mabrd.wRollingBPlayTypeMIHKD_WithoutInstant,
       mabrd.wEasyBetAPlay,
	   mabrd.wEasyBetAPlayHKD,
       mabrd.wEasyBetBPlay,
	   mabrd.wEasyBetBPlayHKD,
	   mabrd.wEasyBetSettledAPlay,
	   mabrd.wEasyBetSettledAPlayHKD,
       mabrd.wEasyBetSettledBPlay,
	   mabrd.wEasyBetSettledBPlayHKD,
	   mabrd.wEasyBetSettledAPlay_WithoutInstant,
	   mabrd.wEasyBetSettledAPlayHKD_WithoutInstant,
       mabrd.wEasyBetSettledBPlay_WithoutInstant,
	   mabrd.wEasyBetSettledBPlayHKD_WithoutInstant,
	   mabrd.wRollingSecretPlay,
	   mabrd.wRollingSecretPlayHKD,
	   mabrd.wProgramRollingAPlay,
	   mabrd.wProgramRollingAPlayHKD,
	   mabrd.wProgramRollingBPlay,
	   mabrd.wProgramRollingBPlayHKD,
	   mabrd.wWinLossProgramAPlay,
	   mabrd.wWinLossProgramAPlayHKD,
       --hiddenPlay
       mabrd.wRollingHiddenPlay,
       mabrd.wRollingHiddenPlayHKD,
       mabrd.wRollingAPlay_HiddenPlay,
       mabrd.wRollingAPlayHKD_HiddenPlay,
       mabrd.wRollingKeyAPlay_HiddenPlay,
       mabrd.wRollingKeyAPlayHKD_HiddenPlay,
       mabrd.wRollingClosedAPlay_HiddenPlay,
       mabrd.wRollingClosedAPlayHKD_HiddenPlay,
       mabrd.wRollingInstantSettledAPlay_HiddenPlay,
       mabrd.wRollingInstantSettledAPlayHKD_HiddenPlay,
       --mabrd.wRollingEasyBetSettledAPlay_HiddenPlay,
       --mabrd.wRollingEasyBetSettledAPlayHKD_HiddenPlay,
       --mabrd.wRollingEasyBetSettledBPlay_HiddenPlay,
       --mabrd.wRollingEasyBetSettledBPlayHKD_HiddenPlay,
       --mabrd.wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay,
       --mabrd.wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay,
       --mabrd.wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay,
       --mabrd.wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay,
       --mabrd.wRollingBPlay_HiddenPlay,
       --mabrd.wRollingBPlayHKD_HiddenPlay,
       --mabrd.wRollingKeyBPlay_HiddenPlay,
       --mabrd.wRollingKeyBPlayHKD_HiddenPlay,
       --mabrd.wRollingClosedBPlay_HiddenPlay,
       --mabrd.wRollingClosedBPlayHKD_HiddenPlay,
       mabrd.wRollingInstantSettledBPlay_HiddenPlay,
       mabrd.wRollingInstantSettledBPlayHKD_HiddenPlay,
       mabrd.wRollingAPlay_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeC_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeS_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeI_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeCI_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeMI_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlay_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeC_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeS_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeI_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeCI_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeMI_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay,
       mabrd.wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay,
       mabrd.wProgramRollingAPlay_HiddenPlay,
       mabrd.wProgramRollingAPlayHKD_HiddenPlay,
       mabrd.wProgramRollingBPlay_HiddenPlay,
       mabrd.wProgramRollingBPlayHKD_HiddenPlay,
       mabrd.wWinLoss_HiddenPlay,
       mabrd.wWinLossHKD_HiddenPlay,
       mabrd.wWinLossProgram_HiddenPlay,
       mabrd.wWinLossProgramHKD_HiddenPlay
    INTO #sOldRecord
    FROM dbo.mAgentBalRollingDay AS mabrd WITH (NOLOCK)
    WHERE (   @pAgentCodeIn = ''
		    OR mabrd.wAgentCodeIn = @pAgentCodeIn
		)
		AND ((   ISNULL(@pFmDate, '') = ''
			    OR mabrd.wDate >= @pFmDate
			)
			AND (   ISNULL(@pToDate, '') = ''
				   OR mabrd.wDate <= @pToDate
			)
		    )
		AND (   @pCompNo = 0
			   OR mabrd.wCompNo = @pCompNo
		    )
		AND (   @pCageCodeIn = ''
			   OR mabrd.wCageCodeIn = @pCageCodeIn
		    );

    SELECT *
    INTO #sToDo
    FROM
    (   SELECT
		  'NEW' AS wStatus,
		  *
	   FROM (SELECT * FROM #sAgentBalRollingDay AS sabrd EXCEPT SELECT * FROM #sOldRecord AS sor) AS T1
	   UNION ALL
	   SELECT
		  'OLD' AS wStatus,
		  *
	   FROM (SELECT * FROM #sOldRecord AS sor EXCEPT SELECT * FROM #sAgentBalRollingDay AS sabrd) AS T2
    ) AS Preview;

    IF @pPreview = 'Y'
    BEGIN
	   SELECT *
	   FROM #sToDo AS std
	   ORDER BY std.wDate,
			  std.wAgentCodeIn,
			  std.wCompNo,
			  std.wCageCodeIn,
			  std.wCurrCode,
			  std.wStatus;
    END;

    IF @pUpdate = 'Y'
    BEGIN
	   DECLARE @sNow DATETIME2;
	   SET @sNow = dbo.fnUTC8Now();

	   DELETE abrd
	   FROM dbo.mAgentBalRollingDay AS abrd WITH (NOLOCK)
	   INNER JOIN #sToDo AS std ON std.wAgentCodeIn = abrd.wAgentCodeIn
							 AND std.wCageCodeIn = abrd.wCageCodeIn
							 AND std.wCompNo = abrd.wCompNo
							 AND std.wCurrCode = abrd.wCurrCode
							 AND std.wDate = abrd.wDate
							 AND std.wYearMth = abrd.wYearMth
							 AND std.wStatus = 'OLD';

	   INSERT INTO dbo.mAgentBalRollingDay (   wDate,
									   wAgentCodeIn,
									   wCompNo,
									   wCageCodeIn,
									   wCurrCode,
									   wYearMth,
									   wRollingAPlay,
									   wRollingAPlayHKD,
									   wRollingKeyAPlay,
									   wRollingKeyAPlayHKD,
									   wRollingClosedAPlay,
									   wRollingClosedAPlayHKD,
									   wTelAPlay,
									   wTelAPlayHKD,
									   wTelAPlay_WithoutInstant,
									   wTelAPlayHKD_WithoutInstant,
									   wRollingInstantSettledAPlay,
									   wRollingInstantSettledAPlayHKD,
									   wRollingAPlayTypeC,
									   wRollingAPlayTypeS,
									   wRollingAPlayTypeI,
									   wRollingAPlayTypeCI,
									   wRollingAPlayTypeMI,
									   wRollingAPlayTypeCHKD,
									   wRollingAPlayTypeSHKD,
									   wRollingAPlayTypeIHKD,
									   wRollingAPlayTypeCIHKD,
									   wRollingAPlayTypeMIHKD,
									   wRollingBPlay,
									   wRollingBPlayHKD,
									   wRollingKeyBPlay,
									   wRollingKeyBPlayHKD,
									   wRollingClosedBPlay,
									   wRollingClosedBPlayHKD,
									   wTelBPlay,
									   wTelBPlayHKD,
									   wTelBPlay_WithoutInstant,
									   wTelBPlayHKD_WithoutInstant,
									   wRollingInstantSettledBPlay,
									   wRollingInstantSettledBPlayHKD,
									   wRollingBPlayTypeC,
									   wRollingBPlayTypeS,
									   wRollingBPlayTypeI,
									   wRollingBPlayTypeCI,
									   wRollingBPlayTypeMI,
									   wRollingBPlayTypeCHKD,
									   wRollingBPlayTypeSHKD,
									   wRollingBPlayTypeIHKD,
									   wRollingBPlayTypeCIHKD,
									   wRollingBPlayTypeMIHKD,
									   wForeignTran,
									   wForeignTranHKD,
									   wWinLossAPlay,
									   wWinLossAPlayHKD,
									   wWinLossTelAPlay,
									   wWinLossTelAPlayHKD,
									   wWinLossBPlay,
									   wWinLossBPlayHKD,
									   wWinLossTelBPlay,
									   wWinLossTelBPlayHKD,
									   wWinLossForeign,
									   wWinLossForeignHKD,
									   wUpdDt,
									   wRollingAPlay_WithoutInstant,
									   wRollingAPlayHKD_WithoutInstant,
									   wRollingAPlayTypeC_WithoutInstant,
									   wRollingAPlayTypeS_WithoutInstant,
									   wRollingAPlayTypeI_WithoutInstant,
									   wRollingAPlayTypeCI_WithoutInstant,
									   wRollingAPlayTypeMI_WithoutInstant,
									   wRollingAPlayTypeCHKD_WithoutInstant,
									   wRollingAPlayTypeSHKD_WithoutInstant,
									   wRollingAPlayTypeIHKD_WithoutInstant,
									   wRollingAPlayTypeCIHKD_WithoutInstant,
									   wRollingAPlayTypeMIHKD_WithoutInstant,
									   wRollingBPlay_WithoutInstant,
									   wRollingBPlayHKD_WithoutInstant,
									   wRollingBPlayTypeC_WithoutInstant,
									   wRollingBPlayTypeS_WithoutInstant,
									   wRollingBPlayTypeI_WithoutInstant,
									   wRollingBPlayTypeCI_WithoutInstant,
									   wRollingBPlayTypeMI_WithoutInstant,
									   wRollingBPlayTypeCHKD_WithoutInstant,
									   wRollingBPlayTypeSHKD_WithoutInstant,
									   wRollingBPlayTypeIHKD_WithoutInstant,
									   wRollingBPlayTypeCIHKD_WithoutInstant,
									   wRollingBPlayTypeMIHKD_WithoutInstant,
                                       wEasyBetAPlay,
									   wEasyBetAPlayHKD,
                                       wEasyBetBPlay,
									   wEasyBetBPlayHKD,
									   wEasyBetSettledAPlay,
									   wEasyBetSettledAPlayHKD,
                                       wEasyBetSettledBPlay,
									   wEasyBetSettledBPlayHKD,
									   wEasyBetSettledAPlay_WithoutInstant,
									   wEasyBetSettledAPlayHKD_WithoutInstant,
                                       wEasyBetSettledBPlay_WithoutInstant,
									   wEasyBetSettledBPlayHKD_WithoutInstant,
									   wRollingSecretPlay,
									   wRollingSecretPlayHKD,
									   wProgramRollingAPlay,
									   wProgramRollingAPlayHKD,
									   wProgramRollingBPlay,
									   wProgramRollingBPlayHKD,
									   wWinLossProgramAPlay,
									   wWinLossProgramAPlayHKD,
                                       --hiddenPlay
                                       wRollingHiddenPlay,
                                       wRollingHiddenPlayHKD,
                                       wRollingAPlay_HiddenPlay,
                                       wRollingAPlayHKD_HiddenPlay,
                                       wRollingKeyAPlay_HiddenPlay,
                                       wRollingKeyAPlayHKD_HiddenPlay,
                                       wRollingClosedAPlay_HiddenPlay,
                                       wRollingClosedAPlayHKD_HiddenPlay,
                                       wRollingInstantSettledAPlay_HiddenPlay,
                                       wRollingInstantSettledAPlayHKD_HiddenPlay,
                                       --wRollingEasyBetSettledAPlay_HiddenPlay,
                                       --wRollingEasyBetSettledAPlayHKD_HiddenPlay,
                                       --wRollingEasyBetSettledBPlay_HiddenPlay,
                                       --wRollingEasyBetSettledBPlayHKD_HiddenPlay,
                                       --wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay,
                                       --wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay,
                                       --wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay,
                                       --wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay,
                                       --wRollingBPlay_HiddenPlay,
                                       --wRollingBPlayHKD_HiddenPlay,
                                       --wRollingKeyBPlay_HiddenPlay,
                                       --wRollingKeyBPlayHKD_HiddenPlay,
                                       --wRollingClosedBPlay_HiddenPlay,
                                       --wRollingClosedBPlayHKD_HiddenPlay,
                                       wRollingInstantSettledBPlay_HiddenPlay,
                                       wRollingInstantSettledBPlayHKD_HiddenPlay,
                                       wRollingAPlay_WithoutInstant_HiddenPlay,
                                       wRollingAPlayHKD_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeC_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeS_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeI_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeCI_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeMI_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay,
                                       wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlay_WithoutInstant_HiddenPlay,
                                       wRollingBPlayHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeC_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeS_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeI_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeCI_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeMI_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay,
                                       wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay,
                                       wProgramRollingAPlay_HiddenPlay,
                                       wProgramRollingAPlayHKD_HiddenPlay,
                                       wProgramRollingBPlay_HiddenPlay,
                                       wProgramRollingBPlayHKD_HiddenPlay,
                                       wWinLoss_HiddenPlay,
                                       wWinLossHKD_HiddenPlay,
                                       wWinLossProgram_HiddenPlay,
                                       wWinLossProgramHKD_HiddenPlay
								    )
	   SELECT
		  sabrd.wDate,
		  sabrd.wAgentCodeIn,
		  sabrd.wCompNo,
		  sabrd.wCageCodeIn,
		  sabrd.wCurrCode,
		  sabrd.wYearMth,
		  sabrd.wRollingAPlay,
		  sabrd.wRollingAPlayHKD,
		  sabrd.wRollingKeyAPlay,
		  sabrd.wRollingKeyAPlayHKD,
		  sabrd.wRollingClosedAPlay,
		  sabrd.wRollingClosedAPlayHKD,
		  sabrd.wTelAPlay,
		  sabrd.wTelAPlayHKD,
		  sabrd.wTelAPlay_WithoutInstant,
		  sabrd.wTelAPlayHKD_WithoutInstant,
		  sabrd.wRollingInstantSettledAPlay,
		  sabrd.wRollingInstantSettledAPlayHKD,
		  sabrd.wRollingAPlayTypeC,
		  sabrd.wRollingAPlayTypeS,
		  sabrd.wRollingAPlayTypeI,
		  sabrd.wRollingAPlayTypeCI,
		  sabrd.wRollingAPlayTypeMI,
		  sabrd.wRollingAPlayTypeCHKD,
		  sabrd.wRollingAPlayTypeSHKD,
		  sabrd.wRollingAPlayTypeIHKD,
		  sabrd.wRollingAPlayTypeCIHKD,
		  sabrd.wRollingAPlayTypeMIHKD,
		  sabrd.wRollingBPlay,
		  sabrd.wRollingBPlayHKD,
		  sabrd.wRollingKeyBPlay,
		  sabrd.wRollingKeyBPlayHKD,
		  sabrd.wRollingClosedBPlay,
		  sabrd.wRollingClosedBPlayHKD,
		  sabrd.wTelBPlay,
		  sabrd.wTelBPlayHKD,
		  sabrd.wTelBPlay_WithoutInstant,
		  sabrd.wTelBPlayHKD_WithoutInstant,
		  sabrd.wRollingInstantSettledBPlay,
		  sabrd.wRollingInstantSettledBPlayHKD,
		  sabrd.wRollingBPlayTypeC,
		  sabrd.wRollingBPlayTypeS,
		  sabrd.wRollingBPlayTypeI,
		  sabrd.wRollingBPlayTypeCI,
		  sabrd.wRollingBPlayTypeMI,
		  sabrd.wRollingBPlayTypeCHKD,
		  sabrd.wRollingBPlayTypeSHKD,
		  sabrd.wRollingBPlayTypeIHKD,
		  sabrd.wRollingBPlayTypeCIHKD,
		  sabrd.wRollingBPlayTypeMIHKD,
		  sabrd.wForeignTran,
		  sabrd.wForeignTranHKD,
		  sabrd.wWinLossAPlay,
		  sabrd.wWinLossAPlayHKD,
		  sabrd.wWinLossTelAPlay,
		  sabrd.wWinLossTelAPlayHKD,
		  sabrd.wWinLossBPlay,
		  sabrd.wWinLossBPlayHKD,
		  sabrd.wWinLossTelBPlay,
		  sabrd.wWinLossTelBPlayHKD,
		  sabrd.wWinLossForeign,
		  sabrd.wWinLossForeignHKD,
		  @sNow,
		  sabrd.wRollingAPlay_WithoutInstant,
		  sabrd.wRollingAPlayHKD_WithoutInstant,
		  sabrd.wRollingAPlayTypeC_WithoutInstant,
		  sabrd.wRollingAPlayTypeS_WithoutInstant,
		  sabrd.wRollingAPlayTypeI_WithoutInstant,
		  sabrd.wRollingAPlayTypeCI_WithoutInstant,
		  sabrd.wRollingAPlayTypeMI_WithoutInstant,
		  sabrd.wRollingAPlayTypeCHKD_WithoutInstant,
		  sabrd.wRollingAPlayTypeSHKD_WithoutInstant,
		  sabrd.wRollingAPlayTypeIHKD_WithoutInstant,
		  sabrd.wRollingAPlayTypeCIHKD_WithoutInstant,
		  sabrd.wRollingAPlayTypeMIHKD_WithoutInstant,
		  sabrd.wRollingBPlay_WithoutInstant,
		  sabrd.wRollingBPlayHKD_WithoutInstant,
		  sabrd.wRollingBPlayTypeC_WithoutInstant,
		  sabrd.wRollingBPlayTypeS_WithoutInstant,
		  sabrd.wRollingBPlayTypeI_WithoutInstant,
		  sabrd.wRollingBPlayTypeCI_WithoutInstant,
		  sabrd.wRollingBPlayTypeMI_WithoutInstant,
		  sabrd.wRollingBPlayTypeCHKD_WithoutInstant,
		  sabrd.wRollingBPlayTypeSHKD_WithoutInstant,
		  sabrd.wRollingBPlayTypeIHKD_WithoutInstant,
		  sabrd.wRollingBPlayTypeCIHKD_WithoutInstant,
		  sabrd.wRollingBPlayTypeMIHKD_WithoutInstant,
		  sabrd.wEasyBetAPlay,
		  sabrd.wEasyBetAPlayHKD,
		  sabrd.wEasyBetBPlay,
		  sabrd.wEasyBetBPlayHKD,
		  sabrd.wEasyBetSettledAPlay,
		  sabrd.wEasyBetSettledAPlayHKD,
		  sabrd.wEasyBetSettledBPlay,
		  sabrd.wEasyBetSettledBPlayHKD,
		  sabrd.wEasyBetSettledAPlay_WithoutInstant,
		  sabrd.wEasyBetSettledAPlayHKD_WithoutInstant,
		  sabrd.wEasyBetSettledBPlay_WithoutInstant,
		  sabrd.wEasyBetSettledBPlayHKD_WithoutInstant,
		  sabrd.wRollingSecretPlay,
		  sabrd.wRollingSecretPlayHKD,
		  sabrd.wProgramRollingAPlay,
		  sabrd.wProgramRollingAPlayHKD,
		  sabrd.wProgramRollingBPlay,
		  sabrd.wProgramRollingBPlayHKD,
		  sabrd.wWinLossProgramAPlay,
		  sabrd.wWinLossProgramAPlayHKD,
		  --hiddenPlay
          sabrd.wRollingHiddenPlay,
          sabrd.wRollingHiddenPlayHKD,
          sabrd.wRollingAPlay_HiddenPlay,
          sabrd.wRollingAPlayHKD_HiddenPlay,
          sabrd.wRollingKeyAPlay_HiddenPlay,
          sabrd.wRollingKeyAPlayHKD_HiddenPlay,
          sabrd.wRollingClosedAPlay_HiddenPlay,
          sabrd.wRollingClosedAPlayHKD_HiddenPlay,
          sabrd.wRollingInstantSettledAPlay_HiddenPlay,
          sabrd.wRollingInstantSettledAPlayHKD_HiddenPlay,
          --sabrd.wRollingEasyBetSettledAPlay_HiddenPlay,
          --sabrd.wRollingEasyBetSettledAPlayHKD_HiddenPlay,
          --sabrd.wRollingEasyBetSettledBPlay_HiddenPlay,
          --sabrd.wRollingEasyBetSettledBPlayHKD_HiddenPlay,
          --sabrd.wRollingEasyBetSettledAPlay_WithoutInstant_HiddenPlay,
          --sabrd.wRollingEasyBetSettledAPlayHKD_WithoutInstant_HiddenPlay,
          --sabrd.wRollingEasyBetSettledBPlay_WithoutInstant_HiddenPlay,
          --sabrd.wRollingEasyBetSettledBPlayHKD_WithoutInstant_HiddenPlay,
          --sabrd.wRollingBPlay_HiddenPlay,
          --sabrd.wRollingBPlayHKD_HiddenPlay,
          --sabrd.wRollingKeyBPlay_HiddenPlay,
          --sabrd.wRollingKeyBPlayHKD_HiddenPlay,
          --sabrd.wRollingClosedBPlay_HiddenPlay,
          --sabrd.wRollingClosedBPlayHKD_HiddenPlay,
          sabrd.wRollingInstantSettledBPlay_HiddenPlay,
          sabrd.wRollingInstantSettledBPlayHKD_HiddenPlay,
          sabrd.wRollingAPlay_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeC_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeS_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeI_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeCI_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeMI_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeCHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeSHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeIHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeCIHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingAPlayTypeMIHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlay_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeC_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeS_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeI_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeCI_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeMI_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeCHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeSHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeIHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeCIHKD_WithoutInstant_HiddenPlay,
          sabrd.wRollingBPlayTypeMIHKD_WithoutInstant_HiddenPlay,
          sabrd.wProgramRollingAPlay_HiddenPlay,
          sabrd.wProgramRollingAPlayHKD_HiddenPlay,
          sabrd.wProgramRollingBPlay_HiddenPlay,
          sabrd.wProgramRollingBPlayHKD_HiddenPlay,
          sabrd.wWinLoss_HiddenPlay,
          sabrd.wWinLossHKD_HiddenPlay,
          sabrd.wWinLossProgram_HiddenPlay,
          sabrd.wWinLossProgramHKD_HiddenPlay
	   FROM #sToDo AS sabrd
	   WHERE sabrd.wStatus = 'NEW';

	    IF (  @pFmDate IS NOT NULL
			 AND @pToDate IS NOT NULL
		)
		BEGIN
			Declare @sFYearMth VARCHAR(6); 
			Declare @sTYearMth VARCHAR(6);
			Select TOP 1 @sFYearMth = wYear + wMonth from dbo.mSettlePeriod msp where @pFmDate BETWEEN msp.wStartDate AND msp.wEndDate AND msp.wCompNo = @pCompNo
			Select TOP 1 @sTYearMth = wYear + wMonth from dbo.mSettlePeriod msp where @pToDate BETWEEN msp.wStartDate AND msp.wEndDate AND msp.wCompNo = @pCompNo

			EXEC util.RecalAgentBalRollingMonth @pAgentCodeIn, @sFYearMth, @sTYearMth, @pCompNo, @pCageCodeIn, 'N', 'Y'
		END
		ELSE BEGIN
			EXEC util.RecalAgentBalRollingMonth @pAgentCodeIn, '', '', @pCompNo, @pCageCodeIn, 'N', 'Y'
		END

		--2019-12-11 OP#34846, Call 會籍升降級
		IF ISNULL(@pCallAccountTypeJson,'') <> '' BEGIN
		     DECLARE @pErrCode INT = 0,
                     @pErrMsg NVARCHAR(200), 
		             @vXML XML = (
						SELECT @pCompNo AS wCompNo,
							'DEFAULT' AS wProcsType,
							'spa.ImmediatelyAgentAccountTypeUpDownV4' AS wSpName,
							@pCallAccountTypeJson AS wSpParam,
							1000000000 AS wUpdBy
						FOR XML RAW('Record'),
							ROOT('DataSet')
						)

				EXEC [spa].[SetQueProcs] 'DEFAULT',
					@vXML,
					@pErrCode OUTPUT,
					@pErrMsg OUTPUT

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END	
		END
    END;

	IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
		DROP TABLE #tmpRollTran;
	IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
		DROP TABLE #tmpShowYear;
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate;

	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
	   DROP TABLE #TelebetTranAPlayBEX

	IF OBJECT_ID('tempdb..#sTelebetSessionBPlay') IS NOT NULL
		DROP TABLE #sTelebetSessionBPlay;

    IF OBJECT_ID('tempdb..#tmpRollTranDtl') IS NOT NULL
	   DROP TABLE #tmpRollTranDtl;

    IF OBJECT_ID('tempdb..#sAgentBalRollingDay') IS NOT NULL
	   DROP TABLE #sAgentBalRollingDay;

    IF OBJECT_ID('tempdb..#sOldRecord') IS NOT NULL
	   DROP TABLE #sOldRecord;

    IF OBJECT_ID('tempdb..#sToDo') IS NOT NULL
	   DROP TABLE #sToDo;

	IF OBJECT_ID('tempdb..#sPitTranWinLoss') IS NOT NULL
	   DROP TABLE #sPitTranWinLoss
END;







GO
