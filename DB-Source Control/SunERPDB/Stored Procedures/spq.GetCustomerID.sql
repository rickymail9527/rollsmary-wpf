SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerID]
	@pCustomerID	VARCHAR(14) = '',	
	@pRecStatus		CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerID VARCHAR(14) = @pCustomerID,
        @sRecStatus CHAR(1) = @pRecStatus,
		@sPageSize INT = @pPageSize,
		@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CustomerRID		BIGINT, 
		CustomerID		VARCHAR(14),
		CrtTimestamp	DATETIME2(7), 
		IDType			VARCHAR(10), 
		IDNo			VARCHAR(30), 
		IDNationality	VARCHAR(3), 
		IDName			NVARCHAR(50), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordCount		INT
	)
	--*/

    ;WITH tResult AS (
	SELECT ci.RowID,
           ci.CustomerRID,
		   c.CustomerID,
           ci.CrtTimestamp,
           ci.IDType,
           ci.IDNo,
           ci.IDNationality,
           ci.IDName,
           ci.RecStatus,
           ci.UpdBy,
           ci.UpdDT
	FROM dbo.CustomerID ci
	INNER JOIN dbo.Customer c
		ON c.RowID = ci.CustomerRID
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)		
		AND (@sRecStatus = 'N' OR ci.RecStatus = @sRecStatus)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
END

GO
