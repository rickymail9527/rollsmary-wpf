SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranByAgentCodeInYearMth]
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON

--	DECLARE @dbml AS TABLE(
--	[RowID] bigint, 
--[wCompNo] int, 
--[wCageCodeIn] varchar(14), 
--[wSettleTranNo] varchar(14),
--[wYearMth] varchar(6), 
--[wDate] date, 
--[wCurDateTime] datetime2(7), 
--[wShift] char(1), 
--[wSettleType] varchar(1), 
--[wAgentCodeIn] varchar(14), 
--[wCurrCode] varchar(3), 
--[wC_Roll] decimal(18,4), 
--[wC_Comm] decimal(18,4), 
--[wC_Drink] decimal(18,4), 
--[wS_Roll] decimal(18,4), 
--[wS_Comm] decimal(18,4), 
--[wS_Drink] decimal(18,4), 
--[wI_Roll] decimal(18,4), 
--[wI_Comm] decimal(18,4), 
--[wI_Drink] decimal(18,4), 
--[wCI_Roll] decimal(18,4), 
--[wCI_Comm] decimal(18,4), 
--[wCI_Drink] decimal(18,4), 
--[wBFDrink] decimal(18,4), 
--[wBFDrinkDeduct] decimal(18,4), 
--[wBFExp] decimal(18,4), 
--[wBFExpDeduct] decimal(18,4), 
--[wPenalty] decimal(18,4), 
--[wPenaltyDeduct] decimal(18,4), 
--[wCurTotComm] decimal(18,4), 
--[wCurTotDrink] decimal(18,4), 
--[wCurTotExp] decimal(18,4), 
--[wCurTotExp_Card] decimal(18,4), 
--[wDrinkToNextMonth] decimal(18,4),
-- [wDrinkToCash] decimal(18,4), 
-- [wDrinkRemain] decimal(18,4), 
-- [wExpRemain] decimal(18,4),
--  [wExpRemainFinal_Normal] decimal(18,4), 
--  [wExpRemainFinal_Card] decimal(18,4), 
--  [wCommission] decimal(18,4), 
--  [wCommissionCutoff] decimal(18,4), 
--  [wStatus] char(1), 
--  [wPaidCompNo] int, 
--  [wPaidDate] date, 
--  [wPaidShift] varchar(1),
--   [wPaidBy] bigint, 
--   [wPaidDt] datetime2(7), 
--   [wUpdBy] bigint, 
--   [wUpdDt] datetime2(7), 
--   [wSettleLineGrp] nvarchar(10), 
--   [wCurTotDrinkRemain] decimal(18,4), 
--   [wPaidByCName] nvarchar(30), 
--   [wPaidByEName] nvarchar(40), 
--   [wPaidCompCName] nvarchar(30),
--    [wPaidCompEName] nvarchar(40), 
--	[wAgentCode] nvarchar(20),
--	 [wAgentCName] nvarchar(50), 
--	 [wAgentEName] nvarchar(40), 
--	 [wLineGrp] nvarchar(10), 
--	 [wViewGrp] nvarchar(10),
--	  [wIOUAmt] decimal(38,4), 
--	  [wAgentCode_Display] nvarchar(30), 
--	  [wRecByCName] nvarchar(50), 
--	  [wRemark] nvarchar(500),
--	   [wRemarkCancel] nvarchar(500), 
--	   [wDrinkToCashRate] decimal(18,4), 
--	   [wCurTotExp_Org] decimal(18,4), 
--	   [wCurTotExp_CardOrg] decimal(18,4), 
--	   [wCurTotExpFxRate] decimal(12,6), 
--	   [wGlobalPoint_InHKD] decimal(18,4),
--	    [wGlobalPointUse_InHKD] decimal(18,4),
--		 [wGlobalPointUse_InForeignCurr] decimal(18,4),
--		  [wGlobalPointFxRateToLocal] decimal(12,6),
--		   [wCommissionCutoffHKD] decimal(18,4),
--		    [wRealCommissionCutoffHKD] decimal(31,10),
--			 [wLocationGrp] varchar(15), 
--			 [wLocationName] nvarchar(50), 
--			 [wLocationEName] varchar(30), 
--			 [wCentralUpdBy] bigint,
--			  [wCentralUpdbyCName] nvarchar(30), [wAuthBy] bigint, [wAuthByCName] nvarchar(30), [wIVRAuthBy] varchar(14), [wIVRAuthByCName] nvarchar(30), [wIVRAuthDt] datetime2(7), [wCustomerRid] bigint, 
--[wBFExpAmt] decimal(38,4) 
--	)

--	SELECT * FROM @dbml; RETURN;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	
	--OP#16032 [一熊API] GetReportCommission只返回6個月的報表數據
	DECLARE @sLimitYearMth VARCHAR(6) = FORMAT(DATEADD(MONTH,-6,dbo.fnUTC8Now()),'yyyyMM')

	;WITH cteAllBFTran AS (
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
     ), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
	), cteAllSettleTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wSettleLineGrp,
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wCurTotDrinkRemain, wCustomerRid, wRecBy,
			wRemark, wRemarkCancel, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wGuid 
			FROM dbo.eSettleTran AS est
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wSettleLineGrp,
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wCurTotDrinkRemain, wCustomerRid, wRecBy,
			wRemark, wRemarkCancel, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wGuid 
			FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	), cteData AS
	(
		SELECT   st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
                st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, st.wS_Roll, st.wS_Comm, 
                st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, 
                st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, 
                st.wCurTotExp, st.wCurTotExp_Card, st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, 
                st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, st.wCommissionCutoff, st.wStatus, 
                st.wPaidCompNo, st.wPaidDate, st.wPaidShift, st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, 
                st.wCurTotDrinkRemain, u.wCName AS wPaidByCName, u.wName AS wPaidByEName, 
                c.wCName AS wPaidCompCName, c.wEName AS wPaidCompEName, a.wAgentCode, a.wCName AS wAgentCName, 
                a.wEName AS wAgentEName, st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
                (CASE WHEN st.wCustomerRid IS NULL THEN st.wRecBy ELSE cust.wCustCName END) AS wRecByCName, st.wRemark, 
                st.wRemarkCancel, st.wDrinkToCashRate, st.wCurTotExp_Org, st.wCurTotExp_CardOrg, st.wCurTotExpFxRate, 
                st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr, st.wGlobalPointFxRateToLocal, 
                st.wCommissionCutoffHKD, (CASE WHEN st.wCommissionCutoffHKD IS NOT NULL 
                THEN st.wCommissionCutoffHKD ELSE st.wCommissionCutoff * cu.wFxRate END) AS wRealCommissionCutoffHKD, 
                st.wLocationGrp, ml.wTitle AS wLocationName, ml.wCode AS wLocationEName, st.wCentralUpdBy, 
                cent.wCName AS wCentralUpdbyCName, st.wAuthBy, auth.wCName AS wAuthByCName, st.wIVRAuthBy, 
                ivr.wCName AS wIVRAuthByCName, st.wIVRAuthDt, st.wCustomerRid, bfexp.wBFExpAmt
	FROM      cteAllSettleTran AS st LEFT OUTER JOIN
                dbo.mAgent AS a ON st.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u ON st.wPaidBy = u.RowID LEFT OUTER JOIN
                dbo.mAgent AS ag ON st.wRecBy = ag.wAgentCodeIn LEFT OUTER JOIN
                    (SELECT   wAgentCodeIn, SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
                     FROM      cteAllIOUTran cait
                     WHERE   (wTranType IN ('IO', 'SO', 'CIO','PO')) AND (wStatus = 'O')
                     GROUP BY wAgentCodeIn) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn LEFT OUTER JOIN
                dbo.mCompany AS c ON st.wPaidCompNo = c.wCompNo LEFT OUTER JOIN
                dbo.mCompany AS mc ON st.wCompNo = mc.wCompNo LEFT OUTER JOIN
                dbo.mLookUp AS ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY' LEFT OUTER JOIN
                    (SELECT   RowID, wCompNo, wCageCodeIn, wCurrCode, wPeriodCodeIn, wFxRate, wFxRateDivide, wToCurrCode, 
                                     wYearMth, wUpdBy, wUpdDt, wType, wDate
                     FROM      dbo.mCurrencyPeriod AS c
                     WHERE   ((wCurrCode + wToCurrCode + wYearMth) IN
                                         (SELECT   wCurrCode + wToCurrCode + MAX(wYearMth) AS wYearMth
                                          FROM      dbo.mCurrencyPeriod
                                          WHERE   (wToCurrCode = 'HKD')
                                          GROUP BY wCurrCode, wToCurrCode))) AS cu ON cu.wCurrCode = st.wCurrCode AND 
                cu.wToCurrCode = 'HKD' LEFT OUTER JOIN
                dbo.mUsr AS cent ON st.wCentralUpdBy = cent.RowID LEFT OUTER JOIN
                dbo.mUsr AS auth ON st.wAuthBy = auth.RowID LEFT OUTER JOIN
                dbo.mAgent AS ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn LEFT OUTER JOIN
                dbo.mCustomer AS cust ON st.wCustomerRid = cust.RowID LEFT OUTER JOIN
                    (SELECT   wAgentCodeIn, SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
                     FROM      cteAllBFTran
                     WHERE   (wItemGrp = 'BFEXP') AND (wStatus = 'O')
                     GROUP BY wAgentCodeIn) AS bfexp ON bfexp.wAgentCodeIn = st.wAgentCodeIn
	)
	SELECT *
	FROM cteData
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wYearMth = @pYearMth
		AND @pYearMth >= @sLimitYearMth
		
END

GO
