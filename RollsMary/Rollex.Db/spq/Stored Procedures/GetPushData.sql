CREATE PROCEDURE [spq].[GetPushData] ( @pKey VARCHAR(200) )
AS
    SET NOCOUNT ON;
    SELECT  pd.RowID,
            pd.wTarget,
            pd.wKey,
            pd.wValue,
            pd.wType,
            pd.wDetails,
			pd.wStatusCode,
            pd.wUpdDt
    FROM    [dbo].[ePushData] pd
    WHERE   wKey = @pKey;

    RETURN 0;