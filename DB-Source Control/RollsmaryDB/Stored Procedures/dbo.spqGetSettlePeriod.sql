SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetSettlePeriod]
(
    @pCompNo int,
    @pShowType varchar(2)  -- G- Group, I -Individula
)
AS
BEGIN
	SET NOCOUNT ON;
	SET NOCOUNT ON;
	DECLARE @sPeriodLst TABLE
    (
        wCodeIn varchar(14) not null,
        wYearMth varchar(9) not null,        
        wYear varchar(4) not null,
        wMonth varchar(2) not null,
        wPeriod varchar(2) not null
    );
    ----------------------------------------------------------------------------------------------------------------------
    IF (@pShowType = 'G')
    BEGIN
		Insert into @sPeriodLst
			Select MIN(s.wPeriodCodeIn) as wCodeIn, s.wYear + ' / ' + s.wMonth AS wYearMth, s.wYear, s.wMonth, s.wPeriod 
				From vwSettlePeriod s Group by wYear, wMonth, wPeriod 
				--Order by s.wYear desc, s.wMonth desc, s.wPeriod desc
	END
	ELSE IF (@pShowType = 'I')
	BEGIN
		Insert into @sPeriodLst
			Select  s.wPeriodCodeIn as wCodeIn, s.wYear + ' / ' + s.wMonth AS wYearMth, s.wYear, s.wMonth, s.wPeriod 
				From vwSettlePeriod s Where s.wCompNo = @pCompNo 
				--Order by s.wYear desc, s.wMonth desc, s.wPeriod desc
	END
	Select * from @sPeriodLst Order by wYear desc, wMonth desc, wPeriod desc
END




GO
