SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_Base_PrintData]
/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸

	EXEC [spq].[GetIOUTran_Base_PrintData] 10000000010997, '', 1, ''
*/

	@pRowID	 BIGINT,
	@pIsEnablePrintContractNo VARCHAR(1),
	@pIsIOURefNo_AutoGen BIT,
	@pExtLineGrp VARCHAR(100)
AS
BEGIN	
/*
	DECLARE @Result TABLE (
		[RowID] BIGINT,
		[wCompLocation] VARCHAR(50),
		[wCompLocationGrp] VARCHAR(15),
		[wBorrower] NVARCHAR(30),
		[wCustIDNo] VARCHAR(30),
		[wCurDateTime] DATETIME2(7),
		[wAmount] NUMERIC(18, 4),
		[wAmountHKD] NUMERIC(18, 4),
		[wRemark] NVARCHAR(1500),
		[wIOUType] VARCHAR(10),
		[wTranType] VARCHAR(5),
		[wIOUContractNo] NVARCHAR(50),
		[wCashIOUContractNo] NVARCHAR(50),
		[wTitle] NVARCHAR(50),
		[wRefNo] VARCHAR(200),
		[wAgentCode] NVARCHAR(20),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(50),
		[wAgentStaff] NVARCHAR(100),
		[wSunCityline] VARCHAR(1),
		[wPenaltyRtnAmount] NUMERIC(18, 4),
		[wPenaltyRtnAmountHKD] NUMERIC(18, 4),
		[wReturnType] VARCHAR(10),
		[wIsEnablePrintContractNo] VARCHAR(1),
		[wOutStanding] NUMERIC(18, 4),		
		[wOutStandingHKD] NUMERIC(18, 4),
		[wOriginalAmount] NUMERIC(18, 4),
		[wOriginalAmountHKD] NUMERIC(18, 4),
		[wCompCName_IOU] Nvarchar(40),
		[wCurrCode] VARCHAR(3),
		[wCurrCodeCName] NVARCHAR(10),
		[wRateType] CHAR(1),
		[wFxRate] NUMERIC(12, 6),
		[wCageCodeIn] VARCHAR(14)
	)

	SELECT * FROM @Result
	RETURN;
--*/
	DECLARE @pGroupRefNo VARCHAR(200);

	
	
	WITH cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime, wAmount, wRemark, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wRefNo,
		  wAgentStaff, wPenaltyRtnAmount, wPenaltyRtnAmountHKD, wReturnType, wFxRate, wCurrCode, wRateType,
		  wAgentCodeIn, wCustomerRid, wCompNo, wCageCodeIn, wSourceFxRate, wSourceCurrCode
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCurDateTime, wAmount, wRemark, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wRefNo,
		  wAgentStaff, wPenaltyRtnAmount, wPenaltyRtnAmountHKD, wReturnType, wFxRate, wCurrCode, wRateType,
		  wAgentCodeIn, wCustomerRid, wCompNo, wCageCodeIn, wSourceFxRate, wSourceCurrCode
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	SELECT iou.RowID,
		m.wLocation AS wCompLocation,
		m.wLocationGrp AS wCompLocationGrp,
		ISNULL(mc.wCustCName, '') AS wBorrower,
		mc.wIDNo AS wCustIDNo,
		iou.wCurDateTime,
		iou.wAmount,
		CONVERT(NUMERIC(18, 4), NULL) AS wAmountHKD,
		iou.wRemark,
		iou.wIOUType,
		iou.wTranType,
		iou.wIOUContractNo,
		iou.wCashIOUContractNo,
		l.wTitle,
		CONVERT(VARCHAR(200), iou.wRefNo) AS wRefNo,
		a.wAgentCode_Old AS wAgentCode,
		a.wAgentCode_Display,
		a.wCName AS wAgentCName,
		iou.wAgentStaff,
		CASE WHEN CHARINDEX(('|' + a.wLineGrp + '|'), @pExtLineGrp) > 0 THEN 'N' ELSE 'Y' END wSunCityline,
		iou.wPenaltyRtnAmount,
		iou.wPenaltyRtnAmountHKD,
		iou.wReturnType,
		@pIsEnablePrintContractNo AS wIsEnablePrintContractNo,
		CONVERT(NUMERIC(18, 4), NULL) AS wOutStanding,
		CONVERT(NUMERIC(18, 4), NULL) AS wOutStandingHKD,
		iou.wAmount AS wOriginalAmount,
		iou.wAmount * iou.wFxRate AS wOriginalAmountHKD ,
		clg.wCompCName_IOU, -- mod by Ivan tsang
		iou.wCurrCode,
		mcc.wCName AS wCurrCodeCName,
		iou.wRateType,
		iou.wFxRate,
		iou.wSourceFxRate, 
		iou.wSourceCurrCode,
		iou.wCageCodeIn
	INTO	#temp
	FROM	cteAllIOUTran AS iou INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mLookUp AS l ON l.wType = 'TRANTYPE_PRINT' AND l.wActive = 'Y' AND iou.wTranType = l.wCode LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
		    dbo.mCompanyLineGrp AS clg WITH (NOLOCK) ON clg.wCompNo = iou.wCompNo AND clg.wCageCodeIn = iou.wCageCodeIn AND clg.wLineGrp = '' AND wExpireYearMth ='' LEFT JOIN 
			dbo.mCurrency mcc ON iou.wCurrCode = mcc.wCurrCode            
	WHERE iou.RowID = @pRowID;

	UPDATE #temp SET wRefNo = ''
	WHERE @pIsIOURefNo_AutoGen = 0 OR wSunCityline <> 'Y'

	IF (SELECT COUNT(*) FROM #temp WHERE wTranType IN ('CIR','IR','SR','PR')) > 0
	BEGIN
		DECLARE @pRefNo	 VARCHAR(15),
				@pBorrower	NVARCHAR(30),
				@pCustIDNo VARCHAR(30),
				@pResult NUMERIC(18,2),
				@pGuid_R VARCHAR(30),
				@pGuid_O VARCHAR(30),
				@pGroupwAmount NUMERIC(18,4),
				@pGroupwPenalty NUMERIC(18,4),
				@pMthRate NUMERIC(12,6)	
							

		SELECT TOP 1 @pRefNo = wRefNo FROM #temp;

		WITH cteAllIOUTran AS (
			 SELECT RowID, wGuid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wGuid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		SELECT @pGuid_R = wGuid FROM cteAllIOUTran WHERE RowID = @pRowID;

		WITH cteAllIOUTran AS (
			 SELECT RowID, wGuid, wRefNo, wTranType, eit.wFxRate, eit.wSourceFxRate FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wGuid, wRefNo, wTranType, vit.wFxRate, vit.wSourceFxRate FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		--SELECT @pGuid_O = wGuid , @pMthRate = wFxRate FROM cteAllIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O';

		SELECT @pGuid_O = wGuid , @pMthRate = wSourceFxRate FROM cteAllIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O';

		

		EXEC [spq].[GetVwIOUTran_ByRowIDOutStanding] @pRowID,@pRefNo,@pBorrower OUTPUT,@pCustIDNo OUTPUT,@pResult OUTPUT;
			
		-- Group and update wOriginalAmount
		WITH cteAllIOUTran AS (
			 SELECT RowID, wRefNo, wGuid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wRefNo, wGuid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		SELECT wRefNo INTO #TmpRefNo FROM cteAllIOUTran WHERE wGuid = @pGuid_O
		
		-- Case for old record no guid
		IF (SELECT COUNT(1) FROM #TmpRefNo) = 0
		BEGIN 
			INSERT INTO #TmpRefNo (wRefNo)
			VALUES  (@pRefNo)
		END 

		;WITH cteAllIOUTran AS (
			 SELECT RowID, wAmount, wPenaltyRtnAmount, wRefNo, wGuid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wAmount, wPenaltyRtnAmount, wRefNo, wGuid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		SELECT @pGroupwAmount = SUM(wAmount) 
		, @pGroupwPenalty = SUM(wPenaltyRtnAmount)
		FROM cteAllIOUTran iouR 
		INNER JOIN #TmpRefNo iouO ON iouR.wRefNo = iouO.wRefNo
		WHERE iouR.wGuid = @pGuid_R

		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM #TmpRefNo FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp
		SET wOutStanding = @pResult,
			wOutStandingHKD = @pResult * CASE WHEN wRateType = 'M' THEN @pMthRate ELSE wFxRate END ,
			wAmount = @pResult,
			wAmountHKD = @pResult *  CASE WHEN wRateType = 'M' THEN @pMthRate ELSE wFxRate END ,
			wBorrower = ISNULL(@pBorrower, ''),
			wCustIDNo = @pCustIDNo,
			wOriginalAmount = @pGroupwAmount,
			wOriginalAmountHKD = @pGroupwAmount *  CASE WHEN wRateType = 'M' THEN @pMthRate ELSE wFxRate END ,
			wRefNo = @pGroupRefNo,
			wPenaltyRtnAmount = @pGroupwPenalty;


	END
	ELSE
    BEGIN

		DECLARE @pGuid VARCHAR(30),		 
				@pOutStanding NUMERIC(18,2);

	     WITH cteAllIOUTran AS (
			 SELECT RowID, wGuid FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wGuid FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		SELECT @pGuid = wGuid FROM cteAllIOUTran WHERE RowID = @pRowID;

		WITH cteAllIOUTran AS (
			 SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, 
			 wAgentCodeInRoll, wAgentStaff, wBorrower, wOrgDate, wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, 
			 wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, 
			 wPeriodCodeIn, wUpdBy, wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, wAgentCodeInFroze, wFrozeDt,
			 wPenaltyRtnAmount, wPenaltyRtnRid, wCustomerRid, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, 
			 wEliteCodeIn, wSettleCompNo, wSPIOURefNo, wBadDebt, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, 
			 wPenaltyRtnAmountHKD, wToken, wIOUContractNo, wIOUContractNoAgentCodeIn, wCashIOUContractNo, wSettleInstantTranNo, 
			 wCheckOutDateTime, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wSysRemark, wGuid, wRollSource, wRateType, 
			 wTelebetRid, wTelebetSessionID, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn , wSourceFxRate
			 FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			 UNION ALL
			 SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, 
			 wAgentCodeInRoll, wAgentStaff, wBorrower, wOrgDate, wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, 
			 wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, 
			 wPeriodCodeIn, wUpdBy, wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, wAgentCodeInFroze, wFrozeDt,
			 wPenaltyRtnAmount, wPenaltyRtnRid, wCustomerRid, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, 
			 wEliteCodeIn, wSettleCompNo, wSPIOURefNo, wBadDebt, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, 
			 wPenaltyRtnAmountHKD, wToken, wIOUContractNo, wIOUContractNoAgentCodeIn, wCashIOUContractNo, wSettleInstantTranNo, 
			 wCheckOutDateTime, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wSysRemark, wGuid, wRollSource, wRateType, 
			 wTelebetRid, wTelebetSessionID, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn  , wSourceFxRate
			 FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	     )
		SELECT * INTO #sIOUTran FROM dbo.eIOUTran AS eit WHERE eit.wGuid = @pGuid;

		SELECT @pOutStanding = SUM(wAmount - wTotSetAmt) FROM #sIOUTran WHERE wGuid = @pGuid
			
		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM #sIOUTran WHERE wGuid = @pGuid FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp
		SET wOutStanding = @pOutStanding,
			--wOutStandingHKD = @pOutStanding * wFxRate,
			wOutStandingHKD = @pOutStanding * CASE WHEN wRateType = 'M' THEN wSourceFxRate ELSE wFxRate END, 
			wAmount = @pOutStanding,
			--wAmountHKD = @pOutStanding * wFxRate,
			wAmountHKD = @pOutStanding * CASE WHEN wRateType = 'M' THEN wSourceFxRate ELSE wFxRate END,
			wRefNo = @pGroupRefNo

	END 

	SELECT * FROM #temp

	IF object_id('tempdb..#TmpRefNo') IS NOT NULL
		DROP TABLE #TmpRefNo
	IF object_id('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
     IF object_id('tempdb..#sIOUTran') IS NOT NULL
		DROP TABLE #sIOUTran
END


GO
