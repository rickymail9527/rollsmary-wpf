SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	   WITH cteAllPushData AS (
		  SELECT epd.RowID,
			    epd.wKey,
			    epd.wValue,
			    epd.wStatusCode,
			    epd.wUpdDt FROM dbo.ePushData AS epd
		  UNION ALL
		  SELECT vpd.RowID,
			    vpd.wKey,
			    vpd.wValue,
			    vpd.wStatusCode,
			    vpd.wUpdDt FROM arch.vwPushData AS vpd
	   )
        SELECT  pd.RowID ,
                pd.wKey ,
                pd.wStatusCode ,
			 pd.wValue,
                pd.wUpdDt
        FROM    cteAllPushData pd
        WHERE   pd.wKey = @pInGuid
                OR pd.wKey = @pOutGuid;      
    END;
	
GO
