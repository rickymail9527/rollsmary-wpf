SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCommissionSummary]
	/*
		版面:	出糧管理
		Remark:	查詢[本地出],[澳門出]  		@LoadCommissionSummary   function

		exec spqGetCommissionSummary '', '', 'mac01', '1000048649', '', 0, null, null, '', 'HAVECOMM', 'N'
		exec spqGetCommissionSummary '201506', '', 'mac01', '', '', 0, null, null, '', '', 'Y'
		exec spqGetCommissionSummary '201506', '', 'philip02', '', '', 0, null, null, '', '', 'N'
		exec spqGetCommissionSummary '201506', '', 'philip01', '', '', 0, null, null, '', '', 'N'

		select wLocation, wLocationGrp,* from mcompany

	*/
	@pYearMth VARCHAR(6),
	@pUserLineGrp NVARCHAR(10),
	@pLocationGrp VARCHAR(15),
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(30),
	@pPaidCompNo INT,
	@pPaidDateFrom DATETIME,
	@pPaidDateTo DATETIME,
	@pStatus VARCHAR(3),
	@pShowType VARCHAR(10), --BFExp, NoComm, HaveComm
	@pIsTryRun VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT; 	

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT; 	
	/* For edmx*/
	/*
	DECLARE @rtn TABLE (
		wLocationGrp VARCHAR(15),
		wLocationName NVARCHAR(18),
		wLocationGrp_SalaryOut VARCHAR(15),
		wLocationName_SalaryOut NVARCHAR(18),
		wCurrCode VARCHAR(5),
		wCurrCodeCName NVARCHAR(18),
		wStatus VARCHAR(3),
		wPaidComm NUMERIC(18, 4)
		
	)
	SELECT * FROM @rtn
	Return;
	*/
	DECLARE @sSettleExcludeLineGrp VARCHAR(30)

	--SELECT dbo.fnGetAllFieldNameInTable ('eSettleTran','','Y', 'N', 'N', '')
	CREATE TABLE #sSettleTranOrgData (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wSettleTranNo VARCHAR(14),
		wYearMth VARCHAR(6),
		wDate DATETIME,
		wCurDateTime DATETIME2(7),
		wShift VARCHAR(1),
		wSettleType VARCHAR(1),
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3),
		wC_Roll NUMERIC(18, 4),
		wC_Comm NUMERIC(18, 4),
		wC_Drink NUMERIC(18, 4),
		wS_Roll NUMERIC(18, 4),
		wS_Comm NUMERIC(18, 4),
		wS_Drink NUMERIC(18, 4),
		wI_Roll NUMERIC(18, 4),
		wI_Comm NUMERIC(18, 4),
		wI_Drink NUMERIC(18, 4),
		wCI_Roll NUMERIC(18, 4),
		wCI_Comm NUMERIC(18, 4),
		wCI_Drink NUMERIC(18, 4),
		wBFDrink NUMERIC(18, 4),
		wBFDrinkDeduct NUMERIC(18, 4),
		wBFExp NUMERIC(18, 4),
		wBFExpDeduct NUMERIC(18, 4),
		wPenalty NUMERIC(18, 4),
		wPenaltyDeduct NUMERIC(18, 4),
		wCurTotComm NUMERIC(18, 4),
		wCurTotDrink NUMERIC(18, 4),
		wCurTotExp NUMERIC(18, 4),
		wCurTotExp_Card NUMERIC(18, 4),
		wDrinkToNextMonth NUMERIC(18, 4),
		wDrinkToCash NUMERIC(18, 4),
		wDrinkRemain NUMERIC(18, 4),
		wExpRemain NUMERIC(18, 4),
		wCommission NUMERIC(18, 4),
		wCommissionCutoff NUMERIC(18, 4),
		wStatus VARCHAR(2),
		wPaidCompNo INT,
		--wPaidCageCodeIn Varchar(14),
		wPaidDate DATE,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wSettleLineGrp NVARCHAR(10),
		wCurTotDrinkRemain NUMERIC(18, 4),
		wRecBy NVARCHAR(100),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wDrinkToCashRate NUMERIC(18, 4),
		wLocationGrp VARCHAR(15),
		wCurTotExp_Org NUMERIC(18, 4),
		wCurTotExp_CardOrg NUMERIC(18, 4),
		wCurTotExpFxRate NUMERIC(12,6),
		wGlobalPoint_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InForeignCurr NUMERIC(18, 4),
		wGlobalPointFxRateToLocal NUMERIC(12,6),
		wCommissionCutoffHKD NUMERIC(18, 4),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wExpRemainFinal_Normal NUMERIC(18, 4),
		wExpRemainFinal_Card NUMERIC(18, 4),
		wCustomerRid BIGINT
		)

	CREATE TABLE #sSettleTranData (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wSettleTranNo VARCHAR(14),
		wYearMth VARCHAR(6),
		wDate DATETIME,
		wCurDateTime DATETIME,
		wShift VARCHAR(1),
		wSettleType VARCHAR(1),
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3),
		wC_Roll NUMERIC(18, 4),
		wC_Comm NUMERIC(18, 4),
		wC_Drink NUMERIC(18, 4),
		wS_Roll NUMERIC(18, 4),
		wS_Comm NUMERIC(18, 4),
		wS_Drink NUMERIC(18, 4),
		wI_Roll NUMERIC(18, 4),
		wI_Comm NUMERIC(18, 4),
		wI_Drink NUMERIC(18, 4),
		wCI_Roll NUMERIC(18, 4),
		wCI_Comm NUMERIC(18, 4),
		wCI_Drink NUMERIC(18, 4),
		wBFDrink NUMERIC(18, 4),
		wBFDrinkDeduct NUMERIC(18, 4),
		wBFExp NUMERIC(18, 4),
		wBFExpDeduct NUMERIC(18, 4),
		wPenalty NUMERIC(18, 4),
		wPenaltyDeduct NUMERIC(18, 4),
		wCurTotComm NUMERIC(18, 4),
		wCurTotDrink NUMERIC(18, 4),
		wCurTotExp NUMERIC(18, 4),
		wCurTotExp_Card NUMERIC(18, 4),
		wDrinkToNextMonth NUMERIC(18, 4),
		wDrinkToCash NUMERIC(18, 4),
		wDrinkRemain NUMERIC(18, 4),
		wExpRemain NUMERIC(18, 4),
		wCommission NUMERIC(18, 4),
		wCommissionCutoff NUMERIC(18, 4),
		wStatus VARCHAR(2),
		wPaidCompNo INT,
		--wPaidCageCodeIn VARCHAR(14),
		wPaidDate DATETIME,
		wPaidShift VARCHAR(1),
		wPaidBy BIGINT,
		wPaidDt DATETIME,
		wUpdBy BIGINT,
		wUpdDt DATETIME,
		wSettleLineGrp NVARCHAR(10),
		wCurTotDrinkRemain NUMERIC(18, 4),
		wRecBy NVARCHAR(100),
		wRemark NVARCHAR(500),
		wRemarkCancel NVARCHAR(500),
		wDrinkToCashRate NUMERIC(18, 4),
		wLocationGrp VARCHAR(15),
		wCurTotExp_Org NUMERIC(18, 4),
		wCurTotExp_CardOrg NUMERIC(18, 4),
		wCurTotExpFxRate NUMERIC(12,6),
		wGlobalPoint_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InForeignCurr NUMERIC(18, 4),
		wGlobalPointFxRateToLocal NUMERIC(12,6),
		wCommissionCutoffHKD NUMERIC(18, 4),
		wCentralUpdBy BIGINT,
		wAuthBy BIGINT,
		wIVRAuthBy VARCHAR(14),
		wIVRAuthDt DATETIME2(7),
		wExpRemainFinal_Normal NUMERIC(18, 4),
		wExpRemainFinal_Card NUMERIC(18, 4),
		wCustomerRid BIGINT
		)

	CREATE TABLE #sSettleTranDtlSum (
		wAgentCodeIn VARCHAR(14),
		wYearMth VARCHAR(6),
		wSettleTranNo VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wLocationGrp_SalaryOut VARCHAR(15),
		wCurrCode VARCHAR(3),
		wComm NUMERIC(18, 4),
		wStatus VARCHAR(3)
		)

	--- Get Original data  -------------------------------------
	IF (@pIsTryRun = 'N')
	BEGIN
		IF (@pYearMth = '')
		BEGIN
			SELECT @pYearMth = max(s.wYear + s.wMonth)
			FROM eCompShift cs
			INNER JOIN mSettlePeriod s
				ON s.wCompNo = cs.wCompNo AND s.wCageCodeIn = cs.wCageCodeIn
					AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
			WHERE wComplete = 0

			--SELECT @pYearMth
			IF (@pUserLineGrp = '')
			BEGIN
				SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
				FROM mCompanyLineGrp mclg
				WHERE mclg.wLineGrp = @pUserLineGrp
					AND mclg.wEffectYearMth <= @pYearMth
					AND (
						mclg.wExpireYearMth = ''
						OR mclg.wExpireYearMth >= @pYearMth
						)
					--SELECT @sSettleExcludeLineGrp
			END

			;WITH cteAllSettleTran AS (
			    SELECT RowID,
				    wCompNo,
				    wCageCodeIn,
				    wSettleTranNo,
				    wYearMth,
				    wDate,
				    wCurDateTime,
				    wShift,
				    wSettleType,
				    wAgentCodeIn,
				    wCurrCode,
				    wC_Roll,
				    wC_Comm,
				    wC_Drink,
				    wS_Roll,
				    wS_Comm,
				    wS_Drink,
				    wI_Roll,
				    wI_Comm,
				    wI_Drink,
				    wCI_Roll,
				    wCI_Comm,
				    wCI_Drink,
				    wBFDrink,
				    wBFDrinkDeduct,
				    wBFExp,
				    wBFExpDeduct,
				    wPenalty,
				    wPenaltyDeduct,
				    wCurTotComm,
				    wCurTotDrink,
				    wCurTotExp,
				    wCurTotExp_Card,
				    wDrinkToNextMonth,
				    wDrinkToCash,
				    wDrinkRemain,
				    wExpRemain,
				    wCommission,
				    wCommissionCutoff,
				    wStatus,
				    wPaidCompNo,
				    --wPaidCageCodeIn,
				    wPaidDate,
				    wPaidShift,
				    wPaidBy,
				    wPaidDt,
				    wUpdBy,
				    wUpdDt,
				    wSettleLineGrp,
				    wCurTotDrinkRemain,
				    wRecBy,
				    wRemark,
				    wRemarkCancel,
				    wDrinkToCashRate,
				    wLocationGrp,
				    wCurTotExp_Org,
				    wCurTotExp_CardOrg,
				    wCurTotExpFxRate,
				    wGlobalPoint_InHKD,
				    wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr,
				    wGlobalPointFxRateToLocal,
				    wCommissionCutoffHKD,
				    wCentralUpdBy,
				    wAuthBy,
				    wIVRAuthBy,
				    wIVRAuthDt,
				    wExpRemainFinal_Normal,
				    wExpRemainFinal_Card FROM dbo.eSettleTran AS est
			    UNION ALL
			    SELECT RowID,
				    wCompNo,
				    wCageCodeIn,
				    wSettleTranNo,
				    wYearMth,
				    wDate,
				    wCurDateTime,
				    wShift,
				    wSettleType,
				    wAgentCodeIn,
				    wCurrCode,
				    wC_Roll,
				    wC_Comm,
				    wC_Drink,
				    wS_Roll,
				    wS_Comm,
				    wS_Drink,
				    wI_Roll,
				    wI_Comm,
				    wI_Drink,
				    wCI_Roll,
				    wCI_Comm,
				    wCI_Drink,
				    wBFDrink,
				    wBFDrinkDeduct,
				    wBFExp,
				    wBFExpDeduct,
				    wPenalty,
				    wPenaltyDeduct,
				    wCurTotComm,
				    wCurTotDrink,
				    wCurTotExp,
				    wCurTotExp_Card,
				    wDrinkToNextMonth,
				    wDrinkToCash,
				    wDrinkRemain,
				    wExpRemain,
				    wCommission,
				    wCommissionCutoff,
				    wStatus,
				    wPaidCompNo,
				    --wPaidCageCodeIn,
				    wPaidDate,
				    wPaidShift,
				    wPaidBy,
				    wPaidDt,
				    wUpdBy,
				    wUpdDt,
				    wSettleLineGrp,
				    wCurTotDrinkRemain,
				    wRecBy,
				    wRemark,
				    wRemarkCancel,
				    wDrinkToCashRate,
				    wLocationGrp,
				    wCurTotExp_Org,
				    wCurTotExp_CardOrg,
				    wCurTotExpFxRate,
				    wGlobalPoint_InHKD,
				    wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr,
				    wGlobalPointFxRateToLocal,
				    wCommissionCutoffHKD,
				    wCentralUpdBy,
				    wAuthBy,
				    wIVRAuthBy,
				    wIVRAuthDt,
				    wExpRemainFinal_Normal,
				    wExpRemainFinal_Card FROM arch.vwSettleTran AS vst
			)
			INSERT INTO #sSettleTranOrgData (
				RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				wStatus,
				wPaidCompNo,
				--wPaidCageCodeIn,
				wPaidDate,
				wPaidShift,
				wPaidBy,
				wPaidDt,
				wUpdBy,
				wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				wRecBy,
				wRemark,
				wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				wCentralUpdBy,
				wAuthBy,
				wIVRAuthBy,
				wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card
				)
			--,
			--wCustomerRid
			SELECT est.RowID,
				est.wCompNo,
				est.wCageCodeIn,
				est.wSettleTranNo,
				est.wYearMth,
				est.wDate,
				est.wCurDateTime,
				est.wShift,
				est.wSettleType,
				est.wAgentCodeIn,
				est.wCurrCode,
				est.wC_Roll,
				est.wC_Comm,
				est.wC_Drink,
				est.wS_Roll,
				est.wS_Comm,
				est.wS_Drink,
				est.wI_Roll,
				est.wI_Comm,
				est.wI_Drink,
				est.wCI_Roll,
				est.wCI_Comm,
				est.wCI_Drink,
				est.wBFDrink,
				est.wBFDrinkDeduct,
				est.wBFExp,
				est.wBFExpDeduct,
				est.wPenalty,
				est.wPenaltyDeduct,
				est.wCurTotComm,
				est.wCurTotDrink,
				est.wCurTotExp,
				est.wCurTotExp_Card,
				est.wDrinkToNextMonth,
				est.wDrinkToCash,
				est.wDrinkRemain,
				est.wExpRemain,
				est.wCommission,
				est.wCommissionCutoff,
				est.wStatus,
				est.wPaidCompNo,
				--est.wPaidwCageCodeIn,
				est.wPaidDate,
				est.wPaidShift,
				est.wPaidBy,
				est.wPaidDt,
				est.wUpdBy,
				est.wUpdDt,
				est.wSettleLineGrp,
				est.wCurTotDrinkRemain,
				est.wRecBy,
				est.wRemark,
				est.wRemarkCancel,
				est.wDrinkToCashRate,
				est.wLocationGrp,
				est.wCurTotExp_Org,
				est.wCurTotExp_CardOrg,
				est.wCurTotExpFxRate,
				est.wGlobalPoint_InHKD,
				est.wGlobalPointUse_InHKD,
				est.wGlobalPointUse_InForeignCurr,
				est.wGlobalPointFxRateToLocal,
				est.wCommissionCutoffHKD,
				est.wCentralUpdBy,
				est.wAuthBy,
				est.wIVRAuthBy,
				est.wIVRAuthDt,
				est.wExpRemainFinal_Normal,
				est.wExpRemainFinal_Card
			--,
			--   est.wCustomerRid
			FROM cteAllSettleTran est
			LEFT JOIN mAgent a
				ON est.wAgentCodeIn = a.wAgentCodeIn
			WHERE est.wStatus <> 'X'
				--AND est.wGuid is null
				AND (
					(
						(
							est.wSettleLineGrp = @pUserLineGrp
							OR a.wViewGrp = @pUserLineGrp
							)
						AND @pUserLineGrp <> ''
						)
					OR (
						(
							@sSettleExcludeLineGrp NOT LIKE '%' + wSettleLineGrp + '%'
							OR wSettleLineGrp = ''
							)
						AND @pUserLineGrp = ''
						)
					)
				AND (
						(
							(
								est.wCommissionCutoffHKD IS NOT NULL
								OR est.wLocationGrp = @pLocationGrp
								)
							AND @pLocationGrp = 'mac01'
							)
						OR (
							(
								(
									est.wLocationGrp = @pLocationGrp
									AND (
										@pLocationGrp <> 'philip01'
										OR @pYearMth < '201506'
										)
									)
								OR (
									est.wLocationGrp = 'philip02'
									AND (
										@pLocationGrp = 'philip01'
										OR @pYearMth >= '201506'
										)
									)
								)
							AND @pLocationGrp <> 'mac01'
							)
						)


		END
		ELSE
		BEGIN
			IF (@pUserLineGrp = '')
			BEGIN
				SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
				FROM mCompanyLineGrp mclg
				WHERE mclg.wLineGrp = @pUserLineGrp
					AND mclg.wEffectYearMth <= @pYearMth
					AND (
						mclg.wExpireYearMth = ''
						OR mclg.wExpireYearMth >= @pYearMth
						)
					--SELECT @sSettleExcludeLineGrp
			END

			--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

			;WITH cteAllSettleTran AS (
			    SELECT RowID,
				    wCompNo,
				    wCageCodeIn,
				    wSettleTranNo,
				    wYearMth,
				    wDate,
				    wCurDateTime,
				    wShift,
				    wSettleType,
				    wAgentCodeIn,
				    wCurrCode,
				    wC_Roll,
				    wC_Comm,
				    wC_Drink,
				    wS_Roll,
				    wS_Comm,
				    wS_Drink,
				    wI_Roll,
				    wI_Comm,
				    wI_Drink,
				    wCI_Roll,
				    wCI_Comm,
				    wCI_Drink,
				    wBFDrink,
				    wBFDrinkDeduct,
				    wBFExp,
				    wBFExpDeduct,
				    wPenalty,
				    wPenaltyDeduct,
				    wCurTotComm,
				    wCurTotDrink,
				    wCurTotExp,
				    wCurTotExp_Card,
				    wDrinkToNextMonth,
				    wDrinkToCash,
				    wDrinkRemain,
				    wExpRemain,
				    wCommission,
				    wCommissionCutoff,
				    wStatus,
				    wPaidCompNo,
				    --wPaidCageCodeIn,
				    wPaidDate,
				    wPaidShift,
				    wPaidBy,
				    wPaidDt,
				    wUpdBy,
				    wUpdDt,
				    wSettleLineGrp,
				    wCurTotDrinkRemain,
				    wRecBy,
				    wRemark,
				    wRemarkCancel,
				    wDrinkToCashRate,
				    wLocationGrp,
				    wCurTotExp_Org,
				    wCurTotExp_CardOrg,
				    wCurTotExpFxRate,
				    wGlobalPoint_InHKD,
				    wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr,
				    wGlobalPointFxRateToLocal,
				    wCommissionCutoffHKD,
				    wCentralUpdBy,
				    wAuthBy,
				    wIVRAuthBy,
				    wIVRAuthDt,
				    wExpRemainFinal_Normal,
				    wExpRemainFinal_Card FROM dbo.eSettleTran AS est
			    UNION ALL
			    SELECT RowID,
				    wCompNo,
				    wCageCodeIn,
				    wSettleTranNo,
				    wYearMth,
				    wDate,
				    wCurDateTime,
				    wShift,
				    wSettleType,
				    wAgentCodeIn,
				    wCurrCode,
				    wC_Roll,
				    wC_Comm,
				    wC_Drink,
				    wS_Roll,
				    wS_Comm,
				    wS_Drink,
				    wI_Roll,
				    wI_Comm,
				    wI_Drink,
				    wCI_Roll,
				    wCI_Comm,
				    wCI_Drink,
				    wBFDrink,
				    wBFDrinkDeduct,
				    wBFExp,
				    wBFExpDeduct,
				    wPenalty,
				    wPenaltyDeduct,
				    wCurTotComm,
				    wCurTotDrink,
				    wCurTotExp,
				    wCurTotExp_Card,
				    wDrinkToNextMonth,
				    wDrinkToCash,
				    wDrinkRemain,
				    wExpRemain,
				    wCommission,
				    wCommissionCutoff,
				    wStatus,
				    wPaidCompNo,
				    --wPaidCageCodeIn,
				    wPaidDate,
				    wPaidShift,
				    wPaidBy,
				    wPaidDt,
				    wUpdBy,
				    wUpdDt,
				    wSettleLineGrp,
				    wCurTotDrinkRemain,
				    wRecBy,
				    wRemark,
				    wRemarkCancel,
				    wDrinkToCashRate,
				    wLocationGrp,
				    wCurTotExp_Org,
				    wCurTotExp_CardOrg,
				    wCurTotExpFxRate,
				    wGlobalPoint_InHKD,
				    wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr,
				    wGlobalPointFxRateToLocal,
				    wCommissionCutoffHKD,
				    wCentralUpdBy,
				    wAuthBy,
				    wIVRAuthBy,
				    wIVRAuthDt,
				    wExpRemainFinal_Normal,
				    wExpRemainFinal_Card FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
			)
			INSERT INTO #sSettleTranOrgData (
				RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				wStatus,
				wPaidCompNo,
				--wPaidCageCodeIn,
				wPaidDate,
				wPaidShift,
				wPaidBy,
				wPaidDt,
				wUpdBy,
				wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				wRecBy,
				wRemark,
				wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				wCentralUpdBy,
				wAuthBy,
				wIVRAuthBy,
				wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card
				)
			--,
			--wCustomerRid
			SELECT est.RowID,
				est.wCompNo,
				est.wCageCodeIn,
				est.wSettleTranNo,
				est.wYearMth,
				est.wDate,
				est.wCurDateTime,
				est.wShift,
				est.wSettleType,
				est.wAgentCodeIn,
				est.wCurrCode,
				est.wC_Roll,
				est.wC_Comm,
				est.wC_Drink,
				est.wS_Roll,
				est.wS_Comm,
				est.wS_Drink,
				est.wI_Roll,
				est.wI_Comm,
				est.wI_Drink,
				est.wCI_Roll,
				est.wCI_Comm,
				est.wCI_Drink,
				est.wBFDrink,
				est.wBFDrinkDeduct,
				est.wBFExp,
				est.wBFExpDeduct,
				est.wPenalty,
				est.wPenaltyDeduct,
				est.wCurTotComm,
				est.wCurTotDrink,
				est.wCurTotExp,
				est.wCurTotExp_Card,
				est.wDrinkToNextMonth,
				est.wDrinkToCash,
				est.wDrinkRemain,
				est.wExpRemain,
				est.wCommission,
				est.wCommissionCutoff,
				est.wStatus,
				est.wPaidCompNo,
				--est.wPaidCageCodeIn,
				est.wPaidDate,
				est.wPaidShift,
				est.wPaidBy,
				est.wPaidDt,
				est.wUpdBy,
				est.wUpdDt,
				est.wSettleLineGrp,
				est.wCurTotDrinkRemain,
				est.wRecBy,
				est.wRemark,
				est.wRemarkCancel,
				est.wDrinkToCashRate,
				est.wLocationGrp,
				est.wCurTotExp_Org,
				est.wCurTotExp_CardOrg,
				est.wCurTotExpFxRate,
				est.wGlobalPoint_InHKD,
				est.wGlobalPointUse_InHKD,
				est.wGlobalPointUse_InForeignCurr,
				est.wGlobalPointFxRateToLocal,
				est.wCommissionCutoffHKD,
				est.wCentralUpdBy,
				est.wAuthBy,
				est.wIVRAuthBy,
				est.wIVRAuthDt,
				est.wExpRemainFinal_Normal,
				est.wExpRemainFinal_Card
			--,
			--   est.wCustomerRid
			FROM cteAllSettleTran est
			LEFT JOIN mAgent a
				ON est.wAgentCodeIn = a.wAgentCodeIn
			WHERE est.wStatus <> 'X'
				--AND est.wGuid is null
				AND est.wYearMth = @pYearMth
				AND (
					(
						(
							est.wSettleLineGrp = @pUserLineGrp
							OR a.wViewGrp = @pUserLineGrp
							)
						AND @pUserLineGrp <> ''
						)
					OR (
						(
							@sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
							OR wSettleLineGrp = ''
							)
						AND @pUserLineGrp = ''
						)
					)
				AND (
						(
							(
								est.wCommissionCutoffHKD IS NOT NULL
								OR est.wLocationGrp = @pLocationGrp
								)
							AND @pLocationGrp = 'mac01'
							)
						OR (
							(
								(
									est.wLocationGrp = @pLocationGrp
									AND (
										@pLocationGrp <> 'philip01'
										OR @pYearMth < '201506'
										)
									)
								OR (
									est.wLocationGrp = 'philip02'
									AND (
										@pLocationGrp = 'philip01'
										OR @pYearMth >= '201506'
										)
									)
								)
							AND @pLocationGrp <> 'mac01'
							)
						)
		END
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
		IF (@pYearMth = '')
		BEGIN
			SELECT @pYearMth = max(s.wYear + s.wMonth)
			FROM eCompShift cs
			INNER JOIN mSettlePeriod s
				ON s.wCompNo = cs.wCompNo AND s.wCageCodeIn = cs.wCageCodeIn
					AND cs.wDate BETWEEN s.wStartDate AND s.wEndDate
			WHERE wComplete = 0

			--SELECT @pYearMth
			IF (@pUserLineGrp = '')
			BEGIN
				SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
				FROM mCompanyLineGrp mclg
				WHERE mclg.wLineGrp = @pUserLineGrp
					AND mclg.wEffectYearMth <= @pYearMth
					AND (
						mclg.wExpireYearMth = ''
						OR mclg.wExpireYearMth >= @pYearMth
						)
					--SELECT @sSettleExcludeLineGrp
			END

			;WITH cteAllSettleTran_TryRun AS (
				SELECT
				    RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
				    wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
				    wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission,
				    wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark,
				    wRemarkCancel, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wExpRemainFinal_Normal,
				    wExpRemainFinal_Card
				FROM dbo.eSettleTran_TryRun AS esttr
				UNION ALL
				SELECT
				    RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
				    wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
				    wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission,
				    wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark,
				    wRemarkCancel, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wExpRemainFinal_Normal,
				    wExpRemainFinal_Card
				FROM arch.vwSettleTran_TryRun AS vsttr
			)
			INSERT INTO #sSettleTranOrgData (
				RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				wStatus,
				wPaidCompNo,
				wPaidDate,
				wPaidShift,
				wPaidBy,
				wPaidDt,
				wUpdBy,
				wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				wRecBy,
				wRemark,
				wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				wCentralUpdBy,
				wAuthBy,
				wIVRAuthBy,
				wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card
				)
			--,
			--wCustomerRid
			SELECT est.RowID,
				est.wCompNo,
				est.wCageCodeIn,
				est.wSettleTranNo,
				est.wYearMth,
				est.wDate,
				est.wCurDateTime,
				est.wShift,
				est.wSettleType,
				est.wAgentCodeIn,
				est.wCurrCode,
				est.wC_Roll,
				est.wC_Comm,
				est.wC_Drink,
				est.wS_Roll,
				est.wS_Comm,
				est.wS_Drink,
				est.wI_Roll,
				est.wI_Comm,
				est.wI_Drink,
				est.wCI_Roll,
				est.wCI_Comm,
				est.wCI_Drink,
				est.wBFDrink,
				est.wBFDrinkDeduct,
				est.wBFExp,
				est.wBFExpDeduct,
				est.wPenalty,
				est.wPenaltyDeduct,
				est.wCurTotComm,
				est.wCurTotDrink,
				est.wCurTotExp,
				est.wCurTotExp_Card,
				est.wDrinkToNextMonth,
				est.wDrinkToCash,
				est.wDrinkRemain,
				est.wExpRemain,
				est.wCommission,
				est.wCommissionCutoff,
				est.wStatus,
				est.wPaidCompNo,
				est.wPaidDate,
				est.wPaidShift,
				est.wPaidBy,
				est.wPaidDt,
				est.wUpdBy,
				est.wUpdDt,
				est.wSettleLineGrp,
				est.wCurTotDrinkRemain,
				est.wRecBy,
				est.wRemark,
				est.wRemarkCancel,
				est.wDrinkToCashRate,
				est.wLocationGrp,
				est.wCurTotExp_Org,
				est.wCurTotExp_CardOrg,
				est.wCurTotExpFxRate,
				est.wGlobalPoint_InHKD,
				est.wGlobalPointUse_InHKD,
				est.wGlobalPointUse_InForeignCurr,
				est.wGlobalPointFxRateToLocal,
				est.wCommissionCutoffHKD,
				est.wCentralUpdBy,
				est.wAuthBy,
				est.wIVRAuthBy,
				est.wIVRAuthDt,
				est.wExpRemainFinal_Normal,
				est.wExpRemainFinal_Card
			--,
			--   est.wCustomerRid
			FROM cteAllSettleTran_TryRun est
			LEFT JOIN mAgent a
				ON est.wAgentCodeIn = a.wAgentCodeIn
			WHERE est.wStatus <> 'X'
				--AND est.wGuid is null
				AND (
					(
						(
							est.wSettleLineGrp = @pUserLineGrp
							OR a.wViewGrp = @pUserLineGrp
							)
						AND @pUserLineGrp <> ''
						)
					OR (
						(
							@sSettleExcludeLineGrp NOT LIKE '%' + wSettleLineGrp + '%'
							OR wSettleLineGrp = ''
							)
						AND @pUserLineGrp = ''
						)
					)
				AND (
						(
							(
								est.wCommissionCutoffHKD IS NOT NULL
								OR est.wLocationGrp = @pLocationGrp
								)
							AND @pLocationGrp = 'mac01'
							)
						OR (
							(
								(
									est.wLocationGrp = @pLocationGrp
									AND (
										@pLocationGrp <> 'philip01'
										OR @pYearMth < '201506'
										)
									)
								OR (
									est.wLocationGrp = 'philip02'
									AND (
										@pLocationGrp = 'philip01'
										OR @pYearMth >= '201506'
										)
									)
								)
							AND @pLocationGrp <> 'mac01'
							)
						)
		END
		ELSE
		BEGIN
			IF (@pUserLineGrp = '')
			BEGIN
				SELECT TOP 1 @sSettleExcludeLineGrp = mclg.wSettleExcludeLineGrp
				FROM mCompanyLineGrp mclg
				WHERE mclg.wLineGrp = @pUserLineGrp
					AND mclg.wEffectYearMth <= @pYearMth
					AND (
						mclg.wExpireYearMth = ''
						OR mclg.wExpireYearMth >= @pYearMth
						)
					--SELECT @sSettleExcludeLineGrp
			END

			--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

			;WITH cteAllSettleTran_TryRun AS (
				SELECT
				    RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
				    wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
				    wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission,
				    wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark,
				    wRemarkCancel, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wExpRemainFinal_Normal,
				    wExpRemainFinal_Card
				FROM dbo.eSettleTran_TryRun AS esttr
				UNION ALL
				SELECT
				    RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
				    wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
				    wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wCommission,
				    wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark,
				    wRemarkCancel, wDrinkToCashRate, wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD,
				    wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wExpRemainFinal_Normal,
				    wExpRemainFinal_Card
				FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArcheSettleTran_TryRun = 'Y'
			)
			INSERT INTO #sSettleTranOrgData (
				RowID,
				wCompNo,
				wCageCodeIn,
				wSettleTranNo,
				wYearMth,
				wDate,
				wCurDateTime,
				wShift,
				wSettleType,
				wAgentCodeIn,
				wCurrCode,
				wC_Roll,
				wC_Comm,
				wC_Drink,
				wS_Roll,
				wS_Comm,
				wS_Drink,
				wI_Roll,
				wI_Comm,
				wI_Drink,
				wCI_Roll,
				wCI_Comm,
				wCI_Drink,
				wBFDrink,
				wBFDrinkDeduct,
				wBFExp,
				wBFExpDeduct,
				wPenalty,
				wPenaltyDeduct,
				wCurTotComm,
				wCurTotDrink,
				wCurTotExp,
				wCurTotExp_Card,
				wDrinkToNextMonth,
				wDrinkToCash,
				wDrinkRemain,
				wExpRemain,
				wCommission,
				wCommissionCutoff,
				wStatus,
				wPaidCompNo,
				wPaidDate,
				wPaidShift,
				wPaidBy,
				wPaidDt,
				wUpdBy,
				wUpdDt,
				wSettleLineGrp,
				wCurTotDrinkRemain,
				wRecBy,
				wRemark,
				wRemarkCancel,
				wDrinkToCashRate,
				wLocationGrp,
				wCurTotExp_Org,
				wCurTotExp_CardOrg,
				wCurTotExpFxRate,
				wGlobalPoint_InHKD,
				wGlobalPointUse_InHKD,
				wGlobalPointUse_InForeignCurr,
				wGlobalPointFxRateToLocal,
				wCommissionCutoffHKD,
				wCentralUpdBy,
				wAuthBy,
				wIVRAuthBy,
				wIVRAuthDt,
				wExpRemainFinal_Normal,
				wExpRemainFinal_Card
				)
			--,
			--wCustomerRid
			SELECT est.RowID,
				est.wCompNo,
				est.wCageCodeIn,
				est.wSettleTranNo,
				est.wYearMth,
				est.wDate,
				est.wCurDateTime,
				est.wShift,
				est.wSettleType,
				est.wAgentCodeIn,
				est.wCurrCode,
				est.wC_Roll,
				est.wC_Comm,
				est.wC_Drink,
				est.wS_Roll,
				est.wS_Comm,
				est.wS_Drink,
				est.wI_Roll,
				est.wI_Comm,
				est.wI_Drink,
				est.wCI_Roll,
				est.wCI_Comm,
				est.wCI_Drink,
				est.wBFDrink,
				est.wBFDrinkDeduct,
				est.wBFExp,
				est.wBFExpDeduct,
				est.wPenalty,
				est.wPenaltyDeduct,
				est.wCurTotComm,
				est.wCurTotDrink,
				est.wCurTotExp,
				est.wCurTotExp_Card,
				est.wDrinkToNextMonth,
				est.wDrinkToCash,
				est.wDrinkRemain,
				est.wExpRemain,
				est.wCommission,
				est.wCommissionCutoff,
				est.wStatus,
				est.wPaidCompNo,
				est.wPaidDate,
				est.wPaidShift,
				est.wPaidBy,
				est.wPaidDt,
				est.wUpdBy,
				est.wUpdDt,
				est.wSettleLineGrp,
				est.wCurTotDrinkRemain,
				est.wRecBy,
				est.wRemark,
				est.wRemarkCancel,
				est.wDrinkToCashRate,
				est.wLocationGrp,
				est.wCurTotExp_Org,
				est.wCurTotExp_CardOrg,
				est.wCurTotExpFxRate,
				est.wGlobalPoint_InHKD,
				est.wGlobalPointUse_InHKD,
				est.wGlobalPointUse_InForeignCurr,
				est.wGlobalPointFxRateToLocal,
				est.wCommissionCutoffHKD,
				est.wCentralUpdBy,
				est.wAuthBy,
				est.wIVRAuthBy,
				est.wIVRAuthDt,
				est.wExpRemainFinal_Normal,
				est.wExpRemainFinal_Card
			--,
			--   est.wCustomerRid
			FROM cteAllSettleTran_TryRun est
			LEFT JOIN mAgent a
				ON est.wAgentCodeIn = a.wAgentCodeIn
			WHERE est.wStatus <> 'X'
				--AND est.wGuid is null
				AND est.wYearMth = @pYearMth
				AND (
					(
						(
							est.wSettleLineGrp = @pUserLineGrp
							OR a.wViewGrp = @pUserLineGrp
							)
						AND @pUserLineGrp <> ''
						)
					OR (
						(
							@sSettleExcludeLineGrp NOT LIKE '%' + est.wSettleLineGrp + '%'
							OR wSettleLineGrp = ''
							)
						AND @pUserLineGrp = ''
						)
					)
				AND (
						(
							(
								est.wCommissionCutoffHKD IS NOT NULL
								OR est.wLocationGrp = @pLocationGrp
								)
							AND @pLocationGrp = 'mac01'
							)
						OR (
							(
								(
									est.wLocationGrp = @pLocationGrp
									AND (
										@pLocationGrp <> 'philip01'
										OR @pYearMth < '201506'
										)
									)
								OR (
									est.wLocationGrp = 'philip02'
									AND (
										@pLocationGrp = 'philip01'
										OR @pYearMth >= '201506'
										)
									)
								)
							AND @pLocationGrp <> 'mac01'
							)
						)
		END;
	END;

	--SELECT stod.*
	--FROM #sSettleTranOrgData stod
	--WITH cteSettleTranData
	--AS (
	INSERT INTO #sSettleTranData (
		RowID,
		wCompNo,
		wCageCodeIn,
		wSettleTranNo,
		wYearMth,
		wDate,
		wCurDateTime,
		wShift,
		wSettleType,
		wAgentCodeIn,
		wCurrCode,
		wC_Roll,
		wC_Comm,
		wC_Drink,
		wS_Roll,
		wS_Comm,
		wS_Drink,
		wI_Roll,
		wI_Comm,
		wI_Drink,
		wCI_Roll,
		wCI_Comm,
		wCI_Drink,
		wBFDrink,
		wBFDrinkDeduct,
		wBFExp,
		wBFExpDeduct,
		wPenalty,
		wPenaltyDeduct,
		wCurTotComm,
		wCurTotDrink,
		wCurTotExp,
		wCurTotExp_Card,
		wDrinkToNextMonth,
		wDrinkToCash,
		wDrinkRemain,
		wExpRemain,
		wCommission,
		wCommissionCutoff,
		wStatus,
		wPaidCompNo,
		wPaidDate,
		wPaidShift,
		wPaidBy,
		wPaidDt,
		wUpdBy,
		wUpdDt,
		wSettleLineGrp,
		wCurTotDrinkRemain,
		wRecBy,
		wRemark,
		wRemarkCancel,
		wDrinkToCashRate,
		wLocationGrp,
		wCurTotExp_Org,
		wCurTotExp_CardOrg,
		wCurTotExpFxRate,
		wGlobalPoint_InHKD,
		wGlobalPointUse_InHKD,
		wGlobalPointUse_InForeignCurr,
		wGlobalPointFxRateToLocal,
		wCommissionCutoffHKD,
		wCentralUpdBy,
		wAuthBy,
		wIVRAuthBy,
		wIVRAuthDt,
		wExpRemainFinal_Normal,
		wExpRemainFinal_Card
		)
	SELECT stod.RowID,
		stod.wCompNo,
		stod.wCageCodeIn,
		stod.wSettleTranNo,
		stod.wYearMth,
		stod.wDate,
		stod.wCurDateTime,
		stod.wShift,
		stod.wSettleType,
		stod.wAgentCodeIn,
		stod.wCurrCode,
		stod.wC_Roll,
		stod.wC_Comm,
		stod.wC_Drink,
		stod.wS_Roll,
		stod.wS_Comm,
		stod.wS_Drink,
		stod.wI_Roll,
		stod.wI_Comm,
		stod.wI_Drink,
		stod.wCI_Roll,
		stod.wCI_Comm,
		stod.wCI_Drink,
		stod.wBFDrink,
		stod.wBFDrinkDeduct,
		stod.wBFExp,
		stod.wBFExpDeduct,
		stod.wPenalty,
		stod.wPenaltyDeduct,
		stod.wCurTotComm,
		stod.wCurTotDrink,
		stod.wCurTotExp,
		stod.wCurTotExp_Card,
		stod.wDrinkToNextMonth,
		stod.wDrinkToCash,
		stod.wDrinkRemain,
		stod.wExpRemain,
		stod.wCommission,
		stod.wCommissionCutoff,
		stod.wStatus,
		stod.wPaidCompNo,
		stod.wPaidDate,
		stod.wPaidShift,
		stod.wPaidBy,
		stod.wPaidDt,
		stod.wUpdBy,
		stod.wUpdDt,
		stod.wSettleLineGrp,
		stod.wCurTotDrinkRemain,
		stod.wRecBy,
		stod.wRemark,
		stod.wRemarkCancel,
		stod.wDrinkToCashRate,
		stod.wLocationGrp,
		stod.wCurTotExp_Org,
		stod.wCurTotExp_CardOrg,
		stod.wCurTotExpFxRate,
		stod.wGlobalPoint_InHKD,
		stod.wGlobalPointUse_InHKD,
		stod.wGlobalPointUse_InForeignCurr,
		stod.wGlobalPointFxRateToLocal,
		stod.wCommissionCutoffHKD,
		stod.wCentralUpdBy,
		stod.wAuthBy,
		stod.wIVRAuthBy,
		stod.wIVRAuthDt,
		stod.wExpRemainFinal_Normal,
		stod.wExpRemainFinal_Card
	FROM #sSettleTranOrgData stod
	LEFT JOIN dbo.mAgent ma
		ON stod.wAgentCodeIn = ma.wAgentCodeIn
			AND ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
	WHERE (
			stod.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			ma.wCName = @pAgentCName
			OR @pAgentCName = ''
			)
		AND (
			stod.wPaidCompNo = @pPaidCompNo
			OR @pPaidCompNo = 0
			)
		AND (
			stod.wPaidDate >= @pPaidDateFrom
			OR @pPaidDateFrom IS NULL
			)
		AND (
			stod.wPaidDate <= @pPaidDateTo
			OR @pPaidDateTo IS NULL
			)
		AND (
			stod.wStatus = @pStatus
			OR @pStatus = ''
			)
		AND (
			(
				(
					@pShowType = 'BFExp'
					AND wCommissionCutoff < 0
					)
				OR (
					@pShowType = 'NoComm'
					AND wCommissionCutoff = 0
					)
				OR (
					@pShowType = 'HaveComm'
					AND wCommissionCutoff > 0
					)
				)
			OR @pShowType = ''
			)

	--)
	--SELECT * FROM cteSettleTranData
	--/*
	IF (@pIsTryRun = 'N')
	BEGIN
		;WITH cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wSettleTranNo, wAgentCodeIn, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wSettleTranNo, wAgentCodeIn, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
		INSERT INTO #sSettleTranDtlSum (
			wAgentCodeIn,
			wYearMth,
			wSettleTranNo,
			wLocationGrp,
			wLocationGrp_SalaryOut,
			wCurrCode,
			wComm,
			wStatus
			)
		SELECT est.wAgentCodeIn,
			est.wYearMth,
			est.wSettleTranNo,
			est.wLocationGrp,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END) AS wLocationGrp_SalaryOut,
			estdstr.wSettleCurrCode AS wCurrCode,
			sum(estdstr.wComm) AS wcomm,
			est.wStatus
		FROM cteAllSettleTranDtlSum estdstr
		INNER JOIN #sSettleTranData est
			ON est.wSettleTranNo = estdstr.wSettleTranNo
				AND est.wAgentCodeIn = estdstr.wAgentCodeIn
				AND wStatus <> 'X'	
		WHERE estdstr.wtrantype = 'H_Paid'
			--AND estdstr.wGuid is null
		GROUP BY est.wAgentCodeIn,
			est.wYearMth,
			est.wSettleTranNo,
			est.wLocationGrp,
			estdstr.wSettleCurrCode,
			est.wStatus,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END)
		ORDER BY est.wAgentCodeIn,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END),
			estdstr.wSettleCurrCode,
			est.wStatus
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wSettleTranNo, wAgentCodeIn, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wSettleTranNo, wAgentCodeIn, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		)
		INSERT INTO #sSettleTranDtlSum (
			wAgentCodeIn,
			wYearMth,
			wSettleTranNo,
			wLocationGrp,
			wLocationGrp_SalaryOut,
			wCurrCode,
			wComm,
			wStatus
			)
		SELECT est.wAgentCodeIn,
			est.wYearMth,
			est.wSettleTranNo,
			est.wLocationGrp,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END) AS wLocationGrp_SalaryOut,
			estdstr.wSettleCurrCode AS wCurrCode,
			sum(estdstr.wComm) AS wcomm,
			est.wStatus
		FROM cteAllSettleTranDtlSum_TryRun estdstr
		INNER JOIN #sSettleTranData est
			ON est.wSettleTranNo = estdstr.wSettleTranNo
				AND est.wAgentCodeIn = estdstr.wAgentCodeIn
				AND wStatus <> 'X'
		WHERE estdstr.wtrantype = 'H_Paid'
			--AND estdstr.wGuid is null
		GROUP BY est.wAgentCodeIn,
			est.wYearMth,
			est.wSettleTranNo,
			est.wLocationGrp,
			estdstr.wSettleCurrCode,
			est.wStatus,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END)
		ORDER BY est.wAgentCodeIn,
			(CASE WHEN isnull(est.wCommissionCutoffHKD, 0) <> 0 THEN 'mac01' ELSE est.wLocationGrp END),
			estdstr.wSettleCurrCode,
			est.wStatus
	END

	--/*
	-----------------------------------------------------------
	SELECT 
		stds.wLocationGrp,
		ml2.wTitle AS wLocationName,
		wLocationGrp_SalaryOut,
		ml.wTitle AS wLocationName_SalaryOut,
		stds.wCurrCode,
		mc.wCName AS wCurrCodeCName,
		wStatus,
		sum(wComm) AS wPaidComm
	FROM #sSettleTranDtlSum stds
	LEFT JOIN dbo.mCurrency mc
		ON mc.wCurrCode = stds.wCurrCode
	LEFT JOIN (
		SELECT mc.wLocation,
			mc.wLocationGrp
		FROM dbo.mCompany mc
		GROUP BY mc.wLocation,
			mc.wLocationGrp
		) mcomp
		ON mcomp.wLocationGrp = stds.wLocationGrp_SalaryOut
	LEFT JOIN mLookup ml
		ON mcomp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	LEFT JOIN (
		SELECT mc.wLocation,
			mc.wLocationGrp
		FROM dbo.mCompany mc
		GROUP BY mc.wLocation,
			mc.wLocationGrp
		) mcomp2
		ON mcomp2.wLocationGrp = stds.wLocationGrp
	LEFT JOIN mLookup ml2
		ON mcomp2.wLocation = ml2.wCode
			AND ml2.wType = 'COUNTRY'
	GROUP BY 
		stds.wLocationGrp,
		ml2.wTitle,
		wLocationGrp_SalaryOut,
		ml.wTitle,
		stds.wCurrCode,
		mc.wCName,
		wStatus

	--*/
	--- Get Original data  -------------------------------------
	IF OBJECT_ID('tempdb..#sSettleTranOrgData') IS NOT NULL
		DROP TABLE #sSettleTranOrgData

	IF OBJECT_ID('tempdb..#sSettleTranData') IS NOT NULL
		DROP TABLE #sSettleTranData

	IF OBJECT_ID('tempdb..#sSettleTranDtlSum') IS NOT NULL
		DROP TABLE #sSettleTranDtlSum
END
GO
