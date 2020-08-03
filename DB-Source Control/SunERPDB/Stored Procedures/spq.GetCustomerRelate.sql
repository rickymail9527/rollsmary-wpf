SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerRelate]
	@pCustomerID	VARCHAR(14) = '',
	@pAgentCodeIn	VARCHAR(14) = '',
	@pRecStatus		CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

DECLARE @sCustomerID VARCHAR(14) = @pCustomerID,
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
    @sRecStatus CHAR(1) = @pRecStatus,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		CustomerRID		BIGINT, 
		CustomerID		VARCHAR(14), 
		AgentCodeIn		VARCHAR(14), 
		RecStatus		CHAR(1), 
		RecType			VARCHAR(20),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),		
		RecordCount		INT
	)
	--*/

    ;WITH tResult AS (
	SELECT 
		cr.CustomerRID,
		c.CustomerID,		
        cr.AgentCodeIn,
        cr.RecStatus,
		cr.RecType,
        cr.UpdBy,
        cr.UpdDT
	FROM dbo.CustomerRelate cr
	INNER JOIN dbo.Customer c
		ON c.RowID = cr.CustomerRID
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)
		AND (@sAgentCodeIn = '' OR cr.AgentCodeIn = @sAgentCodeIn)
		AND (@sRecStatus = 'N' OR cr.RecStatus = @sRecStatus)
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.CustomerRID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
END


GO
