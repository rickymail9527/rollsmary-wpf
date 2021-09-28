SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetNextCageYearMonth] 
/*
取得帳房下一個月

*/
()
RETURNS VARCHAR(6)
AS
BEGIN
		----------CageYearNext, & CageMonthNext -----------------------------------
		DECLARE @sNow	DATETIME2 = dbo.fnUTC8Now();
	    DECLARE @sCageYearTemp VARCHAR(4) = DATEPART(YEAR ,@sNow),
				 @sCageMonthTemp VARCHAR(2) =RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
				 @sCageYearNext VARCHAR(4), ---下個月(年)
				 @sCageMonthNext  VARCHAR(2);---下個月(月)
			   --用mSettlePeriod的中央賬房拿Year, Month
		SELECT  @sCageYearTemp =  msp.wYear, @sCageMonthTemp= msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

		IF CONVERT(int,@sCageMonthTemp) = 12
		BEGIN 
			SELECT @sCageYearNext = CONVERT(VARCHAR(4), CONVERT(int,@sCageYearTemp) + 1);
			SELECT @sCageMonthNext =  '01'
		END
		ELSE
		BEGIN
			SELECT @sCageYearNext = @sCageYearTemp;
    		SELECT @sCageMonthNext = RIGHT('0'+CONVERT(VARCHAR, CONVERT(int,@sCageMonthTemp) + 1),2) ;
		END

		RETURN @sCageYearNext + @sCageMonthNext;
END
GO
