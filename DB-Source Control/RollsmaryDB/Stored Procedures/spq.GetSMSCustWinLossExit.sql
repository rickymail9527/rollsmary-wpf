SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	)
	SELECT @sRelateCustWLRID = (CASE WHEN ISNULL(cwt.wRelateCustWLTranRID, 0)= 0 THEN RowID ELSE wRelateCustWLTranRID END), @sRollTranNo = cwt.wRollTranNo FROM cteAllCustWinLossTran cwt WHERE cwt.RowID = @pRowID
      
	;WITH cteAllCustWinLossTran AS (
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wWinLoss FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID, wRollTranNo, wWinLoss FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	) 
	SELECT @sTotalCustWinLoss = SUM(isnull(wWinLoss,0)) FROM cteAllCustWinLossTran ecwlt WHERE (ecwlt.RowID = @sRelateCustWLRID OR ecwlt.wRelateCustWLTranRID = @sRelateCustWLRID) AND ecwlt.wRollTranNo = @sRollTranNo 

	;WITH cteAllCustWinLossTran AS (
		SELECT RowID,wCapitalRemark, wLeaveRemark, wCurrCode, wOperateType, wSMSRemark, wShowSMSRemark, wPlayType, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID,wCapitalRemark, wLeaveRemark, wCurrCode, wOperateType, wSMSRemark, wShowSMSRemark, wPlayType, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	)
	SELECT 
		wCustName = mc.wCustCName,
		wCapitalRemark = wCapitalRemark,
		wLeaveRemark = wLeaveRemark,
		wCurrCode = wCurrCode,
		wCustWinLoss = @sTotalCustWinLoss,
		cwt.wOperateType,
		cwt.wSMSRemark, 'Y' as wShowSMSRemark,
		cwt.wPlayType
	FROM cteAllCustWinLossTran cwt WITH (NOLOCK)
	INNER JOIN dbo.mCustomer mc ON cwt.wCustomerRid = mc.RowID
	WHERE cwt.RowID = @pRowID
	
		
END
GO
