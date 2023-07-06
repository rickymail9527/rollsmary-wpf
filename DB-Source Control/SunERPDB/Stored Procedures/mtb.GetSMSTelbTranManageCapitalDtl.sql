SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [mtb].[GetSMSTelbTranManageCapitalDtl]
(
    /*場面開場, 離場SMS*/
    /*
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '1000021365'
		*/
    @pRowID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

	SELECT ttd2.RowID, ttd2.AdmissionID, ttd2.Amount, ttd2.AmountC, ttd2.AmountS, ttd2.AmountI, ttd2.AmountCI, ttd2.AmountMI, ttd2.CrtTimestamp
	FROM dbo.TelebetTranDtl AS ttd 
	INNER JOIN dbo.TelebetTran AS tt ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN dbo.TelebetTranDtl AS ttd2 ON ttd.AdmissionID = ttd2.AdmissionID AND ttd2.ActionType IN ('FUND_IN','FUND_IN_REQUEST','TRANSFER_FUND_IN')
	WHERE ttd.RowID = @pRowID
	ORDER BY ttd2.CrtTimestamp

END
GO
