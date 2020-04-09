SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSettleTran]
(
	@pYearMth VARCHAR(6),
	@pUserLineGrp NVARCHAR(10),
	@pLocationGrp VARCHAR(15),
	@pAgentCodeIn VARCHAR(14),
	@pPaidCompNo INT,
	@pAgentCName NVARCHAR(30),
	@pPaidDtFrom DATETIME2,
	@pPaidDtTo DATETIME2,
	@pStatus VARCHAR(1),
	@pShowType VARCHAR(10), -- BFExp/NoComm/HaveComm

	@pSort		VARCHAR(20),
	@pPageSize	INT = 20,
	@pPageNum	INT = 1,
	@pMsg		VARCHAR(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET @pMsg = 'OK';
	SET @pSort = ISNULL(@pSort, 'DEFAULT');

	/*
		版面：出糧管理、綜合出糧管理
	*/

	DECLARE @dYearMth VARCHAR(6) = @pYearMth,
			@dSettleExcludeLineGrp NVARCHAR(40)

	IF @pYearMth = ''
	BEGIN
		EXEC [spq].[GetCurrShiftYearMth] @dYearMth OUTPUT
	END

	IF @pUserLineGrp = ''
	BEGIN
		EXEC [spq].[GetSettleExcludeLineGrp] '',@dYearMth,@dSettleExcludeLineGrp OUTPUT
		select 1, @dSettleExcludeLineGrp
	END
select 2, @dSettleExcludeLineGrp
SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') --WHERE item > ''
SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
			st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
			st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, st.wCurTotDrinkRemain, 
			u.wCName AS wPaidByCName, u.wName as wPaidByEName,
			c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			mc.wCName AS wCompCName, mc.wEName AS wCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun,st.wGuid
		FROM
			eSettleTran st
		LEFT JOIN
			mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				wAgentCodeIn ,
				SUM(wAmountHKD - wTotSetAmtHKD) as wIOUAmt
			FROM  
				eIOUTran 
			WHERE wTranType IN ('IO','SO','CIO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			mCompany mc ON a.wCompNo = mc.wCompNo
		LEFT JOIN 
			mLookup ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			mCustomer cust ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(SELECT 
				wAgentCodeIn,
				SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
			FROM eBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		 
		 WHERE st.wStatus <> 'X'
		--AND wGuid is null  
		--AND st.wYearMth < '201512'
		--AND ((@pUserLineGrp = '' AND  st.wSettleLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') WHERE item > '')) 
		--		OR (@pUserLineGrp <> '' AND (st.wSettleLineGrp = @pUserLineGrp OR a.wViewGrp = @pUserLineGrp))
		--	)
		AND (@pYearMth = '' OR st.wYearMth = @dYearMth)
		--AND st.wSettleLineGrp = @pUserLineGrp
		--AND ( st.wLocationGrp = @pLocationGrp)
		--AND (ISNULL(@pAgentCodeIn,'') = '' OR st.wAgentCodeIn = @pAgentCodeIn)
		--AND (@pPaidCompNo IS NULL OR @pPaidCompNo = 0 OR wPaidCompNo = @pPaidCompNo)
		--AND (ISNULL(@pAgentCName,'') = '' OR  a.wCName = @pAgentCName)
		--AND (@pPaidDtFrom IS  NULL OR @pPaidDtFrom >= wPaidDt)
		--AND (@pPaidDtTo IS  NULL OR @pPaidDtTo <= wPaidDt)
		--AND (ISNULL(@pStatus,'') = '' OR st.wStatus = @pStatus)
		--AND (@pShowType = '' OR ((@pShowType='BFExp' AND wCommissionCutoff < 0) OR (@pShowType='NoComm' AND wCommissionCutoff = 0) OR (@pShowType='HaveComm' AND wCommissionCutoff > 0)))
		/*
	;WITH tViewData AS (
		SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
			st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
			st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, st.wCurTotDrinkRemain, 
			u.wCName AS wPaidByCName, u.wName as wPaidByEName,
			c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			mc.wCName AS wCompCName, mc.wEName AS wCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun,st.wGuid
		FROM
			eSettleTran st
		LEFT JOIN
			mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				wAgentCodeIn ,
				SUM(wAmountHKD - wTotSetAmtHKD) as wIOUAmt
			FROM  
				eIOUTran 
			WHERE wTranType IN ('IO','SO','CIO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			mCompany mc ON a.wCompNo = mc.wCompNo
		LEFT JOIN 
			mLookup ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			mCustomer cust ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(SELECT 
				wAgentCodeIn,
				SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
			FROM eBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE st.wStatus <> 'X'
		--AND wGuid is null  
		AND st.wYearMth < '201512'
		AND ((@pUserLineGrp = '' AND  st.wSettleLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') WHERE item > '')) OR (@pUserLineGrp <> '' AND (st.wSettleLineGrp = @pUserLineGrp OR a.wViewGrp = @pUserLineGrp)))
		AND (@pYearMth = '' OR st.wYearMth = @dYearMth)
		--AND ((@pLocationGrp = 'mac01' AND (wCommissionCutoffHKD IS NOT NULL OR st.wLocationGrp = @pLocationGrp)) OR (@pLocationGrp <> 'mac01' AND st.wLocationGrp = @pLocationGrp))
		AND ( st.wLocationGrp = @pLocationGrp)
		AND (ISNULL(@pAgentCodeIn,'') = '' OR st.wAgentCodeIn = @pAgentCodeIn)
		AND (@pPaidCompNo IS NULL OR @pPaidCompNo = 0 OR wPaidCompNo = @pPaidCompNo)
		AND (ISNULL(@pAgentCName,'') = '' OR  a.wCName = @pAgentCName)
		AND (@pPaidDtFrom IS  NULL OR @pPaidDtFrom >= wPaidDt)
		AND (@pPaidDtTo IS  NULL OR @pPaidDtTo <= wPaidDt)
		AND (ISNULL(@pStatus,'') = '' OR st.wStatus = @pStatus)
		AND (@pShowType = '' OR ((@pShowType='BFExp' AND wCommissionCutoff < 0) OR (@pShowType='NoComm' AND wCommissionCutoff = 0) OR (@pShowType='HaveComm' AND wCommissionCutoff > 0)))
	)

    ,tResult AS (
		SELECT 
		CASE @pSort
			WHEN 'DEFAULT' THEN
				ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wYearMth ASC)
			ELSE 
				ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wYearMth ASC)  
			END AS wRowNum,
		tViewData.*
	  FROM tViewData
	 -- WHERE wStatus <> 'X' 
		--AND ((@pUserLineGrp = '' AND  wLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') WHERE item > '')) OR (@pUserLineGrp <> '' AND (wLineGrp = @pUserLineGrp OR wViewGrp = @pUserLineGrp)))
		--AND (@pYearMth = '' OR wYearMth = @pYearMth)
		--AND ((@pLocationGrp = 'mac01' AND (wCommissionCutoffHKD IS NOT NULL OR wLocationGrp = @pLocationGrp)) OR (@pLocationGrp <> 'mac01' AND wLocationGrp = @pLocationGrp))
		--AND (ISNULL(@pAgentCodeIn,'') = '' OR wAgentCodeIn = @pAgentCodeIn)
		--AND (@pPaidCompNo = 0 OR wPaidCompNo = @pPaidCompNo)
		--AND (ISNULL(@pAgentCName,'') = '' OR wAgentCName = @pAgentCName)
		--AND (wPaidDt >= ISNULL(@pPaidDtFrom, '1900-01-01'))
		--AND (wPaidDt <= ISNULL(@pPaidDtTo, '2099-12-31'))
		--AND (ISNULL(@pStatus,'') = '' OR wStatus = @pStatus)
		--AND (@pShowType = '' OR (@pShowType='BFExp' AND wCommissionCutoff < 0) OR (@pShowType='NoComm' AND wCommissionCutoff = 0) OR (@pShowType='HaveComm' AND wCommissionCutoff > 0))
	), tCount AS (
		SELECT wCnt = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wCnt
		FROM tResult,tCount
		  ORDER BY wRowNum
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;

*/		  
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
