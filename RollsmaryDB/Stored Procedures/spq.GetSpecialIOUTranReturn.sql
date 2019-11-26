SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTranReturn]
	@pCageCodeIn varchar(14),
	@pTranType varchar(5),
	@pRefNo varchar(15),
	@pLineGrp nvarchar(10),
	@pMsg		VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @pTranTypeRtn VARCHAR(50) = REPLACE(@pTranType, 'O', 'R');
	SET @pMsg = 'OK';
	--wAmountHKD,wPenaltyRtnAmount,wReturnType,wCurDateTime,wRemark,wCompCName,wUserName
	SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	SET @pTranType = ISNULL(@pTranType,'');
	SET @pRefNo = ISNULL(@pRefNo,'');
	SET @pLineGrp = ISNULL(@pLineGrp,'');

	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo FROM arch.vwOperateTran AS vot WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wAmount, wAmountHKD, wPenaltyRtnAmount, wReturnType, wCurDateTime, wCageCodeIn, wTranType, wRefNo, wRemark,
		wAgentCodeIn, wGuarantorCodeIn, wAgentCodeInRoll, wUpdBy, wAuthBy, wCompNo, wCustomerRid, wSite, wCurrCode, wOperateRefNo
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wAmountHKD, wPenaltyRtnAmount, wReturnType, wCurDateTime, wCageCodeIn, wTranType, wRefNo, wRemark,
		wAgentCodeIn, wGuarantorCodeIn, wAgentCodeInRoll, wUpdBy, wAuthBy, wCompNo, wCustomerRid, wSite, wCurrCode, wOperateRefNo 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),
	vwSpIOU as(
		SELECT		iou.RowID,iou.wAmount as wAmount, iou.wAmountHKD,iou.wPenaltyRtnAmount,iou.wReturnType, iou.wCurDateTime,iou.wRemark,
					m.wCName AS wCompCName,u.wCName AS wUserName,iou.wCageCodeIn,iou.wTranType,a.wLineGrp,iou.wRefNo		
		FROM         cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
						  cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
						  dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
						  dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
						  dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
						  dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
						  dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
						  dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
						  dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID Left JOin
						  dbo.mLookUp as ml on iou.wSite=ml.wCode and ml.wType IN ('IOUSITE','F_GAMESITE') LEFT JOIN
						  dbo.mCurrency as mcurr on iou.wCurrCode=mcurr.wCurrCode LEFT JOIN
						  cteAllOperateTran opt on opt.wRefNo = iou.wOperateRefNo
		)
		SELECT iou.wAmount,iou.wAmountHKD,iou.wPenaltyRtnAmount,iou.wReturnType,iou.wCurDateTime,
			iou.wRemark,iou.wCompCName, iou.wUserName 
		FROM vwSpIOU AS iou
		WHERE (@pCageCodeIn='' OR  iou.wCageCodeIn = @pCageCodeIn) AND
			  (@pTranType = '' OR iou.wTranType = @pTranTypeRtn ) AND
			  (@pLineGrp = '' OR iou.wLineGrp = @pLineGrp) AND
			  (@pRefNo = '' OR iou.wRefNo = @pRefNo)
		ORDER BY iou.wCurDateTime DESC

END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
