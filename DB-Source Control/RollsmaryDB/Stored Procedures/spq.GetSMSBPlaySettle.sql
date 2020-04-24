SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetSMSBPlaySettle]
(
	@pGuid		  AS varchar(30),
	@pAgentCodeIn AS varchar(14)
)
AS
--DECLARE
--	@pGuid		  AS varchar(30) = '20190407000522627_3600_TBE',
--	@pAgentCodeIn AS varchar(14) = '2900025443'
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sBPlayRefNo AS		VARCHAR(200) = '',
		@sSCMv3BPlayRefNo AS		VARCHAR(200) = ''
        
	SELECT TOP 1 @sBPlayRefNo = ebel.wBPlayRefNo FROM dbo.eBPlayExchangeLog ebel WHERE ebel.wGuidGen = @pGuid AND ebel.wAgentCodeIn = @pAgentCodeIn

	SELECT TOP 1 @sSCMv3BPlayRefNo = ebel.wBPlayRefNo FROM dbo.eSCMv3_BPlayExchangeLog ebel WHERE ebel.wGuidGen = @pGuid --AND ebel.wAgentCodeIn = @pAgentCodeIn

	
	IF	ISNULL(@sSCMv3BPlayRefNo, '') <> ''
	BEGIN
		SELECT @sBPlayRefNo = wRefBPlayNo FROM dbo.eSCMv3_BPlayTran WHERE wRefNo = @sSCMv3BPlayRefNo
	END

	--SELECT @sBPlayRefNo,@sSCMv3BPlayRefNo

	IF ISNULL(@sBPlayRefNo,'') <> '' BEGIN

		;WITH cteAllTransferCentre AS (
			SELECT wGuid, wAuthBy FROM dbo.eTransferCentre AS etc WITH (nolock)
			-- UNION ALL
			-- SELECT wGuid, wAuthBy FROM arch.vwTransferCentre AS vtc WITH (nolock)
		), cteBPlayCash AS (
			SELECT ebptdio.wRefNo, SUM(ebptdio.wAmount) AS wAmount FROM dbo.eBPlayTranDtlInOut AS ebptdio
			WHERE wInOutType = 'CASH' AND ebptdio.wRefNo = @sBPlayRefNo
			GROUP BY ebptdio.wRefNo
		)
		SELECT ebt.wAgentCodeIn, ebt.wCurrCode, ebt.wCapital,
		ebt.wWinLoss,
		--(ebt.wWinLoss + ISNULL(ebts2.wSettleRealWinLoss,0)) AS wWinLoss, --#OP#4380 ebts2.wSettleRealWinLoss = 水錢
		ebts.wSettleCurrCode, ebts.wSettleRealWinLoss,ebt.wRolling,
		ebts.wCapitalTips, ebts.wCustCommission, U.wUsrId AS wAuthByUsrId, U.wCName AS wAuthByCName, ISNULL(bc.wAmount,0) AS wCashAmount
		FROM dbo.eBPlayTran ebt
		LEFT JOIN dbo.eBPlayTranSettle ebts ON ebt.RowID = ebts.wBPlayTranRID AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn AND ebts.wType = 'COMP'
		LEFT JOIN eBPlayTranSettle ebts2 ON ebt.RowID = ebts2.wBPlayTranRID AND ebts2.wAgentCodeIn = @pAgentCodeIn AND ebts2.wType = 'CUST_TIPS'
		LEFT JOIN cteAllTransferCentre etfc ON etfc.wGuid = @pGuid
		LEFT JOIN cteBPlayCash bc ON bc.wRefNo = ebt.wRefNo
		LEFT JOIN mUsr U ON U.RowID = etfc.wAuthBy
		WHERE ebt.wRefNo = @sBPlayRefNo
	END
	/*
	ELSE IF ISNULL(@sSCMv3BPlayRefNo,'') <> '' BEGIN
		;WITH cteAllTransferCentre AS (
			SELECT wGuid, wAuthBy FROM dbo.eTransferCentre AS etc WITH (nolock)
			-- UNION ALL
			-- SELECT wGuid, wAuthBy FROM arch.vwTransferCentre AS vtc WITH (nolock)
		), cteBPlayCash AS (
			SELECT ebptdio.wRefNo, SUM(ebptdio.wAmount) AS wAmount FROM dbo.eSCMv3_BPlayTranDtlInOut AS ebptdio
			WHERE wInOutType = 'CASH' AND ebptdio.wRefNo = @sSCMv3BPlayRefNo
			GROUP BY ebptdio.wRefNo
		)
		SELECT ebt.wAgentCodeIn, ebt.wCurrCode, ebt.wCapital,
		ebt.wWinLoss,
		--(ebt.wWinLoss + ISNULL(ebts2.wSettleRealWinLoss,0)) AS wWinLoss, --#OP#4380 ebts2.wSettleRealWinLoss = 水錢
		ebts.wSettleCurrCode, ebts.wSettleRealWinLoss,ebt.wRolling,
		ebts.wCapitalTips, ebts.wCustCommission, U.wUsrId AS wAuthByUsrId, U.wCName AS wAuthByCName, ISNULL(bc.wAmount,0) AS wCashAmount
		FROM dbo.eSCMv3_BPlayTran ebt
		LEFT JOIN dbo.eSCMv3_BPlayTranSettle ebts ON ebt.RowID = ebts.wBPlayTranRID AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn AND ebts.wType = 'COMP'
		LEFT JOIN eSCMv3_BPlayTranSettle ebts2 ON ebt.RowID = ebts2.wBPlayTranRID AND ebts2.wAgentCodeIn = @pAgentCodeIn AND ebts2.wType = 'CUST_TIPS'
		LEFT JOIN cteAllTransferCentre etfc ON etfc.wGuid = @pGuid
		LEFT JOIN cteBPlayCash bc ON bc.wRefNo = ebt.wRefNo
		LEFT JOIN mUsr U ON U.RowID = etfc.wAuthBy
		WHERE ebt.wRefNo = @sSCMv3BPlayRefNo
	END*/

END
GO
