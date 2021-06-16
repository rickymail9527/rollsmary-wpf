SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanLitigateDtl_ByLitigateRID]
/*
	Description:
	************
	訴訟情況LIST

	Remarks: 
	********

	Example Execution:
	******************
	exec [spq].[GetCashLoanLitigateDtl_ByLitigateRID] 10000000010000
	*/
    @pLitigateRID			BIGINT
AS
BEGIN
    SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		RecDate				DATE,
		RecRemark			nvarchar(2000)
	)
	*/

	DECLARE @sLitigateRID BIGINT = @pLitigateRID

	SELECT clld.RowID,
	clld.RecDate,
	clld.RecRemark
	FROM dbo.CashLoanLitigateDtl AS clld 
	WHERE clld.LitigateRID = @sLitigateRID
	AND clld.RecStatus = 'A'
	ORDER BY clld.RecDate desc
END
GO
