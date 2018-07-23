SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCurrShiftYearMth] (
	@pRtnYearMth		VARCHAR(6) = '' OUTPUT
)
AS

BEGIN	
	SET NOCOUNT ON ;

select @pRtnYearMth = max(s.wYear+s.wMonth)
	from eCompShift cs 
	inner join mSettlePeriod s on s.wCompNo=cs.wCompNo AND s.wCageCodeIn = cs.wCageCodeIn And cs.wDate between s.wStartDate and s.wEndDate
	where wComplete=0 
END




GO
