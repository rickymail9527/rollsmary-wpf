SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranFundInRequestByRowID](
/*
 版面: 出碼確認List-->確認Button ->Popup

 2019-05-13 修改 ActionType 加上兩種類型, 所以取ActionType要加上從TelebetTranDtlExt.CapitalType 取
 2019-05-14 添加卡錢、出M數據查詢，從TelebetTranDtlExt表中取
*/
	@pTelebetTranDtlRowID BIGINT
) AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sActionType VARCHAR(15); --MARKER,CHIPB, CHIPB_MARKER
	DECLARE @sAmountChipB NUMERIC(18,4),  --卡錢
	        @sAmountMarker NUMERIC(18,4);  --出M

	IF EXISTS(SELECT 1 FROM dbo.TelebetTranDtlExt ttde WHERE ttde.TelebetTranDtlRID = @pTelebetTranDtlRowID)
	BEGIN
		SELECT TOP 1  @sActionType = ttde.CapitalType,@sAmountChipB=ttde.AmountChipB,@sAmountMarker=ttde.AmountMarker
		 FROM dbo.TelebetTranDtlExt ttde WHERE ttde.TelebetTranDtlRID = @pTelebetTranDtlRowID ORDER BY ttde.CrtTimestamp DESC; 
	END
	ELSE	
	BEGIN
	    ;WITH cteFundInRefCount AS(
			SELECT ttdfir.TelebetTranDtlRID, SUM(IIF(ttdfir.ActionType = 'MARKER',1,0)) AS MarkerCount, SUM(IIF(ttdfir.ActionType = 'CHIPB',1,0)) AS ChipBCount
			FROM dbo.TelebetTranDtlFundInRef ttdfir WITH(NOLOCK)
			WHERE ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRowID
			GROUP BY TelebetTranDtlRID
		)
		SELECT @sActionType =  IIF(ISNULL(firc.MarkerCount,0) > 0,'MARKER',IIF(ISNULL(firc.ChipBCount,0) > 0,'CHIPB',NULL))   FROM cteFundInRefCount  firc;
	END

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
		SELECT tt.CustomerRID, CAST(SUM(ttd.Amount) AS NUMERIC(18,10)) AS UsedCredit
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O'
			AND ttd.SysStatus IN ('C')
			AND ttd.ActionType = 'FUND_IN_REQUEST'
		GROUP BY tt.CustomerRID
	),cteTelebetTranPlayTypeInfo AS(
		SELECT ttpti.AdmissionID, ttpti.PlayType, ttpti.RefNo
		FROM dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
		INNER JOIN dbo.TelebetTranDtl ttd WITH(NOLOCK) ON ttd.AdmissionID = ttpti.AdmissionID
		WHERE ttd.RowID = @pTelebetTranDtlRowID
	) ,cteGrpCustomerRatio AS(
		SELECT ROW_NUMBER() OVER(PARTITION BY tt.CustomerRID ORDER BY tt.CrtTimestamp ASC) AS RowNum, 
			tt.CustomerRID, 
			tt.Ratio
		FROM dbo.TelebetTran tt
		INNER JOIN dbo.TelebetTranDtl ttd
			ON ttd.AdmissionID = tt.AdmissionID
		WHERE tt.SysStatus = 'O' 
			AND ttd.ActionType IN ('FUND_IN_REQUEST', 'FUND_IN')
			AND ttd.SysStatus = 'C'	
	),cteTelebetTran AS(
		SELECT tt.RowID,
               tt.CompNo,
               tt.CageCodeIn,
               tt.CageDate,
               tt.CageShift,
               tt.PitDate,
               tt.PitYear,
               tt.PitMonth,
               tt.CrtTimestamp,
               tt.CheckOutDT,
               tt.AgentCodeIn,
               tt.CustomerRID,
               tt.TelbTranVer,
               tt.AdmissionID,
               tt.CurrCode,
               ISNULL(ctegcr.Ratio,tt.Ratio) AS Ratio,
               tt.IsSCGunner,
               tt.SysStatus,
               tt.SysStage,
               tt.UpdBy,
               tt.UpdDT,
               tt.UUID,
			   ctegcr.Ratio AS CurrentActiveRatio
			  FROM dbo.TelebetTran  tt
			  LEFT JOIN cteGrpCustomerRatio ctegcr ON ctegcr.CustomerRID=tt.CustomerRID AND ctegcr.RowNum=1 

	)
	SELECT ma.wAgentCodeIn AS AgentCodeIn,
	    ma.wAgentCode AS AgentCode,
		ma.wAgentCode_Old AS AgentCode_Old,
		ma.wAgentCode_Display AS AgentCode_Display,
		ttd.CrtTimestamp,
		mc.wTelbCustomerID AS TelbCustomerID,
		mc.wCustCName AS CustCName,
		tt.CurrCode,
		ttd.Amount,
		ISNULL(cp.TotAmount, 0) - ISNULL(ccai.UsedCredit, 0)  AS AvailCredit,
		mc.wTelbCreditType AS TelbCreditType,
		mc.wTelbNotifyAgent AS TelbNotifyAgent,
		mc.wTelbBPlayRatio AS TelbBPlayRatio,
		mc.wStatus AS CustStatus,
		ttd.UpdBy,
		mu.wCName AS UpdByCName,
		ttd.AdmissionID,
		ttd.RefRID,
		ttd.RowID,
		@sActionType AS ActionType,
		bt.wCapLimit AS CapLimit,
		bt.wRollSource AS RollSource,
		bt.wRateType AS RateType,
		btd.wCapitalType AS CapitalType,
		ttpbp.RefNo AS BPlayRefNo,
		bt.wSourceCurrCode AS SourceCurrCode,
		ttpop.RefNo AS OperateRefNo,
		twt.RowID AS TelebetWalletTranRID,
		@sAmountChipB AS AmountChipB,
		@sAmountMarker AS AmountMarker,
		tt.Ratio,
		tt.CurrentActiveRatio
	FROM cteTelebetTran tt
	INNER JOIN dbo.TelebetTranDtl ttd
		ON ttd.AdmissionID = tt.AdmissionID
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = tt.CustomerRID
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = tt.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
		ON mu.RowID = tt.UpdBy
	LEFT JOIN ctePoint cp
		ON cp.AgentCodeIn = tt.AgentCodeIn
			AND cp.CustomerRID = tt.CustomerRID
	LEFT JOIN cteCurAdmissionInfo ccai 
		ON ccai.CustomerRID = mc.RowID
	LEFT JOIN cteTelebetTranPlayTypeInfo ttpbp ON ttd.AdmissionID = ttpbp.AdmissionID AND ttpbp.PlayType = 'BPLAY'
	LEFT JOIN cteTelebetTranPlayTypeInfo ttpop ON ttd.AdmissionID = ttpop.AdmissionID AND ttpop.PlayType = 'OPERATE'
	LEFT JOIN RollsMary.dbo.eBPlayTran bt ON ttpbp.RefNo =bt.wRefNo
    LEFT JOIN RollsMary.dbo.eBPlayTranDtl btd ON bt.RowID = btd.wBPlayTranRID
	LEFT JOIN dbo.TelebetTranDtlFundInRef ttdfir ON ttdfir.TelebetTranDtlRID = @pTelebetTranDtlRowID AND ttdfir.ActionType = 'WALLET'
	LEFT JOIN dbo.TelebetWalletTran twt ON twt.UUID = ttdfir.UUID
	WHERE ttd.RowID = @pTelebetTranDtlRowID
		AND ttd.TelbTranVer IN (1,2)
		AND ttd.ActionType = 'FUND_IN_REQUEST'
		AND ttd.SysStatus = 'O'

END


GO
