SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec  [spq].[GetRollingCenterSourceHistory_RollingCard] '20180517160341687_1000_CRL',''
CREATE PROCEDURE  [spq].[GetRollingCenterSourceHistory_RollingCard]
	/*
		版面:一條龍管理 --> 一條龍管理修改
	*/
	@pBatchGuid AS VARCHAR(30),
	@pGuid AS VARCHAR(30)
	
AS
	Begin
	SET NOCOUNT ON;

			
		;WITH cteRollCent AS (
			 SELECT DISTINCT rcd.wBatchGuid, rcd.wGuid, rcd.wCurrCode, rcd.wRefNo, rc.wAgentCodeIn
			 FROM  dbo.eRollingCentre rc
		     INNER JOIN dbo.eRollingCentreDtl rcd
			 ON rc.wBatchGuid = rcd.wBatchGuid 
			 AND rcd.wType = 'ROLLING'
			 WHERE rc.wBatchGuid = @pBatchGuid
			 AND (rcd.wGuid = @pGuid OR ISNULL(@pGuid,'') ='') 
			 Group By rcd.wBatchGuid, rcd.wGuid, rcd.wCurrCode, rcd.wRefRid, rcd.wRefNo, rc.wAgentCodeIn
		),
		 cteRollTran AS(
			SELECT rc.wBatchGuid, ert.RowID AS wRefRid, ert.wTranNo AS wRefNo , ert.wCardCode, SUM(ert.wRolling) AS wRolling, SUM(ert.wRollingKey) AS wRollingKey, MIN(ert.wInDateTime) AS wInDateTime , MAX(ert.wOutDateTime) AS wOutDateTime, ert.wStatus AS wCardStatus
			 FROM cteRollCent rc 
			 INNER JOIN  dbo.eRollTran ert
			 ON rc.wRefNo = ert.wTranNo
			 GROUP BY rc.wBatchGuid, ert.wTranNo, ert.wCardCode, ert.wStatus, ert.RowID, ert.wTranNo

		),
		 cteSuspend AS (
			SELECT rcd.wRefNo, 'Y' AS wIsSuspend
			FROM  cteRollTran rc 
			INNER JOIN dbo.eRollingCentreDtl rcd
			ON rcd.wRefNo = rc.wRefNo AND wType = 'R_SUSPEND' AND rc.wBatchGuid = rcd.wBatchGuid
			AND rc.wCardStatus = 'O' AND rcd.wStatus = 'O'
		 )
		 SELECT DISTINCT rc.wBatchGuid, rc.wGuid, rc.wAgentCodeIn, rc.wCurrCode, rt.wRefRid, rt.wRefNo, rt.wRolling, rt.wRollingKey,
			rt.wCardCode, rt.wInDateTime, rt.wOutDateTime, rt.wCardStatus, ISNULL(sp.wIsSuspend, 'N') AS wIsSuspend,
			a.wAgentCode, a.wAgentCode_Display, a.wCName AS wAgentCName
		 FROM cteRollCent rc
		 INNER JOIN cteRollTran rt
		 ON rc.wRefNo = rt.wRefNo
		 LEFT JOIN cteSuspend sp
		 ON sp.wRefNo = rc.wRefNo
		 LEFT JOIN mAgent a
		ON a.wAgentCodeIn = rc.wAgentCodeIn 
		
		
	END

GO
