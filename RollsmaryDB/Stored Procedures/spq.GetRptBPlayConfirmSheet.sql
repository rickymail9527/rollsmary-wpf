SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetRptBPlayConfirmSheet] @pRefNo varchar(15)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

-------------------------------------------------------------------------------------------------------------
--Get Diff Digit & Diff Base

--DECLARE @sDiffDigit int = 0 , @sDiffBase int = 0
--SELECT @sDiffDigit = wDiffDigit, @sDiffBase = wDiffBase FROM  fnGetBPlayDiffDigit ((SELECT top 1 wCompNo FROM eBPlayTranSettle WHERE wRefNo = @pRefNo GROUP BY wCompNo))

	;WITH 
	cteAllBPlayTran
	AS (
	   SELECT RowID, wRefNo, wAgentCodeIn, wCurDateTime, wCapLimit, wCapLimitAmt, wCompCommRate, wLastSeqNo, wGuarantor, 
	   wStoreLocal, wExchangeStatus FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo, wAgentCodeIn, wCurDateTime, wCapLimit, wCapLimitAmt, wCompCommRate, wLastSeqNo, wGuarantor, 
	   wStoreLocal, wExchangeStatus FROM arch.vwBPlayTran AS vbpt
	),
	cteAllBPlayTranAgent
	AS (
	   SELECT wRatio, wParticipantName, wBPlayTranRID, wAgentCodeIn, wShareRatio FROM dbo.eBPlayTranAgent AS ebpta
	   UNION ALL
	   SELECT wRatio, wParticipantName, wBPlayTranRID, wAgentCodeIn, wShareRatio FROM arch.vwBPlayTranAgent AS vbpta
	),
	cteAllBplayTranDtl AS
     (
	   SELECT wGameSite, wCapitalType, wCapital, wCustType, wRolling, wSeqNo, wTableCheckOutAmt, wWinLoss, wBPlayTranRID,
	   RowID, wRemark, wOpenBalanceRemark FROM dbo.eBPlayTranDtl AS ebptd
	   UNION ALL
	   SELECT wGameSite, wCapitalType, wCapital, wCustType, wRolling, wSeqNo, wTableCheckOutAmt, wWinLoss, wBPlayTranRID,
	   RowID, wRemark, wOpenBalanceRemark FROM arch.vwBPlayTranDtl AS vbptd
     ),
	cteAllBPlayTranSettle AS 
	(
	   SELECT wCurDateTime, wCapitalCommission, wCapitalRealWinLoss, wDiff, wCapitalCurrCode, wRefNo, 
	   wType, wBPlayAgentCodeIn FROM dbo.eBPlayTranSettle AS ebpts
	   UNION ALL
	   SELECT wCurDateTime, wCapitalCommission, wCapitalRealWinLoss, wDiff, wCapitalCurrCode, wRefNo, 
	   wType, wBPlayAgentCodeIn FROM arch.vwBPlayTranSettle AS vbpts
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
			,bp.wStoreLocal
			,bp.wExchangeStatus
		FROM cteAllBPlayTran AS bp
		INNER JOIN cteAllBplayTranDtl AS bpd
			ON bp.RowID = bpd.wBPlayTranRID
		INNER JOIN cteAllBplayTranDtl AS bpdl 
			ON bp.RowID = bpdl.wBPlayTranRID And bpdl.wSeqNo = bp.wLastSeqNo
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
			,bp.wStoreLocal
			,bp.wExchangeStatus
		)


	SELECT 
		bp.wRefNo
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
				SELECT SUM(CASE WHEN bpa.wParticipantName = '公司' THEN 1 ELSE 2 END) AS wParticipant
				FROM cteAllBPlayTranAgent AS bpa
				where bp.RowID = bpa.wBPlayTranRID
				AND bpa.wAgentCodeIn != bp.wAgentCodeIn
				AND (bpa.wRatio > 0 OR bpa.wShareRatio > 0)
				), 0) AS wParticipant
		,bps.wCurDateTime AS wSettleDateTime
		,bp.wRolling
		,isnull(bps.wCapitalCommission,0) as wCapitalCommission
		,bp.wTableCheckOutAmt
		,bp.wWinLoss
		,bps.wCapitalRealWinLoss - isnull(bps.wCapitalCommission,0) AS wCapitalWinLoss
		--,CASE WHEN bps.wCapitalRealWinLoss > 0 THEN 
		--		ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) 
		--	  WHEN (ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) - bps.wCapitalRealWinLoss)  > 0 THEN 
		--		bps.wCapitalRealWinLoss - ABS(@sDiffBase - (ROUND(bps.wCapitalRealWinLoss,@sDiffDigit,1) - bps.wCapitalRealWinLoss))
		--	  ELSE bps.wCapitalRealWinLoss END AS wCapitalRealWinLoss
		,
		-- 計即差
		CASE WHEN bp.wExchangeStatus = 'Y' THEN  bps.wCapitalRealWinLoss - isnull(bps.wDiff,0) WHEN bpa.wRatio = 0 then 0 ELSE
		(
		bps.wCapitalRealWinLoss -
		
		(SELECT CASE WHEN ABS(wDiffAmt) > 0 and ABS(wDiffAmt) < wDiffBase then  wDiffAmt else 0 end FROM dbo.fnGetDiffDigitAmt (bps.wCapitalCurrCode,	
			
		bps.wCapitalRealWinLoss 
		+ isnull(bp.wStoreLocal,0) 
		--+ isnull(ect.wAmount,0) 
		--(SELECT isnull(SUM(wAmount - wTotSetAmt),0) FROM eIOUTran WHERE wBPlayRefNo = bp.wRefNo)
		
		))) END AS wCapitalRealWinLoss 

		,isnull((
				SELECT SUM(isnull(bpio.wAmount, 0)) AS wTips
				FROM dbo.eBPlayTranDtlInOut AS bpio
				WHERE bpio.wBPlayTranDtlRID in 
				(SELECT bpd.RowID FROM cteAllBplayTranDtl AS bpd WHERE bpd.wBPlayTranRID = bp.RowID)
				), 0) AS wTips
		,(
				SELECT CASE WHEN isnull(bpio.wAmount, 0) > 0 THEN CONVERT(NVARCHAR(20),FORMAT(isnull(bpio.wAmount, 0) / 10000,'##,##0.####')) + '萬           ' END 
				FROM dbo.eBPlayTranDtlInOut AS bpio
				WHERE bpio.wBPlayTranDtlRID in 
				(SELECT bpd.RowID FROM cteAllBplayTranDtl AS bpd WHERE bpd.wBPlayTranRID = bp.RowID)
				FOR XML PATH('')
				) AS wTipsStr
		,0.00 AS wAmount
		,(
			SELECT CASE WHEN bpd2.wRemark IS NULL THEN '' ELSE bpd2.wRemark END
			FROM cteAllBplayTranDtl bpd2
			WHERE bp.RowID = bpd2.wBPlayTranRID
			GROUP BY bpd2.wRemark
			FOR XML PATH('')
			) AS wRemark
		,isnull((	--ONLY 股東
			SELECT ma.wAgentCode + ' - ' + convert(nvarchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM cteAllBPlayTranAgent AS bpa
			LEFT JOIN dbo.mAgent ma on 
			bpa.wAgentCodeIn = ma.wAgentCodeIn
			where bp.RowID = bpa.wBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName != '公司'
			FOR XML PATH('')
			),'') AS wParticipantStr
		,isnull((	--ONLY 公司佔成
			SELECT convert(nvarchar(10),convert(real,(bpa.wRatio + bpa.wShareRatio))) + '%'
			FROM cteAllBPlayTranAgent AS bpa
			where bp.RowID = bpa.wBPlayTranRID
			AND bpa.wAgentCodeIn != bp.wAgentCodeIn
			AND bpa.wParticipantName = '公司'
			FOR XML PATH('')
			),'') AS wCompStr
		,bp.wGuarantor
		,ISNULL(ect.wAmount,0) AS wHoldAmt
		,bpd.wOpenBalanceRemark
	FROM tmpData AS bp
	LEFT JOIN cteAllBplayTranDtl AS bpd 
		ON bp.RowID = bpd.wBPlayTranRID
			AND bpd.wSeqNo = bp.wLastSeqNo
	LEFT JOIN cteAllBPlayTranAgent AS bpa
		ON bp.RowID = bpa.wBPlayTranRID
			AND bpa.wAgentCodeIn = bp.wAgentCodeIn
	LEFT JOIN dbo.mAgent AS ag
		ON bp.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCompany AS mc
		ON mc.wCompNo = bp.wGameSite
	LEFT JOIN dbo.eCapitalTran ect 
		ON ect.wBPlayRefNo = bp.wRefNo
			AND ect.wType = 'H' AND ect.wTranType = 'CS' AND ect.wStatus = 'O' and ect.wCompNo = bp.wGameSite
	LEFT JOIN cteAllBPlayTranSettle AS bps
		ON bp.wRefNo = bps.wRefNo
			AND bps.wType = 'COMP'
			AND bps.wBPlayAgentCodeIn = bp.wAgentCodeIn

END



GO
