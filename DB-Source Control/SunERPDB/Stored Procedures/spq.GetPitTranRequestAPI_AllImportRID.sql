SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPitTranRequestAPI_AllImportRID] (
	/*
	版面：iPad查數易APPS cancel 時拎哂所有importRID pass俾查數易APP做cancel API

	EXEC [spq].[GetPitTranRequestAPI_AllImportRID] 1000000002
	*/
	@pImportRID			BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE 
	@sImportRID			BIGINT = @pImportRID,
	@sUUID		VARCHAR(30) = ''
	    
	
	/*
		DECLARE @sResult TABLE (
		ImportRID  VARCHAR(500)	
	)
	--*/
	
	SELECT @sUUID = UUID FROM dbo.PitTranRequest_Api
	WHERE ImportRID = @sImportRID
	
	SELECT STRING_AGG(ImportRID, ',') AS ImportRID FROM dbo.PitTranRequest_Api
	WHERE UUID = @sUUID
	
END

GO
