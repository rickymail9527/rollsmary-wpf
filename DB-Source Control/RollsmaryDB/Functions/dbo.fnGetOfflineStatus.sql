SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetOfflineStatus] ( )
RETURNS @list TABLE
    (
      wIsOnline CHAR(1) ,
      wOfflineDateTime DATETIME2 ,
      wBatchID BIGINT
    )
AS
    BEGIN
	   DECLARE @sIsOnline CHAR(1) = 'Y',
			 @sOfflineDateTime DATETIME2 = NULL,
			 @sBatchID BIGINT = NULL;
	   
	   --Check Slave
	   SELECT @sIsOnline = mi.wIsOnline, @sOfflineDateTime = mi.wLastOfflineDateTime
	   FROM dbo.mIIS mi
	   WHERE mi.wStatus = 'A'
	   AND mi.wMaster = 'N'
	   AND mi.wSlave = 'Y'
	   AND mi.wIsOnline = 'N'
	   ORDER BY mi.wLastOfflineDateTime;

	   --Check HQ 
	   SELECT @sIsOnline = 'Y', @sOfflineDateTime = NULL
	   FROM dbo.mIIS mi
	   WHERE mi.wStatus = 'A'
	   AND mi.wMaster = 'Y'
	   AND mi.wSlave = 'N'
	   AND mi.wHQ = 'Y';

	   --Check Batch ID
	   IF @sIsOnline = 'N'
	   BEGIN
		  SELECT TOP 1 @sBatchID = RowID
		  FROM RollsMary_Offline.dbo.eOfflineTranBatch
		  WHERE wStatus = 'O'
		  ORDER BY wOfflineDateTime DESC
	   END;

	   INSERT INTO @list
	           ( wIsOnline ,
	             wOfflineDateTime ,
	             wBatchID
	           )
	   SELECT @sIsOnline, @sOfflineDateTime, @sBatchID;

        RETURN;
    END;

GO
