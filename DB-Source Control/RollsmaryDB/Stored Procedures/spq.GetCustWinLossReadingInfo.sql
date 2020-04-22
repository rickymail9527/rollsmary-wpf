SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	
	;WITH cteAllBplayTran AS
	(
	    SELECT RowID, wCapLimitAmt, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	    UNION ALL
	    SELECT RowID, wCapLimitAmt, wRefNo FROM arch.vwBPlayTran AS vbpt WITH (nolock)
	),
	cteAllBplayTranDtl AS
	(
	    SELECT RowID, wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
	    UNION ALL
	    SELECT RowID, wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
	),
	cteAllBPlayTranAgent AS (
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM dbo.eBPlayTranAgent AS ebpta WITH (nolock)
	   UNION ALL
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM arch.vwBPlayTranAgent AS vbpta WITH (nolock)
	),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteAllCustWinLossDtl AS (
		SELECT RowID, wCustWinLossTranRID FROM dbo.eCustWinLossDtl AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID FROM arch.vwCustWinLossDtl AS vct WITH (nolock)
	),
	cteAllCustWinLossReading AS (
		SELECT RowID, wCustWinLossTranRID, wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash, wSeqNo, wIn_NN, wIn_Cash,
		wOut_NN, wOut_Cash, wFortuneNum, wStatus, wRolling_NN, wIsCapital
		FROM dbo.eCustWinLossReading AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wTableAmt_NN, wTableAmt_Cash, wWinLoss_NN, wWinLoss_Cash, wSeqNo, wIn_NN, wIn_Cash,
		wOut_NN, wOut_Cash, wFortuneNum, wStatus, wRolling_NN, wIsCapital 
		FROM arch.vwCustWinLossReading AS vct WITH (nolock)
	),
	cteAllCustWinLossTran AS (
		SELECT RowID, wCustName, wTableCodeIn, wRollTranNo, wCustomerRid, wDate, wUpdBy FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCustName, wTableCodeIn, wRollTranNo, wCustomerRid, wDate, wUpdBy FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
	),
	cteAllRollTranDtlBPlay AS (
		SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp
	),
	cteCustWinLossAmt AS (
		SELECT 
			TOP 1
			ecwlr.wCustWinLossTranRID, 
			ISNULL(ecwlr.wTableAmt_NN,0) AS wTableAmt_NN, 
			ISNULL(ecwlr.wTableAmt_Cash,0) AS wTableAmt_Cash, 
			ISNULL(ecwlr.wWinLoss_NN,0) AS wWinLoss_NN, 
			ISNULL(ecwlr.wWinLoss_Cash,0) AS wWinLoss_Cash
		FROM cteAllCustWinLossReading ecwlr
		WHERE ecwlr.wCustWinLossTranRID = @pCustWinLossTranRID AND ecwlr.wStatus = 'A'
		ORDER BY ecwlr.wSeqNo desc
	),
	cteReadingSum AS(		
		SELECT wCustWinLossTranRID, 
			   SUM((ISNULL(wIn_NN,0) + ISNULL(wIn_Cash,0) - ISNULL(wOut_NN,0) - ISNULL(wOut_Cash,0))) AS wInOut, 
			   MAX(wSeqNo) AS wSeqNo,
			   MAX(wFortuneNum) AS wFortuneNum
			FROM cteAllCustWinLossReading
			WHERE wCustWinLossTranRID = @pCustWinLossTranRID AND wStatus = 'A'
			GROUP BY wCustWinLossTranRID
	),
	cteAllRollTran AS
	(
		Select wAgentCodeIn, wTranNo, wRefNoBPlay from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select wAgentCodeIn, wTranNo, wRefNoBPlay from dbo.eRollTran WITH (nolock)
	)
		SELECT top 10 cwt.RowID, a.wAgentCode_Display, a.wAgentCodeIn,
			cwt.wCustName,
			rt.wRefNoBPlay, bta.wRatio AS wBPlayRatio, ISNULL(bpt.wCapLimitAmt,0) AS wCapLimitAmt,
			--cwt.wCapitalAmt ---改為買碼加彩金額
			(SELECT SUM(ISNULL(wRolling_NN,0)) FROM cteAllCustWinLossReading WHERE wStatus = 'A' AND wIsCapital = 'Y' AND wCustWinLossTranRID = @pCustWinLossTranRID) AS wCapitalAmt,
			cwt.wTableCodeIn,d.wTableCName AS wTableName,
			d.wRoomCName, r.wFortuneNum, cwt.wDate, u.wCName AS wSignature, --場面record既經手人名字
			r.wInOut,r.wSeqNo,cwla.wTableAmt_Cash,cwla.wTableAmt_NN,cwla.wWinLoss_Cash,cwla.wWinLoss_NN,
			@pCustWinLossTranRID AS wCustWinLossTranRID
			FROM cteAllCustWinLossTran AS cwt
			LEFT JOIN cteReadingSum AS  r
			    ON r.wCustWinLossTranRID =  cwt.RowID
			LEFT JOIN cteCustWinLossAmt cwla
				ON cwla.wCustWinLossTranRID = cwt.RowID
			LEFT JOIN cteAllCustWinLossDtl cwld
				ON cwld.wCustWinLossTranRID = cwt.RowID
			LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK)
				ON cwt.wRollTranNo = rt.wTranNo
			LEFT OUTER JOIN dbo.mAgent AS a
				ON rt.wAgentCodeIn = a.wAgentCodeIn
			LEFT OUTER JOIN cteAllCreditTran AS ct
				ON rt.wAgentCodeIn = ct.wAgentCodeIn
					AND ct.wStatus = 'O'
			LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
				ON u.RowID = cwt.wUpdBy
			LEFT OUTER JOIN dbo.mCustomer AS mc
				ON cwt.wCustomerRid = mc.RowID
			LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
				ON d.wTableCodeIn = cwt.wTableCodeIn
			LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp
				ON rbp.wTranNo = rt.wTranNo 
			LEFT OUTER JOIN cteAllBPlayTran AS bpt
				ON rt.wRefNoBPlay = bpt.wRefNo
			LEFT OUTER JOIN cteAllBPlayTranDtl AS bpd
				ON bpd.wBPlayTranRID = bpt.RowID
			LEFT OUTER JOIN cteAllBPlayTranAgent AS bta
				ON bta.wBPlayTranRID = rbp.wBPlayTranDtlRID AND	bta.wAgentCodeIn = rt.wAgentCodeIn 
			WHERE  cwt.RowID = @pCustWinLossTranRID;

END

GO
