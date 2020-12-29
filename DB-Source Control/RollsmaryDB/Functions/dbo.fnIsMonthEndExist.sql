SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnIsMonthEndExist]
(
	@pAgentCodeIn  varchar(14),
	@pPeriodCodeIn varchar(14),
	@pLocationGrp  varchar(15)
)
RETURNS int
AS
BEGIN
	DECLARE @dRtn AS int = 0, @dRowId AS bigint, @dYearMth AS varchar(6), @dAgentLineGrp AS nvarchar(10) = '', @dLineGrp AS nvarchar(10) = '';
	SELECT TOP 1 @dRowId = RowID, @dYearMth = wYear + wMonth FROM dbo.mSettlePeriod WHERE wPeriodCodeIn = @pPeriodCodeIn;
	IF @dRowId IS NOT NULL
	BEGIN
		SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
		SELECT TOP 1 @dLineGrp = @dAgentLineGrp
			FROM dbo.mCompanyLineGrp 
			WHERE wLineGrp <> '' AND wLineGrp = @dAgentLineGrp AND wEffectYearMth <= @dYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @dYearMth);

		SELECT TOP 1 @dRtn = 1 FROM dbo.eSettleTran WHERE wSettleLineGrp = @dLineGrp AND wYearMth = @dYearMth AND wLocationGrp = @pLocationGrp;
	END
	RETURN @dRtn;
END
GO
