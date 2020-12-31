SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettlePeriodList]
(
    @pCompNo int,
    @pShowType nvarchar(2)  -- G- Group, I -Individula
)
AS
BEGIN
	SET NOCOUNT ON;
	SET NOCOUNT ON;
	DECLARE @sPeriodLst TABLE
    (
        wCodeIn varchar(14) not null,
        wYearMth varchar(10) not null, --#10727： need 9 chars or more
        wYear varchar(4) not null,
        wMonth varchar(2) not null,
        wPeriod varchar(2) not null
    );
    ----------------------------------------------------------------------------------------------------------------------
    IF (@pShowType = 'G')
    BEGIN
		Insert into @sPeriodLst
			Select s.wYear+s.wMonth+'_'+s.wPeriod as wCodeIn, s.wYear + ' / ' + s.wMonth AS wYearMth, s.wYear, s.wMonth, s.wPeriod 
				From vwSettlePeriod s Group by wYear, wMonth, wPeriod 
				--Order by s.wYear desc, s.wMonth desc, s.wPeriod desc
	END
	ELSE IF (@pShowType = 'I')
	BEGIN
		Insert into @sPeriodLst
			Select  s.wYear+s.wMonth+'_'+s.wPeriod as wCodeIn, s.wYear + ' / ' + s.wMonth AS wYearMth, s.wYear, s.wMonth, s.wPeriod 
				From vwSettlePeriod s Where @pCompNo = @pCompNo 
				--Order by s.wYear desc, s.wMonth desc, s.wPeriod desc
	END
	Select * from @sPeriodLst Order by wYear desc, wMonth desc, wPeriod desc
END
GO
