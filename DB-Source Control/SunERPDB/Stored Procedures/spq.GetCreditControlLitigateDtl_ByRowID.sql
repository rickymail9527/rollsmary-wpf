SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlLitigateDtl_ByRowID]
/*
	Description:
	************
	訴訟情況 Popup

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCreditControlLitigateDtl_ByRowID] 80000000010001


	*/
	@pRowID			BIGINT
    
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRowID BIGINT = @pRowID

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		AgentCodeIn			VARCHAR(14),
		CreditLitigateRID	BIGINT,
		CrtTimestamp		DATETIME2(7),
		RecDate				DATE,
		RecRemark  			NVARCHAR(2000),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7)
	)
	*/
	

	SELECT 
	ccld.RowID,
    ccld.CreditLitigateRID,
    ccld.CrtTimestamp,
    ccld.RecDate,
    ccld.RecRemark,
    ccld.UpdBy,
    ccld.UpdDT
	FROM dbo.CreditControlLitigateDtl ccld
	WHERE
    ccld.RowID = @sRowID

	
	
	
END
GO
