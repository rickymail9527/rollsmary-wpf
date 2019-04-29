SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCenterSourceHistoryICR_RollingCard]
	/*
		版面:一條龍管理 --> 一條龍管理修改 --> PopupRollingCenterICRViewModel
	*/
	@pBatchGuid AS VARCHAR(30),
	@pRefNo AS VARCHAR(30),
	@pSourceType  AS VARCHAR(30) 
	
AS
	Begin
	SET NOCOUNT ON;
		;WITH cteRollCent AS (
			SELECT SUM(rcd.wAmount) AS wAmount, SUM(rcd.wTotSetAmt) AS wTotSetAmt, rcd.wBatchGuid, rcd.wGuid, rcd.wCurrCode, rcd.wRefNo, rc.wAgentCodeIn
			FROM  dbo.eRollingCentre rc
			INNER JOIN dbo.eRollingCentreDtl rcd
			ON rc.wBatchGuid = rcd.wBatchGuid 
			AND rcd.wType = 'ROLLING'
			WHERE rc.wBatchGuid = @pBatchGuid
			Group By rcd.wBatchGuid, rcd.wGuid, rcd.wCurrCode, rcd.wRefNo, rc.wAgentCodeIn
		),
		cteRollTran AS(
		SELECT rc.wBatchGuid, ert.wTranNo, ert.wCardCode, ert.wInDateTime, ert.wOutDateTime, ert.wStatus AS wCardStatus
			FROM cteRollCent rc 
			INNER JOIN  dbo.eRollTran ert
			ON rc.wRefNo = ert.wTranNo
		),
		cteICR AS(
			SELECT rt.wTranNo, ch.wRefNo AS wICRRefNo, rd.wType AS wICRType, ch.wAmount AS wICRAmount, ch.wGuid AS wICRGuid, 
				ch.wCurrCode AS wICRCurrCode, ch.wStatus AS wICRStatus
			FROM cteRollTran rt
			INNER JOIN dbo.eRollingCentreDtl ch
			ON ch.wBatchGuid = rt.wBatchGuid AND wType = 'ECHIP_I' AND wStatus ='O'
			INNER JOIN dbo.eRollingCentreDtl rd
			ON rd.wBatchGuid = ch.wBatchGuid AND rd.wGuid = ch.wGuid AND rt.wTranNo = rd.wRefNo 
			WHERE ((@pSourceType ='ROLLING' AND rd.wRefNo = @pRefNo)	
					OR
					(@pSourceType = 'ICR' AND ch.wRefNo = @pRefNo))
					OR
					@pRefNo = '' AND @pSourceType = ''
			
		)
		
		SELECT rc.wBatchGuid, rc.wGuid, rc.wAgentCodeIn, rc.wCurrCode, rc.wRefNo, rc.wAmount, rc.wTotSetAmt,
		rt.wCardCode, rt.wInDateTime, rt.wOutDateTime, rt.wCardStatus, icr.*,
		a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName
		FROM cteRollCent rc
		INNER JOIN cteRollTran rt
		ON rc.wRefNo = rt.wTranNo
		INNER JOIN cteICR icr
		ON icr.wTranNo = rt.wTranNo
		LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rc.wAgentCodeIn 
		
		
	END





		
		




	
GO
