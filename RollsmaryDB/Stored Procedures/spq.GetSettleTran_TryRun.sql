SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTran_TryRun]
(
	@pYearMth varchar(6),
	@pUserLineGrp nvarchar(10),
	@pLocationGrp varchar(15),
	@pAgentCodeIn varchar(14),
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

	DECLARE @dYearMth varchar(6),
			@dSettleExcludeLineGrp nvarchar(10)

	IF @pYearMth = ''
	BEGIN
		EXEC spq.GetCurrShiftYearMth @dYearMth OUTPUT
	END

	IF @pUserLineGrp = ''
	BEGIN
		EXEC spq.GetSettleExcludeLineGrp '',@dYearMth,@dSettleExcludeLineGrp OUTPUT
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@dYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran_TryRun VARCHAR(1);

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@dYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

	;WITH cteAllBFTran AS
     (
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
     ),
	cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
	),
	cteAllSettleTran_TryRun AS (
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
			 wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
			 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal,
			 wExpRemainFinal_Card, wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp,
			 wRemark, wRemarkCancel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wRecBy, wGlobalPointFxRateToLocal, wCommissionCutoffHKD,
			 wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt
		  FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
			 wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
			 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal,
			 wExpRemainFinal_Card, wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp,
			 wRemark, wRemarkCancel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wRecBy, wGlobalPointFxRateToLocal, wCommissionCutoffHKD,
			 wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt
		  FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	),
	tViewData AS (
		SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
			st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
			st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp,
			u.wCName AS wPaidByCName,
			c.wCName AS wPaidCompCName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp,
			iou.wIOUAmt, a.wAgentCode_Display,
			st.wRecBy AS wRecByCName, st.wRemark, st.wRemarkCancel,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			st.wLocationGrp,ml.wTitle AS wLocationName,
			st.wCentralUpdBy AS wCentralUpdBy, cent.wCName as wCentralUpdByCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt,
			bfexp.wBFExpAmt, CONVERT(BIT, 1) AS wIsTryRun
		FROM
			cteAllSettleTran_TryRun st
		LEFT JOIN
			dbo.mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			--SELECT
			--	wAgentCodeIn,
			--    SUM(CASE WHEN wTranType IN ('IO','SO','CIO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
			--FROM
			--	eIOUTran
			--GROUP BY
			--	wAgentCodeIn
			SELECT
				cait.wAgentCodeIn ,
				SUM(cait.wAmountHKD - cait.wTotSetAmtHKD) as wIOUAmt
			FROM  
				cteAllIOUTran cait
			WHERE cait.wTranType IN ('IO','SO','CIO','PO') and cait.wStatus ='O'
			GROUP BY
				cait.wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			dbo.mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			dbo.mCompany mc ON st.wCompNo = mc.wCompNo
		LEFT JOIN 
			dbo.mLookUp ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from dbo.mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From dbo.mCurrencyPeriod where wYearMth!='' And wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			dbo.mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			dbo.mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			dbo.mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			(SELECT 
				cteAllBFTran.wAgentCodeIn,
				SUM(cteAllBFTran.wInAmtHKD - cteAllBFTran.wTotSetAmtHKD) AS wBFExpAmt
			FROM cteAllBFTran
			WHERE
				cteAllBFTran.wItemGrp='BFEXP' and cteAllBFTran.wStatus='O'
			GROUP BY
				cteAllBFTran.wAgentCodeIn
			) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE st.wStatus <> 'X' 
		AND st.wYearMth <= '201508'
		AND ((@pUserLineGrp = '' AND  st.wSettleLineGrp NOT IN (SELECT item FROM dbo.fnSplit(@dSettleExcludeLineGrp,',') WHERE item > '')) OR (@pUserLineGrp <> '' AND (st.wSettleLineGrp = @pUserLineGrp OR a.wViewGrp = @pUserLineGrp)))
		AND (@pYearMth = '' OR st.wYearMth = @dYearMth)
		AND ((@pLocationGrp = 'mac01' AND st.wCommissionCutoffHKD IS NOT NULL AND st.wLocationGrp = @pLocationGrp) OR (@pLocationGrp <> 'mac01' AND st.wLocationGrp = @pLocationGrp))
		AND (ISNULL(@pAgentCodeIn,'') = '' OR st.wAgentCodeIn = @pAgentCodeIn)
		AND (@pPaidCompNo = 0 OR st.wPaidCompNo = @pPaidCompNo)
		AND (ISNULL(@pAgentCName,'') = '' OR  a.wCName = @pAgentCName)
		AND (@pPaidDtFrom IS NOT NULL OR @pPaidDtFrom >= st.wPaidDt)
		AND (@pPaidDtTo IS NOT NULL OR @pPaidDtTo <= st.wPaidDt)
		AND (ISNULL(@pStatus,'') = '' OR st.wStatus = @pStatus)
		AND (@pShowType='BFExp' AND st.wCommissionCutoff < 0) OR (@pShowType='NoComm' AND st.wCommissionCutoff = 0) OR (@pShowType='HaveComm' AND st.wCommissionCutoff > 0)
	)
	
    ,tResult AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER BY tViewData.wAgentCode, tViewData.wYearMth) 
		 wRowNum,
		tViewData.*
	  FROM tViewData
	
	), tCount AS (
		SELECT wCnt = COUNT(*) FROM tResult
	)
	SELECT tResult.*, tCount.wCnt
		FROM tResult,tCount
		  ORDER BY tResult.wRowNum
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
