SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitContactList]
/*
	Description:
	************
	This SP Get a checklist of contact info (場面接觸) based on @pPitTranRID

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetPitContactList] 10000000010257
	*/
	@pPitTranRID BIGINT
    
AS
BEGIN
    
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		PitTranRID			BIGINT,
	    CrtTimestamp		DATETIME2(7),
		PitAuthType			varchar(10),
		ReferRID			bigint,
		CustName			nvarchar(50),
	    ContactDetail		NVARCHAR(1000),
	    RecStatus			CHAR(1),
		CreateBy			BIGINT,

		-- Dtl
		ActionDtlRowID		BIGINT,
		PitContactRID		BIGINT,
		RecType				VARCHAR(30), -- added on 1/04/2020
		ItemCode			VARCHAR(30),
		ContactTitle		NVARCHAR(50), -- from dbo.LookUpitem
		ContactValue		VARCHAR(50),
		UpdBy				BIGINT, -- Dtl's UpdBy, not Header's ()
	    UpdDT				DATETIME2(7),
		SeqNo				smallint
	);

	*/

	CREATE TABLE #sPitContactList (
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14),
		PitTranRID			BIGINT,
	    CrtTimestamp		DATETIME2(7),
		PitAuthType			varchar(10),
		ReferRID			bigint,
		CustName			nvarchar(50),
	    ContactDetail		NVARCHAR(1000),
	    RecStatus			CHAR(1),
		CreateBy			BIGINT,

		-- Dtl
		ActionDtlRowID		BIGINT,
		PitContactRID		BIGINT,
		RecType				VARCHAR(30), -- added on 1/04/2020
		ItemCode			VARCHAR(30),
		Title				NVARCHAR(50), -- from dbo.LookUpitem
		ContactValue		VARCHAR(50),
		UpdBy				BIGINT, -- Dtl's UpdBy, not Header's ()
	    UpdDT				DATETIME2(7),
		SeqNo				smallint
	)

	DECLARE 
	@sPitTranRID  BIGINT = @pPitTranRID;
	

	-- 接觸類型
	INSERT INTO #sPitContactList
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
	    PitAuthType,
	    ReferRID,
	    CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy,
	    ActionDtlRowID,
	    PitContactRID,
	    RecType,
	    ItemCode,
	    Title,
	    ContactValue,
	    UpdBy,
	    UpdDT,
	    SeqNo
	)
	SELECT 
		ISNULL(pc.RowID, 0) AS RowID,
		ISNULL(pc.CompNo, 0) AS CompNo,
		ISNULL(pc.CageCodeIn, '') AS CageCodeIn,
		@pPitTranRID AS PitTranRID,
		pc.CrtTimestamp AS CrtTimestamp,
		ISNULL(pc.PitAuthType, '') AS PitAuthType,
		ISNULL(pc.ReferRID, 0) AS ReferRID,
		ISNULL(pc.CustName, N'')AS CustName,
		ISNULL(pc.ContactDetail, '') AS ContactDetail,
		ISNULL(pc.RecStatus, 'A') AS RecStatus,
		ISNULL(pc.CreateBy, 0) AS CreateBy,
		ISNULL(pcd.RowID, 0) AS ActionDtlRowID,
		ISNULL(pc.RowID, 0) AS PitContactRID,
		'PIT_CONTACT_TYPE' AS RecType,
		lui.RecCode AS ItemCode,
		lui.Title,
		ISNULL(pcd.ContactValue, '') AS ContactValue,
		ISNULL(pc.UpdBy, 0) AS UpdBy,
		pc.UpdDT AS UpdDT,		
		lui.SeqNo
	FROM dbo.LookUpItem lui
	FULL JOIN dbo.PitContact pc
		ON pc.PitTranRID = @sPitTranRID
	LEFT JOIN dbo.PitContactDtl pcd
		ON pcd.PitContactRID = pc.RowID
		AND pcd.ItemCode = lui.RecCode
		AND pcd.RecType = 'PIT_CONTACT_TYPE' 
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE' AND lui.RecStatus = 'A'
	

	-- 個性化接觸
	INSERT INTO #sPitContactList
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
	    PitAuthType,
	    ReferRID,
	    CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy,
	    ActionDtlRowID,
	    PitContactRID,
	    RecType,
	    ItemCode,
	    Title,
	    ContactValue,
	    UpdBy,
	    UpdDT,
	    SeqNo
	)
	SELECT 
		ISNULL(pc.RowID, 0) AS RowID,
		ISNULL(pc.CompNo, 0) AS CompNo,
		ISNULL(pc.CageCodeIn, '') AS CageCodeIn,
		@pPitTranRID AS PitTranRID,
		pc.CrtTimestamp AS CrtTimestamp,
		ISNULL(pc.PitAuthType, '') AS PitAuthType,
		ISNULL(pc.ReferRID, 0) AS ReferRID,
		ISNULL(pc.CustName, N'')AS CustName,
		ISNULL(pc.ContactDetail, '') AS ContactDetail,
		ISNULL(pc.RecStatus, 'A') AS RecStatus,
		ISNULL(pc.CreateBy, 0) AS CreateBy,
		ISNULL(pcd.RowID, 0) AS ActionDtlRowID,
		ISNULL(pc.RowID, 0) AS PitContactRID,
		'PIT_PERSONALIZED_CONTACT_TYPE' AS RecType,
		lui.RecCode AS ItemCode,
		lui.Title,
		ISNULL(pcd.ContactValue, '') AS ContactValue,
		ISNULL(pc.UpdBy, 0) AS UpdBy,
		pc.UpdDT AS UpdDT,		
		lui.SeqNo
	FROM dbo.LookUpItem lui
	FULL JOIN dbo.PitContact pc
		ON pc.PitTranRID = @sPitTranRID
	LEFT JOIN dbo.PitContactDtl pcd
		ON pcd.PitContactRID = pc.RowID
		AND pcd.ItemCode = lui.RecCode
		AND pcd.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	WHERE lui.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND lui.RecStatus = 'A'

	-- 接觸內容
	INSERT INTO #sPitContactList
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitTranRID,
	    CrtTimestamp,
	    PitAuthType,
	    ReferRID,
	    CustName,
	    ContactDetail,
	    RecStatus,
	    CreateBy,
	    ActionDtlRowID,
	    PitContactRID,
	    RecType,
	    ItemCode,
	    Title,
	    ContactValue,
	    UpdBy,
	    UpdDT,
	    SeqNo
	)
	SELECT 
		ISNULL(pc.RowID, 0) AS RowID,
		ISNULL(pc.CompNo, 0) AS CompNo,
		ISNULL(pc.CageCodeIn, '') AS CageCodeIn,
		@pPitTranRID AS PitTranRID,
		pc.CrtTimestamp AS CrtTimestamp,
		ISNULL(pc.PitAuthType, '') AS PitAuthType,
		ISNULL(pc.ReferRID, 0) AS ReferRID,
		ISNULL(pc.CustName, N'')AS CustName,
		ISNULL(pc.ContactDetail, '') AS ContactDetail,
		ISNULL(pc.RecStatus, 'A') AS RecStatus,
		ISNULL(pc.CreateBy, 0) AS CreateBy,
		ISNULL(pcd.RowID, 0) AS ActionDtlRowID,
		ISNULL(pc.RowID, 0) AS PitContactRID,
		'PIT_CONTACT_CONTENT_TYPE' AS RecType,
		lui.RecCode AS ItemCode,
		lui.Title,
		ISNULL(pcd.ContactValue, '') AS ContactValue,
		ISNULL(pc.UpdBy, 0) AS UpdBy,
		pc.UpdDT AS UpdDT,		
		lui.SeqNo
	FROM dbo.LookUpItem lui
	FULL JOIN dbo.PitContact pc
		ON pc.PitTranRID = @sPitTranRID
	LEFT JOIN dbo.PitContactDtl pcd
		ON pcd.PitContactRID = pc.RowID
		AND pcd.ItemCode = lui.RecCode
		AND pcd.RecType = 'PIT_CONTACT_CONTENT_TYPE' 
	WHERE lui.RecType = 'PIT_CONTACT_CONTENT_TYPE' AND lui.RecStatus = 'A'

	SELECT
		spcl.RowID,
		spcl.CompNo,
		spcl.CageCodeIn,
		spcl.PitTranRID,
		spcl.CrtTimestamp,
		spcl.PitAuthType,
		spcl.ReferRID,
		spcl.CustName,
		spcl.ContactDetail,
		spcl.RecStatus,
		spcl.CreateBy,
		spcl.ActionDtlRowID,
		spcl.PitContactRID,
		spcl.RecType,
		spcl.ItemCode,
		spcl.Title,
		spcl.ContactValue,
		spcl.UpdBy,
		spcl.UpdDT,
		spcl.SeqNo
	FROM #sPitContactList spcl
	ORDER BY 
	spcl.RecType, spcl.SeqNo


	IF OBJECT_ID('tempdb..#sPitContactList') IS NOT NULL 
	DROP TABLE #sPitContactList

END

GO
