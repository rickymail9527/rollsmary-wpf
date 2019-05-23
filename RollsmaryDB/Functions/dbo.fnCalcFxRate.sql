SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnCalcFxRate] (
	--@pAmount			AS		NUMERIC(18, 4),
	@pCapitalFxRate		AS		NUMERIC(12,6),
	@pCapitalFxRateDiv	AS		NUMERIC(12,6),
	@pCustFxRate		AS		NUMERIC(12,6),
	@pCustFxRateDiv		AS		NUMERIC(12,6)
)
RETURNS NUMERIC(18, 4)
AS
BEGIN
	DECLARE @sRtn AS NUMERIC(18, 4)
	SET @sRtn = 1;
	SET @pCapitalFxRate = (CASE WHEN isnull(@pCapitalFxRate,0) = 0 THEN 1 ELSE @pCapitalFxRate END);
	SET @pCapitalFxRateDiv = (CASE WHEN isnull(@pCapitalFxRateDiv,0) = 0 THEN 1 ELSE @pCapitalFxRateDiv END);
	SET @pCustFxRate = (CASE WHEN isnull(@pCustFxRate,0) = 0 THEN 1 ELSE @pCustFxRate END);
	SET @pCustFxRateDiv = (CASE WHEN isnull(@pCustFxRateDiv,0) = 0 THEN 1 ELSE @pCustFxRateDiv END);
	---
	--SET @sRtn = @pAmount * (dbo.fnZeroThanOneElseValue(@pCapitalFxRate) * dbo.fnZeroThanOneElseValue(@pCustFxRate) / 
	--						dbo.fnZeroThanOneElseValue(@pCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(@pCustFxRateDiv)) 
	IF ((@pCapitalFxRate <>1 Or @pCapitalFxRateDiv <>1) And (@pCustFxRate <> 1 Or @pCustFxRateDiv <> 1)) BEGIN
		SET @sRtn = @pCapitalFxRate/@pCapitalFxRateDiv * @pCustFxRate/@pCustFxRateDiv;
	END
	ELSE IF (@pCapitalFxRate Not In (0,1) Or @pCapitalFxRateDiv Not In (0,1)) BEGIN
		SET @sRtn = (CASE WHEN @pCapitalFxRate =1 THEN @pCapitalFxRateDiv ELSE @pCapitalFxRate END);
	END
	ELSE IF (@pCustFxRate Not In (0,1) Or @pCustFxRateDiv Not In (0,1)) BEGIN
		SET @sRtn = (CASE WHEN @pCustFxRate =1 THEN @pCustFxRateDiv ELSE @pCustFxRate END);
	END
    ---
	RETURN @sRtn;
END


GO
