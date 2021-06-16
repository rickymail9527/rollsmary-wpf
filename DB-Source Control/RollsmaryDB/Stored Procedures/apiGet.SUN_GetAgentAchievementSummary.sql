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
--DECLARE @pAgentCodeIn  VARCHAR(14) = '1000023664',
--    @pShowSubLevel VARCHAR(1) = 'Y',
--    @pLocation     VARCHAR(50) = ''
BEGIN
    SET NOCOUNT ON;

    IF @@TRANCOUNT = 0
    	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @sResult Table(
    	wShowType nvarchar(1),
    	wYearMth nvarchar(6),
    	wValue	DECIMAL(18,4),
    	wAmountType nvarchar(30)
    )
 --   SELECT * FROM @sResult
	--RETURN
    -----------------------------------------------
    DECLARE @sMinYearMth VARCHAR(6),
            @sMaxYearMth VARCHAR(6),
			@sAmountTypes VARCHAR(1000);

	DECLARE @sSelectedAmountTypes TABLE(
		AmountType VARCHAR(25)
	)

	SELECT @sMinYearMth = LEFT(CONVERT(VARCHAR(8), @pMinYearMthDate, 112), 6)
	SELECT @sMaxYearMth = LEFT(CONVERT(VARCHAR(8), @pMaxYearMthDate, 112), 6)
	SET @sAmountTypes = ISNULL(@pAmountTypes, '')
	IF @sAmountTypes <> ''
	BEGIN
	INSERT INTO
		@sSelectedAmountTypes
	SELECT item FROM dbo.fnSplit(@sAmountTypes,'|') WHERE item <> ''
	END

	INSERT INTO
		@sResult
	EXEC spq.GetRptMDV4WinLossMthDtlWithMoreFilters @pAgentCodeIn = @pAgentCodeIn,
	                                                @pShowSubLevel = @pShowSubLevel,
	                                                @pLocation = @pLocation, 
	                                                @pShowTypes = @pShowTypes, 
	                                                @pMinYearMthDate = @pMinYearMthDate, 
	                                                @pMaxYearMthDate = @pMaxYearMthDate, 
	                                                @pAmountTypes = @pAmountTypes
	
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
	END
    --UPDATE #FinalResult SET wValue = wValue * -1 WHERE wAmountType = 'WinLoss';

    SELECT wShowType,
           wYearMth,
           wValue,
           wAmountType
    FROM @sResult
    ORDER BY wAmountType,
             wYearMth;
END;




















GO
