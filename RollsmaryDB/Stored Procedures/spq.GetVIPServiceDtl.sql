SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVIPServiceDtl] (
	@pRowID BIGINT = 0,
	@pVIPServiceRid BIGINT = 0,
	@pStatus char(1) = null /* P = PROCESS處理中, C = COMPLETE已完成, D = CANCEL已取消 */

		/*
		EXEC [spq].[GetVIPServiceDtl]
		EXEC [spq].[GetVIPServiceDtl] 10000000010006
		EXEC [spq].[GetVIPServiceDtl] 0,10000000010001
		select * from eVIPServiceDtl
		*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
			        
	DECLARE @dbml AS table ( 
	[RowID] bigint, 
	[wVIPServiceRid] bigint, 
	[wStatus] char(1), 
	[wRemark] nvarchar(200), 
	wAuditLog nvarchar(50), 
	[wUpdDt] datetime2(7), 
	[wUpdBy] bigint, 
	wUsrId VARCHAR(15),
	[wUpdByEName] nvarchar(40), 
	[wUpdByCName] nvarchar(30), 
	[wStatusEName] varchar(14), 
	[wStatusCName] nvarchar(30) 
	)
	--RETURN SELECT * FROM @dbml; 

	CREATE table #VIPTouchOption(
		wType VARCHAR(14),
		wCode VARCHAR(14),
		wTitle NVARCHAR(30),
		wSeqNo INT,
		wParentCode VARCHAR(14)
	)
	INSERT INTO #VIPTouchOption EXEC [apiGet].[SUNMD_GetVIPTouchOption] 

		DECLARE @ServiceStatus AS TABLE (
		wStatusCode CHAR(1),
		wStatusEName varchar(50),
		wStatusCName nvarchar(50)
	);
	INSERT INTO @ServiceStatus values('P','PROCESS',N'處理中')
	INSERT INTO @ServiceStatus values('C','COMPLETE',N'已完成')
	INSERT INTO @ServiceStatus values('D','CANCEL',N'已取消')


		SELECT dtl.RowID ,
               dtl.wVIPServiceRid ,
               dtl.wStatus ,
               dtl.wRemark ,
			   dtl.wAuditLog,
               dtl.wUpdDt ,
               dtl.wUpdBy ,
			   u.wUsrId,
			   u.wName AS wUpdByEName,
			   u.wCName AS wUpdByCName,
			   VIPto.wCode AS wStatusEName,
			   VIPto.wTitle AS wStatusCName
		FROM dbo.eVIPServiceDtl dtl INNER JOIN dbo.mUsr u ON dtl.wUpdBy = u.RowID
		INNER JOIN @ServiceStatus ss ON ss.wStatusCode = dtl.wStatus
		INNER JOIN #VIPTouchOption VIPto ON  VIPto.wType = 'Serv_Status' AND ss.wStatusEName = VIPto.wCode
		WHERE (@pRowID = 0 OR dtl.RowID = @pRowID) AND
			(@pVIPServiceRid = 0 OR dtl.wVIPServiceRid = @pVIPServiceRid) AND
			(@pStatus IS NULL OR dtl.wStatus = @pStatus)
		ORDER BY 
			dtl.wUpdDt desc
END
GO
