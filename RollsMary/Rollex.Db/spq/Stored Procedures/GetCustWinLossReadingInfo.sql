CREATE PROCEDURE [spq].[GetCustWinLossReadingInfo]
(
	/*
		版面:IPad抄錶
		Remark: 抄錶上面的戶口,佔成,本金等信息

		EXEC  [spq].[GetCustWinLossReadingInfo] 1000020729
	*/
	@pCustWinLossTranRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	;WITH cteCustWinLossAmt AS (
		SELECT 
			TOP 1
			wCustWinLossTranRID, 
			ISNULL(wTableAmt_NN,0) AS wTableAmt_NN, 
			ISNULL(wTableAmt_Cash,0) AS wTableAmt_Cash, 
			ISNULL(wWinLoss_NN,0) AS wWinLoss_NN, 
			ISNULL(wWinLoss_Cash,0) AS wWinLoss_Cash
		FROM dbo.eCustWinLossReading ecwlr
		WHERE ecwlr.wCustWinLossTranRID = @pCustWinLossTranRID AND wStatus = 'A'
		ORDER BY ecwlr.wSeqNo desc
	),
	cteReadingSum AS(		
		SELECT wCustWinLossTranRID, 
			   SUM((ISNULL(wIn_NN,0) + ISNULL(wIn_Cash,0) - ISNULL(wOut_NN,0) - ISNULL(wOut_Cash,0))) AS wInOut, 
			   MAX(wSeqNo) AS wSeqNo,
			   MAX(wFortuneNum) AS wFortuneNum
			FROM [dbo].[eCustWinLossReading]
			WHERE wCustWinLossTranRID = @pCustWinLossTranRID AND wStatus = 'A'
			GROUP BY wCustWinLossTranRID
	)
		SELECT top 10 cwt.RowID, a.wAgentCode_Display, a.wAgentCodeIn,
			cwt.wCustName,
			rt.wRefNoBPlay, bta.wRatio AS wBPlayRatio, ISNULL(bpt.wCapLimitAmt,0) AS wCapLimitAmt,
			--cwt.wCapitalAmt ---改為買碼加彩金額
			(SELECT SUM(ISNULL(wRolling_NN,0)) FROM [dbo].[eCustWinLossReading] WHERE wStatus = 'A' AND wIsCapital = 'Y' AND wCustWinLossTranRID = @pCustWinLossTranRID) AS wCapitalAmt,
			cwt.wTableCodeIn,d.wTableCName AS wTableName,
			d.wRoomCName, r.wFortuneNum, cwt.wDate, u.wCName AS wSignature, --場面record既經手人名字
			r.wInOut,r.wSeqNo,cwla.wTableAmt_Cash,cwla.wTableAmt_NN,cwla.wWinLoss_Cash,cwla.wWinLoss_NN,
			@pCustWinLossTranRID AS wCustWinLossTranRID
			FROM dbo.eCustWinLossTran AS cwt
			LEFT JOIN cteReadingSum AS  r
			    ON r.wCustWinLossTranRID =  cwt.RowID
			LEFT JOIN cteCustWinLossAmt cwla
				ON cwla.wCustWinLossTranRID = cwt.RowID
			LEFT JOIN dbo.eCustWinLossDtl cwld
				ON cwld.wCustWinLossTranRID = cwt.RowID
			LEFT OUTER JOIN dbo.eRollTran AS rt
				ON cwt.wRollTranNo = rt.wTranNo
			LEFT OUTER JOIN dbo.mAgent AS a
				ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT OUTER JOIN dbo.eCreditTran AS ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
				ON u.RowID = cwt.wUpdBy
			LEFT OUTER JOIN dbo.mCustomer AS mc
				ON cwt.wCustomerRid = mc.RowID
			LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
				ON d.wTableCodeIn = cwt.wTableCodeIn
			LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
				ON rbp.wTranNo = rt.wTranNo 
			LEFT OUTER JOIN dbo.eBPlayTran AS bpt
				ON rt.wRefNoBPlay = bpt.wRefNo
			LEFT OUTER JOIN dbo.eBPlayTranDtl AS bpd
				ON bpd.wBPlayTranRID = bpt.RowID
			LEFT OUTER JOIN [dbo].[eBPlayTranAgent] AS bta
				ON bta.wBPlayTranRID = rbp.wBPlayTranDtlRID AND	bta.wAgentCodeIn = rt.wAgentCodeIn 
			WHERE  cwt.RowID = @pCustWinLossTranRID;

END
