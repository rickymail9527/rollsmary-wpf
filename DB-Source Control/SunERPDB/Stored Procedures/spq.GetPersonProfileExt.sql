SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPersonProfileExt]
	@pPersonProfileRID	BIGINT = 0,
	@pExtType		    VARCHAR(30) = ''

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sPersonProfileRID BIGINT = @pPersonProfileRID,
        @sExtType VARCHAR(30) = @pExtType;
	/*
	DECLARE @sResult TABLE (
		RowID			        BIGINT, 
		PersonProfileRID		BIGINT, 
		ExtType                 VARCHAR(30),
		ExtValue                NVARCHAR(300),
		RecStatus               CHAR(1),
		UpdBy                   BIGINT,
		UpdDT                   DATETIME2(7),
		CrtBy                   BIGINT,
		CrtTimestamp            DATETIME2(7)
	)
	SELECT * FROM @sResult */

	SELECT 
		ppe.RowID,
        ppe.PersonProfileRID,
		ppe.ExtType,
		ppe.ItemCode,
		ppe.ExtValue,
		ppe.RecStatus,
		ppe.UpdBy,
		ppe.UpdDT,
		ppe.CrtBy,
		ppe.CrtTimestamp
	FROM dbo.PersonProfileExt AS ppe
	INNER JOIN dbo.PersonProfile AS pp
		ON pp.RowID = ppe.PersonProfileRID
	WHERE 
		(@pPersonProfileRID = '' OR ppe.PersonProfileRID = @pPersonProfileRID)
		AND (@sExtType = '' OR ppe.ExtType = @sExtType)
		AND ppe.RecStatus = 'A'
END

GO
