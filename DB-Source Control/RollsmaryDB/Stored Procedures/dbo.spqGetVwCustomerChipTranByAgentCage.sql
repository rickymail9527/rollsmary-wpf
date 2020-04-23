SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetVwCustomerChipTranByAgentCage] (
	/*
		exec dbo.spqGetVwCustomerChipTranByAgentCage '1000010180', '', '', 'TB', '201410', ''	-- AA1
		exec dbo.spqGetVwCustomerChipTranByAgentCage '1000010180', '2600000001', '', 'TB', '201310', ''	-- AA1
	*/
	@pAgentCodeIn varchar(14) = '', -- CANNOT BE EMPTY
	@pCageCodeIn varchar(14) = '',
	@pTranType varchar(5) = '',
	@pType AS NVARCHAR(10) = '',
	@pYearMth varchar(6),
	@pLineGrp nvarchar(10),
	@pLocation AS NVARCHAR(15) = ''
	)
AS
BEGIN
	/*
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
			wAgentCodeIn, wDepositor, '' as wTelbCustomerID, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
			wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, 
			wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wIsInternal, wInterestYearMth, 
			wIsInterest, wAuthBy, wIOURefNo, wCompCName, wTotalAmount, wAgentCode, wAgentCode_Old, wAgentCode_Src, 
			wAgentCName, wAgentEName, wUpLvlAgentCodeIn, wAllLevelAgentCodeIn, wLineGrp, wTel, wUserName, 
			wCashPendingAmount, wNNPendingAmount, wAgentCode_Display, wTotalPendingAmount, wTotalSetAmt, 
			wNewRefNo, wAuthCName, wCustomerRowID, '' as wCurrencyCName, wCurrCode, wCompLocation
		FROM vwChipTran c;return;
	*/
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (wAgentCodeIn varchar(14))

	CREATE NONCLUSTERED INDEX [#sTmpLevelList_idx] ON #sTmpLevelList ([wAgentCodeIn] ASC)
		WITH (
				PAD_INDEX = OFF,
				STATISTICS_NORECOMPUTE = OFF,
				SORT_IN_TEMPDB = OFF,
				DROP_EXISTING = OFF,
				ONLINE = OFF,
				ALLOW_ROW_LOCKS = ON,
				ALLOW_PAGE_LOCKS = ON,
				FILLFACTOR = 80
				) ON [PRIMARY]

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'

	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @sSHRInterfaceOn = 'Y';

		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn
		FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT @pAgentCodeIn
	END

	----------------------------------------------------------------------------
	
	SELECT ct.RowID,
		ct.wCompNo,
		ct.wCageCodeIn,
		ct.wDate,
		ct.wCurDateTime,
		ct.wShift,
		ct.wOrgDate,
		ct.wCounter,
		ct.wTranType,
		ct.wAgentCodeIn,
		isnull(mc.wCustCName, '') AS wDepositor,
		isnull(mc.wTelbCustomerID, '') AS wTelbCustomerID,
		ct.wRefNo,
		ct.wChipCode,
		ct.wCashChip,
		ct.wNNChip,
		ct.wCashChip_ToNew,
		ct.wNNChip_ToNew,
		ct.wStoreType,
		ct.wType,
		ct.wRemark,
		ct.wStatus,
		ct.wLastSettleDate,
		ct.wTotSetAmt_Cash,
		ct.wTotSetAmt_NN,
		ct.wGrpTotAmt_Cash,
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
		ct.wIOURefNo,
		m.wCName AS wCompCName,
		(ct.wCashChip + ct.wNNChip) AS wTotalAmount,
		a.wAgentCode,
		a.wAgentCode_Old,
		a.wAgentCode_Src,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		a.wUpLvlAgentCodeIn,
		a.wAllLevelAgentCodeIn,
		a.wLineGrp,
		a.wTel,
		u.wCName AS wUserName,
		(ct.wCashChip - ct.wTotSetAmt_Cash) AS wCashPendingAmount,
		(ct.wNNChip - ct.wTotSetAmt_NN) AS wNNPendingAmount,
		a.wAgentCode_Display,
		(
			CASE WHEN ct.wType = 'I'
					AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END
			) AS wTotalPendingAmount,
		(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN) AS wTotalSetAmt,
		--CAST(ctAll.wTotalCashChip AS NUMERIC(18,4)) AS wTotalCashChip,
		CAST(NULL AS VARCHAR(10)) AS wNewRefNo,
		uu.wCName AS wAuthCName,
		ct.wCustomerRid AS wCustomerRowID,
		wCurrencyCName = c.wCName,
		ct.wCurrCode,
		m.wLocation AS wCompLocation
	FROM eCustomerChipTran ct WITH (NOLOCK)
	INNER JOIN mCustomer mc WITH (NOLOCK)
		ON ct.wCustomerRid = mc.RowID
	INNER JOIN #sTmpLevelList v
		ON v.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN mCompany m WITH (NOLOCK)
		ON m.wCompNo = ct.wCompNo
	LEFT JOIN mAgent a WITH (NOLOCK)
		ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mUsr u WITH (NOLOCK)
		ON ct.wUpdBy = u.RowID
	LEFT JOIN mUsr uu WITH (NOLOCK)
		ON ct.wAuthBy = uu.RowID
	LEFT JOIN mCurrency c
		ON ct.wCurrCode = c.wCurrCode
	WHERE (
			@pCageCodeIn = ''
			OR ct.wCageCodeIn = @pCageCodeIn
			)
		AND (
			@pTranType = ''
			OR (
				ct.wTranType = @pTranType
				AND ct.wStatus = 'O'
				)
			)
		AND (
			@pType = ''
			OR ct.wType = @pType
			)
		AND (
			@pLineGrp = ''
			OR @pLineGrp IN (a.wLineGrp, a.wViewGrp)
			)
		AND (
			@pLocation = ''
			OR m.wLocation = @pLocation
			)

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
