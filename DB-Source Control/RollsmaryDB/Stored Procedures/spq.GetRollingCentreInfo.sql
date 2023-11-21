SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


--exec [spq].[GetRollingCentreAgentInfo] 0,'1000048719','','','','O'
CREATE PROCEDURE [spq].[GetRollingCentreInfo] 
	/*
		版面:一條龍管理修改
	*/
	@pBatchGuid AS VARCHAR(30)=''
	
AS
	BEGIN
	SET NOCOUNT ON;

		SELECT  rc.wRefNo, rc.RowID, rc.wAgentCodeIn, rc.wBatchGuid, rc.wChipCode, rc.wCurrCode, rc.wSettleCurrCode, rc.wIsSkipNation,
			rc.wRateType, rc.wStatus, rc.wSystage ,min(rcd.wCurDateTime) AS wCurDateTime , rc.wCompNo, MAX(ISNULL(rt.wAgentStaffName,'')) AS wAgentStaffName,
			rc.wFxRate, rc.wRemark,rc.wCustomerRid,rc.wDepositor,rc.wIDNo, rc.wIsOneToOneProgram, rc.wIsHiddenPlay
		FROM eRollingCentre rc
		INNER JOIN eRollingCentreDtl rcd	
		ON rc.wBatchGuid = rcd.wBatchGuid	
		LEFT JOIN eRollTran rt
		ON rcd.wType = 'ROLLING' 
		AND rcd.wRefNo = rt.wTranNo
		WHERE rc.wBatchGuid = @pBatchGuid
		GROUP BY rc.RowID, rc.wAgentCodeIn, rc.wBatchGuid, rc.wChipCode, rc.wCurrCode, rc.wSettleCurrCode, rc.wIsSkipNation,
			rc.wRateType, rc.wStatus, rc.wSystage,rc.wRefNo, rc.wCompNo,rc.wFxRate, rc.wRemark,rc.wCustomerRid,rc.wDepositor,rc.wIDNo, rc.wIsOneToOneProgram, rc.wIsHiddenPlay
		
	END





GO
