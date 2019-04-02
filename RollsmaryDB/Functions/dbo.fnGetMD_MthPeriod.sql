SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetMD_MthPeriod]
    (
    /*

		DECLARE @sCurYearMth VARCHAR(6),
			@sCurDateTime DATETIME2(7),
			@sCurMonthStartDateTime DATETIME2(7),
			@sCurMonthEndDateTime DATETIME2(7),
			@sCurMonthStartDate DATE,
			@sCurMonthEndDate DATE,
			@sIsCurrent VARCHAR(1) = 'Y'
		
		SELECT @sCurYearMth = wCurYearMth,
			@sCurDateTime = wCurDateTime,
			@sCurMonthStartDate = wCurMonthStartDateTime,
			@sCurMonthEndDate = wCurMonthEndDateTime,
			@sCurMonthStartDateTime = wCurMonthStartDate,
			@sCurMonthEndDateTime = wCurMonthEndDate,
			@sIsCurrent = wIsCurrent
		FROM [dbo].[fnGetMD_MthPeriod]('201510')

	 */
    @pYearMth VARCHAR(6) = ''
)
RETURNS @sMthPeriod TABLE (
    wCurYearMth		  VARCHAR(6),
    wCurDateTime		  DATETIME2(7),
    wCurMonthStartDateTime DATETIME2(7),
    wCurMonthEndDateTime	  DATETIME2(7),
    wCurMonthStartDate	  DATE,
    wCurMonthEndDate	  DATE,
    wIsCurrent			  VARCHAR(1)
)
AS
BEGIN

    DECLARE
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sDefaultMainCompNo	  INT	    = 95,
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    --獲取當前月份	
    --本月的開始時間和結束時間
    IF ISNULL(@pYearMth, '') = ''
	  OR (@pYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
    BEGIN
	   SET @sCurDateTime = FORMAT(dbo.fnUTC8Now(), 'yyyy-MM-dd 00:00');

	   SELECT
		  @sCurYearMth = CONCAT(sp.wYear, sp.wMonth),
		  @sCurMonthStartDate = sp.wStartDate,
		  @sCurMonthEndDate = sp.wEndDate,
		  @sCurMonthStartDateTime = sp.wStartDateTime,
		  @sCurMonthEndDateTime = sp.wEndDateTime
	   FROM dbo.mSettlePeriod sp WITH (NOLOCK)
	   WHERE sp.wCompNo = @sDefaultMainCompNo
		    AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		    AND @sCurDateTime
		    BETWEEN sp.wStartDateTime AND sp.wEndDateTime;
    END;
    ELSE
    BEGIN
	   SET @sCurYearMth = @pYearMth;

	   SELECT
		  @sCurDateTime = sp.wEndDateTime,
		  @sCurMonthStartDate = sp.wStartDate,
		  @sCurMonthEndDate = sp.wEndDate,
		  @sCurMonthStartDateTime = sp.wStartDateTime,
		  @sCurMonthEndDateTime = sp.wEndDateTime
	   FROM dbo.mSettlePeriod sp WITH (NOLOCK)
	   WHERE sp.wCompNo = @sDefaultMainCompNo
		    AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		    AND sp.wYear + sp.wMonth = @sCurYearMth;

	   IF FORMAT(@sCurDateTime, 'yyyyMM') < dbo.fnGetNowPeriodYearMonth(@sDefaultMainCompNo)
	   BEGIN
		  SET @sIsCurrent = 'N';
	   END;
    END;

    INSERT INTO @sMthPeriod (	  wCurYearMth,
						  wCurDateTime,
						  wCurMonthStartDateTime,
						  wCurMonthEndDateTime,
						  wCurMonthStartDate,
						  wCurMonthEndDate,
						  wIsCurrent
					   )
    VALUES (
			@sCurYearMth,
			@sCurDateTime,
			@sCurMonthStartDateTime,
			@sCurMonthEndDateTime,
			@sCurMonthStartDate,
			@sCurMonthEndDate,
			@sIsCurrent
		 );

    RETURN;
END;


GO
