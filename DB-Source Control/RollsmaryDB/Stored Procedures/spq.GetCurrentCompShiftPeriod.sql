SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCurrentCompShiftPeriod]
(
	@pCompNo			INT,
	@pCageCodeIn		varchar(14),
    @pLineGrp			NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
    
    SELECT
    	cs.wDate, cs.wShift, sp.wPeriodCodeIn
    FROM
    	eCompShift cs
    INNER JOIN	
		mSettlePeriod sp ON cs.wCompNo = sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn
		AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
    WHERE
    	cs.wCompNo = @pCompNo AND cs.wCageCodeIn = @pCageCodeIn
--    AND
--    	cs.wLineGrp = @pLineGrp
    AND
    	cs.wComplete = 0
    ORDER BY
    	cs.wDate DESC, cs.wShift DESC
END
GO
