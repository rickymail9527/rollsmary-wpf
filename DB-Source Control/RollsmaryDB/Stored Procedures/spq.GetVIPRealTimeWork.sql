SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPRealTimeWork] (
	@pRowID BIGINT = 0

	/*
		EXEC [spq].[GetVIPRealTimeWork] 99000000010038
		select * from dbo.eVIPRealTimeWork
		select * from mUsr
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
			        
	--Declare @dbml AS table ( [RowID] bigint, [wTableRid] bigint, [wTableName] varchar(50), [wUsrRID] bigint, [wEName] nvarchar(40), [wCName] nvarchar(30) )
	--SELECT * FROM @dbml; RETURN;

		SELECT w.RowID ,
                 w.wLatitude ,
                 w.wLongitude ,
                 w.wPublicIP ,
                 w.wCurDateTime ,
                 w.wUpdDt ,
                 w.wUpdBy ,
                 w.wIsAPI ,
                 w.wUsrRid
		FROM eVIPRealTimeWork w INNER JOIN musr u ON w.wUpdBy = u.RowID
		WHERE 
		  (@pRowID = 0 OR w.[RowID] = @pRowID)

		  
END
GO
