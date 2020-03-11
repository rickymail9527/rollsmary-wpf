SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CreateBPlaySettleItemSetMissing]
(
	@pRefNo			VARCHAR(20) = '',
	@pAgentCodeIn	VARCHAR(14) = '',
	@pYearMth		varchar(6) = '',
	@pStartDate		DATETIME2 = null,
	@pIsPreview		CHAR(1) = 'Y',
	@pIsInsert		CHAR(1) = 'N'
)
/*
	EXEC [util].[CreateBPlaySettleItemSetMissing] '', '', '', null, 'Y', 'N'
*/
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBPlayTran VARCHAR(1);

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)

	DECLARE
		@sNow			DATETIME2 = dbo.fnUTC8Now(),
		@sUpdBy			BIGINT = 1000000000,
		@cCompNo		INT,
		@cCageCodeIn	VARCHAR(14),
		@cAgentCodeIn	VARCHAR(14),
		@cRefNo			VARCHAR(20),
		@cPlayType		VARCHAR(10),
		@cCapitalType	VARCHAR(15),
		@cCurrCode		VARCHAR(3),
		@cChipCode		VARCHAR(10),
		@cCustType		CHAR(1),
		@cRatio			NUMERIC(12,6),
		@cCommRate		NUMERIC(18,4),
		@cDrinkRate		NUMERIC(18,4),
		@pRtnCode		INT,
		@pErrMessage	NVARCHAR(2000)


	CREATE TABLE #tmpBPlay (
		RowID int,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCodeIn VARCHAR(14),
		wRefNo VARCHAR(20),
		wPlayType VARCHAR(10),
		wCapitalType VARCHAR(15),
		wCurrCode VARCHAR(3),
		wChipCode VARCHAR(10),
		wCustType CHAR(1),
		wRatio NUMERIC(12,6),
		wCommRate NUMERIC(18,4),
		wDrinkRate NUMERIC(18,4)
	);

	WITH cteAllBPlayTran AS (
	   SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurrCode, wLastSeqNo, wPeriodCodeIn, wStartDate, wIsDiffRate FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wCurrCode, wLastSeqNo, wPeriodCodeIn, wStartDate, wIsDiffRate FROM arch.vwBPlayTran AS vbpt WHERE @sUseArchBPlayTran = 'Y'
	),
	cteAllBPlayTranDtl AS (
	   SELECT wPlayType, wCapitalType, wChipCode, wCustType, wCommRate, wDrinkRate, wBPlayTranRID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wPlayType, wCapitalType, wChipCode, wCustType, wCommRate, wDrinkRate, wBPlayTranRID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WHERE @sUseArchBPlayTran = 'Y'
	),
	cteAllBPlayTranAgent AS (
	   SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM dbo.eBPlayTranAgent AS ebpta
	   UNION ALL
	   SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM arch.vwBPlayTranAgent AS vbpta WHERE @sUseArchBPlayTran = 'Y'
	)
	INSERT INTO #tmpBPlay ( RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wRefNo, wPlayType, wCapitalType, wCurrCode, wChipCode, wCustType, wRatio, wCommRate, wDrinkRate )
	SELECT 
		ROW_NUMBER() OVER (ORDER BY ebpt.wRefNo) AS RowID,
		ebpt.wCompNo, 
		ebpt.wCageCodeIn, 
		ebpt.wAgentCodeIn, 
		ebpt.wRefNo,
		ebptd.wPlayType, 
		ebptd.wCapitalType, 
		ebpt.wCurrCode,
		ebptd.wChipCode,
		ebptd.wCustType,
		ebpta.wRatio,
		ebptd.wCommRate,
		ebptd.wDrinkRate
	FROM cteAllBPlayTran ebpt
	INNER JOIN cteAllBPlayTranDtl ebptd
		ON ebpt.RowID = ebptd.wBPlayTranRID
		AND ebpt.wLastSeqNo = ebptd.wSeqNo
	INNER JOIN cteAllBPlayTranAgent ebpta
		ON ebpta.wBPlayTranRID = ebpt.RowID
		AND ebpta.wAgentCodeIn = ebpt.wAgentCodeIn
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wCompNo = ebpt.wCompNo
		AND msp.wCageCodeIn = ebpt.wCageCodeIn
		AND msp.wPeriodCodeIn = ebpt.wPeriodCodeIn
	WHERE 
			(@pRefNo = ''
				OR ebpt.wRefNo = @pRefNo)
		AND 
			(@pAgentCodeIn = ''
				OR ebpt.wAgentCodeIn = @pAgentCodeIn)
		AND 
			(@pStartDate IS NULL
			OR ebpt.wStartDate >= @pStartDate)
		AND 
			(@pYearMth = ''
			OR msp.wYear + msp.wMonth = @pYearMth)
		AND 
			ebpt.wIsDiffRate = 'Y'
		AND 
			ebptd.wCommRate > 0

	IF (@pIsPreview = 'Y') BEGIN
		SELECT 
			tbp.wCompNo, 
			tbp.wCageCodeIn, 
			tbp.wAgentCodeIn, 
			tbp.wRefNo, 
			tbp.wPlayType, 
			tbp.wCapitalType,
			tbp.wCurrCode, 
			tbp.wChipCode, 
			tbp.wCustType, 
			tbp.wRatio, 
			tbp.wCommRate, 
			tbp.wDrinkRate 
		FROM #tmpBPlay tbp
	END

	IF (@pIsInsert = 'Y') BEGIN
		BEGIN TRY
		DECLARE @sLoopStart int = 0,
				@sLoopCount INT = (	SELECT COUNT(*)	FROM #tmpBPlay	);

		BEGIN TRAN
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN

			select 
				@cCompNo = wCompNo,
				@cCageCodeIn = wCageCodeIn,
				@cAgentCodeIn = wAgentCodeIn,
				@cRefNo	= wRefNo,
				@cPlayType = wPlayType,
				@cCapitalType = wCapitalType,
				@cCurrCode = wCurrCode,
				@cChipCode = wChipCode,
				@cCustType = wCustType,
				@cRatio = wRatio,
				@cCommRate = wCommRate,
				@cDrinkRate = wDrinkRate
			from #tmpBPlay where RowID = @sLoopStart+1;

			EXEC spa.BPlaySettleItemSetCreate 
					@cCompNo, 
					@cCageCodeIn,
					@cAgentCodeIn, 
					@cPlayType, 
					@cCapitalType, 
					@cCurrCode,
					@cChipCode,
					@cCustType,
					@cRatio,
					@cCommRate,
					@cDrinkRate,
					@sUpdBy,
					@sNow,
					@pRtnCode OUTPUT,
					@pErrMessage OUTPUT
			
			IF @pRtnCode > 0 BEGIN
				RAISERROR ('INSERT BPlaySettleItemSet ERROR', 16, 1);
			END

			SET @sLoopStart = @sLoopStart + 1
		END
		COMMIT

		END TRY
		BEGIN CATCH
				SELECT error_message()
			RETURN - 1
		END CATCH
	END

	IF OBJECT_ID('tempdb..#tmpBPlay') IS NOT NULL
		DROP TABLE #tmpBPlay
END



GO
