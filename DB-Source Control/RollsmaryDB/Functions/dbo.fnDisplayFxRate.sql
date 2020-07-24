SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnDisplayFxRate] (
	@pGrp1FxRate		AS		NUMERIC(12,6),
	@pGrp1FxRateDiv		AS		NUMERIC(12,6),
	@pGrp2FxRate		AS		NUMERIC(12,6),
	@pGrp2FxRateDiv		AS		NUMERIC(12,6)
)
RETURNS NUMERIC(18, 4)
AS
BEGIN
	DECLARE @sRtn AS NUMERIC(18, 4)
	SET @sRtn = 1;
	SET @pGrp1FxRate = (CASE WHEN isnull(@pGrp1FxRate,0) = 0 THEN 1 ELSE @pGrp1FxRate END);
	SET @pGrp1FxRateDiv = (CASE WHEN isnull(@pGrp1FxRateDiv,0) = 0 THEN 1 ELSE @pGrp1FxRateDiv END);
	SET @pGrp2FxRate = (CASE WHEN isnull(@pGrp2FxRate,0) = 0 THEN 1 ELSE @pGrp2FxRate END);
	SET @pGrp2FxRateDiv = (CASE WHEN isnull(@pGrp2FxRateDiv,0) = 0 THEN 1 ELSE @pGrp2FxRateDiv END);
	---
	IF ((@pGrp1FxRate <>1 Or @pGrp1FxRateDiv <>1) And (@pGrp2FxRate <> 1 Or @pGrp2FxRateDiv <> 1)) BEGIN
		SET @sRtn = @pGrp1FxRate/@pGrp1FxRateDiv * @pGrp2FxRate/@pGrp2FxRateDiv;
	END
	ELSE IF (@pGrp1FxRate Not In (0,1) Or @pGrp1FxRateDiv Not In (0,1)) BEGIN
		SET @sRtn = (CASE WHEN @pGrp1FxRate =1 THEN @pGrp1FxRateDiv ELSE @pGrp1FxRate END);
	END
	ELSE IF (@pGrp2FxRate Not In (0,1) Or @pGrp2FxRateDiv Not In (0,1)) BEGIN
		SET @sRtn = (CASE WHEN @pGrp2FxRate =1 THEN @pGrp2FxRateDiv ELSE @pGrp2FxRate END);
	END
    ---
	RETURN @sRtn;
END


GO
