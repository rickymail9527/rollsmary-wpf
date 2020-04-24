SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranFundInRequest](
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
) AS 
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	/*
	 2019-04-02晨麗3登入可以確認晨麗2的E城出碼(同樣COD2可確認COD1)
	*/
	SET @pCageCodeIn = dbo.fnChangeTelebetLoginCageCodeInToActual(@pCageCodeIn);

	;WITH ctePoint AS (
		SELECT etcb.AgentCodeIn,
			etcb.CustomerRID,
			SUM(CASE WHEN etcb.CreditType IN ('LIVE_WIN_LOSS') THEN 0 ELSE etcb.Amount * cl.wFxRate END) AS TotAmount
		FROM dbo.TelebetCreditBal etcb
		LEFT JOIN RollsMary.dbo.mCustomer mc
			ON mc.RowID = etcb.CustomerRID
		LEFT JOIN (
			SELECT *
			FROM RollsMary.dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.CurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		GROUP BY etcb.AgentCodeIn,
			etcb.CustomerRID
	),cteCurAdmissionInfo AS (
		SELECT tt.CustomerRID, SUM(ttd.Amount) AS UsedCredit
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
		GROUP BY tt.CustomerRID
	),cteFundInCnt AS(
		--已經有完成的FUND_IN，下次就是加彩了，否則為買碼
		SELECT ttd.AdmissionID, COUNT(1) AS FundInCnt
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		WHERE ttd.ActionType = 'FUND_IN_REQUEST' AND 
			  ttd.SysStatus = 'C'
		GROUP BY ttd.AdmissionID
	)
	SELECT ma.wAgentCode AS AgentCode,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Display AS AgentCode_Display,
		ttd.CrtTimestamp,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wCustCName AS CustCName,
		tt.CurrCode,
		ttd.Amount,
		ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0) AS AvailCredit,
		mc.wTelbCreditType AS TelbCreditType,
		mc.wTelbNotifyAgent AS TelbNotifyAgent,
		IIF(ISNULL(cfic.FundInCnt,0) > 0 OR tt.Ratio>0, tt.Ratio, mc.wTelbBPlayRatio) AS TelbBPlayRatio, --如果是加彩，或者買碼的時候Ratio已經Set了，就直接用tt.Ratio
		mc.wStatus AS CustStatus,
		ttd.UpdBy,
		mu.wCName AS UpdByCName,
		ttd.AdmissionID,
		ttd.RefRID,
		ttd.RowID,
        ttd.TelbTranVer,
		ttd.SysStatus,
		ttd.ResponseStatus,
        tt.AgentCodeIn,
        tt.Ratio,
		IIF(tt.Ratio > 0,'Y','N') AS IsBPlay,
		IIF(ISNULL(cfic.FundInCnt,0) > 0, 'ADDCAPITAL', 'BUYCHIP') AS RecType,
		IIF(ISNULL(mur.wCName, '') = '', 'N', 'Y') AS IsReserved,
		mc.wRemark AS Remark,
		ttd.ReservedBy,
		mae.wIsExtGrp AS IsExtGrp
	FROM dbo.TelebetTran tt
	INNER JOIN dbo.TelebetTranDtl ttd
		ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = tt.CustomerRID
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN RollsMary.dbo.mAgentExt mae
		ON mae.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = tt.UpdBy
	LEFT JOIN ctePoint cp
		ON cp.AgentCodeIn = tt.AgentCodeIn
			AND cp.CustomerRID = tt.CustomerRID
	LEFT JOIN cteFundInCnt cfic
		ON cfic.AdmissionID = ttd.AdmissionID
	LEFT JOIN RollsMary.dbo.mUsr mur 
		ON mur.RowID = ttd.ReservedBy
	LEFT JOIN cteCurAdmissionInfo ccai 
		ON ccai.CustomerRID = mc.RowID
	WHERE ttd.CompNo = @pCompNo
		AND ttd.CageCodeIn = @pCageCodeIn
		AND ttd.TelbTranVer IN (1,2)
		AND ttd.ActionType = 'FUND_IN_REQUEST'
		AND ttd.SysStatus = 'O'
	ORDER BY ttd.CrtTimestamp DESC

END
GO
