SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetWinLossTemplate] (
    @sWinLoss NUMERIC(18, 4),
    @sLang    VARCHAR(10) = 'zh-TW' -- zh-TW | en-US
)
RETURNS NVARCHAR(30)
AS
BEGIN
    DECLARE @sRtn NVARCHAR(30);

    DECLARE
	   @sWin	NVARCHAR(10),
	   @sLoss NVARCHAR(10);

    SET @sWin = CASE WHEN @sLang = 'zh-TW' THEN N'上' WHEN @sLang = 'en-US' THEN 'win' ELSE N'上' END;
    SET @sLoss = CASE WHEN @sLang = 'zh-TW' THEN N'下' WHEN @sLang = 'en-US' THEN 'loss' ELSE N'下' END;

    SELECT @sRtn = (CASE
					WHEN @sWinLoss >= 0 THEN @sWin + CAST(dbo.FormatNumber(@sWinLoss, 0, 1) AS NVARCHAR(30))
					ELSE @sLoss + CAST(dbo.FormatNumber(@sWinLoss * -1, 0, 1) AS NVARCHAR(30))
				END
			    );
    RETURN @sRtn;
END;







GO
