SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_ByCage]
	--MarkerLst 貸款管理/個人貸款管理列表
	--2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
	--2020-04-30_15:31 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
	--2020-06-01 OP#38394,HIDE前外團櫃,之前用Rowid排除,改為統一方法
	--OldView: vwIOUTran
	--OldCode:1.Wcf.Views.cs -> GetVwIOUTranByCage(string CageCodeIn, string TranType)  & 2.Rollex.Views.Marker.MarkerLst.xaml.cs  --> LoadData
	-- Example: EXEC [GetIOUTran_ByCage] @pCurDateFrom='20150301', @pCompNo = 10, @pCompLocation = 'macau', @pCompLocationGrp='mac01', @pLineGrp = ''
	@pAllLevelAgentCodeIn VARCHAR(200) = '',
	@pStatus VARCHAR(2) = '',
	@pPendingAmount NUMERIC(19, 4) = NULL, --??????????
	@pIOUType VARCHAR(10) = '',
	@pCurDateFrom DATETIME2,
	@pCurDateTo DATETIME2,
	@pCompNo INT = 0,
	@pRefNo VARCHAR(15) = '',
	@pCompLocation VARCHAR(50) = '',
	@pCompLocationGrp VARCHAR(15) = '',
	@pCurrCode VARCHAR(3) = '',
	@pLineGrp NVARCHAR(10) = '',
	@pCageCodeIn VARCHAR(14) = '',
	@pTranType VARCHAR(5) = '',
	@pPageNum INT = 1,
	@pPageSize INT = 20,
	@pMsg VARCHAR(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pCurDateFrom, '1990-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = ISNULL(@pCurDateFrom, '1990-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	SET @pMsg = 'OK';
	SET @pAllLevelAgentCodeIn = ISNULL(@pAllLevelAgentCodeIn, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pIOUType = ISNULL(@pIOUType, '');
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pRefNo = ISNULL(@pRefNo, '');
	SET @pCompLocation = ISNULL(@pCompLocation, '');
	SET @pCompLocationGrp = ISNULL(@pCompLocationGrp, '');
	SET @pCurrCode = ISNULL(@pCurrCode, '');
	SET @pLineGrp = ISNULL(@pLineGrp, '');
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');
	SET @pTranType = ISNULL(@pTranType, '');

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll,
		  wAgentStaff, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		  wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt,
		  wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo, wIOUContractNoAgentCodeIn,
		  wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID, wGuid, wSysRemark
		  FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll,
		  wAgentStaff, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmount, wAmountHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		  wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt,
		  wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wIOUContractNo, wIOUContractNoAgentCodeIn,
		  wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID, wGuid, wSysRemark 
		  FROM arch.vwIOUTran AS vit WITH (NOLOCK) WHERE @sUseArcheIOUTran = 'Y'
	),
	cte_tempTable_eRollingCentreDtl AS (SELECT 
											DISTINCT wBatchGuid
											, wRefNo 
										FROM dbo.eRollingCentreDtl  
										WHERE dbo.eRollingCentreDtl.wType = 'EIOU' 
										AND (dbo.eRollingCentreDtl.wCompNo = @pCompNo OR ISNULL(@pCompNo,0) = 0)						  
	),
	cteData
	AS (
		SELECT iou.RowID,
			m.wLocation AS wCompLocation,
			m.wLocationGrp AS wCompLocationGrp,
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wDate,
			iou.wCurDateTime,
			iou.wShift,
			iou.wCounter,
			iou.wTranType,
			iou.wIOUType,
			iou.wAgentCodeIn,
			iou.wAgentCodeInRoll,
			iou.wAgentStaff,
			ISNULL(mc.wCustCName, '') AS wBorrower,
			iou.wOrgDate,
			iou.wRefNo,
			iou.wCurrCode,
			iou.wFxRate,
			iou.wAmount,
			iou.wAmountHKD,
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wRemark,
			iou.wGuarantorCodeIn,
			iou.wChqCodeIn,
			iou.wStatus,
			iou.wLastSettleDate,
			iou.wReturnType,
			iou.wTotSetAmt,
			iou.wTotSetAmtHKD,
			iou.wReferRID,
			iou.wPeriodCodeIn,
			iou.wUpdBy,
			iou.wUpdDt,
			iou.wAuthBy,
			iou.wConditionType,
			iou.wVoidRid,
			ISNULL(iou.wIsVoid, 'N') AS wIsVoid,
			iou.wCageTotal,
			iou.wGroupTotal,
			iou.wGroupAllTotal,
			iou.wSettleCompNo,
			iou.wSPIOURefNo,
			iou.wToken,
			iou.wCheckOutDateTime,
			aR.wAgentCode AS wAgentCodeRoll,
			aR.wAgentCode_Old AS wAgentCode_OldRoll,
			aR.wAgentCode_Src AS wAgentCode_SrcRoll,
			aR.wCName AS wAgentCNameRoll,
			m.wCName AS wCompCName,
			mc2.wShortName AS wCompShortName,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmount - iou.wTotSetAmt
							) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS 
			wPendingAmount,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD
							) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) END AS 
			wPendingAmountHKD,
			a.wAgentCode,
			a.wAgentCode_Old,
			a.wAgentCode_Src,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wAgentCode_Display,
			a.wUpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wViewGrp,
			ag.wAgentCode AS wGuarantorCode,
			ag.wAgentCode_Old AS wGuarantorCode_Old,
			ag.wAgentCode_Src AS wGuarantorCode_Src,
			ag.wCName AS wGuarantorCName,
			ag.wEName AS wGuarantorEName,
			u.wCName AS wUserName,
			u.wUsrId AS wUsrID,
			iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount,
			iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD,
			'N' AS wSMSSelected,
			iou.wCustomerRid AS wCustomerRowID,
			uu.wUsrId AS wAuthUsrID,
			uu.wCName AS wAuthCName,
			mc.wIDNo,
			iou.wTotSetAmt * 0.0 AS wPenaltyAmount,
			iou.wPenaltyRtnAmount,
			iou.wPenaltyRtnRid,
			iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD,
			iou.wPenaltyRtnAmountHKD,
			(
				CASE WHEN (
							isnull(iou.wBadDebt, '') = ''
							OR iou.wBadDebt = 'N'
							) THEN 'N' ELSE 'Y' END
				) AS wBadDebt,
			iou.wIOUContractNo,
			iou.wIOUContractNoAgentCodeIn,
			iou.wCashIOUContractNo,
			iou.wBPlayRefNo,
			iou.wFBPlayRefNo,
			iou.wTelbSessionID,
			iou.wTelebetRid,
			iou.wTelebetSessionID,
			iou.wGuid,
			iou.wSysRemark,
			CASE WHEN ISNULL(iou.wBPlayRefNo, '') != '' THEN 'BPLAY' WHEN ISNULL(iou.wTelbSessionID, '') != '' 
					THEN 'TELEBET' ELSE '' END AS wBindingType,
			mc2.wCName AS wCageCName,				
			(CASE
				WHEN SUBSTRING(ISNULL(table_erc.wRefNo,iou.wBPlayRefNo), 1, 1) ='A' THEN ISNULL(table_erc.wRefNo,'')
				WHEN SUBSTRING(ISNULL(table_erc.wRefNo,iou.wBPlayRefNo), 1, 1) ='B' THEN ISNULL(iou.wBPlayRefNo,'')
				ELSE null
			END ) AS wRelatedRefNo,				
			ISNULL(table_erc.wBatchGuid, '') AS wBatchGuid,
			ISNULL(SUBSTRING(table_erc.wRefNo, 1, 1)
					, SUBSTRING(iou.wBPlayRefNo, 1, 1)) AS wPlayType
		FROM cteAllIOUTran AS iou
				LEFT OUTER JOIN cteAllIOUTran AS iouCS
					ON iou.wTranType IN ('SR', 'IR', 'CIR','PR')
						AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO')
						AND iou.wRefNo = iouCS.wRefNo
				INNER JOIN dbo.mAgent AS a WITH (NOLOCK)
					ON iou.wAgentCodeIn = a.wAgentCodeIn
				LEFT OUTER JOIN dbo.mAgent AS ag WITH (NOLOCK)
					ON iou.wGuarantorCodeIn = ag.wAgentCodeIn
				LEFT OUTER JOIN dbo.mAgent AS aR WITH (NOLOCK)
					ON iou.wAgentCodeInRoll = aR.wAgentCodeIn
				LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
					ON iou.wUpdBy = u.RowID
				LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
					ON iou.wAuthBy = uu.RowID
				LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
					ON m.wCompNo = iou.wCompNo
				LEFT OUTER JOIN dbo.mCustomer AS mc
					ON iou.wCustomerRid = mc.RowID
				LEFT OUTER JOIN dbo.mCage AS mc2 WITH (NOLOCK)
					ON mc2.wCageCodeIn = iou.wCageCodeIn
				LEFT JOIN cte_tempTable_eRollingCentreDtl as temp_ercd
						ON iou.wRefNo = temp_ercd.wRefNo 
				LEFT JOIN  dbo.eRollingCentre  as table_erc
						ON table_erc.wBatchGuid = temp_ercd.wBatchGuid
				LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = iou.wPeriodCodeIn
								OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
									WHERE a.wLineGrp = mclg.wLineGrp
										AND iou.wCompNo = mclg.wCompNo 
										AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
		WHERE (
				iou.wCurDateTime <= ISNULL(@pCurDateTo, '2099-01-01')
				)
			AND (
				iou.wCurDateTime > = ISNULL(@pCurDateFrom, '1990-01-01')
				)
			AND (
				@pIOUType = ''
				OR iou.wIOUType = @pIOUType
				)
			AND (
				@pCompNo = 0
				OR iou.wCompNo = @pCompNo
				)
			AND (
				@pRefNo = ''
				OR iou.wRefNo = @pRefNo
				)
			AND (
				@pCurrCode = ''
				OR iou.wCurrCode = @pCurrCode
				)
			--AND (
			--	(
			--		@pCageCodeIn <> ''
			--		AND (
			--			@pTranType = ''
			--			OR iou.wTranType LIKE '%' + @pTranType
			--			)
			--		)
			--	OR (
			--		@pCageCodeIn = ''
			--		AND iou.wTranType LIKE '%' + @pTranType
			--		)
			--	)
			AND (
				@pStatus = ''
				OR iou.wStatus = @pStatus
				)
			AND (
				@pCompLocation = ''
				OR m.wLocation = @pCompLocation
				)
			AND (
				@pCompLocationGrp = ''
				OR m.wLocationGrp = @pCompLocationGrp
				)
			AND (
				@pLineGrp = ''
				OR a.wLineGrp = @pLineGrp
				OR a.wViewGrp = @pLineGrp
				)
			AND (
				@pAllLevelAgentCodeIn = ''
				OR a.wAllLevelAgentCodeIn LIKE '%' + @pAllLevelAgentCodeIn + '%'
				)
			AND ( 
				@pCageCodeIn = '' 
				OR @pCageCodeIn = iou.wCageCodeIn
				)
			AND (
				@pTranType = ''
				OR iou.wTranType LIKE '%' + @pTranType
				)
			----2020-03-30_18:30:02 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
			--AND iou.RowID NOT IN(29000000161091,29000000161090,29000000161089,29000000161088,29000000161087,29000000161086,29000000161085,29000000161084,29000000161083,29000000161082,29000000161081,29000000161079,29000000161077,29000000161076,29000000161075,29000000161074,29000000161073,29000000161071,29000000161070,29000000161069,29000000161068,29000000161067,29000000161066,29000000161065,29000000161064,29000000161063,86000000058720,86000000058721,86000000058722,86000000058723,86000000058724,86000000058725,86000000058726,86000000058727,86000000058728,86000000058729,86000000058730,86000000058731,86000000058732,86000000058733,86000000058734)
			----2020-04-30_15:31 Hidden特別Case：最近我們將R, 跟外OW線搬入,太陽城我們搬之前有自己2020-03-26做了一埋平數的TRANSACTION 他們帳房想EXCLUDE 掉,不想看到, 主要是eChipTran eIOUTran
			--AND NOT(iou.RowID >= 25000000157403 AND iou.RowID <= 25000000157420)
			AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-06-01 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
		),
	cteView
	AS (
		SELECT *
		FROM cteData
		WHERE (
				@pStatus = 'O'
				AND wPendingAmount > 0
				AND wStatus = @pStatus
				)
			OR (
				@pStatus <> 'O'
				AND wStatus = @pStatus
				)
			OR (@pStatus = '')
		),
	cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteView AS cd
		)
	SELECT *
	FROM cteView AS cd,
		cteCnt AS cc
	ORDER BY wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
	
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);
	
END TRY

BEGIN CATCH
	SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS NVARCHAR(4000),
		@ErrSeverity AS INT,
		@dRtnCode AS INT;

	SELECT @ErrMsg = ERROR_MESSAGE(),
		@ErrSeverity = ERROR_SEVERITY();

	RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
END CATCH

IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
	DROP TABLE #sCompanyLineGrp;
GO
