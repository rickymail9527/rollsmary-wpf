SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetNowPeriodYearMonth] 
(
	@pCompNo AS			INT
)
RETURNS VARCHAR(6)
AS
BEGIN
	DECLARE @rtn AS	VARCHAR(6), @sDate datetime	
	select top 1 @sDate=wDate from eCompshift Where wCompNo = @pCompNo order by wCompNo, wDate desc, wShift desc
    SELECT @rtn = CAST(wYear AS VARCHAR(4)) + dbo.fnFillZero(CAST(wMonth AS INT), 2) FROM mSettlePeriod 
		WHERE wCompNo = @pCompNo AND @sDate BETWEEN wStartDate AND wEndDate
	RETURN @rtn
END
GO
