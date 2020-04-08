SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerChipTranByType]
/*
		版面:  電投客人存款及明細
		Remark:
		exec  [spq].[GetCustomerChipTranByType] '','',N'',NULL,10,0,'macau','mac01','HKD','2011-09-12 11:26:24','2017-05-26 11:25:30.987',N'',N'',NULL,1,20
*/
	@pTranType	AS VARCHAR(2),
	@pType		AS VARCHAR(10)='TB',	
	@pLineGrp		AS NVARCHAR(10),
	@pCName			AS VARCHAR(30),
	@pCompNo			AS INT=0,
	@pCageCodeIn	AS VARCHAR(14),
	@pCustomerRowID		AS BIGINT,	
	@pCompLocation		AS VARCHAR(50),
	@pCompLocationGrp		AS VARCHAR(15),
	@pCurrCode			AS VARCHAR(5),
	@pFromCreateDate   AS DATETIME,
	@pToCreateDate		AS DATETIME,
	@pDepositor		AS NVARCHAR(30),
	@pTelbSMS		AS NVARCHAR(100),

	@pSort			AS VARCHAR(20),
	@pPageNum		AS INT,
	@pPageSize		AS INT
AS
BEGIN
	SET NOCOUNT ON;

	SET @pTranType = ISNULL(@pTranType,'');
	SET @pType = ISNULL(@pType, '');
	SET @pLineGrp = ISNULL(@pLineGrp,'');
	SET @pCName = ISNULL(@pCName,'');
	SET @pCompLocation = ISNULL(@pCompLocation,'');
	SET @pCurrCode = ISNULL(@pCurrCode,'');
	SET @pCustomerRowID = ISNULL(@pCustomerRowID,0);

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFromCreateDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCustomerChipTran VARCHAR(1);

	SET @sTable = 'eCustomerChipTran';
	SET @sDateTime = @pFromCreateDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustomerChipTran OUTPUT;

	;WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
		wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, 
		wPrtRow, wLinkRefNo,wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wIsInternal,wIsTransfer, wInterestYearMth, wIsInterest, wAuthBy, wIOURefNo,
		wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wCustomerRid, wCurrCode, wFxRate, wToken
		FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, 
		wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wGrpTotAmt_Cash, wPeriodCodeIn, wPrtPage, 
		wPrtRow, wLinkRefNo,wMonthlyRowID, wGuid, wUpdBy, wUpdDt, wIsInternal,wIsTransfer, wInterestYearMth, wIsInterest, wAuthBy, wIOURefNo,
		wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wCustomerRid, wCurrCode, wFxRate, wToken
		FROM arch.vwCustomerChipTran AS vcct WHERE @sUseArcheCustomerChipTran = 'Y'
	), cteVwCustomerChipTran
	AS (
		SELECT
		ct.RowID, m.wLocation as wCompLocation,m.wLocationGrp as wCompLocationGrp,ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
		mc.wCustCName as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, 
		ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, 
		ct.wPrtRow, ct.wLinkRefNo,ct.wMonthlyRowID, ct.wGuid, ct.wUpdBy, ct.wUpdDt, ct.wIsInternal,ct.wIsTransfer, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURefNo, 
		m.wCName AS wCompCName, cg.wCName AS wCageCName,
		ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wToken,
		(ct.wCashChip + ct.wNNChip) AS wTotalAmount,
		a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src,
		a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wTel,
		u.wCName AS wUserName,
		(ct.wCashChip - ct.wTotSetAmt_Cash) AS wCashPendingAmount,
		(ct.wNNChip - ct.wTotSetAmt_NN) AS wNNPendingAmount,
		a.wAgentCode_Display,
		--提單, 結存一定係零
		CASE WHEN ct.wType = 'I' AND ct.wTranType = 'CR' THEN 0 ELSE
			(ct.wCashChip + ct.wNNChip - ct.wTotSetAmt_NN - ct.wTotSetAmt_Cash) END AS wTotalPendingAmount,
		(ct.wTotSetAmt_Cash + ct.wTotSetAmt_NN) AS wTotalSetAmt,
		CAST(Isnull(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalTelbCashChip,
		CAST(NULL AS VARCHAR(15)) AS wNewRefNo,
		uu.wCName AS wAuthCName,
		-- For Silverlight Data Transfer
		ct.wCustomerRid AS wCustomerRowID,
		mc.wTelbCustomerID, mc.wTelbSMS
		--------------------------------
		FROM
		cteAllCustomerChipTran ct WITH (NOLOCK)
		LEFT JOIN
		dbo.mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
		LEFT JOIN
		dbo.mCage cg WITH (NOLOCK) ON ct.wCompNo = cg.wCompNo AND ct.wCageCodeIn = cg.wCageCodeIn
		LEFT JOIN
		dbo.mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
		dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
		LEFT JOIN
		dbo.mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
		LEFT JOIN
		(SELECT 
			wCustomerRID, mab.wCurrCode,mc2.wLocationGrp, SUM(mab.wTelBChip) AS wTotalCashChip 
		FROM 
			mCustomerBal mab WITH (NOLOCK)
		INNER JOIN 
			mCompany mc2 ON mab.wCompNo = mc2.wCompNo
		GROUP BY wCustomerRID, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wCustomerRid = ctAll.wCustomerRID AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp
		LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
		LEFT JOIN
		mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
	),cteData
	AS (
		SELECT *
		FROM cteVwCustomerChipTran cv
		WHERE (@pTranType='' OR wTranType=@pTranType) AND
				(@pType='' OR wType=@pType) AND
				--(@pLineGrp='' OR wLineGrp=@pTranType ) AND
				(@pLineGrp = '' OR cv.wLineGrp = @pLineGrp OR cv.wViewGrp = @pLineGrp) AND --20170526 Task #32102 電投Menu 處理 wLineGrp
				(@pCompNo=0 OR wCompNo=@pCompNo) AND
				(@pCageCodeIn='' OR cv.wCageCodeIn=@pCageCodeIn) AND
				(@pCustomerRowID=0 OR wCustomerRowID=@pCustomerRowID) AND
				(@pCompLocation='' OR wCompLocation=@pCompLocation) AND
				(@pComplocationGrp='' OR wCompLocationGrp=@pComplocationGrp) AND
				(@pCurrCode='' OR wCurrCode=@pCurrCode) AND
				((@pFromCreateDate IS NULL OR wCurDateTime >= @pFromCreateDate) AND (@pToCreateDate IS NULL OR wCurDateTime <= @pToCreateDate )) AND
				(@pDepositor='' OR wDepositor=@pDepositor) AND 
				(@pTelbSMS='' OR wTelbSMS = @pTelbSMS)

	),cteCnt
	AS
	(
	SELECT count(cd.RowID) AS wRecordCount 
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
				,cteCnt cc
		ORDER BY wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;

	RETURN 0
END
GO
