SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMthEndPeriod]
	@pLineGrp nvarchar(10),
	@pRnt INT OUTPUT
AS
BEGIN
	
	DECLARE @pItemCode VARCHAR(50)= 'MTHEND_READYPERIOD';
    if (@pLineGrp != '') BEGIN
        SET @pItemCode = @pItemCode + '_' + @pLineGrp;
    END
	SET @pRnt = 0;
	SELECT TOP 1 @pRnt = CONVERT(INT,wValue) FROM mSysTable WHERE wItemCode = @pItemCode ORDER BY wValue DESC

END


GO
