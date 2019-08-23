SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSCRMCashTransferCounter]
(
	/*
		exec dbo.spqGetSMSCustChip 3400010001
	*/
	@pGuid AS VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	SELECT sc.wTransferSMSName, scc.wTel FROM CRM.dbo.eCashTransfer ect
	LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = ect.wInCounterRid
	LEFT JOIN CRM.dbo.mServiceCounterContact scc ON sc.RowID = scc.wSeriverCounterRid
	WHERE ect.wTransferGUID = @pGuid

END




GO
