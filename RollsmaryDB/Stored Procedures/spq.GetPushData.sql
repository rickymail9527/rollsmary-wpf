SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPushData] ( @pKey VARCHAR(200) )
AS
    SET NOCOUNT ON;

    WITH cteAllPushData AS (
	   SELECT epd.RowID,
			epd.wTarget,
			epd.wKey,
			epd.wValue,
			epd.wType,
			epd.wDetails,
			epd.wStatusCode,
			epd.wUpdDt FROM dbo.ePushData AS epd
	   UNION ALL
	   SELECT vpd.RowID,
			vpd.wTarget,
			vpd.wKey,
			vpd.wValue,
			vpd.wType,
			vpd.wDetails,
			vpd.wStatusCode,
			vpd.wUpdDt FROM arch.vwPushData AS vpd
    )
    SELECT  pd.RowID,
            pd.wTarget,
            pd.wKey,
            pd.wValue,
            pd.wType,
            pd.wDetails,
		  pd.wStatusCode,
            pd.wUpdDt
    FROM    cteAllPushData pd
    WHERE   wKey = @pKey;

    RETURN 0;

GO
