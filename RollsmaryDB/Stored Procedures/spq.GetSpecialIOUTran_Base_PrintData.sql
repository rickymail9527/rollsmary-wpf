SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTran_Base_PrintData]
/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
*/

	@pRowID	 BIGINT,
	@pIsEnablePrintContractNo VARCHAR(1),
	@pIsIOURefNo_AutoGen BIT,
	@pExtLineGrp VARCHAR(100)
AS
BEGIN	

	--DECLARE @Result TABLE (
	--	[RowID] BIGINT,
	--	[wCompLocation] VARCHAR(50),
	--	[wCompLocationGrp] VARCHAR(15),
	--	[wBorrower] NVARCHAR(30),
	--	[wCustIDNo] VARCHAR(30),
	--	[wCurDateTime] DATETIME2(7),
	--	[wAmount] NUMERIC(18, 4),
	--	[wRemark] NVARCHAR(1500),
	--	[wIOUType] VARCHAR(10),
	--	[wTranType] VARCHAR(5),
	--	[wTitle] NVARCHAR(50),
	--	[wRefNo] VARCHAR(200),
	--	[wAgentCode] NVARCHAR(20),
	--	[wAgentCode_Display] NVARCHAR(20),
	--	[wAgentCName] NVARCHAR(30),
	--	[wAgentStaff] NVARCHAR(100),
	--	[wSunCityline] VARCHAR(1),
	--	[wPenaltyRtnAmount] NUMERIC(18, 4),
	--	[wReturnType] VARCHAR(10),
	--	[wIsEnablePrintContractNo] VARCHAR(1),
	--	[wOutStanding] NUMERIC(18, 4),
	--	[wOriginalAmount] NUMERIC(18, 4)
	--)

	--SELECT * FROM @Result
	--RETURN;

	DECLARE @pGroupRefNo VARCHAR(200)

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCurDateTime, wAmount, wRemark, wIOUType, wTranType, wRefNo, wAgentStaff, wPenaltyRtnAmount, wReturnType,
		wAgentCodeIn, wCustomerRid, wCompNo 
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wAmount, wRemark, wIOUType, wTranType, wRefNo, wAgentStaff, wPenaltyRtnAmount, wReturnType,
		wAgentCodeIn, wCustomerRid, wCompNo  
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT iou.RowID,
		m.wLocation AS wCompLocation,
		m.wLocationGrp AS wCompLocationGrp,
		ISNULL(mc.wCustCName, '') AS wBorrower,
		mc.wIDNo AS wCustIDNo,
		iou.wCurDateTime,
		iou.wAmount,
		iou.wRemark,
		iou.wIOUType,
		iou.wTranType,
		l.wTitle,
		CONVERT(VARCHAR(200), iou.wRefNo) AS wRefNo,
		a.wAgentCode,
		a.wAgentCode_Display,
		a.wCName AS wAgentCName,
		iou.wAgentStaff,
		CASE WHEN CHARINDEX(('|' + a.wLineGrp + '|'), @pExtLineGrp) > 0 THEN 'N' ELSE 'Y' END wSunCityline,
		iou.wPenaltyRtnAmount,
		iou.wReturnType,
		@pIsEnablePrintContractNo AS wIsEnablePrintContractNo,
		CONVERT(NUMERIC(18, 4), NULL) AS wOutStanding,
		iou.wAmount AS wOriginalAmount
	INTO	#temp
	FROM	cteAllSpecialIOUTran AS iou INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mLookUp AS l ON l.wType = 'TRANTYPE_PRINT' AND l.wActive = 'Y' AND iou.wTranType = l.wCode LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo 
	WHERE iou.RowID = @pRowID;

	--UPDATE #temp SET wRefNo = ''
	--WHERE @pIsIOURefNo_AutoGen = 0 OR wSunCityline <> 'Y'

	IF (SELECT COUNT(*) FROM #temp WHERE wTranType IN ('CIR','IR','SR')) > 0
	BEGIN
		DECLARE @pRefNo	 VARCHAR(15),
				@pBorrower	NVARCHAR(30),
				@pResult NUMERIC(18,2),
				@pGuid_R VARCHAR(30),
				@pGuid_O VARCHAR(30),
				@pGroupwAmount NUMERIC(18,4),
				@pGroupwPenalty NUMERIC(18,4)	
							

		SELECT TOP 1 @pRefNo = wRefNo FROM #temp

		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wGuid FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wGuid FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT @pGuid_R = wGuid FROM cteAllSpecialIOUTran WHERE RowID = @pRowID

		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wGuid, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wGuid, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT @pGuid_O = wGuid FROM cteAllSpecialIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O'

		EXEC [spq].[GetSpecialIOUTran_ByRowIDOutStanding] @pRowID,@pRefNo,@pBorrower OUTPUT,@pResult OUTPUT
			
		-- Group and update wOriginalAmount
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wGuid, wRefNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wGuid, wRefNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT wRefNo INTO #TmpRefNo FROM cteAllSpecialIOUTran WHERE wGuid = @pGuid_O
		
		-- Case for old record no guid
		IF (SELECT COUNT(1) FROM #TmpRefNo) = 0
		BEGIN 
			INSERT INTO #TmpRefNo (wRefNo)
			VALUES  (@pRefNo)
		END 		
		
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wAmount, wPenaltyRtnAmount, wRefNo, wGuid FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wAmount, wPenaltyRtnAmount, wRefNo, wGuid FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT @pGroupwAmount = SUM(wAmount) 
		, @pGroupwPenalty = SUM(wPenaltyRtnAmount)
		FROM cteAllSpecialIOUTran iouR 
		INNER JOIN #TmpRefNo iouO ON iouR.wRefNo = iouO.wRefNo
		WHERE iouR.wGuid = @pGuid_R

		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM #TmpRefNo FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp SET wOutStanding = @pResult, wAmount = @pResult, wBorrower = ISNULL(@pBorrower,''), wOriginalAmount = @pGroupwAmount, wRefNo = @pGroupRefNo, wPenaltyRtnAmount = @pGroupwPenalty;

	END
	ELSE
    BEGIN

		DECLARE @pGuid VARCHAR(30),		 
				@pOutStanding NUMERIC(18,2)

		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wGuid FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT RowID, wGuid FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT @pGuid = wGuid FROM cteAllSpecialIOUTran WHERE RowID = @pRowID;

		;WITH cteAllSpecialIOUTran AS (
			SELECT wGuid, wAmount, wTotSetAmt, wRefNo FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
			UNION ALL
			SELECT wGuid, wAmount, wTotSetAmt, wRefNo FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
		)
		SELECT * INTO #sAllSpecialIOUTran FROM cteAllSpecialIOUTran AS eit WHERE eit.wGuid = @pGuid;

		SELECT @pOutStanding = SUM(wAmount - wTotSetAmt) FROM #sAllSpecialIOUTran WHERE wGuid = @pGuid
			
		SET @pGroupRefNo = (SELECT convert(varchar(20),wRefNo),',' FROM #sAllSpecialIOUTran WHERE wGuid = @pGuid FOR XML PATH(''))
		SET @pGroupRefNo = SUBSTRING(@pGroupRefNo,0,LEN(@pGroupRefNo))

		UPDATE #temp SET wOutStanding = @pOutStanding, wAmount = @pOutStanding, wRefNo = @pGroupRefNo
	END 

	SELECT * FROM #temp

	IF object_id('tempdb..#TmpRefNo') IS NOT NULL
		DROP TABLE #TmpRefNo
	IF object_id('tempdb..#temp') IS NOT NULL
		DROP TABLE #temp
	 IF object_id('tempdb..#sAllSpecialIOUTran') IS NOT NULL
		DROP TABLE #sAllSpecialIOUTran
END

GO
