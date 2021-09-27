CREATE PROCEDURE [spq].[GetCiscoStatusByGuid]
    (
      @pInGuid AS VARCHAR(200) ,
      @pOutGuid AS VARCHAR(200)
    )
AS
    BEGIN
        SET NOCOUNT ON;		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SELECT  pd.RowID ,
                pd.wKey ,
                pd.wStatusCode ,
				pd.wValue,
                pd.wUpdDt
        FROM    dbo.ePushData pd
        WHERE   pd.wKey = @pInGuid
                OR pd.wKey = @pOutGuid;      
    END;