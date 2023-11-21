SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCRMCashTransferRefundCounter]
(
    /*
		exec dbo.spqGetSMSCustChip 3400010001
	*/
    @pGuid AS VARCHAR(30)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT sc.wTransferSMSName,
           scc.wTel
    FROM CRM.dbo.eCashTransferRefund AS ectr
        INNER JOIN CRM.dbo.eCashTransfer AS ect
            ON ect.RowID = ectr.wRefRID
        LEFT JOIN CRM.dbo.mServiceCounter AS sc
            ON sc.RowID = ect.wInCounterRid
        LEFT JOIN CRM.dbo.mServiceCounterContact AS scc
            ON sc.RowID = scc.wSeriverCounterRid
    WHERE ectr.wStatus = 'C'
          AND ectr.wTransferGUID = @pGuid;

END;




GO
