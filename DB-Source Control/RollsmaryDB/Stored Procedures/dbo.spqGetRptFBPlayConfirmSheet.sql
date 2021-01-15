SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetRptFBPlayConfirmSheet] @pRefNo varchar(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

-------------------------------------------------------------------------------------------------------------
--Get Diff Digit & Diff Base

DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0
SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM  fnGetBPlayDiffDigit ((SELECT top 1 wCompNo FROM eFBPlayTranSettle WHERE wRefNo = @pRefNo GROUP BY wCompNo))

	;WITH tmpData
	AS (
		SELECT bp.RowID
			,bp.wRefNo
			,bp.wAgentCodeIn
			,bpd.wGameSite
			,bpd.wCapitalType
			,bp.wCurDateTime
			,MAX(bpd.wCapital) as wCapital
			,bpd.wCustType
			,isnull(bp.wCapLimit, 'N') AS wCapLimit
			,isnull(bp.wCapLimitAmt, 0) AS wCapLimitAmt
			,bp.wCompCommRate * 100 AS wCompCommRate
			,SUM(bpd.wRolling) AS wRolling
			,SUM(CASE WHEN bpd.wSeqNo = bp.wLastSeqNo THEN bpd.wTableCheckOutAmt ELSE 0 END) AS wTableCheckOutAmt
			,SUM(bpd.wWinLoss) as wWinLoss
			,bp.wLastSeqNo
			,bp.wGuarantor
		FROM eFBPlayTran AS bp
		INNER JOIN eFBPlayTranDtl AS bpd
			ON bp.RowID = bpd.wFBPlayTranRID
		WHERE bp.wRefNo = @pRefNo
		GROUP BY bp.RowID
			,bp.wRefNo
			,bp.wAgentCodeIn
			,bpd.wGameSite
			,bpd.wCapitalType
			,bp.wCurDateTime
			,bpd.wCustType
			,bp.wCapLimit
			,bp.wCapLimitAmt
			,bp.wCompCommRate
			,bp.wLastSeqNo
			,bp.wGuarantor
		)


	SELECT bp.wRefNo
		,bp.wAgentCodeIn
		,bp.wGameSite
		,mc.wCName AS wGameSiteCName
		,ag.wAgentCode
		,ag.wCName
		,bp.wCapitalType
		,bp.wCurDateTime
		,bp.wCapital
		,bp.wCustType
		,isnull(bp.wCapLimit, 'N') AS wCapLimit
		,isnull(bp.wCapLimitAmt, 0) AS wCapLimitAmt
		,isnull(bpa.wRatio,0) AS wRatio
		,bp.wCompCommRate AS wCommRate
		,isnull((
				--	1 as 公司 
				--	2 as 股東 
				-->=3 as 公司 + 股東
				SELECT SUM(CASE WHEN wParticipantName = N'公司' THEN 1 ELSE 2 END) AS wParticipant
				FROM eFBPlayTranAgent AS bpa
				where bp.RowID = bpa.wFBPlayTranRID
				AND bpa.wAgentCodeIn != bp.wAgentCodeIn
				AND (bpa.wRatio > 0 OR bpa.wShareRatio > 0)
				), 0) AS wParticipant
		,bps.wCurDateTime AS wSettleDateTime
		,bp.wRolling
		,bps.wCapitalCommission
		,bp.wTableCheckOutAmt
		,bp.wWinLoss
		,bps.wCapitalRealWinLoss - bps.wCapitalCommission AS wCapitalWinLoss
		,CASE WHEN bps.wCapitalRealWinLoss > 0 THEN 
				ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) 
			  WHEN (ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) - bps.wCapitalRealWinLoss)  > 0 THEN 
				bps.wCapitalRealWinLoss - ABS(@sDiffBase - (ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) - bps.wCapitalRealWinLoss))
			  ELSE bps.wCapitalRealWinLoss END AS wCapitalRealWinLoss
		,isnull((
				SELECT SUM(isnull(wAmount, 0)) AS wTips
				FROM eFBPlayTranDtlInOut AS bpio
				WHERE bpio.wFBPlayTranDtlRID in 
				(SELECT RowID FROM eFBPlayTranDtl AS bpd WHERE bpd.wFBPlayTranRID = bp.RowID)
				), 0) AS wTips
		,(
				SELECT CASE WHEN isnull(wAmount, 0) > 0 THEN CONVERT(VARCHAR(20),FORMAT(isnull(wAmount, 0) / 10000,'##,##0.####')) + N'萬           ' END 
				FROM eFBPlayTranDtlInOut AS bpio
				WHERE bpio.wFBPlayTranDtlRID in 
				(SELECT RowID FROM eFBPlayTranDtl AS bpd WHERE bpd.wFBPlayTranRID = bp.RowID)
				FOR XML PATH('')
				) AS wTipsStr
		--,isnull(iou.wAmount, 0) AS wAmount
		,0.00 AS wAmount
		,(
			SELECT CASE WHEN wRemark IS NULL THEN '' ELSE wRemark END
			FROM eFBPlayTranDtl bpd2
			WHERE bp.RowID = bpd2.wFBPlayTranRID
			GROUP BY wRemark
			FOR XML PATH('')
			) AS wRemark
		,isnull((	--ONLY 股東
			SELECT ma.wAgentCode + ' - ' + convert(varchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM eFBPlayTranAgent AS bpa
			LEFT JOIN mAgent ma on 
			bpa.wAgentCodeIn = ma.wAgentCodeIn
			where bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName != N'公司'
			FOR XML PATH('')
			),'') AS wParticipantStr
		,isnull((	--ONLY 公司佔成
			SELECT convert(varchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM eFBPlayTranAgent AS bpa
			where bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName = N'公司'
			FOR XML PATH('')
			),'') AS wCompStr
		,bp.wGuarantor
		,ISNULL(ect.wAmount,0) AS wHoldAmt
		,bpd.wOpenBalanceRemark
	FROM tmpData AS bp
	LEFT JOIN eFBPlayTranDtl AS bpd 
		ON bp.RowID = bpd.wFBPlayTranRID
			AND bpd.wSeqNo = bp.wLastSeqNo
	LEFT JOIN eFBPlayTranAgent AS bpa
		ON bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn = bp.wAgentCodeIn
	LEFT JOIN mAgent AS ag
		ON bp.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCompany AS mc
		ON mc.wCompNo = bp.wGameSite
	LEFT JOIN eCapitalTran ect 
		ON ect.wFBPlayRefNo = bp.wRefNo
			AND ect.wType = 'H' AND ect.wTranType = 'CS' AND ect.wStatus = 'O'
	LEFT JOIN eFBPlayTranSettle AS bps
		ON bp.wRefNo = bps.wRefNo
			AND bps.wType = 'COMP'
			AND bps.wFBPlayAgentCodeIn = bp.wAgentCodeIn
END




GO
