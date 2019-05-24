SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCurrShiftYearMth] (
	@pRtnYearMth		VARCHAR(6) = '' OUTPUT
)
AS

BEGIN	
	SET NOCOUNT ON ;

	SELECT @pRtnYearMth = MAX(s.wYear+s.wMonth)
		FROM eCompShift cs 
		INNER JOIN mSettlePeriod s ON
			 s.wCompNo=cs.wCompNo AND 
			 s.wCageCodeIn = cs.wCageCodeIn AND
			 cs.wDate BETWEEN s.wStartDate AND s.wEndDate
		WHERE wComplete=0 
END

GO
