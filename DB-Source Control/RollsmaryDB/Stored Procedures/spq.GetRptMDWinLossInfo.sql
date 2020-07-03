SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
exec [spq].[GetRptMDWinLossInfo] '1000010180' , 'N'
exec [spq].[GetRptMDWinLossInfo_bak] '1000010180' , 'N'
*/
CREATE PROCEDURE [spq].[GetRptMDWinLossInfo]
(
	
	/* Also it be called by SUN API GetAgentMDWinLoss */
	@pAgentCodeIn varchar(14),
	@pShowSubLevel VARCHAR(1)	
)
AS
BEGIN
	/*
	DECLARE @RESULT TABLE 
	(
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Old VARCHAR(50),
		wCName VARCHAR(50),
		wProvince VARCHAR(50),
		wAgentType VARCHAR(50),
		wTeamFollow VARCHAR(50),
		wCreateDate DATE,
		wBirthDate DATE,
		wAge	INT,
		wPlaceOfIssue Nvarchar(30),
		wBAmount DECIMAL(18,4),
		wCredit_SUM DECIMAL(18,4),
		wCapitalAmt DECIMAL(18,4),
		wMthInterestAmt DECIMAL(18,4),
		wFreezeAmt DECIMAL(18,4),
		wIOUPenalty DECIMAL(18,4),
		wOutstanding_SUM DECIMAL(18,4),
		wOutstanding_M DECIMAL(18,4),
		wOutstanding_F DECIMAL(18,4),
		wOutstanding_Y DECIMAL(18,4),
		wOutstanding_SUM_N DECIMAL(18,4),
		wOutstanding_M_N DECIMAL(18,4),
		wOutstanding_F_N DECIMAL(18,4),
		wOutstanding_Y_N DECIMAL(18,4),
		wULOutstanding_SUM DECIMAL(18,4),
		wULOutstanding_M DECIMAL(18,4),
		wULOutstanding_F DECIMAL(18,4),
		wULOutstanding_Y DECIMAL(18,4),
		wULOutstanding_SUM_N DECIMAL(18,4),
		wULOutstanding_M_N DECIMAL(18,4),
		wULOutstanding_F_N DECIMAL(18,4),
		wULOutstanding_Y_N DECIMAL(18,4),
		wBackDate DATE,
		wSolution VARCHAR(1000),
		wMDBossCodeIn VARCHAR(14),
		wMDBossName VARCHAR(50),
        wIOUContractNo NVARCHAR(50)
	)
	Select * from @RESULT;
    RETURN;
	*/
	SET NOCOUNT ON;
	CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCreditAmt NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_MTH NUMERIC(18,4)
		,wOutstanding_MASTER NUMERIC(18,4)
		,wOutstanding_CREDIT NUMERIC(18,4)
		,wOutstanding_IOU NUMERIC(18,4)
		,wOutstanding_CIO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)
		,wOutstanding_POKER NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_MTH_N NUMERIC(18,4)
		,wOutstanding_MASTER_N NUMERIC(18,4)
		,wOutstanding_CREDIT_N NUMERIC(18,4)
		,wOutstanding_IOU_N NUMERIC(18,4)
		,wOutstanding_CIO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)
		,wOutstanding_POKER_N NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_MTH_OD NUMERIC(18,4)
		,wOutstanding_MASTER_OD NUMERIC(18,4)
		,wOutstanding_CREDIT_OD NUMERIC(18,4)
		,wOutstanding_IOU_OD NUMERIC(18,4)
		,wOutstanding_CIO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)
		,wOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_MTH NUMERIC(18,4)
		,wTTLOutstanding_MASTER NUMERIC(18,4)
		,wTTLOutstanding_CREDIT NUMERIC(18,4)
		,wTTLOutstanding_IOU NUMERIC(18,4)
		,wTTLOutstanding_CIO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
		,wTTLOutstanding_POKER NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_MTH_N NUMERIC(18,4)
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)
		,wTTLOutstanding_IOU_N NUMERIC(18,4)
		,wTTLOutstanding_CIO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_N NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)
	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_MTH NUMERIC(18,4)
		,wRealOutstanding_MASTER NUMERIC(18,4)
		,wRealOutstanding_CREDIT NUMERIC(18,4)
		,wRealOutstanding_IOU NUMERIC(18,4)
		,wRealOutstanding_CIO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
		,wRealOutstanding_POKER NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_MTH_N NUMERIC(18,4)
		,wRealOutstanding_MASTER_N NUMERIC(18,4)
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)
		,wRealOutstanding_IOU_N NUMERIC(18,4)
		,wRealOutstanding_CIO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)
		,wRealOutstanding_POKER_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_MTH_OD NUMERIC(18,4)
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)
		,wRealOutstanding_IOU_OD NUMERIC(18,4)
		,wRealOutstanding_CIO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)
		
	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE
		-------
		,wDnAgentLevel NVARCHAR(50)
	)
	CREATE INDEX ResultData_idx ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (wAgentCodeIn ASC,wAgentLevel ASC)

	CREATE TABLE #tmpAgentType(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)
----------------------------------------------------------------------------------------------------------------------------
	DECLARE @wBAmount DECIMAL(18,4)
	DECLARE @wBackDate DATE
	DECLARE @wSolution NVARCHAR(1000)
	DECLARE @wAgentType VARCHAR(15)
	DECLARE @wTeamFollow NVARCHAR(50)
	DECLARE @wIOUPenalty DECIMAL(18,4)	
	DECLARE @wOutstanding_M DECIMAL(18,4)
	DECLARE @wOutstanding_F DECIMAL(18,4)
	DECLARE @wOutstanding_Y DECIMAL(18,4)
	DECLARE @wOutstanding_M_N DECIMAL(18,4)
	DECLARE @wOutstanding_F_N DECIMAL(18,4)
	DECLARE @wOutstanding_Y_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_M DECIMAL(18,4)
	DECLARE @wTTLOutstanding_F DECIMAL(18,4)
	DECLARE @wTTLOutstanding_Y DECIMAL(18,4)
	DECLARE @wTTLOutstanding_M_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_F_N DECIMAL(18,4)
	DECLARE @wTTLOutstanding_Y_N DECIMAL(18,4)

	--Get Current Rate
	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType 
	INTO #sCurrRate 
	FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	--Get amount from [spq].[GetAgentSummaryCredit_UpLvl_V3]
	INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
	EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn,'A','A','HKD'

	--Get Agent Type
	INSERT INTO #tmpAgentType
	EXEC [spq].[GetAgentTypeRatioV2] @pAgentCodeIn,'','',0

	SELECT @wAgentType = wAgentType FROM #tmpAgentType

	--Get MD跟進人/組別
	--SELECT TOP 1 @wTeamFollow = T.wName +' | '+ U.wCName
	--FROM mAgentFollow AF
	--INNER JOIN mAgentFollowDtl AFD
	--ON AF.RowID = AFD.wAgentFollowRid
	--AND AFD.wYearMth = ''
	--INNER JOIN mTeam T
	--ON T.RowID = AF.wTeamRid
	--AND T.wYearMth = ''
	--INNER JOIN mUsr U
	--ON U.RowID = AFD.wUsrRid
	--WHERE AF.wYearMth = '' AND AF.wStatus = 'A' AND AF.wAgentCodeIn = @pAgentCodeIn 

	SELECT TOP 1 @wTeamFollow = T.wName +' | '+ U.wCName
	FROM mAgentFollow AF
	INNER JOIN mAgentFollowDtl AFD
	ON AF.RowID = AFD.wAgentFollowRid
	AND AFD.wYearMth = ''
	INNER JOIN mTeam T
	ON T.RowID = AF.wTeamRid
	AND T.wYearMth = ''
	INNER JOIN mUsr U
	ON U.RowID = AFD.wUsrRid
	LEFT JOIN dbo.mDepartment AS md 
	ON AF.wDeptRid = md.RowID
	WHERE AF.wYearMth = '' AND AF.wStatus = 'A' AND AF.wAgentCodeIn = @pAgentCodeIn AND AFD.wIsMainInCharge = 'Y' AND md.wCode = 'DEVELOP'

	--Get 存卡Amount	
	SELECT @wBAmount = SUM(AB.wStoreCashChip * ISNULL(CR.wFxRate, 1))
	FROM dbo.mAgentBal AB
	LEFT JOIN #sCurrRate CR
	ON AB.wCurrCode = CR.wCurrCode AND CR.wToCurrCode = 'HKD'
	WHERE AB.wAgentCodeIn = @pAgentCodeIn
	
	--Get 已簽M, 已簽海外, 已簽營運 & 已簽M, 已簽海外, 已簽營運 (未過期)
	--IF @pShowSubLevel = 'N' Begin
		SELECT 
			   --個人
			   @wOutstanding_M = wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO,
			   @wOutstanding_F = wOutstanding_F,
			   @wOutstanding_Y = wOutstanding_Y,
	    	   @wOutstanding_M_N =  wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N + wOutstanding_IOU_N + wOutstanding_CIO_N,
			   @wOutstanding_F_N = wOutstanding_F_N,
			   @wOutstanding_Y_N = wOutstanding_Y_N,
			   --連下線
			   @wTTLOutstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
			   @wTTLOutstanding_F = wTTLOutstanding_F,
			   @wTTLOutstanding_Y = wTTLOutstanding_Y,
			   @wTTLOutstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
			   @wTTLOutstanding_F_N = wTTLOutstanding_F_N,
			   @wTTLOutstanding_Y_N = wTTLOutstanding_Y_N
		FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END Else BEGIN
		--SELECT @wOutstanding_M = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO,
		--	   @wOutstanding_F = wTTLOutstanding_F,
		--	   @wOutstanding_Y = wTTLOutstanding_Y,
		--	   @wOutstanding_M_N = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N,
		--	   @wOutstanding_F_N = wTTLOutstanding_F_N,
		--	   @wOutstanding_Y_N = wTTLOutstanding_Y_N
		--FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData
	--END
	--Get 還款方案
	;WITH cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wDate, wSolution FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wDate, wSolution FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT top 1 @wBackDate = wDate, @wSolution = wSolution from cteAllCreditControlContact
	WHERE wAgentCodeIn = @pAgentCodeIn
	ORDER BY wDate DESC;

	--Get 罰息
	WITH cteAllIOUPenalty AS 
     (
		SELECT wCurPenaltyHKD, wTotSettleAmtHKD, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn FROM dbo.eIOUPenalty AS eip
		-- UNION ALL
		-- SELECT wCurPenaltyHKD, wTotSettleAmtHKD, wCompNo, wActionType, wDisable_Current, wDisable_Permanent, wStatus, wAgentCodeIn FROM arch.vwIOUPenalty AS vip
     )
	SELECT @wIOUPenalty = sum(isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0))
	FROM cteAllIOUPenalty ip
	INNER JOIN mCompany mc
	ON ip.wCompNo = mc.wCompNo
	WHERE ip.wActionType = ''
	AND ip.wDisable_Current != 1
	AND ip.wDisable_Permanent != 1
	AND ip.wStatus = 'O'
	AND ip.wAgentCodeIn = @pAgentCodeIn
	
	--Final Result
	SELECT AG.wAgentCodeIn, AG.wAgentCode_Old, AG.wCName, AG.wIOUContractNo,
		--ISNULL(LU.wTitle, '') AS wProvince,
		ISNULL(cy.wCName, '') + (CASE WHEN (AG.wNationality = 'CHN') THEN ISNULL(province.wCName + province.wCSuffix + city.wCName + city.wCSuffix + county.wCName + county.wCSuffix, '') ELSE '' END) AS wProvince, ISNULL(cy2.wCName,'') AS wPlaceOfIssue,
		@wAgentType AS wAgentType, isnull(@wTeamFollow , '')AS wTeamFollow, AG.wCreateDate, AG.wBirthDate, convert(int,DATEDIFF(d, AG.wBirthDate, getdate())/365.25) AS wAge,
		@wBAmount AS wBAmount,
		(AC.wCapitalAmt + AC.wMthInterestAmt + AC.wCreditAmt + AC.wCreditCapitalAmt + AC.wMasterCasinoCreditAmt) AS wCredit_SUM, 
		AC.wCapitalAmt, AC.wMthInterestAmt, 
		Case When @pShowSubLevel = 'Y' THEN AC.wTTLFreezeAmt ELSE AC.wFreezeAmt END AS wFreezeAmt, 
		@wIOUPenalty AS wIOUPenalty, 
		ISNULL(@wOutstanding_M, 0) + ISNULL(@wOutstanding_F, 0) + ISNULL(@wOutstanding_Y, 0) AS wOutstanding_SUM,
		ISNULL(@wOutstanding_M, 0)  AS wOutstanding_M, 
		ISNULL(@wOutstanding_F, 0) AS wOutstanding_F, 
		ISNULL(@wOutstanding_Y, 0) AS wOutstanding_Y, 
		ISNULL(@wOutstanding_M_N, 0) + ISNULL(@wOutstanding_F_N, 0) + ISNULL(@wOutstanding_Y_N, 0) as wOutstanding_SUM_N,
		ISNULL(@wOutstanding_M_N, 0) AS wOutstanding_M_N, 
		ISNULL(@wOutstanding_F_N, 0) AS wOutstanding_F_N, 
		ISNULL(@wOutstanding_Y_N, 0) AS wOutstanding_Y_N, 
		--連下線 - 個人 = 下線
		ISNULL(@wTTLOutstanding_M, 0) + ISNULL(@wTTLOutstanding_F, 0) + ISNULL(@wTTLOutstanding_Y, 0) - ISNULL(@wOutstanding_M, 0) - ISNULL(@wOutstanding_F, 0) - ISNULL(@wOutstanding_Y, 0) AS wULOutstanding_SUM,
		ISNULL(@wTTLOutstanding_M, 0) - ISNULL(@wOutstanding_M, 0)  AS wULOutstanding_M, 
		ISNULL(@wTTLOutstanding_F, 0) - ISNULL(@wOutstanding_F, 0) AS wULOutstanding_F, 
		ISNULL(@wTTLOutstanding_Y, 0) - ISNULL(@wOutstanding_Y, 0)  AS wULOutstanding_Y, 
		ISNULL(@wTTLOutstanding_M_N, 0) + ISNULL(@wTTLOutstanding_F_N, 0) + ISNULL(@wTTLOutstanding_Y_N, 0) - ISNULL(@wOutstanding_M_N, 0) + ISNULL(@wOutstanding_F_N, 0) + ISNULL(@wOutstanding_Y_N, 0) as wULOutstanding_SUM_N,
		ISNULL(@wTTLOutstanding_M_N, 0) - ISNULL(@wOutstanding_M_N, 0) AS wULOutstanding_M_N, 
		ISNULL(@wTTLOutstanding_F_N, 0) - ISNULL(@wOutstanding_F_N, 0) AS wULOutstanding_F_N, 
		ISNULL(@wTTLOutstanding_Y_N, 0) - ISNULL(@wOutstanding_Y_N, 0) AS wULOutstanding_Y_N, 
		@wBackDate AS wBackDate, @wSolution AS wSolution,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wAgentCodeIn ELSE '' END) AS wMDBossCodeIn,
		(CASE WHEN ae.wIsPatron = 'Y' THEN ma2.wCName ELSE '' END) As wMDBossName
	FROM mAgent AG
	LEFT JOIN dbo.mAgent ma2
	ON ma2.wUpLvlAgentCodeIn = AG.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH'
	LEFT JOIN mAgentExt ae
	ON ae.wAgentCodeIn = ag.wAgentCodeIn 
	LEFT JOIN mCountry cy
	ON cy.wCountryCode = AG.wNationality
	LEFT JOIN mCountry cy2
	ON cy2.wCountryCode = ae.wPlaceOfIssue
	INNER JOIN #GetAgentSummaryCredit_UpLvl_V3_ResultData AC
	ON AG.wAgentCodeIn = AC.wAgentCodeIn
	LEFT JOIN mCountryDtl province
	ON ae.wProvinceCode = province.wCountryDtlCode
	LEFT JOIN mCountryDtl city
	ON ae.wCityCode = city.wCountryDtlCode
	LEFT JOIN mCountryDtl county
	ON ae.wCountyCode = county.wCountryDtlCode
	WHERE AG.wAgentCodeIn = @pAgentCodeIn

	--Drop Table
	IF object_id('tempdb..#sCurrRate') IS NOT NULL
			DROP TABLE #sCurrRate
	IF object_id('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
			DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	IF object_id('tempdb..#tmpAgentType') IS NOT NULL
			DROP TABLE #tmpAgentType
END
GO
