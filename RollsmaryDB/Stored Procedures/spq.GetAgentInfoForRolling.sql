SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
			dbo.eCompShift cs WITH ( NOLOCK )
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

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYear, @sMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;With cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wCompNo, wRolling, wCurrCode, wYear, wMonth, wDate from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wCompNo, wRolling, wCurrCode, wYear, wMonth, wDate from dbo.eRollTranDtl WITH (nolock)
		)
		SELECT RowID, wAgentCodeIn, wCompNo, wRolling, wCurrCode, wYear, wMonth, wDate INTO #sALLRollTranDtl
		FROM cteAllRollTranDtl WITH (nolock)
		WHERE wYear = @sYear
		AND wMonth = @sMonth
		AND wAgentCodeIn = @pAgentCodeIn

		;WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
		  UNION ALL
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
		)
		SELECT
			@sIOUOutstanding = SUM(wAmount - wTotSetAmt)
		FROM
			cteAllIOUTran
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
			#sALLRollTranDtl rtd WITH (NOLOCK)
		WHERE
			wYear = @sYear
			AND wMonth = @sMonth
			AND wAgentCodeIn = @pAgentCodeIn;
	--AND
	--	r.wCardCode = @pCardCode 
		;With cteAllRollTran AS
		(
			Select RowID, wRolling, wAgentStaffName, wCompNo, wAgentCodeIn, wCardCode, wStatus from arch.vwRollTran WITH (nolock)
			UNION
			Select RowID, wRolling, wAgentStaffName, wCompNo, wAgentCodeIn, wCardCode, wStatus from dbo.eRollTran WITH (nolock)
		)
		SELECT
			@sRollTranRolling = SUM(wRolling),
			@sAgentStaffName = MAX(wAgentStaffName)
		FROM
			cteAllRollTran rt WITH (nolock)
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
			#sALLRollTranDtl rtd WITH (NOLOCK)
		WHERE
			wYear = @sYear
			AND wMonth = @sMonth
			AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY
			wCurrCode;


	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl		
END;
GO
