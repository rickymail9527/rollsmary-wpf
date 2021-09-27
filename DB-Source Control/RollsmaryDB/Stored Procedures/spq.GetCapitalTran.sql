SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCapitalTran]
/*
	版面：代理信貸額記錄Dtl
    exec [spq].[GetCapitalTran] '','','','','','','',1,20
*/
	@pAgentCodeIn varchar(14),
	@pType char(1),
	@pStatus char(1),
	@pTranType char(2),
	@pRefNo varchar(15),
	@pCurrCode varchar(3),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
BEGIN
	SET NOCOUNT ON; 

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	;WITH cteAllCapitalTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo, wTelbSessionID,
			wTelebetRid, wTelebetSessionID
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn,
			wRefNo, wChipCode, wCurrCode, wFxRate, wAmount, wAmount_ToNew, wTotSetAmt, wType, wMType, wRemark, 
			wStatus, wLastSettleDate, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wDayIssueInterest,
            wUpdDt, wIsInternal, wInterestYearMth, wIsInterest, wAuthBy, wIOURid, wIOUType, wIOURefNo, wIsIncludeCredit, wRate, wIsVoid, wVoidRid, wOperateRefNo,
			wForeignTourNo, wBPlayRefNo, wToken, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wCustomerRid, wFBPlayRefNo, wTelbSessionID,
			wTelebetRid, wTelebetSessionID
			FROM arch.vwCapitalTran AS vct WITH (nolock)
	),
	cteView AS
	(
		SELECT ct.RowID,m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,ct.wCompNo,ct.wCageCodeIn,ct.wDate,ct.wCurDateTime,
			ct.wShift,ct.wOrgDate,ct.wTranType,ct.wAgentCodeIn,ISNULL(mc.wCustCName, '') AS wDepositor,ct.wRefNo,ct.wChipCode,ct.wCurrCode,
			cu.wCName AS wCurrCName,ct.wFxRate,ct.wAmount,ct.wAmount_ToNew,ct.wTotSetAmt,ct.wAmount AS wCashPendingAmount,ct.wAmountHKD,
			ct.wAmount_ToNewHKD,ct.wTotSetAmtHKD,ct.wAmount AS wCashPendingAmountHKD,ct.wType,ct.wMType,ct.wRemark,ct.wStatus,ct.wLastSettleDate,
			ct.wGrpTotAmt,ct.wPeriodCodeIn,ct.wPrtPage,ct.wPrtRow,ct.wLinkRefNo,ct.wGuid,ct.wUpdBy,ct.wUpdDt,ct.wIsInternal,ct.wInterestYearMth,
			ct.wIsInterest,ct.wAuthBy,ct.wIOURid,ct.wIOUType,ct.wIOURefNo,m.wCName AS wCompCName,a.wAgentCode,a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,a.wUpLvlAgentCodeIn,a.wAllLevelAgentCodeIn,a.wLineGrp,a.wTel,a.wAgentCode_Old,a.wAgentCode_Src,
			ct.wIsIncludeCredit,ct.wRate,ct.wIsVoid,ct.wVoidRid,ct.wOperateRefNo,ct.wForeignTourNo,ct.wBPlayRefNo,ct.wToken,u.wCName AS wUserName,
			ct.wDayIssueInterest,a.wAgentCode_Display,
			(CASE WHEN ct.wType = 'M' THEN CAST(ctAmt.wMthInterestAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wMthInterestAmt,
			(CASE WHEN ct.wType = 'M' THEN CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wMthInterestAmtGroup,
			(CASE WHEN ct.wType = 'S' THEN CAST(ctAmt.wCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmt,
			(CASE WHEN ct.wType = 'S' THEN CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wCapitalAmtGroup,
			(CASE WHEN ct.wType = 'C' THEN CAST(ctAmt.wForeignCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wForeignCapitalAmt,
			(CASE WHEN ct.wType = 'C' THEN CAST(ctAmtGroup.wForeignCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wForeignCapitalAmtGroup,
			(CASE WHEN ct.wType = 'F' THEN CAST(ctAmt.wFreezeAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmt,
			(CASE WHEN ct.wType = 'F' THEN CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wFreezeAmtGroup,
			(CASE WHEN ct.wType = 'Y' THEN CAST(ctAmt.wYellowAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmt,
			(CASE WHEN ct.wType = 'Y' THEN CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wYellowAmtGroup,
			(CASE WHEN ct.wType = 'H' THEN CAST(ctAmt.wHoldChipAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmt,
			(CASE WHEN ct.wType = 'H' THEN CAST(ctAmtGroup.wHoldChipAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wHoldChipAmtGroup,
			(CASE WHEN ct.wType = 'O' THEN CAST(ctAmt.wOperateAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmt,
			(CASE WHEN ct.wType = 'O' THEN CAST(ctAmtGroup.wOperateAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) AS wOperateAmtGroup,
			CASE WHEN (
						ct.wType = 'M'
						OR ct.wType = 'H'
						)
					AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wAmount_ToNew - ct.wTotSetAmt) END AS wTotalPendingAmount,
			CAST(NULL AS VARCHAR(10)) AS wNewRefNo,
			uu.wCName AS wAuthCName,
			ct.wCustomerRid AS wCustomerRowID,
			ct.wFBPlayRefNo,
			ct.wTelbSessionID,
			ct.wTelebetRid,
			ct.wTelebetSessionID,
			cg.wCName AS wCageCName
		FROM cteAllCapitalTran AS ct WITH (NOLOCK)
		LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = ct.wCompNo
		LEFT OUTER JOIN dbo.mCage cg WITH (NOLOCK)
			on cg.wCageCodeIn = ct.wCageCodeIn
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT OUTER JOIN (
			SELECT wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode,
				SUM(wMthInterestAmt) AS wMthInterestAmt,
				SUM(wCapitalAmt) AS wCapitalAmt,
				SUM(wForeignCapitalAmt) AS wForeignCapitalAmt,
				SUM(wFreezeAmt) AS wFreezeAmt,
				SUM(wYellowAmt) AS wYellowAmt,
				SUM(wHoldChipAmt) AS wHoldChipAmt,
				SUM(wOperateAmt) AS wOperateAmt
			FROM dbo.mAgentBal
			GROUP BY wAgentCodeIn,
				wCompNo,
				wCageCodeIn,
				wCurrCode
			) AS ctAmt
			ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn
				AND ct.wCompNo = ctAmt.wCompNo
				AND ct.wCageCodeIn = ctAmt.wCageCodeIn
				AND ct.wCurrCode = ctAmt.wCurrCode
		LEFT OUTER JOIN (
			SELECT mAgentBal_1.wAgentCodeIn,
				mc.wLocationGrp,
				SUM(mAgentBal_1.wMthInterestAmt) AS wMthInterestAmtGroup,
				SUM(mAgentBal_1.wCapitalAmt) AS wCapitalAmtGroup,
				SUM(mAgentBal_1.wForeignCapitalAmt) AS wForeignCapitalAmtGroup,
				SUM(mAgentBal_1.wFreezeAmt) AS wFreezeAmtGroup,
				SUM(mAgentBal_1.wYellowAmt) AS wYellowAmtGroup,
				SUM(mAgentBal_1.wHoldChipAmt) AS wHoldChipAmtGroup,
				SUM(mAgentBal_1.wOperateAmt) AS wOperateAmtGroup
			FROM dbo.mAgentBal AS mAgentBal_1
			INNER JOIN dbo.mCompany AS mc
				ON mAgentBal_1.wCompNo = mc.wCompNo
			INNER JOIN mCage cg
				ON mAgentBal_1.wCageCodeIn = cg.wCageCodeIn
			GROUP BY mAgentBal_1.wAgentCodeIn,
				mc.wLocationGrp
			) AS ctAmtGroup
			ON ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn
				AND ctAmtGroup.wLocationGrp = m.wLocationGrp
		LEFT OUTER JOIN dbo.mUsr AS uA WITH (NOLOCK)
			ON uA.RowID = ct.wAuthBy
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON ct.wCustomerRid = mc.RowID
		LEFT OUTER JOIN dbo.mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
	),tResult AS (
		SELECT CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wCurDateTime DESC)
			WHEN 'RETURN' THEN
				ROW_NUMBER() OVER (ORDER BY wDate DESC)
			ELSE 
				ROW_NUMBER() OVER (ORDER BY RowID)
			END AS wRowNum,cteView.*
		  FROM cteView
		  WHERE (@pAgentCodeIn IS NULL OR wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pType,'')='' OR wType = @pType)
			AND (ISNULL(@pStatus,'')='' OR wStatus = @pStatus)
			AND (ISNULL(@pTranType,'')='' OR wTranType LIKE ('%' + RTRIM(LTRIM(@pTranType)) + '%'))
			AND (ISNULL(@pRefNo,'')='' OR wRefNo = @pRefNo)
			AND (ISNULL(@pCurrCode,'')='' OR wCurrCode = @pCurrCode)
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount	
	ORDER BY wRowNum
	OFFSET (@pPageNum -1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
