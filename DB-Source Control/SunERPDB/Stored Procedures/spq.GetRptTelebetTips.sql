SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptTelebetTips](
	/*
		版面：報表-->水錢(E城)報表
		Remark:OP#26411 [SCM v3]水錢
			   只有電投有水錢，好E投沒水錢的

		exec [spq].[GetRptTelebetTips] '1000010180','HKD','2018-05-01 00:00:00.000','2019-05-15 00:00:00.000',N''

	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pFDate DATETIME2(7),
	@pTDate DATETIME2(7),
	@pLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteTransferFundIn AS 
	(
		SELECT ttd.AdmissionID 
		FROM dbo.TelebetTranDtl ttd WITH(NOLOCK)
		WHERE ttd.ActionType = 'TRANSFER_FUND_IN' AND
			  ttd.TelbTranVer = 1 AND
			  ttd.SysStatus = 'C'
		GROUP BY ttd.AdmissionID
	), cteBPlayRatio AS (
		SELECT tt.AdmissionID, ebpta.wRatio --取得開數 Agent wRatio =0, 有B數單爲偷食
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
		INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
		INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	)
	SELECT tgh.TranDateTime, --入數日期
		   tgh.PitDate, --場面日期
		   mcg.wCName AS CageCName, --場館
		   ma.wAgentCode_Display AS AgentCode_Display, --戶口號碼
		   ma.wCName AS AgentCName, --戶口姓名
		   tt.CurrCode,--貨幣
		   ISNULL(cbp.wRatio, tt.Ratio) AS Ratio, --佔成
		   tgh.AdmissionID, --入場編號
		   IIF(ctfi.AdmissionID IS NOT NULL,N'錢包',N'非錢包') AS TelbTranVerType, --點數來源
		   mc.wTelbCustomerID AS TelbCustomerID, --電投客人編號 
		   (-1 * (tgh.CashChipAmt + tgh.NNChipAmt)) AS Tips, --水錢
		   mu.wCName AS UpdByCName--經手人
	FROM dbo.TelebetGameHist tgh WITH(NOLOCK)
	INNER JOIN dbo.TelebetTran tt WITH(NOLOCK) ON tt.AdmissionID = tgh.AdmissionID 
	INNER JOIN RollsMary.dbo.mCage mcg ON mcg.wCompNo = tgh.CompNo AND mcg.wCageCodeIn = tgh.CageCodeIn
	INNER JOIN Rollsmary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tt.AgentCodeIn
	INNER JOIN Rollsmary.dbo.mCustomer mc WITH(NOLOCK)  ON mc.RowID = tt.CustomerRID
	LEFT JOIN cteTransferFundIn ctfi ON ctfi.AdmissionID = tgh.AdmissionID
	LEFT JOIN Rollsmary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = tgh.UpdBy
	LEFT JOIN cteBPlayRatio cbp WITH(NOLOCK) ON cbp.AdmissionID = tt.AdmissionID
	WHERE tgh.TranTypeCd = 'PT' AND
		  (ISNULL(@pAgentCodeIn,'') = '' OR tt.AgentCodeIn = @pAgentCodeIn) AND
		  (ISNULL(@pCurrCode,'') = '' OR tt.CurrCode = @pCurrCode) AND
		  (@pFDate IS NULL OR tgh.TranDateTime >= @pFDate) AND
		  (@pTDate IS NULL OR tgh.TranDateTime <= @pTDate) AND
		  (tgh.TranDateTime>='2019-04-30 09:00:00.000') AND --這個時間開始才算水錢
		  (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) 
	ORDER BY tgh.TranDateTime
END
GO
