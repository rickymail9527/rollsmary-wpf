SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPeriodCodeIn]
(
	@pMainCompNo	AS int,
	@pCompNo		AS int,
	@pCageCodeIn	As varchar(14),
	@pFromCRM		AS varchar(1) = 'Y',
	@pInputDate		AS datetime2(7),
	@pInputTime		AS datetime2(7),
	@pPreiodCodeIn	AS varchar(14) OUTPUT
)
AS
BEGIN
	DECLARE @dPeriodCodeIn AS varchar(14) = '';

	if (ISNULL(@pCageCodeIn, '') = '') BEGIN
		SELECT TOP 1 @pCageCodeIn = mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @pCompNo ORDER BY mc.wCageCodeIn
	END

	IF @pInputDate IS NOT NULL
		SELECT TOP 1 @dPeriodCodeIn = wPeriodCodeIn FROM dbo.mSettlePeriod 
		WHERE wCageCodeIn = @pCageCodeIn AND wCompNo = @pCompNo 
		AND (@pInputDate >= wStartDate AND @pInputDate <= wEndDate);
	ELSE IF @pInputTime IS NOT NULL
		SELECT TOP 1 @dPeriodCodeIn = wPeriodCodeIn 
			FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
			AND (@pInputTime >= wStartDateTime AND @pInputTime <= ISNULL(wEndDateTime, dbo.fnUTC8Now()));
	
	IF @dPeriodCodeIn = '' AND @pInputDate IS NOT NULL --2019-09-05， @dPeriodCodeIn為空時，@pInputDate不為null call sp: GetCompPeriod才有意義，否則先返回空先
	BEGIN
		IF @pFromCRM  = 'Y'
			SET @pMainCompNo = @pCompNo;

		DECLARE @sTmp TABLE
		(
			wCompNo int,
			wCageCodeIn varchar(14),
			wPeriodCodeIn varchar(14),
			wYear varchar(4),
			wMonth varchar(2),
			wPeriod varchar(2),
			wStartDate date, 
			wEndDate date
		);

		INSERT INTO @sTmp 
			EXEC [spq].[GetCompPeriod]
			--(
				@pCompMainNo  = @pMainCompNo,
				@pCompNo	  = @pCompNo,
				@pCageCodeIn  = @pCageCodeIn,
				@pInputDate   = @pInputDate,
				@pCreateRec	  = 'Y',
				@pShowRec	  = 'Y'
			--)

		SELECT TOP 1 @dPeriodCodeIn = wPeriodCodeIn FROM @sTmp;
	END

	SET @pPreiodCodeIn = @dPeriodCodeIn;
END
GO
