SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAppVersion]
    (
		@pRowID BIGINT,
		@pAppName VARCHAR(24)
    )
AS 
    BEGIN	  
	
	SELECT pav.RowID,
           pav.AppName,
           pav.Version,
           pav.DownloadPath,
           pav.RecStatus,
           pav.UpdBy,
           pav.UpdDT,
           pav.CrtBy,
           pav.CrtTimestamp
	  FROM dbo.PokerAppVersion pav
	  WHERE(pav.RowID=@pRowID OR ISNULL(@pRowID,0)=0) AND
			(pav.AppName=@pAppName OR ISNULL(@pAppName,'')='')

    END;

GO
