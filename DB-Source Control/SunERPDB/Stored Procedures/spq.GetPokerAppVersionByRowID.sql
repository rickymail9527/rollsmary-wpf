SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAppVersionByRowID]
    (
		@pRowID BIGINT		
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
	  WHERE pav.RowID=@pRowID 

    END;

GO
