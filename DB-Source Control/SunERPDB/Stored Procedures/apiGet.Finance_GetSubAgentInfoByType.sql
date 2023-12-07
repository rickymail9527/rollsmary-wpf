SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetSubAgentInfoByType]
(
	/*
		Finance App
		4.13 Get Sub Agent Info By Type 下線管理-下線貸款/下線轉碼/下線收益(總數)

		EXEC [apiGet].[Finance_GetSubAgentInfoByType] '10000000015857','MARKER'
		EXEC [apiGet].[Finance_GetSubAgentInfoByType] '1000010180','MARKER'
		EXEC [apiGet].[Finance_GetSubAgentInfoByType] '1000010180','ROLLING'
		EXEC [apiGet].[Finance_GetSubAgentInfoByType] '1000010180','COMM'
	*/
    @pAgentCodeIn VARCHAR(14),
	@pShowType VARCHAR(10), --類型(MARKER(下線貸款)/ROLLING(下線轉碼),COMM(下線收益))
	@pAppType VARCHAR(20)='' 
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sRtnList TABLE( 
		AmountHKD	NUMERIC(18,4) NOT NULL, --總金額折算HKD
		CurrCode	VARCHAR(3), --貨幣
		Amount		NUMERIC(18,4) NOT NULL, --金額
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		TotalAmount NUMERIC(18,4) NOT NULL, --總金額
		SelfAmount NUMERIC(18,4) NOT NULL, --本人金額
		SubDirectDownCount INT NOT NULL, --直接下線人數
		SubAmount NUMERIC(18,4) NOT NULL, --下線金額
		AmountAPlay	NUMERIC(18,4) NOT NULL, --金額A數(pShowType=ROLLING(下線轉碼)才有)
		AmountBPlay	NUMERIC(18,4) NOT NULL --金額A數(pShowType=ROLLING(下線轉碼)才有)
	)

	--FOR DBML 
	 
	  --SELECT * FROM @sRtnList
	  --RETURN
	

	DECLARE @sAgentCodeIn VARCHAR(14),
			@sYearMth VARCHAR(6),
			@sCutOffDate DATETIME;

	--------------------------------------------------------------------------------------------------------------------

	SET @sAgentCodeIn = @pAgentCodeIn
	SET @sCutOffDate = CONVERT(DATE, GETDATE());

	SELECT @sYearMth = MAX(msp.wYear + msp.wMonth)
	FROM Rollsmary.dbo.mSettlePeriod msp
	WHERE msp.wStartDateTime BETWEEN GETDATE() AND msp.wEndDateTime

	IF @sYearMth IS NULL
	BEGIN
		SET @sYearMth = CONVERT(VARCHAR(4), YEAR(@sCutOffDate)) + RIGHT('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)), 2);
	END


	--------------------------------------------------------------------------------------------------------------------

	DECLARE @sAgentCode NVARCHAR(20),
		    @sType		VARCHAR(10);

	SELECT @sAgentCode = ma.wAgentCode, @sType = ma.wType
	FROM Rollsmary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sAgentCodeIn

	IF @sType <> 'AGENT'
	BEGIN
		SELECT @sAgentCodeIn = ma.wAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma
		WHERE ma.wAgentCode = @sAgentCode AND
			  ma.wType = 'AGENT' AND
			  ma.wStatus = 'A'
	END

	--------------------------------------------------------------------------------------------------------------------

	CREATE TABLE #sSubAgentList(
		AgentCodeIn VARCHAR(14),
		LvlAgentCodeIn VARCHAR(14),
		UpLvlAgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50)
	)
	CREATE INDEX index_AgentCodeIn ON #sSubAgentList(AgentCodeIn)

	CREATE TABLE #sDirectDownAgentList(
		AgentCodeIn VARCHAR(14),
		AgentCode_Display NVARCHAR(30),
		AgentCName NVARCHAR(50),
		SubDirectDownCount INT
	)
	CREATE INDEX index_AgentCodeIn ON #sDirectDownAgentList(AgentCodeIn)

	--當前戶口和直接下線戶口 的 所有下線
	CREATE TABLE #sDirectDownSubAgentList(
		AgentCodeIn VARCHAR(14),
		LvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX index_AgentCodeIn ON #sDirectDownSubAgentList(AgentCodeIn)
	
	INSERT INTO #sSubAgentList
	(
	    AgentCodeIn,
	    LvlAgentCodeIn,
	    UpLvlAgentCodeIn,
	    AgentCode_Display,
	    AgentCName
	)
	SELECT mal.wAgentCodeIn, 
		   mal.wLvlAgentCodeIn, 
		   ma.wUpLvlAgentCodeIn, 
		   ma.wAgentCode_Display, 
		   ma.wCName
	FROM Rollsmary.dbo.mAgentLevel mal 
	INNER JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = mal.wAgentCodeIn AND ma.wStatus <> 'T'
	WHERE mal.wLvlAgentCodeIn = @sAgentCodeIn AND
		  (
			mal.wEffectYearMth <= @sYearMth AND --舊版有去掉YearMth的判斷，暫時跟[apiGet].[UEApps_GetAgentMarkerSummary]統一，要住先
			(mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
		  ) AND
		  mal.wLvlAgentCodeIn <> mal.wAgentCodeIn --只是計算下線,不需要包自己的

	;WITH cteDirectDownAgentList AS(
		SELECT ssal.AgentCodeIn, ssal.AgentCode_Display, ssal.AgentCName
		FROM #sSubAgentList ssal
		WHERE ssal.UpLvlAgentCodeIn = @sAgentCodeIn
	),cteSubDirectDownCount AS(
		SELECT cddal.AgentCodeIn, COUNT(1) AS SubDirectDownCount
		FROM #sSubAgentList ssal
		INNER JOIN cteDirectDownAgentList cddal ON cddal.AgentCodeIn = ssal.UpLvlAgentCodeIn
		GROUP BY cddal.AgentCodeIn
	)
	INSERT INTO #sDirectDownAgentList
	(
	    AgentCodeIn,
	    AgentCode_Display,
	    AgentCName,
		SubDirectDownCount
	)
	SELECT cddal.AgentCodeIn,
		   cddal.AgentCode_Display,
		   cddal.AgentCName,
		   ISNULL(csddc.SubDirectDownCount,0) AS SubDirectDownCount
	FROM cteDirectDownAgentList cddal
	LEFT JOIN cteSubDirectDownCount csddc ON csddc.AgentCodeIn = cddal.AgentCodeIn
	

	--獲取戶口的所有下線
	;WITH cteSelfAndDirectDownSubAgentList AS(
		--獲取直接下線的下線
		SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn
		FROM #sDirectDownAgentList sl
		INNER JOIN Rollsmary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = sl.AgentCodeIn
		WHERE (
				mal.wEffectYearMth <= @sYearMth AND --舊版有去掉YearMth的判斷，暫時跟[apiGet].[UEApps_GetAgentMarkerSummary]統一，要住先
				(mal.wExpireYearMth ='' OR mal.wExpireYearMth >= @sYearMth)
			  ) AND
			  mal.wAgentCodeIn IN (SELECT AgentCodeIn FROM #sSubAgentList)
	)
	INSERT INTO #sDirectDownSubAgentList
	(
	    AgentCodeIn,
	    LvlAgentCodeIn
	)
	SELECT cl.wAgentCodeIn, cl.wLvlAgentCodeIn
	FROM cteSelfAndDirectDownSubAgentList cl

	--------------------------------------------------------------------------------------------------------------------
	
	IF @pShowType = 'MARKER' --下線貸款
	BEGIN
		--折算HKD部分需要唱M，參考sp: [SUNERP].[apiGet].[UEApps_GetAgentSummary] 和 [Rollsmary].[apiGet].[SUN_GetAgentMarkerInHKD] 和 查數易的集團概況：[Rollsmary].[spq].[GetAgentSummary_AmountByCurrCode]
		CREATE TABLE #sIOU (	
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

		,wDnLvlAgentCodeIn VARCHAR(14)

			,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
		)

		--總貸款
		INSERT INTO #sIOU
		EXEC [Rollsmary].[spq].[GetAgentSummaryCredit_UpLvl_V3] @sAgentCodeIn,'N','A','HKD' 

		DECLARE @sIOUAmountHKD NUMERIC(18,4)

		SELECT TOP 1 @sIOUAmountHKD = (wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + 
									   wTTLOutstanding_CREDIT + wTTLOutstanding_IOU + wTTLOutstanding_CIO + 
									   wTTLOutstanding_CH + wTTLOutstanding_Y + wTTLOutstanding_F + wTTLOutstanding_POKER) -
									  (wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + 
									   wOutstanding_CREDIT + wOutstanding_IOU + wOutstanding_CIO + 
									   wOutstanding_CH + wOutstanding_Y + wOutstanding_F + wOutstanding_POKER)
		FROM #sIOU

		SET @sIOUAmountHKD = ISNULL(@sIOUAmountHKD,0)

		;WITH cteIOU AS(
			SELECT e.wAgentCodeIn, e.wCurrCode, SUM(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS wIOU
			FROM Rollsmary.dbo.eIOUTran e
			INNER JOIN #sSubAgentList ssal ON e.wAgentCodeIn = ssal.AgentCodeIn
			WHERE e.wTranType IN ('SO','IO','CIO') AND
				  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				  (
					 e.wStatus = 'O' OR
					 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
				  )
			GROUP BY e.wAgentCodeIn, e.wCurrCode

			UNION ALL

			SELECT e.wAgentCodeIn, e.wCurrCode, SUM(ISNULL(e.wAmount,0) - ISNULL(e.wTotSetAmt,0)) AS wIOU
			FROM Rollsmary.dbo.eSpecialIOUTran e 
			INNER JOIN #sSubAgentList ssal ON e.wAgentCodeIn = ssal.AgentCodeIn 
			WHERE e.wTranType IN ('SO','IO','CIO') AND
				  CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)) <= @sCutOffDate AND
				  (
					 e.wStatus = 'O' OR
					 CONVERT(DATE, e.wLastSettleDate) > @sCutOffDate		
				  )
			GROUP BY e.wAgentCodeIn, e.wCurrCode
		),cteTotalIOU AS(
			SELECT ci.wAgentCodeIn, ci.wCurrCode, SUM(ci.wIOU) AS wIOU
			FROM cteIOU ci
			GROUP BY ci.wAgentCodeIn, ci.wCurrCode
		),cteDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn, 
				   cti.wCurrCode AS CurrCode,
				   SUM(cti.wIOU) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cti.wIOU,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cti.wIOU,0)) AS SubAmount
 			FROM #sDirectDownSubAgentList sal
			INNER JOIN cteTotalIOU cti ON cti.wAgentCodeIn = sal.AgentCodeIn
			GROUP BY sal.LvlAgentCodeIn, cti.wCurrCode
		),cteCurrCodeList AS(
			SELECT cddsaa.CurrCode, SUM(cddsaa.TotalAmount) AS Amount
			FROM cteDirectDownSubAgentAmount cddsaa
			GROUP BY cddsaa.CurrCode
		),cteDetailList AS(
			SELECT cccl.CurrCode, 
				   ISNULL(cccl.Amount,0) AS Amount, 
				   sddal.AgentCodeIn, 
				   sddal.AgentCode_Display, 
				   sddal.AgentCName, 
				   ISNULL(cddsaa.TotalAmount,0) AS TotalAmount, 
				   ISNULL(cddsaa.SelfAmount,0) AS SelfAmount, 
				   sddal.SubDirectDownCount, 
				   ISNULL(cddsaa.SubAmount,0) AS SubAmount
			FROM cteCurrCodeList cccl
			INNER JOIN #sDirectDownAgentList sddal ON 1 = 1
			LEFT JOIN cteDirectDownSubAgentAmount cddsaa ON cddsaa.CurrCode = cccl.CurrCode AND cddsaa.LvlAgentCodeIn = sddal.AgentCodeIn
		)
		INSERT INTO @sRtnList
		(
		    AmountHKD,
		    CurrCode,
		    Amount,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    TotalAmount,
		    SelfAmount,
		    SubDirectDownCount,
		    SubAmount,
		    AmountAPlay,
		    AmountBPlay
		)
		SELECT @sIOUAmountHKD,
			   cdl.CurrCode,
			   cdl.Amount,
			   cdl.AgentCodeIn,
			   cdl.AgentCode_Display,
			   cdl.AgentCName,
			   cdl.TotalAmount,
			   cdl.SelfAmount,
			   cdl.SubDirectDownCount,
			   cdl.SubAmount,
			   0,
			   0
		FROM cteDetailList cdl

	END
	ELSE IF @pShowType = 'ROLLING' --下線轉碼
	BEGIN
		;WITH cteRolling AS(
			SELECT mabrm.wAgentCodeIn,
				   mabrm.wCurrCode,
				   SUM(mabrm.wRollingAPlay + mabrm.wRollingBPlay) AS wRolling,
				   SUM(mabrm.wRollingAPlayHKD + mabrm.wRollingBPlayHKD) AS wRollingHKD,
				   SUM(mabrm.wRollingAPlay) AS wRollingAPlay,
				   SUM(mabrm.wRollingBPlay) AS wRollingBPlay
			FROM Rollsmary.dbo.mAgentBalRollingMonth mabrm
			INNER JOIN #sSubAgentList ssal ON ssal.AgentCodeIn = mabrm.wAgentCodeIn
			GROUP BY mabrm.wAgentCodeIn, mabrm.wCurrCode
		),cteDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn, 
				   cr.wCurrCode AS CurrCode,
				   SUM(cr.wRollingHKD) AS TotalAmountHKD,
				   SUM(cr.wRolling) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cr.wRolling,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cr.wRolling,0)) AS SubAmount,
				   SUM(cr.wRollingAPlay) AS AmountAPlay,
				   SUM(cr.wRollingBPlay) AS AmountBPlay
 			FROM #sDirectDownSubAgentList sal
			INNER JOIN cteRolling cr ON cr.wAgentCodeIn = sal.AgentCodeIn
			GROUP BY sal.LvlAgentCodeIn, cr.wCurrCode
		),cteCurrCodeList AS(
			SELECT cddsaa.CurrCode, SUM(cddsaa.TotalAmount) AS Amount
			FROM cteDirectDownSubAgentAmount cddsaa
			GROUP BY cddsaa.CurrCode
		),cteTotalAmountHKD AS(
			SELECT SUM(cddsaa.TotalAmountHKD) AS AmountHKD
			FROM cteDirectDownSubAgentAmount cddsaa
		),cteDetailList AS(
			SELECT ISNULL(ctah.AmountHKD,0) AS AmountHKD, 
				   cccl.CurrCode, 
				   ISNULL(cccl.Amount,0) AS Amount, 
				   sddal.AgentCodeIn, 
				   sddal.AgentCode_Display, 
				   sddal.AgentCName, 
				   ISNULL(cddsaa.TotalAmount,0) AS TotalAmount, 
				   ISNULL(cddsaa.SelfAmount,0) AS SelfAmount, 
				   sddal.SubDirectDownCount, 
				   ISNULL(cddsaa.SubAmount,0) AS SubAmount, 
				   ISNULL(cddsaa.AmountAPlay,0) AS AmountAPlay,
				   ISNULL(cddsaa.AmountBPlay,0) AS AmountBPlay
			FROM cteTotalAmountHKD ctah
			INNER JOIN cteCurrCodeList cccl ON 1 = 1
			INNER JOIN #sDirectDownAgentList sddal ON 1 = 1
			LEFT JOIN cteDirectDownSubAgentAmount cddsaa ON cddsaa.CurrCode = cccl.CurrCode AND cddsaa.LvlAgentCodeIn = sddal.AgentCodeIn
		)
		INSERT INTO @sRtnList
		(
		    AmountHKD,
		    CurrCode,
		    Amount,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    TotalAmount,
		    SelfAmount,
		    SubDirectDownCount,
		    SubAmount,
		    AmountAPlay,
		    AmountBPlay
		)
		SELECT cdl.AmountHKD,
			   cdl.CurrCode,
			   cdl.Amount,
			   cdl.AgentCodeIn,
			   cdl.AgentCode_Display,
			   cdl.AgentCName,
			   cdl.TotalAmount,
			   cdl.SelfAmount,
			   cdl.SubDirectDownCount,
			   cdl.SubAmount,
			   cdl.AmountAPlay,
			   cdl.AmountBPlay
		FROM cteDetailList cdl
	END
	ELSE IF @pShowType = 'COMM'
	BEGIN

		-- 參考sp:[spq].[GetAgentPointExp_V2]，積分,佣金,消費的匯率要跟查數易那邊積分概況的平均匯率
		-- New Temp Table For #sCurrList
		CREATE TABLE #sTmpCurrList
		(
			wTableType VARCHAR(10) ,
			wCurr VARCHAR(3) ,
			wCName NVARCHAR(20) ,
			wEName NVARCHAR(20) ,
			wFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0 ,
			wGlobalPointFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wToCurr VARCHAR(3)
		);

		CREATE TABLE #sSettleCurrList
		(
			wYearMth VARCHAR(6) ,
			wType VARCHAR(10) ,
			wCurrCode VARCHAR(3) ,
			wToCurrCode VARCHAR(3) ,
			wFxRate NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDaily NUMERIC(12, 6) DEFAULT 0 ,
			wFxRateDivideDaily NUMERIC(12, 6) DEFAULT 0
		);

		INSERT INTO #sSettleCurrList
		(   wYearMth ,
			wType ,
			wCurrCode ,
			wToCurrCode ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily
		)
		EXEC [Rollsmary].[spq].[GetMthEndCurrList] @sYearMth;
	
		INSERT INTO #sTmpCurrList
		(	wTableType ,
			wCurr ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily ,
			wToCurr
		)
		SELECT  sscl.wType ,
				sscl.wCurrCode ,
				sscl.wFxRate ,
				sscl.wFxRateDivide ,
				sscl.wFxRateDaily ,
				sscl.wFxRateDivideDaily ,
				sscl.wToCurrCode
		FROM #sSettleCurrList sscl
	
		--- Create FxRate which Same Currency of From/To		
		; WITH cteCurr AS (
			SELECT  wCurr AS wCurr ,
					wCurr AS wToCurr
			FROM #sTmpCurrList
			GROUP BY wCurr
		)
		INSERT INTO #sTmpCurrList
		(	wTableType ,
			wCurr ,
			wFxRate ,
			wFxRateDivide ,
			wFxRateDaily ,
			wFxRateDivideDaily ,
			wToCurr
		)
		SELECT '' AS wTableType ,
			   c.wCurr ,
			   1 ,
			   1 ,
			   1 ,
			   1 ,
			   c.wToCurr
		FROM cteCurr c
		LEFT JOIN #sTmpCurrList cu ON cu.wCurr = c.wCurr AND cu.wToCurr = c.wToCurr
		WHERE cu.wCurr IS NULL;

		--- if RMB Use wFxRateDivide, others use wFxRate
		UPDATE #sTmpCurrList
		SET wFxRate = ISNULL(wFxRate, 1) ,
			wFxRateDivide = ISNULL(wFxRateDivide, 1);

		--下線收益只需要拿本月的
		CREATE TABLE #sLocalCommRtnList
		(	
			wSeqNo INT,
			wCompNo INT,
			wCompCName NVARCHAR(30),
			wAgentCode NVARCHAR(20),
    		wAgentCodeIn VARCHAR(14),
			wAgentCName NVARCHAR(30),
			wLvlAgentCode VARCHAR(14),
			wLvlAgentCodeIn VARCHAR(14),
			wLvlAgentCName NVARCHAR(30),
			wOrgCurrCode VARCHAR(6),
			wRolling NUMERIC(22,4) DEFAULT 0,
			wComm NUMERIC(18,4) DEFAULT 0,
			wDrinkShare NUMERIC(18,4) DEFAULT 0,
			wDrinkNonShare NUMERIC(18,4) DEFAULT 0,
			wType NVARCHAR(2)
		);

		INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
										wLvlAgentCodeIn, wLvlAgentCName, wOrgCurrCode, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
		EXEC Rollsmary.spq.GetAgentCommDrinkDtl_AgentLine 0, @sYearMth, @sAgentCodeIn, '', '', '', '', ''

		;WITH cteComm AS(
			SELECT slcrl.wAgentCodeIn, slcrl.wOrgCurrCode AS wCurrCode, SUM(slcrl.wComm) AS wComm
			FROM #sSubAgentList ssal
			INNER JOIN #sLocalCommRtnList slcrl ON slcrl.wAgentCodeIn = ssal.AgentCodeIn
			GROUP BY slcrl.wAgentCodeIn, slcrl.wOrgCurrCode
		),cteDirectDownSubAgentAmount AS(
			SELECT sal.LvlAgentCodeIn, 
				   cm.wCurrCode AS CurrCode,
				   SUM(cm.wComm * (ISNULL(stcl.wFxRateDaily, 1) / ISNULL(stcl.wFxRateDivideDaily, 1))) AS TotalAmountHKD,
				   SUM(cm.wComm) AS TotalAmount,
				   SUM(IIF(sal.AgentCodeIn = sal.LvlAgentCodeIn,cm.wComm,0)) AS SelfAmount,
				   SUM(IIF(sal.AgentCodeIn <> sal.LvlAgentCodeIn,cm.wComm,0)) AS SubAmount
 			FROM #sDirectDownSubAgentList sal
			INNER JOIN cteComm cm ON cm.wAgentCodeIn = sal.AgentCodeIn
			LEFT JOIN #sTmpCurrList stcl ON stcl.wCurr = cm.wCurrCode AND stcl.wToCurr = 'HKD'
			GROUP BY sal.LvlAgentCodeIn, cm.wCurrCode
		),cteCurrCodeList AS(
			SELECT cddsaa.CurrCode, SUM(cddsaa.TotalAmount) AS Amount
			FROM cteDirectDownSubAgentAmount cddsaa
			GROUP BY cddsaa.CurrCode
		),cteTotalAmountHKD AS(
			SELECT SUM(cddsaa.TotalAmountHKD) AS AmountHKD
			FROM cteDirectDownSubAgentAmount cddsaa
		),cteDetailList AS(
			SELECT ISNULL(ctah.AmountHKD,0) AS AmountHKD, 
				   cccl.CurrCode, 
				   ISNULL(cccl.Amount,0) AS Amount, 
				   sddal.AgentCodeIn, 
				   sddal.AgentCode_Display, 
				   sddal.AgentCName, 
				   ISNULL(cddsaa.TotalAmount,0) AS TotalAmount, 
				   ISNULL(cddsaa.SelfAmount,0) AS SelfAmount, 
				   sddal.SubDirectDownCount, 
				   ISNULL(cddsaa.SubAmount,0) AS SubAmount
			FROM cteTotalAmountHKD ctah
			INNER JOIN cteCurrCodeList cccl ON 1 = 1
			INNER JOIN #sDirectDownAgentList sddal ON 1 = 1
			LEFT JOIN cteDirectDownSubAgentAmount cddsaa ON cddsaa.CurrCode = cccl.CurrCode AND cddsaa.LvlAgentCodeIn = sddal.AgentCodeIn
		)
		INSERT INTO @sRtnList
		(
		    AmountHKD,
		    CurrCode,
		    Amount,
		    AgentCodeIn,
		    AgentCode_Display,
		    AgentCName,
		    TotalAmount,
		    SelfAmount,
		    SubDirectDownCount,
		    SubAmount,
		    AmountAPlay,
		    AmountBPlay
		)
		SELECT cdl.AmountHKD,
			   cdl.CurrCode,
			   cdl.Amount,
			   cdl.AgentCodeIn,
			   cdl.AgentCode_Display,
			   cdl.AgentCName,
			   cdl.TotalAmount,
			   cdl.SelfAmount,
			   cdl.SubDirectDownCount,
			   cdl.SubAmount,
			   0,
			   0
		FROM cteDetailList cdl
	END
	
	SELECT *
	FROM @sRtnList

	IF OBJECT_ID('tempdb..#sSubAgentList') IS NOT NULL
		DROP TABLE #sSubAgentList

	IF OBJECT_ID('tempdb..#sDirectDownAgentList') IS NOT NULL
		DROP TABLE #sDirectDownAgentList

	IF OBJECT_ID('tempdb..#sDirectDownSubAgentList') IS NOT NULL
		DROP TABLE #sDirectDownSubAgentList

	IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
		DROP TABLE #sTmpCurrRate
	
	IF OBJECT_ID('tempdb..#sIOU') IS NOT NULL
		DROP TABLE #sIOU

	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList

	IF OBJECT_ID('tempdb..#sTmpCurrList') IS NOT NULL
		DROP TABLE #sTmpCurrList

	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList

END






GO
