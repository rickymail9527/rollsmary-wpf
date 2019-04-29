CREATE PROCEDURE  [spq].[GetSMSBPlaySettle]
(
	@pGuid		  AS varchar(30),
	@pAgentCodeIn AS varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE
    	@sBPlayRefNo AS		VARCHAR(200) = ''
        
	SELECT TOP 1 @sBPlayRefNo = ebel.wBPlayRefNo FROM dbo.eBPlayExchangeLog ebel WHERE ebel.wGuidGen = @pGuid AND ebel.wAgentCodeIn = @pAgentCodeIn

	SELECT ebt.wAgentCodeIn, ebt.wCurrCode, ebt.wCapital,
	ebt.wWinLoss,
	--(ebt.wWinLoss + ISNULL(ebts2.wSettleRealWinLoss,0)) AS wWinLoss, --#OP#4380 ebts2.wSettleRealWinLoss = 水錢
	ebts.wSettleCurrCode, ebts.wSettleRealWinLoss,ebt.wRolling,
	ebts.wCapitalTips, ebts.wCustCommission, U.wUsrId AS wAuthByUsrId, U.wCName AS wAuthByCName
	FROM dbo.eBPlayTran ebt
	LEFT JOIN dbo.eBPlayTranSettle ebts ON ebt.RowID = ebts.wBPlayTranRID AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn
	LEFT JOIN eBPlayTranSettle ebts2 ON ebt.RowID = ebts2.wBPlayTranRID AND ebts2.wAgentCodeIn = @pAgentCodeIn AND ebts2.wType = 'CUST_TIPS'
	LEFT JOIN eTransferCentre etfc ON etfc.wGuid = @pGuid
	LEFT JOIN mUsr U ON U.RowID = etfc.wAuthBy
	WHERE ebt.wRefNo = @sBPlayRefNo
END