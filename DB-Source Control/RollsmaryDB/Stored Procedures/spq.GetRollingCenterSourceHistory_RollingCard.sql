SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec  [spq].[GetRollingCenterSourceHistory_RollingCard] '20180517160341687_1000_CRL',''
CREATE PROCEDURE  [spq].[GetRollingCenterSourceHistory_RollingCard]
	/*
		版面:一條龍管理 --> 一條龍管理修改
		退上月碼ON/OFF: 轉碼月份為 本月或上月 + 帳房日期為1-3號
	*/
	@pBatchGuid AS VARCHAR(30)
	,@pWithCheckout AS CHAR(1) = 'Y' -- Y = 要埋CHECKOUT, N = 只要在場
	
AS

--DECLARE

--@pBatchGuid AS VARCHAR(30) = '20191230213815629_2900_CRL'
--	,@pWithCheckout AS CHAR(1) = 'N'

	Begin
	SET NOCOUNT ON;

		--退上月碼BTN 只會出現係每月頭2日
		DECLARE @sRtnLastMthRollingOnOff CHAR(1)

		SELECT @sRtnLastMthRollingOnOff = CASE WHEN DATEDIFF(DAY,sp.wStartDate, cs.wDate) <= 1 THEN 'Y' ELSE 'N' END
		FROM eRollingCentre rc
		INNER JOIN dbo.eCompShift cs
		ON cs.wCompNo = rc.wCompNo
		AND cs.wComplete = 0
		INNER JOIN mSettlePeriod sp
		ON rc.wCompNo = sp.wCompNo
		AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
		WHERE rc.wBatchGuid = @pBatchGuid

		;WITH cteRollCent AS (
			 SELECT 
				DISTINCT rcd.wBatchGuid, rcd.wCurrCode, rcd.wRefNo, rc.wAgentCodeIn, rcd.wCompNo, CASE WHEN rcdout.wStatus = 'S' THEN rcdout.wGuid ELSE '' END AS wExchangeGuid, CASE WHEN rcdout.wStatus = 'O' THEN 'Y' ELSE 'N' END AS wCanReExchange,
				rt.wProgramCentreRID, CASE WHEN pc.ProgramRID > 0 THEN CONCAT(pc.RefNo, ' - ', p.ProgramName) ELSE NULL END AS ProgramName
			 FROM  dbo.eRollingCentre rc
		     INNER JOIN dbo.eRollingCentreDtl rcd
			 ON rc.wBatchGuid = rcd.wBatchGuid 
			 AND rcd.wType = 'ROLLING'
			 LEFT JOIN eRollingCentreDtl rcdout
			 ON rcd.wBatchGuid = rcdout.wBatchGuid
			 AND rcdout.wType = 'CHECKOUT'
			 AND rcd.wRefNo = rcdout.wRefNo
			 AND rcdout.wStatus != 'V'
			 INNER JOIN eRollTran rt
			 ON rcd.wRefNo = rt.wTranNo
			 LEFT JOIN SUNERP.dbo.ProgramCentre pc WITH(NOLOCK)
			 ON rt.wProgramCentreRID = pc.RowID
			 LEFT JOIN SUNERP.dbo.Program p WITH(NOLOCK) 
			 ON p.RowID = pc.ProgramRID
			 WHERE rc.wBatchGuid = @pBatchGuid
			 AND (@pWithCheckout = 'Y' OR (@pWithCheckout = 'N' AND rt.wStatus = 'O'))
			 Group By rcd.wBatchGuid, rcd.wCurrCode, rcd.wRefRid, rcd.wRefNo, rc.wAgentCodeIn, rcd.wCompNo, rcdout.wGuid, rcdout.wStatus, rt.wStatus, rt.wProgramCentreRID, pc.RefNo, pc.ProgramRID, p.ProgramName
		),
		 cteRollTran AS(
			SELECT rc.wBatchGuid,
				   ert.RowID AS wRefRid,
				   ert.wTranNo AS wRefNo,
				   ert.wCardCode,
				   SUM(ertd.wRolling) AS wRolling,
				   SUM(CASE WHEN ertd.wSetType = 'KEY' THEN ertd.wRolling ELSE 0 END) AS wRollingKey,
				   MIN(ert.wInDateTime) AS wInDateTime,
				   MAX(ert.wOutDateTime) AS wOutDateTime,
				   ert.wStatus AS wCardStatus,
				   MIN(ertd.wYear + ertd.wMonth) AS wMinYearMth,
				   MAX(ertd.wYear + ertd.wMonth) AS wMaxYearMth,
				   msp.wYear + msp.wMonth AS wCurYearMth, 
				   wExchangeGuid,
				   ert.wRefNoBPlay,
				   ert.wRefNoOperate,
				   ert.wRefNoForeign,
				   ert.wIsCheckOutSettle,
				   ert.wCompNo
			FROM cteRollCent rc
				INNER JOIN dbo.eRollTran ert
					ON rc.wRefNo = ert.wTranNo
				INNER JOIN dbo.eRollTranDtl ertd
					ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.eCompShift ecs
					ON ert.wCageCodeIn = ecs.wCageCodeIn
					AND ecs.wComplete = '0'
				INNER JOIN dbo.mSettlePeriod msp
					ON msp.wCageCodeIn = ecs.wCageCodeIn
					AND ecs.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			GROUP BY rc.wBatchGuid,
					 ert.wTranNo,
					 ert.wCardCode,
					 ert.wStatus,
					 ert.RowID,
					 ert.wTranNo,					
					 wExchangeGuid,
					 ert.wRefNoBPlay,
					 ert.wRefNoOperate,
					 ert.wRefNoForeign,
					 ert.wIsCheckOutSettle,
					 msp.wYear,
					 msp.wMonth,
					 ert.wCompNo
		), cteCheckOutSettle AS (
			SELECT rt.wBatchGuid, rt.wRefRid, rt.wRefNo, COUNT(estids.RowID) AS wCnt
			FROM cteRollTran rt
			INNER JOIN dbo.eSettleTranInstantDtlSum estids
				ON rt.wRefRid = estids.wReferRID
			INNER JOIN dbo.eSettleTranInstant esti
				ON estids.wSettleTranNo = esti.wSettleTranNo
			WHERE 
				esti.wType = 'NORMAL'
				AND esti.wSettleType = 'RI'
				AND estids.wTranType = 'D'
			GROUP BY rt.wBatchGuid, rt.wRefRid, rt.wRefNo
		),
		 cteSuspend AS (
			SELECT rcd.wRefNo, 'Y' AS wIsSuspend
			FROM  cteRollTran rc 
			INNER JOIN dbo.eRollingCentreDtl rcd
			ON rcd.wRefNo = rc.wRefNo AND wType = 'R_SUSPEND' AND rc.wBatchGuid = rcd.wBatchGuid
			AND rcd.wStatus = 'O'
		 )
		SELECT DISTINCT
			rc.wBatchGuid,
			'' AS wGuid,
			rc.wAgentCodeIn,
			rc.wCurrCode,
			rt.wRefRid,
			rt.wRefNo,
			rt.wRolling,
			rt.wRollingKey,
			rt.wCardCode,
			rt.wInDateTime,
			rt.wOutDateTime,
			rt.wCardStatus,
			ISNULL(sp.wIsSuspend, 'N') AS wIsSuspend,
			a.wAgentCode,
			a.wAgentCode_Display,
			a.wCName AS wAgentCName,
			rc.wCompNo,
			rc.wExchangeGuid,
			wCanReExchange,
			CASE
				WHEN FORMAT(DATEADD(MONTH, 1, rt.wMaxYearMth + '01'), 'yyyyMM') >= rt.wCurYearMth
					AND rt.wMinYearMth < rt.wCurYearMth THEN
					@sRtnLastMthRollingOnOff
				ELSE
					'N'
			END AS wCanRtnLastMthRolling,
			wRefNoBPlay,
			wRefNoOperate,
			wRefNoForeign,
			rc.wProgramCentreRID,
			rc.ProgramName AS wProgramName,
			CASE WHEN rt.wCardStatus = 'C' AND wCanReExchange = 'N' AND ISNULL(co.wCnt,0) = 0 THEN rt.wIsCheckOutSettle ELSE 'N' END AS wIsCheckOutSettle --已離場 及 已交易先可以即出....即出後不能再即出 
	FROM cteRollCent rc
		INNER JOIN cteRollTran rt
			ON rc.wRefNo = rt.wRefNo
		LEFT JOIN cteSuspend sp
			ON sp.wRefNo = rc.wRefNo
		LEFT JOIN cteCheckOutSettle co
			ON rt.wRefNo = co.wRefNo
		LEFT JOIN mAgent a
			ON a.wAgentCodeIn = rc.wAgentCodeIn
	ORDER BY rt.wOutDateTime DESC,
				rt.wInDateTime DESC;
		
		
	END













GO
