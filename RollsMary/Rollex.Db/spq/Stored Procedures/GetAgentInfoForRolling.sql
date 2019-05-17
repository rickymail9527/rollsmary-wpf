CREATE PROCEDURE [spq].[GetAgentInfoForRolling]
	(
	  @pCompNo AS INT,
	  @pCageCodeIn AS VARCHAR(14),
	  @pAgentCodeIn AS VARCHAR(14),
	  @pCardCode AS NVARCHAR(5)
	)
AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
			@sMaxPrtRow INT,
			@sIOUOutstanding NUMERIC(22, 4),
			@sRollDailyAmt NUMERIC(22, 4),
			@sRollMothlyAmt NUMERIC(22, 4),
			@sRollCageDailyAmt NUMERIC(22, 4),
			@sRollCageMonthlyAmt NUMERIC(22, 4),
			@sHasRollingThisMth BIT = 0,
			@sPrtPage INT,
			@sPrtRow INT,
			@sRollTranRolling NUMERIC(22, 4),
			@sDate DATETIME,
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sAgentStaffName NVARCHAR(50);
    
		SELECT TOP 1
			@sDate = wDate
		FROM
			eCompShift cs WITH ( NOLOCK )
		WHERE
			cs.wCompNo = @pCompNo
			AND cs.wCageCodeIn = @pCageCodeIn
			AND cs.wComplete = 0
		ORDER BY
			wDate;

		SELECT
			@sYear = wYear,
			@sMonth = wMonth
		FROM
			mSettlePeriod WITH ( NOLOCK )
		WHERE
			wCompNo = @pCompNo
			AND wCageCodeIn = @pCageCodeIn
			AND @sDate BETWEEN wStartDate AND wEndDate;
		SET @pCardCode = ISNULL(@pCardCode, '');


		SELECT
			@sIOUOutstanding = SUM(wAmount - wTotSetAmt)
		FROM
			eIOUTran WITH ( NOLOCK )
		WHERE
			wAgentCodeIn = @pAgentCodeIn
			AND wStatus = 'O'
			AND RIGHT(wTranType, 1) = 'O';

		SELECT
			@sRollCageDailyAmt = SUM(CASE WHEN wCompNo = @pCompNo 
									--AND wCageCodeIn = @pCageCodeIn 
									AND wDate = @sDate THEN wRolling
										  ELSE 0
									 END),
			@sRollCageMonthlyAmt = SUM(CASE	WHEN wCompNo = @pCompNo 
									--AND wCageCodeIn = @pCageCodeIn 
									THEN wRolling
											ELSE 0
									   END),
			@sRollDailyAmt = SUM(CASE WHEN wDate = @sDate THEN wRolling
									  ELSE 0
								 END),
			@sRollMothlyAmt = SUM(wRolling),
			@sHasRollingThisMth = 1
		FROM
			eRollTranDtl WITH ( NOLOCK )
		WHERE
			wYear = @sYear
			AND wMonth = @sMonth
			AND wAgentCodeIn = @pAgentCodeIn;
	--AND
	--	r.wCardCode = @pCardCode 

		SELECT
			@sRollTranRolling = SUM(wRolling),
			@sAgentStaffName = MAX(wAgentStaffName)
		FROM
			eRollTran WITH ( NOLOCK )
		WHERE
			wCompNo = @pCompNo
			--And wCageCodeIn = @pCageCodeIn
			AND wAgentCodeIn = @pAgentCodeIn
			AND wCardCode = @pCardCode
			AND wStatus = 'O';


	--Next Row for rolling card printout
		SELECT
			@sMaxPrtRow = wValue
		FROM
			mSysTable
		WHERE
			wItemCode = 'PROW_ROLL';

		SET @sPrtRow = ISNULL(@sPrtRow, 0) + 1;
		IF @sPrtRow > @sMaxPrtRow
			BEGIN
				SET @sPrtPage = ISNULL(@sPrtPage, 1) + 1;
				SET @sPrtRow = 1;
			END;

		SELECT
			wIOUOutstanding = ISNULL(@sIOUOutstanding, 0),
			wRollCageDailyAmt = ISNULL(@sRollCageDailyAmt, 0),
			wRollCageMonthlyAmt = ISNULL(@sRollCageMonthlyAmt, 0),
			wRollDailyAmt = ISNULL(@sRollDailyAmt, 0),
			wRollMothlyAmt = ISNULL(@sRollMothlyAmt, 0),
			wHasRollingThisMth = ISNULL(@sHasRollingThisMth, 0),
			wPrtPage = ISNULL(@sPrtPage, 0),
			wPrtRow = ISNULL(@sPrtRow, 0),
			wRollTranRolling = ISNULL(@sRollTranRolling, 0),
			wAgentStaffName = ISNULL(@sAgentStaffName, ''),
			wCurrCode = 'ALL'
		UNION
		SELECT
			wIOUOutstanding = ISNULL(@sIOUOutstanding, 0),
			wRollCageDailyAmt = SUM(CASE WHEN wCompNo = @pCompNo 
										--AND wCageCodeIn = @pCageCodeIn 
										AND wDate = @sDate THEN wRolling
										 ELSE 0
									END),
			wRollCageMonthlyAmt = SUM(CASE WHEN wCompNo = @pCompNo 
										--AND wCageCodeIn = @pCageCodeIn 
										THEN wRolling
										   ELSE 0
									  END),
			wRollDailyAmt = SUM(CASE WHEN wDate = @sDate THEN wRolling
									 ELSE 0
								END),
			wRollMothlyAmt = SUM(wRolling),
			wHasRollingThisMth = ISNULL(@sHasRollingThisMth, 0),
			wPrtPage = ISNULL(@sPrtPage, 0),
			wPrtRow = ISNULL(@sPrtRow, 0),
			wRollTranRolling = ISNULL(@sRollTranRolling, 0),
			wAgentStaffName = ISNULL(@sAgentStaffName, ''),
			wCurrCode AS wCurrCode
		FROM
			eRollTranDtl WITH ( NOLOCK )
		WHERE
			wYear = @sYear
			AND wMonth = @sMonth
			AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY
			wCurrCode;

	END;