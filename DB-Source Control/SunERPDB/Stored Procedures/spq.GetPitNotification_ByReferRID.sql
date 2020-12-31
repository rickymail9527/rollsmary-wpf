SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitNotification_ByReferRID]
	@pReferRID		BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 		
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CrtTimestamp	DATETIME2(7), 
		PitDate			DATE, 
		ReferRID		BIGINT, 
		TableRID		BIGINT, 
		FollowBy		BIGINT, 
		RecType			VARCHAR(30), 
		ContentMsg		NVARCHAR(500),
		RecStatus		CHAR(1), 
		IsRead			CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordCount		INT
	)
	--*/

   
	;WITH tResult AS (
	SELECT 
		pn.RowID,        
        pn.CompNo,
        pn.CageCodeIn,
        pn.CrtTimestamp,
        pn.PitDate,
        pn.ReferRID,
		pn.TableRID,
        pn.FollowBy,
        pn.RecType,
		pn.ContentMsg,
        pn.RecStatus,
        pn.IsRead,
        pn.UpdBy,
        pn.UpdDT
	FROM dbo.PitNotification pn	
	WHERE 
		pn.ReferRID = @pReferRID
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
	
END
GO
