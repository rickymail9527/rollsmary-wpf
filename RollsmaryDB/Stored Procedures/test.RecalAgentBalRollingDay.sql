SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[RecalAgentBalRollingDay] (
    --EXEC util.RecalAgentBalRollingDay '2100043168', '2017-11-10', '2017-11-10', 0, '', 'Y', 'N'
    @pAgentCodeIn VARCHAR(14) = '',
    @pFmDate	   DATE		= NULL,
    @pToDate	   DATE		= NULL,
    @pCompNo	   INT		= 0,
    @pCageCodeIn  VARCHAR(14) = '',
    @pPreview	   VARCHAR	= 'Y',
    @pUpdate	   VARCHAR	= 'N'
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
				@sUseArchTelebetTranInfo_EasyBet VARCHAR(1);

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
		wRollingInstantSettledAPlay    NUMERIC(22, 4) NOT NULL,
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
		wEasyBetBPlayHKD      NUMERIC(22, 4) NOT NULL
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
	   r.wIsSCGunner, r.wPointSettleType, r.wTableCheckOutAmt, r.wTips, r.wWinLoss, r.wGuid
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
	SELECT 0 AS RowID, @pFmDate AS dt
	UNION ALL
	SELECT s.RowID + 1, DATEADD(MM, 1, s.dt)
	FROM cteDateRange s
	WHERE DATEADD(MM, 1, s.dt) <= @pToDate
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
	
	;WITH cteAllRollTran AS
    (
	   SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode FROM dbo.eRollTran AS ert WITH (NOLOCK)
	   UNION ALL
	   SELECT wShowType, wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode FROM arch.vwRollTran AS vrt WITH (NOLOCK)
    ),
    cteAllRollTranDtlRatio AS (
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   UNION ALL
	   SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
    ),
    cteAllForeignTranDtl AS (
	   SELECT wAgentCodeIn, wDate, wCompNo, wCageCodeIn, wRolling, wWinLoss, wGameSite, wPeriodCodeIn, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurrCode FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wDate, wCompNo, wCageCodeIn, wRolling, wWinLoss, wGameSite, wPeriodCodeIn, wStatusForeign, wCustCurrCode, wCapitalFxRate, wCapitalFxRateDiv, wCapitalCurrCode FROM arch.vwForeignTranDtl AS vftd WITH (NOLOCK)
    ),
    cteAllCustWinLossTran AS (
	   SELECT wDate, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wFxRate, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT wDate, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wFxRate, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
    cteAllPlaceShift AS (
	   SELECT wCompNo, wCageCodeIn, wDate FROM dbo.ePlaceShift AS eps WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wDate FROM arch.vwPlaceShift AS vps WITH (NOLOCK) WHERE @sUseArchPlaceShift = 'Y'
    ),
    cteAllBPlayTran AS (
	   SELECT wDate, wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wWinLoss, wTelbSessionID, wPeriodCodeIn, wStatus, ISNULL(wIsSecretPlay, 'N') AS wIsSecretPlay FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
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
		  wRollingAPlayTypeC = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeS = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeCI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeMI = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END), 0),
		  wRollingAPlayTypeCHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeSHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeCIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingAPlayTypeMIHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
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
		  wRollingAPlayTypeC_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeS_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeCI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeMI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingAPlayTypeCHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeSHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeCIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingAPlayTypeMIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeC_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeS_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeCI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeMI_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio) ELSE 0 END), 0),
		  wRollingBPlayTypeCHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'C' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeSHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'S' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'I' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeCIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'CI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingBPlayTypeMIHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') AND ertdr.wRollTypeCode = 'MI' THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, ertdr.wRollRatio * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0)
	   FROM #tmpRollTranDtl AS rtdI
	   INNER JOIN cteAllRollTranDtlRatio AS ertdr WITH (NOLOCK) ON rtdI.RowID = ertdr.wReferRID
	   INNER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON rtdI.wTranNo = rt.wTranNo
	   --WHERE (@pCompNo = 0 OR rtdI.wCompNo = @pCompNo) AND (@pCageCodeIn = '' OR rtdI.wCageCodeIn = @pCageCodeIn)
	   GROUP BY rtdI.wAgentCodeIn,
			  rtdI.wDate,
			  rtdI.wCompNo,
			  rt.wCurrCode,
			  rtdI.wCageCodeIn,
			  rtdI.wYear + rtdI.wMonth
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
		  wForeignTranHKD = SUM(eftd.wRolling * ISNULL(mcp.wFxRateDivide, eftd.wCapitalFxRateDiv)),
		  wWinLoss = SUM(eftd.wWinLoss),
		  wWinLossHKD = SUM(eftd.wWinLoss * ISNULL(mcp.wFxRateDivide, eftd.wCapitalFxRateDiv))
	   FROM cteAllForeignTranDtl AS eftd WITH (NOLOCK)
	   INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK) ON eftd.wGameSite = mfgs.wGameSiteCode
	   INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
	   LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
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
		  wRollingAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingKeyAPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingKeyAPlayHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingClosedAPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingClosedAPlayHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  --wTelAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  --wTelAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wTelAPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END), 0),
		  wTelAPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('', 'BX') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingInstantSettledAPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledAPlayHKD = ISNULL(SUM(   CASE
												    WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
													    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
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
		  wRollingBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingKeyBPlay = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingKeyBPlayHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wRollingClosedBPlay = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingClosedBPlayHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  --wTelBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  --wTelBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
		  wTelBPlay = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling) ELSE 0 END), 0),
		  wTelBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rt.wTelbSessionID, '') <> '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG') THEN IIF(mctl.wSessionID IS NULL, 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
		  wRollingInstantSettledBPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling ELSE 0 END), 0),
		  wRollingInstantSettledBPlayHKD = ISNULL(SUM(   CASE
												    WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != ''
													    AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip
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
		  wRollingAPlay_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling) ELSE 0 END), 0),
		  wRollingAPlayHKD_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'E') THEN IIF(ISNULL(rtdI.wSettleInstantTranNo, '') <> '', 0, rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip) ELSE 0 END), 0),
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
		  wRollingBPlayTypeMIHKD_WithoutInstant = ISNULL(MAX(crtdr.wRollingBPlayTypeMIHKD_WithoutInstant), 0)
	   FROM #tmpRollTranDtl AS rtdI
	   INNER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON rtdI.wTranNo = rt.wTranNo
	   LEFT JOIN cteRollTranDtlRatio AS crtdr ON rtdI.wDate = crtdr.wDate
										AND rtdI.wAgentCodeIn = crtdr.wAgentCodeIn
										AND rtdI.wCompNo = crtdr.wCompNo
										AND rt.wCurrCode = crtdr.wCurrCode
										AND rtdI.wCageCodeIn = crtdr.wCageCodeIn
										AND rtdI.wYear + rtdI.wMonth = crtdr.wYearMth
		--電投
		LEFT JOIN mCustomerTelebetLog mctl ON mctl.wType = 'CUSTLOG'
			AND mctl.wRollingStatus <> 9
			AND mctl.wSessionID = rt.wTelbSessionID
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
	    cteWinLossAPlay AS
    (
	   SELECT
		  ecwlt.wDate,
		  ert.wAgentCodeIn,
		  ecwlt.wCompNo,
		  ecwlt.wCageCodeIn,
		  CASE WHEN ISNULL(ecwlt.wCurrCode, '') = '' THEN 'HKD' ELSE ecwlt.wCurrCode END AS wCurrCode,
		  wYearMth = msp.wYear + msp.wMonth,
		  wWinLoss = SUM(ecwlt.wWinLoss),
		  wWinLossHKD = SUM(ecwlt.wWinLoss * ISNULL(ecwlt.wFxRate, 1)),
		  wWinLossTel = ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' THEN ecwlt.wWinLoss ELSE 0 END), 0),
		  wWinLossTelHKD = ISNULL(SUM(CASE WHEN ISNULL(ert.wTelbSessionID, '') <> '' THEN ecwlt.wWinLoss * ISNULL(ecwlt.wFxRate, 1)ELSE 0 END), 0)
	   FROM cteAllCustWinLossTran AS ecwlt WITH (NOLOCK)
	   INNER JOIN cteAllRollTran AS ert WITH (NOLOCK) ON ert.wTranNo = ecwlt.wRollTranNo
	   INNER JOIN cteAllPlaceShift AS eps WITH (NOLOCK) ON ecwlt.wCompNo = eps.wCompNo
											    AND ecwlt.wCageCodeIn = eps.wCageCodeIn
											    AND eps.wDate = ecwlt.wDate
	   INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK) ON eps.wCompNo = msp.wCompNo
												 AND eps.wCageCodeIn = msp.wCageCodeIn
												 AND eps.wDate
												 BETWEEN msp.wStartDate AND msp.wEndDate
	   WHERE (   @pAgentCodeIn = ''
			   OR ert.wAgentCodeIn = @pAgentCodeIn
		    )
		    AND (	  @pCompNo = 0
				  OR ecwlt.wCompNo = @pCompNo
			   )
		    AND (	  @pCageCodeIn = ''
				  OR ecwlt.wCageCodeIn = @pCageCodeIn
			   )
		    AND ((   ISNULL(@pFmDate, '') = ''
				   OR ecwlt.wDate >= @pFmDate
			    )
			    AND (	  ISNULL(@pToDate, '') = ''
					  OR ecwlt.wDate <= @pToDate
			    )
			   )
		    AND ISNULL(ert.wShowType, '') IN ('', 'BX', 'E')
	   GROUP BY ert.wAgentCodeIn,
			  ecwlt.wDate,
			  ecwlt.wCompNo,
			  CASE WHEN ISNULL(ecwlt.wCurrCode, '') = '' THEN 'HKD' ELSE ecwlt.wCurrCode END,
			  ecwlt.wCageCodeIn,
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
	   ) AS k
    )
    INSERT INTO #sAgentBalRollingDay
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
	   wWinLossAPlay = ISNULL(cwla.wWinLoss, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSum,0) + ISNULL(cwlb.wWinLoss_BX, 0),
	   wWinLossAPlayHKD = ISNULL(cwla.wWinLossHKD, 0) + ISNULL(cwle.wEasyBetAPlayWinLossSumHKD,0) + ISNULL(cwlb.wWinLossHKD_BX, 0),
	   wWinLossTelAPlay = ISNULL(cwla.wWinLossTel, 0) + ISNULL(cwlb.wWinLossTel_BX, 0),
	   wWinLossTelAPlayHKD = ISNULL(cwla.wWinLossTelHKD, 0) + ISNULL(cwlb.wWinLossTelHKD_BX, 0),
	   wWinLossBPlay = ISNULL(cwlb.wWinLoss, 0) + ISNULL(cwle.wEasyBetBPlayWinLossSum,0),
	   wWinLossBPlayHKD = ISNULL(cwlb.wWinLossHKD, 0) + ISNULL(cwle.wEasyBetBPlayWinLossSumHKD,0),
	   wWinLossTelBPlay = ISNULL(cwlb.wWinLossTel, 0),
	   wWinLossTelBPlayHKD = ISNULL(cwlb.wWinLossTelHKD, 0),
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
	   wEasyBetAPlay = ISNULL(creb.wEasyBetAPlay, 0),
	   wEasyBetAPlayHKD = ISNULL(creb.wEasyBetAPlayHKD, 0),
       wEasyBetBPlay = ISNULL(creb.wEasyBetBPlay, 0),
	   wEasyBetBPlayHKD = ISNULL(creb.wEasyBetBPlayHKD, 0)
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
							    AND ck.wYearMth = cwle.wYearMth;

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
	   mabrd.wEasyBetBPlayHKD
    INTO #sOldRecord
    FROM test.mAgentBalRollingDay AS mabrd WITH (NOLOCK)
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
	   FROM test.mAgentBalRollingDay AS abrd WITH (NOLOCK)
	   INNER JOIN #sToDo AS std ON std.wAgentCodeIn = abrd.wAgentCodeIn
							 AND std.wCageCodeIn = abrd.wCageCodeIn
							 AND std.wCompNo = abrd.wCompNo
							 AND std.wCurrCode = abrd.wCurrCode
							 AND std.wDate = abrd.wDate
							 AND std.wYearMth = abrd.wYearMth
							 AND std.wStatus = 'OLD';

	   INSERT INTO test.mAgentBalRollingDay (   wDate,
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
									   wEasyBetBPlayHKD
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
		  sabrd.wEasyBetBPlayHKD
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

			EXEC test.RecalAgentBalRollingMonth @pAgentCodeIn, @sFYearMth, @sTYearMth, @pCompNo, @pCageCodeIn, 'N', 'Y'
		END
		ELSE BEGIN
			EXEC test.RecalAgentBalRollingMonth @pAgentCodeIn, '', '', @pCompNo, @pCageCodeIn, 'N', 'Y'
		END
    END;

    IF OBJECT_ID('tempdb..#tmpRollTranDtl') IS NOT NULL
	   DROP TABLE #tmpRollTranDtl;

    IF OBJECT_ID('tempdb..#sAgentBalRollingDay') IS NOT NULL
	   DROP TABLE #sAgentBalRollingDay;

    IF OBJECT_ID('tempdb..#sOldRecord') IS NOT NULL
	   DROP TABLE #sOldRecord;

    IF OBJECT_ID('tempdb..#sToDo') IS NOT NULL
	   DROP TABLE #sToDo;
END;







GO
