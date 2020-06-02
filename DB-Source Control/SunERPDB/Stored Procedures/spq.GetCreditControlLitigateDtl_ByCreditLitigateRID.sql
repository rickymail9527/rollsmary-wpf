SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlLitigateDtl_ByCreditLitigateRID]
/*
	Description:
	************
	訴訟情況LIST

	Remarks: 
	********

	Example Execution:
	******************
	exec [spq].[GetCreditControlLitigateDtl_ByCreditLitigateRID] 10000000010000
	*/
    @pCreditLitigateRID			BIGINT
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

	DECLARE @sCreditLitigateRID BIGINT = @pCreditLitigateRID

	SELECT ccld.RowID,
	ccld.RecDate,
	ccld.RecRemark
	FROM dbo.CreditControlLitigateDtl AS ccld
	WHERE ccld.CreditLitigateRID = @sCreditLitigateRID
	AND ccld.RecStatus = 'A'
	ORDER BY ccld.RecDate desc
END
GO
