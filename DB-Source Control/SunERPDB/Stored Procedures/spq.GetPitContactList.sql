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
	    ContactDetail		NVARCHAR(1000),
	    RecStatus			CHAR(1),
		CreateBy			BIGINT,

		-- Dtl
		ActionDtlRowID		BIGINT,
		PitContactRID		BIGINT,
		ContactCode			VARCHAR(30),
		ContactTitle		NVARCHAR(50), -- from dbo.LookUpitem
		ContactValue		VARCHAR(50),
		UpdBy				BIGINT, -- Dtl's UpdBy, not Header's ()
	    UpdDT				DATETIME2(7),
		SeqNo				smallint
	);

	*/

	DECLARE 
	@sPitTranRID  BIGINT = @pPitTranRID;

	SELECT 
		ISNULL(pc.RowID, 0) AS RowID,
		ISNULL(pc.CompNo, 0) AS CompNo,
		ISNULL(pc.CageCodeIn, '') AS CageCodeIn,
		ISNULL(pc.PitTranRID, 0) AS PitTranRID,
		pc.CrtTimestamp AS CrtTimestamp,
		ISNULL(pc.ContactDetail, '') AS ContactDetail,
		ISNULL(pc.RecStatus, 'A') AS RecStatus,
		ISNULL(pc.CreateBy, 0) AS CreateBy,
		ISNULL(pcd.RowID, 0) AS ActionDtlRowID,
		ISNULL(pc.RowID, 0) AS PitContactRID,
		lui.RecCode AS ContactCode,
		lui.Title AS ContactTitle,
		ISNULL(pcd.ContactValue, '') AS ContactValue,
		ISNULL(pc.UpdBy, 0) AS UpdBy,
		pc.UpdDT AS UpdDT,		
		lui.SeqNo
	FROM dbo.LookUpItem lui
	FULL JOIN dbo.PitContact pc
		ON pc.PitTranRID = @sPitTranRID
	LEFT JOIN dbo.PitContactDtl pcd
		ON pcd.PitContactRID = pc.RowID
		AND pcd.ContactCode = lui.RecCode
	WHERE lui.RecType='PIT_CONTACT_TYPE' AND lui.RecStatus = 'A'
	ORDER BY lui.SeqNo


END

GO
