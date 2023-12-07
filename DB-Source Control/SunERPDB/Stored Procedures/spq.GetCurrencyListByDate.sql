SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrencyListByDate] (

	@pType VARCHAR(10) = ''
	,@pYearMth VARCHAR(6) = ''
	,@pDate DATe

	)
AS
BEGIN
	SET NOCOUNT ON;

	  SELECT wCurrCode CurrCode,
	         wToCurrCode ToCurrCode,
             wFxRate FxRate ,
             wFxRateDivide FxRateDivide
	FROM RollsMary.dbo.mCurrencyPeriod
	WHERE wType=@pType AND ( 	wDate=@pDate OR  wYearMth=@pYearMth)	   
END

GO
