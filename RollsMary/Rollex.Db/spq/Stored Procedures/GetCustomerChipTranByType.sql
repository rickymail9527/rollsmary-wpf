CREATE PROCEDURE [spq].[GetCustomerChipTranByType]
	@pTranType	AS varchar(2),
	@pType		AS varchar(10)='TB',	
	@pLineGrp		AS nvarchar(10),
	@pCName			AS varchar(30),
	@pCompNo			AS int=0,
	@pCustomerRowID		AS bigint,	
	@pCompLocation		AS varchar(50),
	@pCompLocationGrp		AS varchar(15),
	@pCurrCode			AS varchar(5),
	@pFromCreateDate   AS datetime,
	@pToCreateDate		AS datetime,
	@pDepositor		AS nvarchar(30),
	@pTelbSMS		AS nvarchar(100),

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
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
		WITH cteVwCustomerChipTran
	    AS (
			SELECT
			ct.RowID, m.wLocation as wCompLocation,m.wLocationGrp as wCompLocationGrp,ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
			mc.wCustCName as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, 
			ct.wRemark, ct.wStatus, ct.wLastSettleDate, ct.wTotSetAmt_Cash, ct.wTotSetAmt_NN, ct.wGrpTotAmt_Cash, ct.wPeriodCodeIn, ct.wPrtPage, 
			ct.wPrtRow, ct.wLinkRefNo,ct.wMonthlyRowID, ct.wGuid, ct.wUpdBy, ct.wUpdDt, ct.wIsInternal,ct.wIsTransfer, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURefNo, 
			m.wCName AS wCompCName,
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
			eCustomerChipTran ct WITH (NOLOCK)
			LEFT JOIN
			mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
			mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
			mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN
			mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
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
			      (@pLineGrp='' OR wLineGrp=@pTranType) AND
				  (@pCompNo=0 OR wCompNo=@pCompNo) AND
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
