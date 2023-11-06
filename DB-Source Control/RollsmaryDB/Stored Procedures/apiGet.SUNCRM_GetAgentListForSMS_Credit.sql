SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentListForSMS_Credit]
(
	/*
		SUN CRM API 1.23 GetAgentListForSMS

		EXEC [apiGet].[SUNCRM_GetAgentListForSMS_Credit] 'SAVING','AA1',''
	*/
	@pType VARCHAR(10), -- CREDIT | SAVING
	@pSearchKeyword AS		NVARCHAR(20), --戶口
	@pUsrId AS VARCHAR(15),
	@pIsAllowWildcardSearch  VARCHAR(1) = 'Y'   --OP#15851 GetAgentListForSMS isAllowWildcardSearch : "Y" /"N"  這個值是用來判斷這次search 時, 是否允使用 "*" 作為 widecard 符號來做search.
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtnData TABLE(
		wType VARCHAR(10), -- CREDIT | SAVING

		--wType = 'CREDIT'
		wAgentCodeIn VARCHAR(14), --戶口編號
		wAgentCodeIn_Display NVARCHAR(30), --戶口顯示
		wCName NVARCHAR(50), --戶口中文姓名
		wNickName NVARCHAR(40), --戶口暱稱
		wMDBOSS_CName NVARCHAR(30), --幕後老闆中文姓名
		wMDBOSS_NickName NVARCHAR(40), --幕後老闆暱稱
		wIsDirectCreditAcc CHAR(1), --是否 直接授信  Y | N
		wCreditTotalinHKD NUMERIC(18,4), -- 信貸額
		wMarkerTotalinHKD NUMERIC(18,4), --已簽額
		wCreditRemaininHKD NUMERIC(18,4), --信貸餘額
		wMarkerOverdueinHKD NUMERIC(18,4), --過期額
		wMarkerNonSettleinHKD NUMERIC(18,4), --未結算
		wTempStoreinHKD NUMERIC(18,4), --暫存/未取
		wMarkerCreditShareinHKD NUMERIC(18,4), --股本已簽
		wMarkerUinHKD NUMERIC(18,4), --U已簽
		wMarkerPersonalinHKD NUMERIC(18,4), --個人已簽
		wMarkerOperationinHKD NUMERIC(18,4), --營運已簽
		wMarkerOverseainHKD NUMERIC(18,4), --海外已簽
		wMarkerPokerinHKD NUMERIC(18,4), --POKER已簽
		--wType = 'SAVING'
		wTotalSavingAmount NUMERIC(18,4), -- 結餘
		wTotalSavingAmountHKD NUMERIC(18,4), -- 折算港币結餘   --2018-03-07 R#45166,OP#17039 apisuncrm/V1/GetAgentListForSMS return 加入折算港幣結餘, 汇率参考[spq].[GetAgentSummary_AmountByCurrCode]
		wCurrCode VARCHAR(3) --貨幣
	)
	
	--dbml
	--SELECT *  FROM @sRtnData; 
	--RETURN;

	DECLARE @sAgentLst TABLE ([wIndex] BIGINT IDENTITY(1,1), [wAgentCodeIn] varchar(14), [wAgentCode_Display] nvarchar(30), [wCName] nvarchar(50), [wMDBOSS_CName] nvarchar(30), [wIsResponsibleAgent] CHAR(1) )

	

	DECLARE @sIndex INT = 1,
			@sCount INT = 0,
			@sAgentCodeIn VARCHAR(14)

	INSERT INTO @sAgentLst
	EXEC apiGet.SUNCRM_GetAgentCodeIn @pSearchParam = @pSearchKeyword, @pUsrId = @pUsrId,@pIsAllowWildcardSearch = @pIsAllowWildcardSearch -- nvarchar(20)

	-- Exclude V line Agent by Luis 2018-07-05
	DELETE sal
	--SELECT * 
	FROM @sAgentLst sal
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sal.wAgentCodeIn
	WHERE ma.wLineGrp = 'V'

	IF @pType = 'CREDIT'
	BEGIN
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

		SET @sIndex = 1
		SELECT @sCount = COUNT(1) FROM @sAgentLst

		WHILE @sIndex <= @sCount
		BEGIN
			SELECT @sAgentCodeIn = a.wAgentCodeIn
			FROM @sAgentLst a
			WHERE a.wIndex = @sIndex

			INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
			EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @sAgentCodeIn,'N','A','HKD'

			SET @sIndex = @sIndex + 1
		END

		INSERT INTO @sRtnData
				( wType ,
	             wAgentCodeIn ,
	             wAgentCodeIn_Display ,
	             wCName ,
	             wNickName ,
	             wMDBOSS_CName ,
	             wMDBOSS_NickName ,
	             wIsDirectCreditAcc ,
	             wCreditTotalinHKD ,
	             wMarkerTotalinHKD ,
	             wCreditRemaininHKD ,
	             wMarkerOverdueinHKD ,
	             wMarkerNonSettleinHKD ,
	             wTempStoreinHKD ,
	             wMarkerCreditShareinHKD ,
	             wMarkerUinHKD ,
	             wMarkerPersonalinHKD ,
	             wMarkerOperationinHKD ,
	             wMarkerOverseainHKD ,
				 wMarkerPokerinHKD ,
	             wTotalSavingAmount ,
				 wTotalSavingAmountHKD ,
	             wCurrCode
	           )
		SELECT   @pType,
				 a.wAgentCodeIn , -- 戶口編號 - varchar(14)
				 ma.wAgentCode_Display , -- 戶口顯示
				 ma.wCName , -- 戶口中文姓名
				 ma.wNickName , -- 戶口暱稱
				 mamd.wCName , -- 幕後老闆中文姓名
				 mamd.wNickName , -- 幕後老闆暱稱
				 ac.wIsDirectCreditAcc , --直接授信

				 ISNULL(ac.wCapitalAmt,0) + ISNULL(ac.wMthInterestAmt,0) + ISNULL(ac.wCreditAmt,0) + ISNULL(ac.wCreditCapitalAmt,0) + ISNULL(ac.wMasterCasinoCreditAmt,0), -- 已簽額

				 ISNULL(ac.wRealOutstanding_CAP,0) + ISNULL(ac.wRealOutstanding_MTH,0) + ISNULL(ac.wRealOutstanding_MASTER,0) + ISNULL(ac.wRealOutstanding_CREDIT,0) + ISNULL(ac.wRealOutstanding_IOU_OD,0) + 
				 ISNULL(ac.wRealOutstanding_CIO_OD,0) + ISNULL(ac.wOutstanding_CH,0) + ISNULL(ac.wRealOutstanding_F,0) + ISNULL(ac.wRealOutstanding_Y,0) + ISNULL(ac.wRealOutstanding_POKER,0), -- 已簽額

				(ISNULL(ac.wCapitalAmt,0) + ISNULL(ac.wMthInterestAmt,0) + ISNULL(ac.wCreditAmt,0) + ISNULL(ac.wCreditCapitalAmt,0) + ISNULL(ac.wMasterCasinoCreditAmt,0)) -
				(ISNULL(ac.wRealOutstanding_CAP,0) + ISNULL(ac.wRealOutstanding_MTH,0) + ISNULL(ac.wRealOutstanding_MASTER,0) + ISNULL(ac.wRealOutstanding_CREDIT,0) + ISNULL(ac.wRealOutstanding_IOU_OD,0) + 
				 ISNULL(ac.wRealOutstanding_CIO_OD,0) + ISNULL(ac.wOutstanding_CH,0) + ISNULL(ac.wRealOutstanding_F,0) + ISNULL(ac.wRealOutstanding_Y,0) + ISNULL(ac.wRealOutstanding_POKER,0)) , -- 信貸餘額

				ISNULL(ac.wRealOutstanding_CAP_OD,0) + ISNULL(ac.wRealOutstanding_MTH_OD,0) + ISNULL(ac.wRealOutstanding_MASTER_OD,0) + ISNULL(ac.wRealOutstanding_CREDIT_OD,0) + ISNULL(ac.wRealOutstanding_IOU_OD,0) + 
				ISNULL(ac.wRealOutstanding_CIO_OD,0) + ISNULL(ac.wOutstanding_CH_OD,0) + ISNULL(ac.wRealOutstanding_F_OD,0) + ISNULL(ac.wRealOutstanding_Y_OD,0) + ISNULL(ac.wRealOutstanding_POKER_OD,0) , -- 過期額

				ISNULL(ac.wTTLOutstanding_F_NSettle,0) + ISNULL(ac.wTTLOutstanding_Y_NSettle,0) , -- 未結算

				ISNULL(ac.wTTLOutstanding_F_Store,0) + ISNULL(ac.wTTLOutstanding_Y_Store,0) , -- 暫存/未取

				ISNULL(ac.wRealOutstanding_CAP,0) + ISNULL(ac.wRealOutstanding_MTH,0) + ISNULL(ac.wRealOutstanding_MASTER,0) + ISNULL(ac.wRealOutstanding_CREDIT,0) , -- 股本已簽
				ISNULL(ac.wTTLOutstanding_IOU,0) + ISNULL(ac.wTTLOutstanding_CIO,0) , -- U已簽
				ISNULL(ac.wTTLOutstanding_CH,0), -- 個人已簽
				ISNULL(ac.wTTLOutstanding_Y,0) , -- 營運已簽
				ISNULL(ac.wTTLOutstanding_F,0),  -- 海外已簽
				ISNULL(ac.wTTLOutstanding_POKER,0),  -- POKER已簽
				0,
				0, 
				0
		FROM @sAgentLst a
		LEFT JOIN #GetAgentSummaryCredit_UpLvl_V3_ResultData ac ON ac.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.magent mamd WITH(NOLOCK) ON mamd.wType = 'AUTH' AND mamd.wAuthIdentity = 'MDBOSS' AND mamd.wUpLvlAgentCodeIn = a.wAgentCodeIn 
	END
	ELSE IF @pType = 'SAVING'
	BEGIN
	   --參考sp: [apiGet].[UO_GetAgentCardBal]
	   DECLARE @sCompShiftDate DATETIME,
				@sMainCompNo INT,
				@sYearMth VARCHAR(6),
				@sCutOffDate DATETIME --2018-03-07 R#45166,OP#17039 apisuncrm/V1/GetAgentListForSMS return 加入折算港幣結餘, 汇率参考[spq].[GetAgentSummary_AmountByCurrCode]

	   CREATE TABLE #sCurrRate(
		  wCurrCode varchar(3),
		  wFxRate numeric(12,6),
		  wFxRateDefault numeric(12,6)
	   ) 
		
	   SELECT @sMainCompNo = dbo.fnGetMainCompNo(NULL, '');
	   SELECT TOP 1 @sCompShiftDate = wDate FROM dbo.eCompShift WITH (NOLOCK) WHERE wCompNo = @sMainCompNo ORDER BY wDate DESC;
	   SET @sCutOffDate = CONVERT(DATE, Getdate())

	   -- Get Related Year + Month
	   SELECT @sYearMth = wYear + wMonth
	   FROM dbo.mSettlePeriod WITH (NOLOCK)
	   WHERE wCompNo = @sMainCompNo AND
		     @sCompShiftDate BETWEEN wStartDate AND wEndDate;

	   INSERT INTO #sCurrRate
	   SELECT mc.wCurrCode,
			(SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wDate <= @sCutOffDate 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'DATE'
			ORDER BY mcp.wDate DESC), 
			isnull( (SELECT TOP 1 mcp.wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wType = 'DEFAULT'
			ORDER BY mcp.wYearMth DESC),1) 	
	   FROM dbo.mCurrency mc

	   ;WITH cteChipTran AS(
		  SELECT ma.wAgentCodeIn, e.wCurrCode, SUM(e.wCashChip * (CASE WHEN e.wTranType = 'CS' THEN 1 ELSE -1 END))  
		   AS wTotalSavingAmount
		  FROM @sAgentLst ma 
		  INNER JOIN dbo.eChipTran e WITH(NOLOCK) ON e.wAgentCodeIn = ma.wAgentCodeIn
		  INNER JOIN dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn
		  WHERE e.wType = 'B' AND
			    (sp.wYear + sp.wMonth) <= @sYearMth
		  GROUP BY ma.wAgentCodeIn, e.wCurrCode 
	   )
	   INSERT INTO @sRtnData
	           ( wType ,
	             wAgentCodeIn ,
	             wAgentCodeIn_Display ,
	             wCName ,
	             wNickName ,
	             wMDBOSS_CName ,
	             wMDBOSS_NickName ,
	             wIsDirectCreditAcc ,
	             wCreditTotalinHKD ,
	             wMarkerTotalinHKD ,
	             wCreditRemaininHKD ,
	             wMarkerOverdueinHKD ,
	             wMarkerNonSettleinHKD ,
	             wTempStoreinHKD ,
	             wMarkerCreditShareinHKD ,
	             wMarkerUinHKD ,
	             wMarkerPersonalinHKD ,
	             wMarkerOperationinHKD ,
	             wMarkerOverseainHKD ,
				 wMarkerPokerinHKD,
	             wTotalSavingAmount ,
				 wTotalSavingAmountHKD ,
	             wCurrCode
	           )
	  SELECT	@pType , -- wType - varchar(10)
	            ct.wAgentCodeIn , -- wAgentCodeIn - varchar(14)
	            ma.wAgentCode_Display , -- wAgentCodeIn_Display - nvarchar(30)
	            ma.wCName , -- wCName - nvarchar(30)
	            ma.wNickName , -- wNickName - nvarchar(40)
	            mamd.wCName , -- wMDBOSS_CName - nvarchar(30)
	            mamd.wNickName , -- wMDBOSS_NickName - nvarchar(40)
	            '' , -- wIsDirectCreditAcc - char(1)
	            0 , -- wCreditTotalinHKD - numeric
	            0 , -- wMarkerTotalinHKD - numeric
	            0 , -- wCreditRemaininHKD - numeric
	            0 , -- wMarkerOverdueinHKD - numeric
	            0 , -- wMarkerNonSettleinHKD - numeric
	            0 , -- wTempStoreinHKD - numeric
	            0 , -- wMarkerCreditShareinHKD - numeric
	            0 , -- wMarkerUinHKD - numeric
	            0 , -- wMarkerPersonalinHKD - numeric
	            0 , -- wMarkerOperationinHKD - numeric
	            0 , -- wMarkerOverseainHKD - numeric
				0 , -- wMarkePokerinHKD - numeric
	            ct.wTotalSavingAmount , -- wTotalSavingAmount - numeric    結餘
				(ct.wTotalSavingAmount * ISNULL(curr.wFxRate,curr.wFxRateDefault)) , -- wTotalSavingAmountHKD - numeric    折算港币結餘  --2018-03-07 R#45166,OP#17039 apisuncrm/V1/GetAgentListForSMS return 加入折算港幣結餘, 汇率参考[spq].[GetAgentSummary_AmountByCurrCode]
	            ct.wCurrCode  -- wCurrCode - varchar(3)  貨幣
		FROM cteChipTran ct
		LEFT JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN dbo.magent mamd WITH(NOLOCK) ON mamd.wType = 'AUTH' AND mamd.wAuthIdentity = 'MDBOSS' AND mamd.wUpLvlAgentCodeIn = ct.wAgentCodeIn AND mamd.wStatus = 'A'
		LEFT JOIN #sCurrRate curr ON curr.wCurrCode = ct.wCurrCode
	           
	END
	SELECT *
	FROM @sRtnData

	IF object_id('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
			DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
END

GO
