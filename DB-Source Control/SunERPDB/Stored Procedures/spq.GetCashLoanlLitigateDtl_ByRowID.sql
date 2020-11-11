SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanlLitigateDtl_ByRowID]
/*
	Description:
	************
	現金借貸 -> 訴訟POPUP --> 訴訟dtl list

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCashLoanlLitigateDtl_ByRowID] 10000000010002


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
		CreditLitigateRID	BIGINT,
		CrtTimestamp		DATETIME2(7),
		RecDate				DATE,
		RecRemark  			NVARCHAR(2000),
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
	    UpdDT				DATETIME2(7)
	)
	*/
	

	SELECT clld.RowID,
           clld.LitigateRID,
           clld.CrtTimestamp,
           clld.RecDate,
           clld.RecRemark,
           clld.RecStatus,
           clld.UpdBy,
           clld.UpdDT FROM dbo.CashLoanLitigateDtl AS clld
	WHERE clld.RowID = @sRowID


	
	
END
GO
