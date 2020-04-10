SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetMDYearMthByDate] (@sDateTime AS DATETIME2)
RETURNS VARCHAR(6)
AS
BEGIN
    DECLARE
	   @sTemp DATETIME,
	   @sRtn	VARCHAR(6);

    IF ISNULL(@sDateTime, '') <> ''
    BEGIN
	   SELECT @sRtn = msp.wYear + msp.wMonth FROM dbo.mSettlePeriod AS msp WHERE @sDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95;
    END;

    RETURN @sRtn;
END;


GO
GRANT EXECUTE ON  [dbo].[GetMDYearMthByDate] TO [ITUserSU]
GO
