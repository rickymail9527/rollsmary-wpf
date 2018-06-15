SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleExcludeLineGrp]
	@pLineGrp nvarchar(10),
	@pYearMth varchar(6),
	@pSettleExcludeLineGrp nvarchar(10) OUTPUT
AS
BEGIN
	SELECT TOP 1 @pSettleExcludeLineGrp = wSettleExcludeLineGrp 
	FROM mCompanyLineGrp
	WHERE wLineGrp = @pLineGrp AND (wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth))
END


GO
