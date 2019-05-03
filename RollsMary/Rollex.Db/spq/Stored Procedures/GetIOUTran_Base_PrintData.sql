CREATE PROCEDURE [spq].[GetIOUTran_Base_PrintData]
/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸

	EXEC [spq].[GetIOUTran_Base_PrintData] 51000000010000, '', 1, ''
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
		[wAgentCName] NVARCHAR(30),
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
		[wFxRate] NUMERIC(12, 6)
	)

	SELECT * FROM @Result
	RETURN;
*/
	DECLARE @pGroupRefNo VARCHAR(200)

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
		a.wAgentCode,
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
		iou.wFxRate
	INTO	#temp
	FROM	dbo.eIOUTran AS iou INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mLookUp AS l ON l.wType = 'TRANTYPE_PRINT' AND l.wActive = 'Y' AND iou.wTranType = l.wCode LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
		    dbo.mCompanyLineGrp AS clg WITH (NOLOCK) ON clg.wCompNo = iou.wCompNo AND clg.wCageCodeIn = iou.wCageCodeIn AND clg.wLineGrp = '' AND wExpireYearMth ='' LEFT JOIN 
			dbo.mCurrency mcc ON iou.wCurrCode = mcc.wCurrCode            
	WHERE iou.RowID = @pRowID;

	UPDATE #temp SET wRefNo = ''
	WHERE @pIsIOURefNo_AutoGen = 0 OR wSunCityline <> 'Y'

	IF (SELECT COUNT(*) FROM #temp WHERE wTranType IN ('CIR','IR','SR')) > 0
	BEGIN
		DECLARE @pRefNo	 VARCHAR(15),
				@pBorrower	NVARCHAR(30),
				@pCustIDNo VARCHAR(30),
				@pResult NUMERIC(18,2),
				@pGuid_R VARCHAR(30),
				@pGuid_O VARCHAR(30),
				@pGroupwAmount NUMERIC(18,4),
				@pGroupwPenalty NUMERIC(18,4)	
							

		SELECT TOP 1 @pRefNo = wRefNo FROM #temp

		SELECT @pGuid_R = wGuid FROM dbo.eIOUTran WHERE RowID = @pRowID
		SELECT @pGuid_O = wGuid FROM dbo.eIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O'

		EXEC [spq].[GetVwIOUTran_ByRowIDOutStanding] @pRowID,@pRefNo,@pBorrower OUTPUT,@pCustIDNo OUTPUT,@pResult OUTPUT
			
		-- Group and update wOriginalAmount
		SELECT wRefNo INTO #TmpRefNo FROM dbo.eIOUTran WHERE wGuid = @pGuid_O
		
		-- Case for old record no guid
		IF (SELECT COUNT(1) FROM #TmpRefNo) = 0
		BEGIN 
			INSERT INTO #TmpRefNo (wRefNo)
			VALUES  (@pRefNo)
		END 

		SELECT @pGroupwAmount = SUM(wAmount) 
		, @pGroupwPenalty = SUM(wPenaltyRtnAmount)
		FROM dbo.eIOUTran iouR 
		INNER JOIN #TmpRefNo iouO ON iouR.wRefNo = iouO.wRefNo
		WHERE iouR.wGuid = @pGuid_R

		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM #TmpRefNo FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp
		SET wOutStanding = @pResult,
			wOutStandingHKD = @pResult * wFxRate,
			wAmount = @pResult,
			wAmountHKD = @pResult * wFxRate,
			wBorrower = ISNULL(@pBorrower, ''),
			wCustIDNo = @pCustIDNo,
			wOriginalAmount = @pGroupwAmount,
			wOriginalAmountHKD = @pGroupwAmount * wFxRate,
			wRefNo = @pGroupRefNo,
			wPenaltyRtnAmount = @pGroupwPenalty;


	END
	ELSE
    BEGIN

		DECLARE @pGuid VARCHAR(30),		 
				@pOutStanding NUMERIC(18,2)

		SELECT @pGuid = wGuid FROM dbo.eIOUTran WHERE RowID = @pRowID;

		SELECT @pOutStanding = SUM(wAmount - wTotSetAmt) FROM dbo.eIOUTran WHERE wGuid = @pGuid
			
		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM dbo.eIOUTran WHERE wGuid = @pGuid FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp
		SET wOutStanding = @pOutStanding,
			wOutStandingHKD = @pOutStanding * wFxRate,
			wAmount = @pOutStanding,
			wAmountHKD = @pOutStanding * wFxRate,
			wRefNo = @pGroupRefNo

	END 

	SELECT * FROM #temp

	IF object_id('tempdb..#TmpRefNo') IS NOT NULL
		DROP TABLE #TmpRefNo
	IF object_id('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
END
