SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranForInterest]
	@pYearMth VARCHAR(6), @pLineGrp NVARCHAR(10), @pLocationGrp VARCHAR(15)
AS
BEGIN
	DECLARE @excludeLineGrp VARCHAR(50);
	DECLARE @chipTranRID TABLE( RowID BIGINT);
	DECLARE @sentChipTranRID TABLE( RowID BIGINT);
	--SET @excludeLineGrp = (SELECT DISTINCT ''+wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' FOR XML PATH(''))

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1),
			@sUseArcheSMS VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT; 

	SET @sTable = 'eSMS';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSMS OUTPUT; 
						
	--//For resume sms, skip those already gen and sent
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wAuthBy, wCustomerRid, wCurrCode, wIsInterest, wInterestYearMth 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wAuthBy, wCustomerRid, wCurrCode, wIsInterest, wInterestYearMth  
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	)
	INSERT INTO @chipTranRID
	SELECT
		ct.RowID
	FROM
		cteAllChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN
		mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
	LEFT JOIN
		(SELECT 
    		wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
		FROM 
    		mAgentBal mab WITH (NOLOCK)
		INNER JOIN 
			mCompany mc2 ON mab.wCompNo = mc2.wCompNo
		GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
	LEFT JOIN
		mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
	WHERE ct.wIsInterest = 'Y' AND  ct.wInterestYearMth = @pYearMth 
		AND (@pLineGrp = '' OR m.wLocationGrp = @pLocationGrp)
		AND (a.wLineGrp = @pLineGrp OR (@pLineGrp = '' AND a.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '')))
	
	;With cteAllSMS AS
	(
		Select wReferRid , wType from eSMS WITH (nolock)
		UNION ALL
		Select wReferRid , wType from arch.vwSMS WITH (nolock) WHERE @sUseArcheSMS = 'Y'
	)
	INSERT INTO @sentChipTranRID
	SELECT wReferRid
	FROM cteAllSMS WITH (nolock)
	WHERE wType = 'SMS_MONTHLYINT' AND wReferRid IN (SELECT RowID FROM @chipTranRID)

	;WITH cteAllChipTran AS (
		SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
		  ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
		  ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
		  ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
		  ,wIsTransfer,wLocGrpTotAmt_Cash FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo,wChipCode, wCompNo,wCageCodeIn,wDate,wCurDateTime,wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn
		  ,wCashChip,wNNChip,wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash
		  ,wTotSetAmt_NN,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest
		  ,wInterestYearMth,wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,wCurrCode,wFxRate,wMonthlyRowID,wToken
		  ,wIsTransfer,wLocGrpTotAmt_Cash FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT
		ct.RowID, m.wLocation as wCompLocation,m.wLocationGrp as wCompLocationGrp,ct.wCompNo, ct.wCageCodeIn, ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wCounter, ct.wTranType, ct.wAgentCodeIn, 
		isnull(mc.wCustCName,'') as wDepositor, ct.wRefNo, ct.wChipCode, ct.wCashChip, ct.wNNChip, ct.wCashChip_ToNew, ct.wNNChip_ToNew, ct.wStoreType, ct.wType, 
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
		CAST(Isnull(ctAll.wTotalCashChip,0) AS NUMERIC(18,4)) AS wTotalCashChip,
		CAST(NULL AS VARCHAR(15)) AS wNewRefNo,
		uu.wCName AS wAuthCName,
		-- For Silverlight Data Transfer
		ct.wCustomerRid AS wCustomerRowID
		--------------------------------
	FROM
		cteAllChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = ct.wCageCodeIn
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN
		mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
	LEFT JOIN
		(SELECT 
    		wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp, SUM(wStoreCashChip) AS wTotalCashChip 
		FROM 
    		mAgentBal mab WITH (NOLOCK)
		INNER JOIN 
			mCompany mc2 ON mab.wCompNo = mc2.wCompNo
		GROUP BY wAgentCodeIn, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wAgentCodeIn = ctAll.wAgentCodeIn AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp
	LEFT JOIN 
		mCustomer mc on ct.wCustomerRid=mc.RowID
	LEFT JOIN
		mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
	WHERE ct.RowID NOT IN (SELECT RowID FROM @sentChipTranRID) AND ct.RowID IN (SELECT RowID FROM @chipTranRID)

	--string[] _excludeLineGrp = ObjectContext.mCompanyLineGrp.Where(q => q.wExpireYearMth == "" && q.wLineGrp != "").Select(q => q.wLineGrp).Distinct().ToArray();
 --           var _rtn = __Rollex_RptContext.vwChipTran.Where(q => q.wIsInterest.Equals("Y") && q.wInterestYearMth.Equals(pYearMth) && (pLineGrp == "" || q.wCompLocationGrp.Equals(pLocationGrp)) && (q.wLineGrp == pLineGrp || (pLineGrp == "" && (!_excludeLineGrp.Contains(q.wLineGrp)))));


 --           //For resume sms, skip those already gen and sent
 --           long[] _chipTranRID = _rtn.Select(q => q.RowID).ToArray();
 --           var _qSentSMS = __Rollex_RptContext.eSMS.Where(q => q.wType == "SMS_MONTHLYINT" && _chipTranRID.Contains(q.wReferRid ?? 0));
 --           if (_qSentSMS.Any()) {
 --               long?[] _sentChipTranRID = _qSentSMS.Select(q => q.wReferRid).ToArray();
 --               _rtn = _rtn.Where(q => !_sentChipTranRID.Contains(q.RowID));
 --           }

 --           return _rtn;
END


GO
