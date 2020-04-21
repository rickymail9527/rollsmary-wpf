SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptFBPlayConfirmSheet] @pRefNo varchar(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

-------------------------------------------------------------------------------------------------------------
--Get Diff Digit & Diff Base

DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0;

WITH cteAllFBPlayTranSettle AS (
    SELECT wCompNo, wRefNo FROM dbo.eFBPlayTranSettle AS efpts
    --UNION ALL
    --SELECT wCompNo, wRefNo FROM arch.vwFBPlayTranSettle AS vfpts
)
SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM  dbo.fnGetBPlayDiffDigit ((SELECT top 1 wCompNo FROM cteAllFBPlayTranSettle WHERE wRefNo = @pRefNo GROUP BY wCompNo));

	;WITH cteAllFBPlayTran AS (
	   SELECT RowID, wRefNo, wAgentCodeIn, wCurDateTime, wCapLimit, wCapLimitAmt, wCompCommRate, wLastSeqNo, wGuarantor FROM dbo.eFBPlayTran AS efpt
	   --UNION ALL
	   --SELECT RowID, wRefNo, wAgentCodeIn, wCurDateTime, wCapLimit, wCapLimitAmt, wCompCommRate, wLastSeqNo, wGuarantor FROM arch.vwFBPlayTran AS vfpt
	),
	cteAllFBPlayTranAgent AS (
	   SELECT wRatio, wParticipantName, wFBPlayTranRID, wAgentCodeIn, wShareRatio FROM dbo.eFBPlayTranAgent AS efpta
	   --UNION ALL
	   --SELECT wRatio, wParticipantName, wFBPlayTranRID, wAgentCodeIn, wShareRatio FROM arch.vwFBPlayTranAgent AS vfpta
	),
	cteAllFBPlayTranDtl AS (
	   SELECT RowID, wGameSite, wCapitalType, wCapital, wCustType, wRolling, wSeqNo, wTableCheckOutAmt, wWinLoss, wFBPlayTranRID, wRemark, wOpenBalanceRemark FROM dbo.eFBPlayTranDtl AS efptd
	   --UNION ALL
	   --SELECT RowID, wGameSite, wCapitalType, wCapital, wCustType, wRolling, wSeqNo, wTableCheckOutAmt, wWinLoss, wFBPlayTranRID, wRemark, wOpenBalanceRemark FROM arch.vwFBPlayTranDtl AS vfptd
	),
	cteAllFBPlayTranDtlInOut AS (
	   SELECT wAmount, wFBPlayTranDtlRID FROM dbo.eFBPlayTranDtlInOut AS efptdio
	   --UNION ALL
	   --SELECT wAmount, wFBPlayTranDtlRID FROM arch.vwFBPlayTranDtlInOut AS vfptdio
	),
	cteAllFBPlayTranSettle AS (
	   SELECT wCurDateTime, wCapitalCommission, wCapitalRealWinLoss, wRefNo, wType, wFBPlayAgentCodeIn FROM dbo.eFBPlayTranSettle AS efpts
	   --UNION ALL
	   --SELECT wCurDateTime, wCapitalCommission, wCapitalRealWinLoss, wRefNo, wType, wFBPlayAgentCodeIn FROM arch.vwFBPlayTranSettle AS vfpts
     ),
	tmpData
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
		FROM cteAllFBPlayTran AS bp
		INNER JOIN cteAllFBPlayTranDtl AS bpd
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
		),
	cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wAmount, ect.wFBPlayRefNo, ect.wType, ect.wTranType, ect.wStatus FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wAmount, vct.wFBPlayRefNo, vct.wType, vct.wTranType, vct.wStatus FROM arch.vwCapitalTran AS vct WITH (nolock) 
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
				SELECT SUM(CASE WHEN bpa.wParticipantName = N'公司' THEN 1 ELSE 2 END) AS wParticipant
				FROM cteAllFBPlayTranAgent AS bpa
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
				SELECT SUM(isnull(bpio.wAmount, 0)) AS wTips
				FROM cteAllFBPlayTranDtlInOut AS bpio
				WHERE bpio.wFBPlayTranDtlRID in 
				(SELECT bpd.RowID FROM cteAllFBPlayTranDtl AS bpd WHERE bpd.wFBPlayTranRID = bp.RowID)
				), 0) AS wTips
		,(
				SELECT CASE WHEN isnull(bpio.wAmount, 0) > 0 THEN CONVERT(VARCHAR(20),FORMAT(isnull(bpio.wAmount, 0) / 10000,'##,##0.####')) + N'萬           ' END 
				FROM cteAllFBPlayTranDtlInOut AS bpio
				WHERE bpio.wFBPlayTranDtlRID in 
				(SELECT bpd.RowID FROM cteAllFBPlayTranDtl AS bpd WHERE bpd.wFBPlayTranRID = bp.RowID)
				FOR XML PATH('')
				) AS wTipsStr
		--,isnull(iou.wAmount, 0) AS wAmount
		,0.00 AS wAmount
		,(
			SELECT CASE WHEN bpd2.wRemark IS NULL THEN '' ELSE bpd2.wRemark END
			FROM cteAllFBPlayTranDtl bpd2
			WHERE bp.RowID = bpd2.wFBPlayTranRID
			GROUP BY bpd2.wRemark
			FOR XML PATH('')
			) AS wRemark
		,isnull((	--ONLY 股東
			SELECT ma.wAgentCode + ' - ' + convert(varchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM cteAllFBPlayTranAgent AS bpa
			LEFT JOIN dbo.mAgent ma on 
			bpa.wAgentCodeIn = ma.wAgentCodeIn
			where bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName != N'公司'
			FOR XML PATH('')
			),'') AS wParticipantStr
		,isnull((	--ONLY 公司佔成
			SELECT convert(varchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM cteAllFBPlayTranAgent AS bpa
			where bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName = N'公司'
			FOR XML PATH('')
			),'') AS wCompStr
		,bp.wGuarantor
		,ISNULL(ect.wAmount,0) AS wHoldAmt
		,bpd.wOpenBalanceRemark
	FROM tmpData AS bp
	LEFT JOIN cteAllFBPlayTranDtl AS bpd 
		ON bp.RowID = bpd.wFBPlayTranRID
			AND bpd.wSeqNo = bp.wLastSeqNo
	LEFT JOIN cteAllFBPlayTranAgent AS bpa
		ON bp.RowID = bpa.wFBPlayTranRID
			AND bpa.wAgentCodeIn = bp.wAgentCodeIn
	LEFT JOIN dbo.mAgent AS ag
		ON bp.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCompany AS mc
		ON mc.wCompNo = bp.wGameSite
	LEFT JOIN cteAllCapitalTran ect 
		ON ect.wFBPlayRefNo = bp.wRefNo
			AND ect.wType = 'H' AND ect.wTranType = 'CS' AND ect.wStatus = 'O'
	LEFT JOIN cteAllFBPlayTranSettle AS bps
		ON bp.wRefNo = bps.wRefNo
			AND bps.wType = 'COMP'
			AND bps.wFBPlayAgentCodeIn = bp.wAgentCodeIn
END

GO
