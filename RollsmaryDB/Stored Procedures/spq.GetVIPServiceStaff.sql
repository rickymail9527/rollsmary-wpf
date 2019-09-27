SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPServiceStaff] (
	@pRowID BIGINT = 0,
	@pTableRid BIGINT = 0,
	@pTablename VARCHAR(50) = null

	/*
		EXEC [spq].[GetVIPServiceStaff] 10000000010010
		EXEC [spq].[GetVIPServiceStaff] 0,10000000010010,'eVIPService'
		select * from dbo.eVIPInTouchAgentIdentity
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

	SELECT s.[RowID]
      ,[wTableRid]
      ,[wTableName]
      ,[wUsrRID]
	  ,u.wUsrId
	  ,u.wName AS wEName
	  ,u.wCName AS wCName
	  ,u.wTitle

	   FROM [dbo].[eVIPServiceStaff] s INNER JOIN musr u ON [wUsrRID] = u.RowID
	  WHERE 
		  (@pRowID = 0 OR s.[RowID] = @pRowID) AND
		  (@pTableRid = 0 OR s.[wTableRid] = @pTableRid) AND
		  (@pTablename is null OR s.[wTableName] = @pTablename)

END
GO
