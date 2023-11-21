SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentAchievementSummary]
(
    @pAgentCodeIn  VARCHAR(14),
    @pShowSubLevel VARCHAR(1),
    @pLocation     VARCHAR(50) = '',
	@pShowTypes VARCHAR(20) = NULL,
	@pMinYearMthDate DATE,
	@pMaxYearMthDate DATE,
	@pAmountTypes VARCHAR(1000) = NULL
)
 
AS
--DECLARE @pAgentCodeIn    VARCHAR(14)   = '1000048718',
--        @pShowSubLevel   VARCHAR(1)    = 'N',
--        @pLocation       VARCHAR(50)   = '',
--        @pShowTypes      VARCHAR(20)   = 'A|B|Y|F',
--        @pMinYearMthDate DATE          = NULL,
--        @pMaxYearMthDate DATE          = NULL,
--        @pAmountTypes    VARCHAR(1000) = 'Rolling|PokerRolling|WinLoss|RollingKey';
BEGIN
    SET NOCOUNT ON;

    IF @@TRANCOUNT = 0
    	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @sResult Table(
    	wShowType nvarchar(1),
    	wYearMth nvarchar(6),
    	wValue	DECIMAL(18,4),
    	wAmountType nvarchar(30)
    );
 --   SELECT * FROM @sResult
	--RETURN
    -----------------------------------------------
    DECLARE @sMinYearMth VARCHAR(6),
            @sMaxYearMth VARCHAR(6),
			@sAmountTypes VARCHAR(1000);

	DECLARE @sLast3Rolling    DECIMAL(18, 4),
			@sLast3RollingKey DECIMAL(18, 4),
			@sLast3WinLoss    DECIMAL(18, 4);

	DECLARE @sLast3DayRolling    DECIMAL(18, 4),
			@sLast3DayRollingKey DECIMAL(18, 4),
			@sLast3DayWinLoss    DECIMAL(18, 4),
			@sNow                DATETIME2     = dbo.fnUTC8Now(),
			@s3DaysBeforeNow     DATETIME2;

	SET @s3DaysBeforeNow = DATEADD(DAY, -2, CAST(@sNow AS DATE));

	PRINT @s3DaysBeforeNow;

	DECLARE @sSelectedAmountTypes TABLE(
		AmountType VARCHAR(25)
	);

	DECLARE @sTmpCurrLst TABLE
	(
		wCurrCode          VARCHAR(3),
		wCName             NVARCHAR(30),
		wEName             VARCHAR(30),
		wFxRate            DECIMAL(18, 6),
		wFxRateDivide      DECIMAL(18, 6),
		wFxRate_Mth        DECIMAL(18, 6),
		wFxRateDivide_Mth  DECIMAL(18, 6),
		wToCurrCode        VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	);

	INSERT INTO @sTmpCurrLst
	SELECT fgcla.wCurrCode,
		   fgcla.wCName,
		   fgcla.wEName,
		   fgcla.wFxRate,
		   fgcla.wFxRateDivide,
		   fgcla.wFxRate_Mth,
		   fgcla.wFxRateDivide_Mth,
		   fgcla.wToCurrCode,
		   fgcla.wCurrCodeAvailable
	FROM RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;

	SELECT @sMinYearMth = LEFT(CONVERT(VARCHAR(8), @pMinYearMthDate, 112), 6);
	SELECT @sMaxYearMth = LEFT(CONVERT(VARCHAR(8), @pMaxYearMthDate, 112), 6);
	SET @sAmountTypes = ISNULL(@pAmountTypes, '');
	IF @sAmountTypes <> ''
	BEGIN
	INSERT INTO
		@sSelectedAmountTypes
	SELECT item FROM dbo.fnSplit(@sAmountTypes,'|') WHERE item <> '';
	END;

	INSERT INTO
		@sResult
	EXEC spq.GetRptMDV4WinLossMthDtlWithMoreFilters @pAgentCodeIn = @pAgentCodeIn,
	                                                @pShowSubLevel = @pShowSubLevel,
	                                                @pLocation = @pLocation, 
	                                                @pShowTypes = @pShowTypes, 
	                                                @pMinYearMthDate = @pMinYearMthDate, 
	                                                @pMaxYearMthDate = @pMaxYearMthDate, 
	                                                @pAmountTypes = @pAmountTypes;
	
	IF  @sAmountTypes = '' OR EXISTS(SELECT 1 FROM @sSelectedAmountTypes WHERE AmountType = 'PokerRolling')
	BEGIN
		INSERT INTO @sResult
		(
			wShowType,
			wYearMth,
			wValue,
			wAmountType
		)
		SELECT 
			'',
			msp.wYear + msp.wMonth,
			SUM(pc.ChipAmt),
			'PokerRolling'
		FROM [SUNERP].[dbo].[PokerCentre] AS pc
		INNER JOIN [RollsMary].[dbo].[mSettlePeriod] AS msp
		ON pc.CageDate BETWEEN msp.wStartDate AND msp.wEndDate
		AND 
			pc.CompNo = msp.wCompNo
		AND 
			pc.CageCodeIn = msp.wCageCodeIn
		WHERE 
			pc.RecType = 'FUND_IN'
		AND 
			pc.RecStatus = 'T'
		AND
			pc.AgentCodeIn = @pAgentCodeIn
		AND 
			msp.wYear + msp.wMonth BETWEEN @sMinYearMth AND @sMaxYearMth
		GROUP BY 
			msp.wYear + msp.wMonth;
	END;
    --UPDATE #FinalResult SET wValue = wValue * -1 WHERE wAmountType = 'WinLoss';

	-- 最近3場本金, 最近3場轉碼, 最近3場上下數
	IF (1=0)
	BEGIN
		WITH ctePitTran AS
		(
			SELECT TOP (3)
				   pt.RowID,pt.CurrCode
			FROM SUNERP.dbo.PitTran AS pt
			WHERE pt.RecStatus = 'T'
				  AND pt.AgentCodeIn = @pAgentCodeIn
			ORDER BY pt.CheckOutDT DESC
		)
		SELECT @sLast3WinLoss = SUM(ptc.Amt * IIF(ptc.RecType = 'LEAVE', 1, -1) * stcl.wFxRate)
			,@sLast3RollingKey = SUM(ptc.Amt * IIF(ptc.RecType = 'CAPITAL', 1, 0) * stcl.wFxRate)
		FROM ctePitTran                      AS pt
		INNER JOIN @sTmpCurrLst      AS stcl
				ON stcl.wCurrCode = pt.CurrCode
		INNER JOIN SUNERP.dbo.PitTranCapital AS ptc
			ON ptc.PitTranRID = pt.RowID
			   AND ptc.RecStatus = 'A';

		WITH cteRolling AS
		(
			SELECT TOP (3)
				   ert.wRolling * stcl.wFxRate    AS wRollingHKD,
				   ert.wRollingKey * stcl.wFxRate AS wRollingKeyHKD
			FROM RollsMary.dbo.eRollTran AS ert
			INNER JOIN @sTmpCurrLst      AS stcl
				ON stcl.wCurrCode = ert.wCurrCode
			WHERE ert.wAgentCodeIn = @pAgentCodeIn
			ORDER BY ert.wOutDateTime DESC
		)
		SELECT @sLast3Rolling    = SUM(cr.wRollingHKD)
			   --,@sLast3RollingKey = SUM(cr.wRollingKeyHKD)
		FROM cteRolling AS cr;

		INSERT INTO @sResult
		(
			wShowType,
			wYearMth,
			wValue,
			wAmountType
		)
		VALUES
		(N'I', N'', @sLast3Rolling, N'Last3Rolling'),
		(N'I', N'', @sLast3RollingKey, N'Last3RollingKey'),
		(N'I', N'', @sLast3WinLoss, N'Last3WinLoss');
	END;

	-- 最近3日本金, 最近3場轉碼, 最近3場上下數
	BEGIN
		WITH ctePitTran AS
		(
			SELECT pt.RowID,pt.CurrCode
			FROM SUNERP.dbo.PitTran AS pt
			WHERE pt.RecStatus = 'T'
				  AND pt.AgentCodeIn = @pAgentCodeIn
				  AND pt.CheckOutDT BETWEEN @s3DaysBeforeNow AND @sNow
		)
		SELECT @sLast3DayWinLoss = SUM(ptc.Amt * IIF(ptc.RecType = 'LEAVE', 1, -1) * stcl.wFxRate)
			,@sLast3DayRollingKey = SUM(ptc.Amt * IIF(ptc.RecType = 'CAPITAL', 1, 0) * stcl.wFxRate)
		FROM ctePitTran                      AS pt
		INNER JOIN @sTmpCurrLst      AS stcl
				ON stcl.wCurrCode = pt.CurrCode
		INNER JOIN SUNERP.dbo.PitTranCapital AS ptc
			ON ptc.PitTranRID = pt.RowID
			   AND ptc.RecStatus = 'A';

		WITH cteRolling AS
		(
			SELECT ert.wRolling * stcl.wFxRate    AS wRollingHKD,
				   ert.wRollingKey * stcl.wFxRate AS wRollingKeyHKD
			FROM RollsMary.dbo.eRollTran AS ert
			INNER JOIN @sTmpCurrLst      AS stcl
				ON stcl.wCurrCode = ert.wCurrCode
			WHERE ert.wAgentCodeIn = @pAgentCodeIn
					AND ert.wOutDateTime BETWEEN @s3DaysBeforeNow AND @sNow
		)
		SELECT @sLast3DayRolling    = SUM(cr.wRollingHKD)
			   --,@sLast3DayRollingKey = SUM(cr.wRollingKeyHKD)
		FROM cteRolling AS cr;

		INSERT INTO @sResult
		(
			wShowType,
			wYearMth,
			wValue,
			wAmountType
		)
		VALUES
		(N'I', N'', ISNULL(@sLast3DayRolling, 0), N'Last3DayRolling'),
		(N'I', N'', ISNULL(@sLast3DayRollingKey, 0), N'Last3DayRollingKey'),
		(N'I', N'', ISNULL(@sLast3DayWinLoss, 0), N'Last3DayWinLoss');
	END

    SELECT wShowType,
           wYearMth,
           wValue,
           wAmountType
    FROM @sResult
    ORDER BY wAmountType,
             wYearMth;
END;




















GO
