SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNVIP_GetVIPServiceRecordList] (
	@pType VARCHAR(50), --USER/ROWID
	@pUsrRowID BIGINT = 0,
	@pRowID BIGINT = 0

	/*
		EXEC [apiGet].[SUNVIP_GetVIPServiceRecordList] 'USER',1000000234,0
		EXEC [apiGet].[SUNVIP_GetVIPServiceRecordList] 'ROWID',0,10000000010001

		select * from dbo.eVIPInTouchAgentIdentity
		select * from musr
		select DATEDIFF(day,wRecordDatetime,getdate()),* from eVIPService 
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	DECLARE @sReturn TABLE(
		[RowID] bigint, 
		[wRecordDatetime] datetime2(7), 
		[wAgentCodeIn] varchar(14), 
		[wAgentCode_Display] nvarchar(30), 
		[wCName] nvarchar(30), 
		[wNickName] nvarchar(40), 
		[wInTouchType] varchar(20), 
		[wInTouchTypeName] nvarchar(30), 
		[wServiceCategory] varchar(20), 
		[wServiceCategoryName] nvarchar(30), 
		[wServiceSubCategory] varchar(20), 
		[wServiceSubCategoryName] nvarchar(30), 
		[wCompNo] int, 
		wIsCrossborder CHAR(1),
		[wCompNName] nvarchar(30), 
		[wRemark] nvarchar(400), 
		[wStatusEName] varchar(50), 
		[wStatusCName] nvarchar(50), 
		[wRollTranNo] varchar(14), 
		[wUpdUsrId] bigint, 
		[wUpdUsrEmpNo] varchar(15), 
		[wUpdUsrCName] nvarchar(30), 
		[wUpdUsrEName] nvarchar(40)
	)
	--SELECT * FROM @sReturn; RETURN


	IF(@pType = 'USER')
	BEGIN
		IF(@pUsrRowID = 0) RAISERROR ('@pUsrRowID cannot be 0', 16, 1);	
	END
    ELSE IF(@pType = 'ROWID')
	BEGIN 
		IF(@pRowID = 0) RAISERROR ('@@pRowID cannot be 0', 16, 1);	
	END


	DECLARE @ServiceStatus AS TABLE (
		wStatusCode CHAR(1),
		wStatusEName varchar(50),
		wStatusCName nvarchar(50)
	);
	INSERT INTO @ServiceStatus values('P','PROCESS',N'處理中')
	INSERT INTO @ServiceStatus values('C','COMPLETE',N'已完成')
	INSERT INTO @ServiceStatus values('D','CANCEL',N'已取消')

	
	CREATE table #VIPTouchOption(
		wType VARCHAR(14),
		wCode VARCHAR(14),
		wTitle NVARCHAR(30),
		wSeqNo INT,
		wParentCode VARCHAR(14)
	)
	INSERT INTO #VIPTouchOption EXEC [apiGet].[SUNMD_GetVIPTouchOption] 

	--SELECT * FROM #VIPTouchOption

	CREATE table #VIPTouchStatusRemark(
		wRowID BIGINT,
		wStatus CHAR(1),
		wRemark NVARCHAR(400)
	)
	--SELECT TOP 1 @wStatus = wStatus, @wRemark = wRemark FROM dbo.eVIPServiceDtl WHERE wVIPServiceRid = @pRowID ORDER BY wUpdDt DESC
    --SELECT @wStatus, @wRemark

	DECLARE @relatedRecordRowIDLst AS TABLE (
		wRowID bigint
	);

	IF @pType = 'USER'
	BEGIN
		--INSERT INTO @relatedRecordRowIDLst SELECT RowID FROM eVIPService WHERE wUpdBy = @pUsrRowID;
		INSERT INTO @relatedRecordRowIDLst SELECT wTableRid FROM eVIPServiceStaff WHERE wUsrRID = @pUsrRowID AND wTableName = 'eVIPService';

		WITH cteServiceDTL AS (
			SELECT dtl.wVIPServiceRid,dtl.wStatus,dtl.wRemark,dtl.wUpdDt FROM dbo.eVIPServiceDtl dtl INNER JOIN @relatedRecordRowIDLst r ON r.wRowID = dtl.wVIPServiceRid
		),
		 cteFilter AS (
			SELECT wVIPServiceRid, wStatus, wRemark, ROW_NUMBER() OVER (PARTITION BY wVIPServiceRid ORDER BY wUpdDt desc) AS wRowIDUpdDt FROM cteServiceDTL
		)
		INSERT INTO #VIPTouchStatusRemark SELECT wVIPServiceRid, wStatus, wRemark FROM cteFilter f WHERE f.wRowIDUpdDt = 1
	END
	ELSE IF @pType = 'ROWID'
	BEGIN 
		INSERT INTO @relatedRecordRowIDLst VALUES (@pRowID)
		INSERT INTO #VIPTouchStatusRemark SELECT TOP 1 @pRowID, wStatus, wRemark FROM dbo.eVIPServiceDtl WHERE wVIPServiceRid = @pRowID ORDER BY wUpdDt DESC
	END
    
	--SELECT * FROM @relatedRecordRowIDLst
	--SELECT * FROM #VIPTouchStatusRemark

	SELECT 
			svc.RowID ,
			svc.wRecordDatetime,
			svc.wAgentCodeIn,
			a.wAgentCode_Display,
			a.wCName,
			a.wNickName,
			svc.wInTouchType,
			(SELECT TOP 1 wTitle FROM #VIPTouchOption where wCode = svc.wInTouchType AND wType = 'TOUCH_TYPE') AS wInTouchTypeName,
			svc.wServiceCategory,
			(SELECT TOP 1 wTitle FROM #VIPTouchOption where wCode = svc.wServiceCategory AND wType = 'Serv_Catgy') AS wServiceCategoryName,
			svc.wServiceSubCategory,
			(SELECT TOP 1 wTitle FROM #VIPTouchOption where wCode = svc.wServiceSubCategory AND wType = 'Serv_SubCatgy') AS wServiceSubCategoryName,
			svc.wCompNo,
			svc.wIsCrossborder,
			c.wCName AS wCompNName,
			statusRemark.wRemark AS wRemark,
			(SELECT TOP 1 wStatusEName FROM @ServiceStatus WHERE wStatusCode = statusRemark.wStatus) AS wStatusEName,
			(SELECT TOP 1 wStatusCName FROM @ServiceStatus WHERE wStatusCode = statusRemark.wStatus) AS wStatusCName,
			svc.wRollTranNo,
			svc.wUpdBy AS wUpdUsrId,
			u.wUsrId AS wUpdUsrEmpNo,
			u.wCName AS wUpdUsrCName,
			u.wName AS wUpdUsrEName
	FROM dbo.eVIPService svc 
		INNER JOIN dbo.mAgent a ON svc.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN dbo.mUsr u ON svc.wUpdBy = u.RowID
		INNER JOIN dbo.mCompany c ON svc.wCompNo = c.wCompNo
		INNER JOIN #VIPTouchStatusRemark statusRemark on svc.RowID = statusRemark.wRowID
	WHERE 
		svc.RowID IN (SELECT DISTINCT wRowID FROM @relatedRecordRowIDLst) AND
        DATEDIFF(day,wRecordDatetime,getdate()) <= 30
		AND statusRemark.wStatus <> 'T'

	IF OBJECT_ID('tempdb..#VIPTouchOption') IS NOT NULL
		DROP TABLE #VIPTouchOption

	IF OBJECT_ID('tempdb..#VIPTouchStatusRemark') IS NOT NULL
		DROP TABLE #VIPTouchStatusRemark

END

GO
