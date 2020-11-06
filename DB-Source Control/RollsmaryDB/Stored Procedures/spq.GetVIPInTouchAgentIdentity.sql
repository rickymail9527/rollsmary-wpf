SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPInTouchAgentIdentity] (
	@pRowID BIGINT = 0,
	@pTableRid BIGINT = 0,
	@pTablename VARCHAR(50) = null

	/*
		EXEC [spq].[GetVIPInTouchAgentIdentity] 99000000010009
		select * from dbo.eVIPInTouchAgentIdentity
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE @dbml AS Table ( [RowID] bigint, [wTableRid] bigint, [wTableName] varchar(50), [wAuthIdentity] varchar(10), [wAuthIdentityCode] nvarchar(30) )
	--SELECT * FROM @dbml; RETURN;

	CREATE table #VIPTouchOption(
		wType VARCHAR(14),
		wCode VARCHAR(14),
		wTitle NVARCHAR(30),
		wSeqNo INT,
		wParentCode VARCHAR(14)
	)
	INSERT INTO #VIPTouchOption EXEC [apiGet].[SUNMD_GetVIPTouchOption] 
	 
	SELECT [RowID]
      ,[wTableRid]
      ,[wTableName]
      ,[wAuthIdentity]
	  ,VIPto.wTitle AS wAuthIdentityCode
	  FROM dbo.eVIPInTouchAgentIdentity INNER JOIN #VIPTouchOption VIPto ON wType = 'ACCT_AUTHTYPE' AND [wAuthIdentity] = VIPto.wCode
	  WHERE (@pRowID = 0 OR [RowID] = @pRowID) AND
      (@pTableRid = 0 OR [wTableRid] = @pTableRid) AND
	  (@pTablename is null OR [wTableName] = @pTablename) 

END
GO
