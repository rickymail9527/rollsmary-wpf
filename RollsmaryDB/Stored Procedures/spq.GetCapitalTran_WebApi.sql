SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCapitalTran_WebApi]
/*For 舊代碼\Rollex.Web\Api_For_SunCity\EmployeeCapitalChipTran.aspx.cs line 255*/
	@pAgentCodeIn		VARCHAR(14),
	@pType				CHAR(1),
	@pStatus			CHAR(1),
	@pTranType			CHAR(2),
	@pRefNo				VARCHAR(15),
	@pCurrCode			VARCHAR(5),
	@pCompLocationGrp	VARCHAR(15)
AS
BEGIN
	SET NOCOUNT ON;
	--SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
	--SET @pType = ISNULL(@pType,'');
	--SET @pStatus = ISNULL(@pStatus,'');
	--SET @pTranType = ISNULL(@pTranType,'');
	--SET @pRefNo = ISNULL(@pRefNo, '');
	--SET @pCurrCode = ISNULL(@pCurrCode,'');
	--SET @pCompLocationGrp = ISNULL(@pCompLocationGrp,'');

	;WITH cteAllCapitalTran AS (
		SELECT 			
			RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wRefNo,
			wChipCode,
			wCurrCode,
			wFxRate,
			wAmount,
			wAmount_ToNew,
			wTotSetAmt,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wType,
			wMType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wInterestYearMth,
			wIsInterest,
			wAuthBy,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wIsIncludeCredit,
			wRate,
			wIsVoid,
			wVoidRid,
			wOperateRefNo,
			wForeignTourNo,
			wBPlayRefNo,
			wToken,
			wDayIssueInterest,
			wFBPlayRefNo,
			wTelbSessionID,
			wTelebetRid,
			wTelebetSessionID,
			wCustomerRid
			FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT 
			RowID,
			wCompNo,
			wCageCodeIn,
			wDate,
			wCurDateTime,
			wShift,
			wOrgDate,
			wTranType,
			wAgentCodeIn,
			wRefNo,
			wChipCode,
			wCurrCode,
			wFxRate,
			wAmount,
			wAmount_ToNew,
			wTotSetAmt,
			wAmountHKD,
			wAmount_ToNewHKD,
			wTotSetAmtHKD,
			wType,
			wMType,
			wRemark,
			wStatus,
			wLastSettleDate,
			wGrpTotAmt,
			wPeriodCodeIn,
			wPrtPage,
			wPrtRow,
			wLinkRefNo,
			wGuid,
			wUpdBy,
			wUpdDt,
			wIsInternal,
			wInterestYearMth,
			wIsInterest,
			wAuthBy,
			wIOURid,
			wIOUType,
			wIOURefNo,
			wIsIncludeCredit,
			wRate,
			wIsVoid,
			wVoidRid,
			wOperateRefNo,
			wForeignTourNo,
			wBPlayRefNo,
			wToken,
			wDayIssueInterest,
			wFBPlayRefNo,
			wTelbSessionID,
			wTelebetRid,
			wTelebetSessionID,
			wCustomerRid
		FROM arch.vwCapitalTran AS vct WITH (nolock)
	),tVwResult AS(
		SELECT ct.RowID,
			m.wLocation AS wCompLocation,
			m.wLocationGrp AS wCompLocationGrp,
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wDate,
			ct.wCurDateTime,
			ct.wShift,
			ct.wOrgDate,
			ct.wTranType,
			ct.wAgentCodeIn,
			ISNULL(mc.wCustCName, '') AS wDepositor,
			ct.wRefNo,
			ct.wChipCode,
			ct.wCurrCode,
			cu.wCName AS wCurrCName,
			ct.wFxRate,
			ct.wAmount,
			ct.wAmount_ToNew,
			ct.wTotSetAmt,
			ct.wAmount AS wCashPendingAmount,
			ct.wAmountHKD,
			ct.wAmount_ToNewHKD,
			ct.wTotSetAmtHKD,
			ct.wAmount AS wCashPendingAmountHKD,
			ct.wType,
			ct.wMType,
			ct.wRemark,
			ct.wStatus,
			ct.wLastSettleDate,
			ct.wGrpTotAmt,
			ct.wPeriodCodeIn,
			ct.wPrtPage,
			ct.wPrtRow,
			ct.wLinkRefNo,
			ct.wGuid,
			ct.wUpdBy,
			ct.wUpdDt,
			ct.wIsInternal,
			ct.wInterestYearMth,
			ct.wIsInterest,
			ct.wAuthBy,
			ct.wIOURid,
			ct.wIOUType,
			ct.wIOURefNo,
			m.wCName AS wCompCName,
			a.wAgentCode,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wUpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wTel,
			a.wAgentCode_Old,
			a.wAgentCode_Src,
			ct.wIsIncludeCredit,
			ct.wRate,
			ct.wIsVoid,
			ct.wVoidRid,
			ct.wOperateRefNo,
			ct.wForeignTourNo,
			ct.wBPlayRefNo,
			ct.wToken,
			u.wCName AS wUserName,
			ct.wDayIssueInterest,
			a.wAgentCode_Display,
			uu.wCName AS wAuthCName,
			ct.wCustomerRid AS wCustomerRowID,
			ct.wFBPlayRefNo,
			ct.wTelbSessionID,
			ct.wTelebetRid,
			ct.wTelebetSessionID
		FROM cteAllCapitalTran AS ct WITH (NOLOCK)
		LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = ct.wCompNo
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN dbo.mUsr AS uA WITH (NOLOCK)
			ON uA.RowID = ct.wAuthBy
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode

	)
	SELECT * FROM tVwResult AS v
		 WHERE (ISNULL(@pAgentCodeIn,'')='' OR wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pType,'')='' OR wType = @pType)
			AND (ISNULL(@pStatus,'')='' OR wStatus = @pStatus)
			AND (ISNULL(@pTranType,'')='' OR wTranType LIKE ('%' + RTRIM(LTRIM(@pTranType)) + '%'))
			AND (ISNULL(@pRefNo,'')='' OR wRefNo = @pRefNo)
			AND (ISNULL(@pCurrCode,'')='' OR wCurrCode = @pCurrCode)
			AND (ISNULL(@pCompLocationGrp,'') = '' OR wCompLocationGrp = @pCompLocationGrp)
		ORDER BY RowID DESC;
END
GO
