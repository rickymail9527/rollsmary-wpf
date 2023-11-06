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
		(@pCustomerID = '' OR c.CustomerID = @pCustomerID)		
		AND (@pRecStatus = 'N' OR ci.RecStatus = @pRecStatus)
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY tResult.RowID
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END
GO
