SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPrintData_IOUTran]
	@pRowID	 BIGINT,
	@pIsEnablePrintContractNo VARCHAR(1),
	@pIsIOURefNo_AutoGen BIT,
	@pExtLineGrp VARCHAR(100)
AS
BEGIN
     WITH cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime, wAmount, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wRefNo, wAgentCodeIn, wAgentStaff,
		  wPenaltyRtnAmountHKD, wReturnType, wCustomerRid, wRemark FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCurDateTime, wAmount, wIOUType, wTranType, wIOUContractNo, wCashIOUContractNo, wRefNo, wAgentCodeIn, wAgentStaff,
		  wPenaltyRtnAmountHKD, wReturnType, wCustomerRid, wRemark FROM arch.vwIOUTran AS vit
	)
	SELECT iou.RowID, ISNULL(mc.wCustCName, '') AS wBorrower,mc.wIDNo AS wCustIDNo,iou.wCurDateTime, iou.wAmount,iou.wRemark, iou.wIOUType, iou.wTranType, 
		    iou.wIOUContractNo, iou.wCashIOUContractNo,l.wTitle,iou.wRefNo,a.wAgentCode,a.wCName AS wAgentCName,iou.wAgentStaff,
			CASE WHEN CHARINDEX(('|' + a.wLineGrp + '|'), @pExtLineGrp) > 0 THEN 'N' ELSE 'Y' END wSunCityline, iou.wPenaltyRtnAmountHKD, iou.wReturnType,
			@pIsEnablePrintContractNo AS wIsEnablePrintContractNo, CONVERT(NUMERIC(18,4), NULL) AS wOutStanding, iou.wAmount AS wOriginalAmount
	INTO	#temp
	FROM	cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mLookUp AS l ON l.wType = 'TRANTYPE_PRINT' AND l.wActive = 'Y' AND iou.wTranType = l.wCode LEFT OUTER JOIN
			--dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			--dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			--dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			--dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			--dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	WHERE iou.RowID = @pRowID;

	UPDATE #temp SET wRefNo = ''
	WHERE @pIsIOURefNo_AutoGen = 0 OR wSunCityline <> 'Y'

	IF (SELECT COUNT(*) FROM #temp WHERE wTranType IN ('CIR','IR','SR','PR')) > 0
	BEGIN
		DECLARE @pRefNo	 VARCHAR(15),
				@pBorrower	NVARCHAR(30),
				@pCustIDNo VARCHAR(30),
				@pResult DECIMAL(18,2)

		SELECT TOP 1 @pRefNo = wRefNo FROM #temp

		EXEC [spq].[GetVwIOUTran_ByRowIDOutStanding] @pRowID,@pRefNo,@pBorrower OUTPUT,@pCustIDNo OUTPUT,@pResult OUTPUT

		UPDATE #temp SET wOutStanding = @pResult, wAmount = @pResult, wBorrower = @pBorrower,wCustIDNo = @pCustIDNo
	END

	SELECT * FROM #temp
END


GO
