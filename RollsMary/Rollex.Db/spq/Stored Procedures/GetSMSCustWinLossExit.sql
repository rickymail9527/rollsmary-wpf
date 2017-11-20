----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSCustWinLossExit] (
	/*SMS_TABLEROLL
		Select * from mAgent Where wType = 'AGENT' And wStatus='A' And wAgentCode_Old='AA10'
		exec spq.GetSMSCustWinLoss '1600078309'
		exec spq.GetSMSCustWinLoss '1000135167'		
		exec spq.GetSMSCustWinLoss '2600028902'
		*/
	@pRowID AS BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sCustomerRid bigint,
	@sRollTranNo varchar(14),
	@sTotalCustWinLoss numeric(18,4),
	@sRelateCustWLRID bigint

	SELECT @sRelateCustWLRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0)= 0 THEN RowID ELSE wRelateCustWLTranRID END), @sRollTranNo = cwt.wRollTranNo FROM dbo.eCustWinLossTran cwt WHERE cwt.RowID = @pRowID
        
	SELECT @sTotalCustWinLoss = SUM(isnull(wWinLoss,0)) FROM dbo.eCustWinLossTran ecwlt WHERE (ecwlt.RowID = @sRelateCustWLRID OR ecwlt.wRelateCustWLTranRID = @sRelateCustWLRID) AND ecwlt.wRollTranNo = @sRollTranNo 

	SELECT 
		wCustName = mc.wCustCName,
		wCapitalRemark = wCapitalRemark,
		wLeaveRemark = wLeaveRemark,
		wCurrCode = wCurrCode,
		wCustWinLoss = @sTotalCustWinLoss,
		cwt.wOperateType,
		cwt.wSMSRemark, cwt.wShowSMSRemark,
		cwt.wPlayType
	FROM eCustWinLossTran cwt WITH (NOLOCK)
	INNER JOIN dbo.mCustomer mc ON cwt.wCustomerRid = mc.RowID
	WHERE cwt.RowID = @pRowID
	
		
END