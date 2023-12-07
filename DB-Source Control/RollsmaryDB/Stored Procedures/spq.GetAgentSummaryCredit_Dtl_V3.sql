SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummaryCredit_Dtl_V3] (
	
	--EXEC [spq].[GetAgentSummaryCredit_Dtl_V3] '1000010180','Y'
	--EXEC [spq].[GetAgentSummaryCredit_Dtl_V3] '1000010016','N','A','N'
	/*
		版面: 查數易,綜合借貨,信貸監控,SMS
	*/
	@pAgentCodeIn VARCHAR(14),
	@pDeduction CHAR(1) = 'Y', -- Y = 已扣減 | N = 未扣減	
	@pCreditType CHAR(1) = 'A',	-- A = ALL | I = IOU | Y = Operate + IOU | F = Foreign + IOU 
	@pAddToTop CHAR(1) = 'Y', -- Special for Level 1 Y = 全線加至最頂層 N = 只加至直接授信
	@pCurrCode VARCHAR(3) = 'HKD'
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	/*
	唱M基本原理

	1.計算下線總借貸(自己凍M不計算..扣減後先推上線) *******直接授信不用再推上線,只推上第一層
	2.下線 先以 月息(如有) 扣除自己借貸
	3.餘額推上上一層
	4.上一層同樣以月息(如有) 扣除借貸
	5.如股東級別,則以股本及月息 扣除

	6.本人則以CREDIT 額對扣所有借貸
	次序為 股本(+娛樂場額)>>批額>>月息>>IOU

	** 所以金額兌換成HKD 對扣
	*** 借貨類型以ROLLSOURCE 為準
	**** 股本月息以mAgentBal 為準
	
	/*  消費信用額
		1. 當沒有Marker的時候：股本ｘ５％ ＋ 當月未提取月息利息ｘ１００％ + 批額ｘ２％
        2. 當有Marker [已用月息轉碼]但沒有過期M的時候：股本ｘ５％＋批額ｘ２％+當月未提取月息利息ｘ１００％
        3. 當有過期M的時候: (批額＋股本＋月息存款－過期M-U可簽M)ｘ２％
        註明：批額包括Ｕ額＋營運額
    */

	***** Load 上線至Lv 2

	*/
	
	----For DBML
	--DECLARE @ResultData TABLE
	--(
	--	wAgentCodeIn VARCHAR(14)
	--	,wAgentCode NVARCHAR(40)
	--	,wAgentCode_Display NVARCHAR(60)
	--	,wAgentCName NVARCHAR(100)
	--	,wAgentLevel INT
		
	--	,wUpLvlAgentCodeIn VARCHAR(14)
	--	,wUpLvlAgentCode_Display NVARCHAR(60)
	--	,wUpLvlCName NVARCHAR(60)
		
	--	,wCreditAmt NUMERIC(18,4)					NOT NULL
	--	,wCapitalAmt NUMERIC(18,4)					NOT NULL
	--	,wMthInterestAmt NUMERIC(18,4)				NOT NULL
	--	,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
	--	,wCashLoanAmt NUMERIC(18,4)					NOT NULL
	--	,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
	--	,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
	--	,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
	--	,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
	--	,wCreditAmtForeign NUMERIC(18,4)			NOT NULL
	--	,wPokerCreditAmt NUMERIC(18,4)				NOT NULL
	--	,wFreezeAmt NUMERIC(18,4)					NOT NULL
	--	,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

	--	--凍M(自己)
	--	,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
	--	,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL
		
	--	--凍M(下線)
	--	,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
	--	,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

	--	--個人 未扣凍M 借貸
	--	,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_CH NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_Y NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_F NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_POKER NUMERIC(18,4)			NOT NULL

	--	--個人 未扣凍M 借貸 -- 未過期
	--	,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
	--	,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_POKER_N NUMERIC(18,4)			NOT NULL

	--	--個人 未扣凍M 借貸 -- 已過期
	--	,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
	--	,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL
	--	,wOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	----------------------------------------------	--------------------------

	--	--連下線 總 借貸
	--	,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
	--	--連下線 總 借貸 -- 未過期
	--	,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

	--	--連下線 總 借貸 -- 已過期
	--	,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
	--	,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
	--	,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL
	--	,wTTLOutstanding_POKER_OD NUMERIC(18,4)	NOT NULL

	------------------------------------------------------------------------

	--	--連下線 已扣凍M 借貸
	--	,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_F NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_POKER NUMERIC(18,4)		NOT NULL

	--	--連下線 已扣凍M 借貸 -- 未過期
	--	,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
	--	,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
	--	,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL
	--	,wRealOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

	--	--連下線 已扣凍M 借貸 -- 已過期
	--	,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
	--	,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
	--	,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL
	--	,wRealOutstanding_POKER_OD NUMERIC(18,4)	NOT NULL

	--)

	--SELECT * FROM @ResultData
	--RETURN

	--Result Set------------------------------------------------------------
	CREATE TABLE #GetAgentSummaryCredit_Dtl_V2_ResultData -- 未扣自己CREDIT
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wAgentCName NVARCHAR(60)
		,wAgentLevel INT
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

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


	--------------------------------------------	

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

	------------------------------------------------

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
	)
	CREATE INDEX ResultData_idx ON #GetAgentSummaryCredit_Dtl_V2_ResultData (wAgentCodeIn ASC,wAgentLevel ASC)


	SELECT * INTO #GetAgentSummaryCredit_Dtl_V2_ResultData_After FROM #GetAgentSummaryCredit_Dtl_V2_ResultData
	-------------------------------------------------------------------------------------------------------------------

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate
	--exec [spq].[GetCurrList] '', 'HKD', '', ''
	SELECT * FROM [dbo].[fnGetCurrList_All]('', '', '', '')

	---------------------------------------------------------------------------------------------------------------------
	--Get Agent 
	CREATE TABLE #tmpAgentLvl_ASCV2(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wIsDirectCreditAcc CHAR(1)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl_ASCV2 (wAgentCodeIn ASC,wAgentLevel ASC)

	DECLARE @sUpAgentCodeIn VARCHAR(18), @sTopAgentLevel INT = 1

	SELECT @sTopAgentLevel = 2 FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wAgentLevel != 1

	SELECT TOP 1 @sUpAgentCodeIn = wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wAgentCodeIn = @pAgentCodeIn AND wAgentLevel = @sTopAgentLevel AND ISNULL(wExpireYearMth,'') = ''

	INSERT INTO #tmpAgentLvl_ASCV2
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn, ISNULL(ag.wIsDirectCreditAcc,'N')
	FROM dbo.mAgentLevel lv
	INNER JOIN dbo.mAgent ag
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn
	AND lv.wExpireYearMth = ''

	--SELECT N'Agent',* FROM #tmpAgentLvl_ASCV2

	---------------------------------------------------------------------------------------------------------------------
	--直接授信Agent的下線,排除其他直接授信或其下線...

	CREATE TABLE #tmpDownLineAgent_ASCV2
        (
            wlvlAgentCodeIn VARCHAR(14) ,
            wAgentCodeIn VARCHAR(14),
			wlvlAgentLevel int
    );	
		
	CREATE INDEX #tmpDownLineAgent_ASCV2_idx ON #tmpDownLineAgent_ASCV2 (wlvlAgentCodeIn ASC,wAgentCodeIn ASC)

	--;WITH cteDirectLevel AS (
	--	SELECT mal.wAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
	--	FROM dbo.mAgentLevel mal 
	--	INNER JOIN dbo.mAgentLevel mal2
	--	ON mal.wAgentCodeIn = mal2.wAgentCodeIn
	--	AND ISNULL(mal2.wExpireYearMth,'') = ''
	--	INNER JOIN dbo.mAgent ma2 
	--	ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn 		
	--	AND ma2.wIsDirectCreditAcc = 'Y'
	--	WHERE mal.wLvlAgentCodeIn = @sUpAgentCodeIn
	--	GROUP BY mal.wAgentCodeIn			
	--)
		
	--INSERT INTO #tmpDownLineAgent_ASCV2	
	--SELECT mal.wLvlAgentCodeIn,dl.wAgentCodeIn,mal.wAgentLevel
	--FROM cteDirectLevel dl
	--INNER JOIN mAgentLevel mal
	--ON dl.wAgentCodeIn = mal.wAgentCodeIn
	--AND dl.wDirectLevel = mal.wAgentLevel
	--AND ISNULL(mal.wExpireYearMth,'') = ''

	INSERT INTO #tmpDownLineAgent_ASCV2
	select wLvlAgentCodeIn, wAgentCodeIn, wAgentLevel From dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, 'Y') 

	--SELECT * FROM #tmpDownLineAgent_ASCV2	
	---------------------------------------------------------------------------------------------------------------------	
	--Get AgentIOU with Convert to HKD
	CREATE TABLE #tmpAgentIOU(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT	
		,wMType VARCHAR(5)
		,wRollSource VARCHAR(15)
		
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_N NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_N NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍隔離
		,wOtherIOUFreezeAmt NUMERIC(18,4)
		,wOtherIOUFreezeAmt_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_OD NUMERIC(18,4)

		------------------------------------------

		,wIOUFreezeAmt_Direct NUMERIC(18,4)
		,wIOUFreezeAmt_N_Direct NUMERIC(18,4)
		,wIOUFreezeAmt_OD_Direct NUMERIC(18,4)
		
		,wTTLIOUFreezeAmt_Direct NUMERIC(18,4)
		,wTTLIOUFreezeAmt_N_Direct NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD_Direct NUMERIC(18,4)

		--凍隔離
		,wOtherIOUFreezeAmt_Direct NUMERIC(18,4)
		,wOtherIOUFreezeAmt_N_Direct NUMERIC(18,4)
		,wOtherIOUFreezeAmt_OD_Direct NUMERIC(18,4)

		------------------------------------------

		,wOutstanding NUMERIC(18,4)
		,wRealOutstanding NUMERIC(18,4)
	
		,wOutstanding_N NUMERIC(18,4)
		,wRealOutstanding_N NUMERIC(18,4)
	
		,wOutstanding_OD NUMERIC(18,4)
		,wRealOutstanding_OD NUMERIC(18,4)

		,wOutStanding_loan NUMERIC(18,4)
		,wOutStanding_N_loan NUMERIC(18,4)
		,wOutStanding_OD_loan NUMERIC(18,4)
		,wOutStanding_Store NUMERIC(18,4)
		,wOutStanding_NSettle NUMERIC(18,4)

	)
	CREATE INDEX tmpAgentIOU_idx ON #tmpAgentIOU (wAgentCodeIn ASC,wAgentLevel ASC, wMType ASC, wRollSource ASC)

	CREATE TABLE #tmpmAgentIOU (
		[wAgentCodeIn] VARCHAR(14),
		[wRefNo] VARCHAR(15),
		[wCompNo] INT,
		[wCurDateTime] DATETIME2(7),
		[wCheckOutDateTime] DATETIME2(7),
		[wCurrCode] CHAR(3),
		[wFxRate] NUMERIC(12, 6),
		[wAmount] NUMERIC(18, 4),
		[wAmountHKD] NUMERIC(18, 4),
		[wTotSetAmt] NUMERIC(18, 4),
		[wTotSetAmtHKD] NUMERIC(18, 4),
		[wOutstanding] NUMERIC(18, 4),
		[wOutstandingHKD] NUMERIC(18, 4),
		[wMType] VARCHAR(5),
		[wTranType] VARCHAR(5),
		[wOverdue] CHAR(1),
		[wBadDebt] CHAR(1),
		[wRefRID] BIGINT,
		[wLastSettleDt] DATETIME2(7),
		[wCreditDay] INT,
		[wPenaltyRate] NUMERIC(12, 6),
		[wFreezeAmt] NUMERIC(18, 4),
		[wFreezeAmtHKD] NUMERIC(18, 4),
		[wRollSource] VARCHAR(15),
		[wRateType] CHAR(1),
		[wMaxIOUHoldAmt] NUMERIC(18,4),
		wSourceCurrCode VARCHAR(3),
		wSourceFxRate NUMERIC(12,6)
	)

	CREATE INDEX tmpmAgentIOU_idx ON #tmpmAgentIOU (wAgentCodeIn ASC, wRollSource ASC)
	
	INSERT INTO #tmpmAgentIOU
	SELECT 
	iou.wAgentCodeIn
	,iou.wRefNo
	,iou.wCompNo
	,iou.wCurDateTime
	,iou.wCheckOutDateTime
	,iou.wCurrCode
	,iou.wFxRate
	,iou.wAmount
	,iou.wAmountHKD
	,iou.wTotSetAmt
	,iou.wTotSetAmtHKD
	,iou.wOutstanding
	,iou.wOutstandingHKD
	,iou.wMType
	,iou.wTranType
	,iou.wOverdue
	,iou.wBadDebt
	,iou.wRefRID
	,iou.wLastSettleDt
	,iou.wCreditDay
	,iou.wPenaltyRate	
	,iou.wFreezeAmt
	,iou.wFreezeAmtHKD
	,iou.wRollSource
	,iou.wRateType
	,iou.wMaxIOUHoldAmt
	,iou.wSourceCurrCode
	,iou.wSourceFxRate
	FROM #tmpAgentLvl_ASCV2 al
	INNER JOIN dbo.mAgentIOU iou 
	ON al.wAgentCodeIn = iou.wAgentCodeIn
	WHERE @pCreditType = 'A'
	OR (@pCreditType = 'I' AND iou.wMType IN ('IOU','CH'))
	OR (@pCreditType = 'Y' AND iou.wMType IN ('IOU','Y','CH'))
	OR (@pCreditType = 'F' AND iou.wMType IN ('IOU','F','CH'))
	
	--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--凍結數

	CREATE TABLE #tmpAgentFreeze_Source (
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wIOUAgentCodeIn VARCHAR(14)
		,wIOUAgentLevel INT
		,wIOURid BIGINT
		,wIOURefNo VARCHAR(15)
		,wFreezeAmt NUMERIC(18,4)
		,wSettleAmt NUMERIC(18,4)
		,wCurrCode VARCHAR(3)
		,wFxRate NUMERIC(18,6)
		,wIsDirect CHAR(1)
		,wSourceCurrCode VARCHAR(3)
		,wSourceFxRate NUMERIC(12,6)
	)

	CREATE INDEX tmpAgentFreeze_Source_idx ON #tmpAgentFreeze_Source (wAgentCodeIn ASC, wIOUAgentCodeIn ASC)

	CREATE TABLE #tmpAgentFreeze(
		wAgentCodeIn VARCHAR(14)
		, wAgentLevel int
		, wMType VARCHAR(5)
		, wRollSource VARCHAR(15)
		, wIOUFreezeAmt NUMERIC(18,4)
		, wIOUFreezeAmt_OD NUMERIC(18,4)		
		, wIOUFreezeAmt_Direct NUMERIC(18,4)
		, wIOUFreezeAmt_OD_Direct NUMERIC(18,4)
	)

	CREATE INDEX tmpAgentFreeze_idx ON #tmpAgentFreeze (wAgentCodeIn ASC)

	CREATE TABLE #tmpAgentFreeze_Other(
		wAgentCodeIn VARCHAR(14)
		, wAgentLevel int
		, wMType VARCHAR(5)
		, wRollSource VARCHAR(15)
		, wIOUFreezeAmt NUMERIC(18,4)
		, wIOUFreezeAmt_OD NUMERIC(18,4)		
		, wIOUFreezeAmt_Direct NUMERIC(18,4)
		, wIOUFreezeAmt_OD_Direct NUMERIC(18,4)
	)

	CREATE INDEX tmpAgentFreeze_Other_idx ON #tmpAgentFreeze_Other (wAgentCodeIn ASC)

	;WITH cteAllCapitalTranFreezeDtl AS (
		SELECT ectfd.RowID, ectfd.wAgentCodeIn, ectfd.wIOUAgentCodeIn, ectfd.wIOURid, ectfd.wIOURefNo, ectfd.wFreezeAmt, ectfd.wSettleAmt, ectfd.wCurrCode, ectfd.wFxRate, ectfd.wEndDate, ectfd.wIOUType
				,miou.wSourceCurrCode, miou.wSourceFxRate
				,al.wAgentLevel as wAgentLvl_ASCV2_AgentLevel, ald.wAgentLevel as wAgentLvl_ASCV2_IOUAgentLevel
				,CASE WHEN al.wAgentLevel >= dla.wlvlAgentLevel THEN 'Y' ELSE 'N' END AS wIsDirect
		FROM 
			#tmpAgentLvl_ASCV2 al
			INNER JOIN dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock) ON ectfd.wAgentCodeIn = al.wAgentCodeIn
			INNER JOIN dbo.mAgentIOU miou ON ectfd.wIOUAgentCodeIn = miou.wAgentCodeIn AND ectfd.wIOURefNo = miou.wRefNo
			INNER JOIN #tmpAgentLvl_ASCV2 ald ON ectfd.wIOUAgentCodeIn = ald.wAgentCodeIn
			INNER JOIN	#tmpDownLineAgent_ASCV2 dla ON ectfd.wIOUAgentCodeIn = dla.wAgentCodeIn		
		WHERE wEndDate is NULL	-- outstanding ?
			AND (@pCreditType = 'A'
					OR (@pCreditType = 'I' AND ectfd.wIOUType IN ('IOU','CH'))
					OR (@pCreditType = 'Y' AND ectfd.wIOUType IN ('IOU','Y','CH'))
					OR (@pCreditType = 'F' AND ectfd.wIOUType IN ('IOU','F','CH'))
				)				
		--UNION ALL
		--SELECT RowID, wAgentCodeIn, wIOUAgentCodeIn, wIOURid, wIOURefNo, wFreezeAmt, wSettleAmt, wCurrCode, wFxRate, wEndDate, wIOUType 
		--FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	)
	INSERT INTO #tmpAgentFreeze_Source (wAgentCodeIn, wAgentLevel, wIOUAgentCodeIn, wIOUAgentLevel, wIOURid, wIOURefNo, wFreezeAmt, wSettleAmt, wCurrCode, wFxRate, wIsDirect, wSourceCurrCode, wSourceFxRate)
	SELECT ctf.wAgentCodeIn
	,ctf.wAgentLvl_ASCV2_AgentLevel
	,ctf.wIOUAgentCodeIn
	,ctf.wAgentLvl_ASCV2_IOUAgentLevel AS wIOUAgentLevel
	,ctf.wIOURid
	,ctf.wIOURefNo
	,SUM(ctf.wFreezeAmt) AS wFreezeAmt
	,SUM(ctf.wSettleAmt) AS wSettleAmt
	,ctf.wCurrCode
	,ctf.wFxRate
	,ctf.wIsDirect
	,ctf.wSourceCurrCode
	,ctf.wSourceFxRate
	FROM cteAllCapitalTranFreezeDtl ctf
	GROUP BY ctf.wAgentCodeIn
	,ctf.wAgentLvl_ASCV2_AgentLevel
	,ctf.wIOUAgentCodeIn
	,ctf.wAgentLvl_ASCV2_IOUAgentLevel 
	,ctf.wIOURid
	,ctf.wIOURefNo
	,ctf.wCurrCode
	,ctf.wFxRate
	,ctf.wIsDirect
	,ctf.wSourceCurrCode
	,ctf.wSourceFxRate

	--SELECT * FROM #tmpAgentFreeze_Source
	----------------------------------------------------------------------------------------------------------------------------------------
	--Cal 凍柴

	CREATE TABLE #sMaxIOUHold ( [tmpID] bigint, [wAgentCodeIn] varchar(14), [wGuid] varchar(30), [wMaxIOUHoldAmt] decimal(38,4), [wTTLAmount] decimal(38,4), [wTTLTotSetAmt] decimal(38,4), [wOutStandingHoldAmt] decimal(38,4), [wTTLFreezeAmt] decimal(38,4) )

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  --UNION ALL
		  --SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)	
	
	INSERT INTO #sMaxIOUHold([tmpID], [wAgentCodeIn], [wGuid], [wMaxIOUHoldAmt], [wTTLAmount], [wTTLTotSetAmt], [wOutStandingHoldAmt], [wTTLFreezeAmt])
	SELECT 
	ROW_NUMBER() OVER (ORDER BY u.wGuid) AS tmpID
	,al.wAgentCodeIn
	,u.wGuid AS wGuid
	,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
	,SUM(u.wAmount) AS wTTLAmount
	,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
	,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
	,SUM(ISNULL(tafs.wFreezeAmt,0)) AS wTTLFreezeAmt
	FROM #tmpAgentLvl_ASCV2 al
	LEFT JOIN cteAllIOUTran u
	ON al.wAgentCodeIn = u.wAgentCodeIn		
	AND u.wTranType IN ('CIO','IO','SO','PO')
	LEFT JOIN #tmpAgentFreeze_Source tafs
	ON u.wAgentCodeIn = tafs.wIOUAgentCodeIn
	AND u.wRefNo = tafs.wIOURefNo
	AND u.RowID = tafs.wIOURid
	GROUP BY al.wAgentCodeIn,u.wGuid
	HAVING SUM(u.wMaxIOUHoldAmt) > 0
	AND SUM(u.wAmount-u.wTotSetAmt) > 0

	DECLARE @vCntIOUHold BIGINT = 0;
	SELECT @vCntIOUHold = COUNT(*) FROM #sMaxIOUHold;
	
	INSERT INTO #sMaxIOUHold([tmpID], [wAgentCodeIn], [wGuid], [wMaxIOUHoldAmt], [wTTLAmount], [wTTLTotSetAmt], [wOutStandingHoldAmt], [wTTLFreezeAmt])
	SELECT 
	ROW_NUMBER() OVER (ORDER BY u.wGuid) + @vCntIOUHold AS tmpID
	,al.wAgentCodeIn
	,u.wGuid AS wGuid
	,SUM(u.wMaxIOUHoldAmt) AS wMaxIOUHoldAmt
	,SUM(u.wAmount) AS wTTLAmount
	,SUM(u.wTotSetAmt) AS wTTLTotSetAmt
	,CASE WHEN SUM(u.wMaxIOUHoldAmt) <= SUM(u.wAmount-u.wTotSetAmt) THEN SUM(u.wMaxIOUHoldAmt) ELSE SUM(u.wAmount-u.wTotSetAmt) END AS wOutStandingHoldAmt
	,SUM(ISNULL(tafs.wFreezeAmt,0)) AS wTTLFreezeAmt
	FROM #tmpAgentLvl_ASCV2 al
	LEFT JOIN dbo.eSpecialIOUTran u
	ON al.wAgentCodeIn = u.wAgentCodeIn
	AND u.wTranType IN ('CIO','CWO','IO','SO','TSO')
	LEFT JOIN #tmpAgentFreeze_Source tafs
	ON u.wAgentCodeIn = tafs.wIOUAgentCodeIn
	AND u.wRefNo = tafs.wIOURefNo
	AND u.RowID = tafs.wIOURid
	GROUP BY al.wAgentCodeIn,u.wGuid
	HAVING SUM(u.wMaxIOUHoldAmt) > 0
	AND SUM(u.wAmount-u.wTotSetAmt) > 0	


	;WITH cteAllIOUTran AS (
		  SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  --UNION ALL
		  --SELECT RowID, wGuid, wMaxIOUHoldAmt, wAmount, wTotSetAmt, wAgentCodeIn, wTranType, wRefNo, wStatus FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)

	SELECT 
		mih.*,
		ISNULL(u.wRefNo, spu.wRefNo) AS wRefNo,
		ISNULL(u.RowID, spu.RowID) AS RowID,
		ISNULL(u.wAmount, spu.wAmount) AS wAmount,
		ISNULL(u.wTotSetAmt, u.wTotSetAmt) AS wTotSetAmt,
		ISNULL(u.wMaxIOUHoldAmt, spu.wMaxIOUHoldAmt) AS wIOUHoldAmt,
		0 AS wRealMaxIOUHoldAmt,		
		0 AS wRealFreezeAmt
	INTO #tmpMaxIOUHold
	FROM #sMaxIOUHold mih
	LEFT JOIN cteAllIOUTran u
	ON mih.wAgentCodeIn = u.wAgentCodeIn
	AND mih.wGuid = u.wGuid
	AND u.wStatus = 'O'
	LEFT JOIN dbo.eSpecialIOUTran spu
	ON mih.wAgentCodeIn = spu.wAgentCodeIn
	AND mih.wGuid = spu.wGuid 
	AND spu.wStatus = 'O'

	DECLARE @smhLoopIndex INT = 1 ,
			@smhLoopCount INT = (SELECT ISNULL(MAX(tmpID),0) FROM #tmpMaxIOUHold),
			@stmpOutStandingHoldAmt DECIMAL(18,6),@stmpOutStandingHoldAmt_Org DECIMAL(18,6),
			@stmpTTLFreezeAmt DECIMAL(18,6),@stmpTTLFreezeAmt_Org DECIMAL(18,6)


	WHILE	@smhLoopIndex <= @smhLoopCount
	BEGIN
		SELECT TOP 1 @stmpOutStandingHoldAmt = tmih.wOutStandingHoldAmt,
		@stmpOutStandingHoldAmt_Org = tmih.wOutStandingHoldAmt,
		@stmpTTLFreezeAmt = tmih.wTTLFreezeAmt,
		@stmpTTLFreezeAmt_Org = tmih.wTTLFreezeAmt 
		FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex
	
		;WITH cteOrder AS (
			SELECT TOP 10000 *
			FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex ORDER BY tmih.wTotSetAmt 
		)

		UPDATE tmih SET 
		tmih.wRealMaxIOUHoldAmt = @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt 
		,@stmpOutStandingHoldAmt_Org = CASE WHEN @stmpOutStandingHoldAmt_Org != @stmpOutStandingHoldAmt THEN @stmpOutStandingHoldAmt ELSE @stmpOutStandingHoldAmt_Org END
		,@stmpOutStandingHoldAmt = CASE WHEN  @stmpOutStandingHoldAmt - wIOUHoldAmt < 0 THEN 0 ELSE @stmpOutStandingHoldAmt - wIOUHoldAmt END 		
		--,tmih.wRealFreezeAmt = @stmpTTLFreezeAmt_Org - @stmpTTLFreezeAmt
		--,@stmpTTLFreezeAmt_Org = CASE WHEN @stmpTTLFreezeAmt_Org != @stmpTTLFreezeAmt THEN @stmpTTLFreezeAmt ELSE @stmpTTLFreezeAmt_Org END
		--,@stmpTTLFreezeAmt = CASE WHEN  @stmpTTLFreezeAmt - @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt < 0 THEN 0 ELSE @stmpTTLFreezeAmt - @stmpOutStandingHoldAmt_Org - @stmpOutStandingHoldAmt END 
		FROM cteOrder tmih

		IF	(@stmpOutStandingHoldAmt > 0 )
		BEGIN
			;WITH cteOrder AS (
				SELECT TOP 1 *
				FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex ORDER BY tmih.wRefNo desc 
			)

			UPDATE tmih SET 
			tmih.wRealMaxIOUHoldAmt = tmih.wRealMaxIOUHoldAmt + @stmpOutStandingHoldAmt 
			FROM cteOrder tmih
		END

		;WITH cteOrder AS (
			SELECT TOP 10000 *
			FROM #tmpMaxIOUHold tmih WHERE tmih.tmpID = @smhLoopIndex ORDER BY tmih.wTotSetAmt 
		)
		
		UPDATE tmih SET 
		tmih.wRealFreezeAmt = @stmpTTLFreezeAmt_Org - @stmpTTLFreezeAmt 
		,@stmpTTLFreezeAmt_Org = CASE WHEN @stmpTTLFreezeAmt_Org != @stmpTTLFreezeAmt THEN @stmpTTLFreezeAmt ELSE @stmpTTLFreezeAmt_Org END
		,@stmpTTLFreezeAmt = CASE WHEN  @stmpTTLFreezeAmt - wRealMaxIOUHoldAmt < 0 THEN 0 ELSE @stmpTTLFreezeAmt - wRealMaxIOUHoldAmt END 
		FROM cteOrder tmih

		SET @smhLoopIndex = @smhLoopIndex + 1
	END

	--PRINT 'P9 ' + FORMAT(getdate(),'mm:ss:ffffff')
	--SELECT * FROM #tmpMaxIOUHold
		----------------------------------------------------------------------------------------------------------------------------------------
	--修正凍M卡+凍柴數字

	UPDATE fs SET fs.wFreezeAmt = ih.wRealFreezeAmt
	FROM #tmpAgentFreeze_Source fs
	INNER JOIN #tmpMaxIOUHold ih
	ON fs.wIOUAgentCodeIn = ih.wAgentCodeIn
	AND fs.wIOURid = ih.RowID
	AND fs.wIOURefNo = ih.wRefNo

	--PRINT 'P10 ' + FORMAT(getdate(),'mm:ss:ffffff')
	----------------------------------------------------------------------------------------------------------------------------------------
	--Get Agent Freeze Amt with Convert to HKD (自己凍自己下線Ｍ)
	;WITH cteAgentFreeze AS (
		SELECT ctf.wAgentCodeIn
		,ctf.wAgentLevel
		,ISNULL(iou.wIOUType,spiou.wType) AS wMType
		,CASE WHEN ISNULL(ISNULL(iou.wRollSource,spiou.wRollSource),'') = '' THEN 
			CASE 
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'SO' THEN 'CAPITAL'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'IO' THEN 'IOU'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'CIO' THEN 'CIO'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'PO' THEN 'POKER'
			END
			WHEN ISNULL(iou.wRollSource,spiou.wRollSource) IN ('CAPITAL','CAPITAL_M','HOLD_COMM','HOLD_STORE','TIMELY') THEN 'CAPITAL'
			WHEN ISNULL(iou.wRollSource,spiou.wRollSource) IN ('MTHINT','MTHINT_M') THEN 'MTHINT' 
			ELSE ISNULL(iou.wRollSource,spiou.wRollSource) END AS wRollSource

		,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/curr.wFxRate) ELSE (ctf.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wIOUFreezeAmt

		,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/curr.wFxRate) ELSE (ctf.wSourceFxRate * (1 / currSrc.wFxRate)) END 
		* CASE WHEN DATEADD(DAY, ISNULL(iou.wCreditDay,spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1 ELSE 0 END
		) AS wIOUFreezeAmt_OD
		, ctf.wIsDirect
		FROM #tmpAgentFreeze_Source ctf
		INNER JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode
		AND curr.wToCurrCode = ctf.wCurrCode
		INNER JOIN #tmpCurrRate currSrc
		ON currSrc.wCurrCode = @pCurrCode
		AND currSrc.wToCurrCode = ctf.wSourceCurrCode

		INNER JOIN dbo.mAgentLevel lv
		ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
		AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
		AND lv.wExpireYearMth = ''

		LEFT JOIN dbo.eIOUTran iou
		ON ctf.wIOURid = iou.RowID
		AND ctf.wIOURefNo = iou.wRefNo

		LEFT JOIN dbo.eSpecialIOUTran spiou
		ON ctf.wIOURid = spiou.RowID
		AND ctf.wIOURefNo = spiou.wRefNo

		WHERE ctf.wSettleAmt < ctf.wFreezeAmt

		GROUP BY ctf.wAgentCodeIn,ctf.wAgentLevel,iou.wRollSource,spiou.wRollSource,iou.wTranType,spiou.wTranType,iou.wIOUType,spiou.wType,ctf.wIsDirect
	)

	INSERT INTO #tmpAgentFreeze
	SELECT af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource, 
	SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt, SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD ,
	SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt ELSE 0 END) AS wIOUFreezeAmt_Direct, SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt_OD ELSE 0 END) AS wIOUFreezeAmt_OD_Direct
	FROM cteAgentFreeze af 
	GROUP BY af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource

	--SELECT * FROM #tmpAgentFreeze
	---------------------------------------------------------------------------------------------------------------------
	--同線同層凍結 
	--即....下線..凍結同線但非自己下線戶口
	--解凍額向上推

	;WITH cteAgentFreeze AS (
		SELECT ctf.wAgentCodeIn
		,ctf.wAgentLevel
		,ISNULL(iou.wIOUType,spiou.wType) AS wMType
		,CASE WHEN ISNULL(ISNULL(iou.wRollSource,spiou.wRollSource),'') = '' THEN 
			CASE 
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'SO' THEN 'CAPITAL'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'IO' THEN 'IOU'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'CIO' THEN 'CIO'
				WHEN ISNULL(iou.wTranType,spiou.wTranType) = 'PO' THEN 'POKER'
			END
			WHEN ISNULL(iou.wRollSource,spiou.wRollSource) IN ('CAPITAL','CAPITAL_M','HOLD_COMM','HOLD_STORE','TIMELY') THEN 'CAPITAL' 
			WHEN ISNULL(iou.wRollSource,spiou.wRollSource) IN ('MTHINT','MTHINT_M') THEN 'MTHINT' 
			ELSE ISNULL(iou.wRollSource,spiou.wRollSource) END AS wRollSource

		,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/curr.wFxRate) ELSE (ctf.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wIOUFreezeAmt

		,SUM((ctf.wFreezeAmt - ctf.wSettleAmt) * CASE WHEN ISNULL(iou.wRateType,spiou.wRateType) = 'D' THEN (1/curr.wFxRate) ELSE (ctf.wSourceFxRate * (1 / currSrc.wFxRate)) END
		* CASE WHEN DATEADD(DAY, ISNULL(iou.wCreditDay,spiou.wCreditDay), CAST(ISNULL(iou.wCheckOutDateTime,spiou.wCheckOutDateTime) AS DATE)) < dbo.fnUTC8Now() THEN 1 ELSE 0 END
		) AS wIOUFreezeAmt_OD
		,ctf.wIsDirect
		FROM #tmpAgentFreeze_Source ctf
		INNER JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode
		AND curr.wToCurrCode = ctf.wCurrCode
		INNER JOIN #tmpCurrRate currSrc
		ON currSrc.wCurrCode = @pCurrCode
		AND currSrc.wToCurrCode = ctf.wSourceCurrCode
		
		LEFT JOIN dbo.mAgentLevel lv
		ON ctf.wAgentCodeIn = lv.wLvlAgentCodeIn
		AND ctf.wIOUAgentCodeIn = lv.wAgentCodeIn
		AND lv.wExpireYearMth = ''

		LEFT JOIN dbo.eIOUTran iou
		ON ctf.wIOURid = iou.RowID
		AND ctf.wIOURefNo = iou.wRefNo

		LEFT JOIN dbo.eSpecialIOUTran spiou
		ON ctf.wIOURid = spiou.RowID
		AND ctf.wIOURefNo = spiou.wRefNo

		WHERE ctf.wSettleAmt < ctf.wFreezeAmt
		AND lv.wAgentCodeIn IS NULL

		GROUP BY ctf.wAgentCodeIn,ctf.wAgentLevel,iou.wRollSource,spiou.wRollSource,iou.wTranType,spiou.wTranType,iou.wIOUType,spiou.wType,ctf.wIsDirect
	), cteAgentFreeze_Grp AS (
		SELECT af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource, SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt, SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD,af.wIsDirect 
		FROM cteAgentFreeze af 
		GROUP BY af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource,af.wIsDirect
	), cteAgentFreeze_UpAgent AS (
		SELECT lv.wLvlAgentCodeIn AS wAgentCodeIn,grp.wAgentLevel -1 AS wAgentLevel,grp.wMType,grp.wRollSource, grp.wIOUFreezeAmt , grp.wIOUFreezeAmt_OD , grp.wIsDirect
		FROM cteAgentFreeze_Grp grp
		INNER JOIN dbo.mAgentLevel lv
		ON grp.wAgentCodeIn = lv.wAgentCodeIn
		AND lv.wAgentLevel = grp.wAgentLevel -1
		AND ISNULL(lv.wExpireYearMth,'') = ''
	), cteAgentFreeze_UpAgentGrp AS (
		SELECT af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource, 
		SUM(af.wIOUFreezeAmt) AS wIOUFreezeAmt, SUM(af.wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD, 
		SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt ELSE 0 END) AS wIOUFreezeAmt_Direct, SUM(CASE WHEN af.wIsDirect = 'Y' THEN af.wIOUFreezeAmt_OD ELSE 0 END) AS wIOUFreezeAmt_OD_Direct
		FROM cteAgentFreeze_UpAgent af 
		GROUP BY af.wAgentCodeIn,af.wAgentLevel,af.wMType,af.wRollSource
	)
		
	INSERT INTO #tmpAgentFreeze_Other
	SELECT * FROM cteAgentFreeze_UpAgentGrp

	--SELECT * FROM #tmpAgentFreeze_Other	

	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
	
	--Convert TranType to IOUSource when IOUSource is null or empty
	;WITH cte_AgentIOU AS (
		SELECT 
		iou.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD
		,iou.wOutstanding
		,iou.wOutstandingHKD
		,iou.wMType
		,iou.wTranType
		,iou.wOverdue
		,iou.wBadDebt
		,iou.wRefRID
		,iou.wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,iou.wFreezeAmt
		,iou.wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
			WHEN iou.wTranType = 'PO' THEN 'POKER'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','HOLD_COMM','HOLD_STORE','TIMELY') THEN 'CAPITAL' 
		 WHEN iou.wRollSource IN ('MTHINT','MTHINT_M') THEN 'MTHINT' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		,wSourceCurrCode
		,wSourceFxRate
		FROM  #tmpmAgentIOU iou
		WHERE iou.wRollSource NOT IN ('HOLD_COMM','HOLD_STORE','TIMELY')
		AND iou.wMaxIOUHoldAmt = 0

		UNION
				
		SELECT 
		iou.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD

		,mh.wRealMaxIOUHoldAmt AS wOutstanding
		,mh.wRealMaxIOUHoldAmt * wFxRate AS wOutstandingHKD

		--,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= iou.wMaxIOUHoldAmt THEN iou.wMaxIOUHoldAmt 
		--	WHEN iou.wAmount > 0 THEN (iou.wAmount - iou.wTotSetAmt) ELSE 0 END  AS wOutstanding
		--,CASE WHEN iou.wAmount > 0 AND (iou.wAmount - iou.wTotSetAmt) >= iou.wMaxIOUHoldAmt THEN iou.wMaxIOUHoldAmt * iou.wFxRate
		--	WHEN iou.wAmount > 0 THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE 0 END  AS wOutstandingHKD

		--,CASE WHEN iou.wAmount > 0 THEN iou.wMaxIOUHoldAmt * ((iou.wAmount - iou.wTotSetAmt) / iou.wAmount) ELSE 0 END  AS wOutstanding
		--,CASE WHEN iou.wAmount > 0 THEN iou.wMaxIOUHoldAmt * ((iou.wAmountHKD - iou.wTotSetAmtHKD) / iou.wAmountHKD) ELSE 0 END  AS wOutstandingHKD
		,iou.wMType
		,iou.wTranType
		,iou.wOverdue
		,iou.wBadDebt
		,iou.wRefRID
		,iou.wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,iou.wFreezeAmt
		,iou.wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
			WHEN iou.wTranType = 'PO' THEN 'POKER'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','HOLD_COMM','HOLD_STORE','TIMELY') THEN 'CAPITAL' 
		 WHEN iou.wRollSource IN ('MTHINT','MTHINT_M') THEN 'MTHINT' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		,wSourceCurrCode
		,wSourceFxRate
		FROM #tmpmAgentIOU iou
		INNER JOIN #tmpMaxIOUHold mh
		ON iou.wRefNo = mh.wRefNo
		AND iou.wRefRID = mh.RowID
		AND iou.wAgentCodeIn = mh.wAgentCodeIn
		WHERE iou.wMaxIOUHoldAmt > 0

		UNION

		SELECT 
		al.wAgentCodeIn
		,iou.wRefNo
		,iou.wCurDateTime
		,iou.wCheckOutDateTime
		,iou.wCurrCode
		,iou.wFxRate
		,iou.wAmount
		,iou.wAmountHKD
		,iou.wTotSetAmt
		,iou.wTotSetAmtHKD
		,iou.wAmount AS wOutstanding
		,iou.wAmountHKD AS wOutstandingHKD
		,iou.wType AS wMType
		,iou.wTranType
		,'N' AS wOverdue
		,iou.wBadDebt
		,iou.RowID AS wRefRID
		,iou.wLastSettleDate AS wLastSettleDt
		,iou.wCreditDay
		,iou.wPenaltyRate
		,iou.wCompNo
		,0 AS wFreezeAmt
		,0 AS wFreezeAmtHKD
		,CASE WHEN ISNULL(iou.wRollSource,'') = '' THEN 
		 CASE 
			WHEN iou.wTranType = 'SO' THEN 'CAPITAL'
			WHEN iou.wTranType = 'IO' THEN 'IOU'
			WHEN iou.wTranType = 'CIO' THEN 'CIO'
			WHEN iou.wTranType = 'PO' THEN 'POKER'
		 END
		 WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','HOLD_STORE','MTHINT','MTHINT_M','TIMELY') THEN 'CAPITAL' 
		 ELSE iou.wRollSource END AS wRollSource
		,iou.wRateType 
		,CASE WHEN iou.wCheckOutDateTime IS NULL THEN 'N' ELSE 'Y' END AS wIsSettle
		,wSourceCurrCode
		,wSourceFxRate
		FROM dbo.eSpecialIOUTran iou
		INNER JOIN #tmpAgentLvl_ASCV2 al
		on iou.wAgentCodeIn = al.wAgentCodeIn
		WHERE iou.wStatus = 'O'
		AND iou.wTranType IN ('CWO','TSO')

	)

	INSERT INTO #tmpAgentIOU
	SELECT al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wMType
	,iou.wRollSource

	, 0 AS wIOUFreezeAmt
	, 0 AS wIOUFreezeAmt_N
	, 0 AS wIOUFreezeAmt_OD

	, 0 AS wTTLIOUFreezeAmt
	, 0 AS wTTLIOUFreezeAmt_N
	, 0 AS wTTLIOUFreezeAmt_OD

	, 0 AS wOtherIOUFreezeAmt
	, 0 AS wOtherIOUFreezeAmt_N
	, 0 AS wOtherIOUFreezeAmt_OD

	, 0 AS wIOUFreezeAmt_Direct
	, 0 AS wIOUFreezeAmt_N_Direct
	, 0 AS wIOUFreezeAmt_OD_Direct

	, 0 AS wTTLIOUFreezeAmt_Direct
	, 0 AS wTTLIOUFreezeAmt_N_Direct
	, 0 AS wTTLIOUFreezeAmt_OD_Direct

	, 0 AS wOtherIOUFreezeAmt_Direct
	, 0 AS wOtherIOUFreezeAmt_N_Direct
	, 0 AS wOtherIOUFreezeAmt_OD_Direct


	,SUM(iou.wOutstanding * CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wOutstanding
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wRealOutstanding

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wOutstanding_N
	
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wRealOutstanding_N
	
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END) AS wOutstanding_OD

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wRealOutstanding_OD

	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'N' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_N_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wOverdue = 'Y' THEN 1 ELSE 0 END 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wTranType NOT IN ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_OD_loan
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'Y' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutstanding_Store
	,SUM(iou.wOutstanding 
	* CASE WHEN iou.wRateType = 'D' THEN (1/curr.wFxRate) ELSE (iou.wSourceFxRate * (1 / currSrc.wFxRate)) END
	* CASE WHEN iou.wIsSettle = 'N' THEN 1 ELSE 0 END
	* CASE WHEN iou.wTranType NOT in ('CWO','TSO') THEN 1 ELSE 0 END) AS wOutStanding_NSettle
	
	FROM #tmpAgentLvl_ASCV2 al
	INNER JOIN cte_AgentIOU iou 
	ON al.wAgentCodeIn = iou.wAgentCodeIn
	--AND iou.wCheckOutDateTime IS NOT NULL 
	LEFT JOIN #tmpCurrRate curr
	ON curr.wCurrCode = @pCurrCode
	AND curr.wToCurrCode = iou.wCurrCode
	LEFT JOIN #tmpCurrRate currSrc
	ON currSrc.wCurrCode = @pCurrCode
	AND currSrc.wToCurrCode = iou.wSourceCurrCode
	
	GROUP BY 
	al.wAgentCodeIn
	,al.wAgentLevel
	,iou.wMType
	,iou.wRollSource

	-- Update Freeze Amt Data.
	UPDATE iou SET 
	iou.wIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	,iou.wIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD,0)

	,iou.wTTLIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wTTLIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	,iou.wTTLIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD,0)

	-----------------------------------------------

	,iou.wIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0)
	,iou.wIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)
	,iou.wIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)

	,iou.wTTLIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0)
	,iou.wTTLIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)
	,iou.wTTLIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)

	FROM #tmpAgentIOU iou
	LEFT JOIN #tmpAgentFreeze Freeze
	ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
	AND iou.wMType = Freeze.wMType
	AND iou.wRollSource = Freeze.wRollSource

	-- INSERT MISSING FREEZE IOU
	INSERT INTO #tmpAgentIOU
	SELECT Freeze.wAgentCodeIn
	,Freeze.wAgentLevel
	,Freeze.wMType
	,Freeze.wRollSource

	,ISNULL(Freeze.wIOUFreezeAmt,0) AS wIOUFreezeAmt
	,ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wIOUFreezeAmt_N
	,ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wIOUFreezeAmt_OD

	,ISNULL(Freeze.wIOUFreezeAmt,0) AS wTTLIOUFreezeAmt
	,ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wTTLIOUFreezeAmt_N
	,ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wTTLIOUFreezeAmt_OD

	-----------------------------------------------

	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) AS wIOUFreezeAmt_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wIOUFreezeAmt_N_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wIOUFreezeAmt_OD_Direct

	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) AS wTTLIOUFreezeAmt_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wTTLIOUFreezeAmt_N_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wTTLIOUFreezeAmt_OD_Direct

	,0 AS wOtherIOUFreezeAmt_Direct
	,0 AS wOtherIOUFreezeAmt_N_Direct
	,0 AS wOtherIOUFreezeAmt_OD_Direct

	-----------------------------------------------

	, 0 AS wOtherIOUFreezeAmt
	, 0 AS wOtherIOUFreezeAmt_N
	, 0 AS wOtherIOUFreezeAmt_OD

	,0 AS wOutstanding
	,0 AS wRealOutstanding

	,0 AS wOutstanding_N
	,0 AS wRealOutstanding_N
	
	,0 AS wOutstanding_OD		 
	,0 AS wRealOutstanding_OD

	,0 AS wOutstanding_loan
	,0 AS wOutStanding_N_loan
	,0 AS wOutstanding_OD_loan
	,0 AS wOutstanding_Store
	,0 AS wOutStanding_NSettle

	FROM #tmpAgentIOU iou
	RIGHT JOIN #tmpAgentFreeze Freeze
	ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
	AND iou.wMType = Freeze.wMType
	AND iou.wRollSource = Freeze.wRollSource
	WHERE iou.wAgentCodeIn IS null
	
-----------------------------------------------------------------------------------------

	-- Update Other Freeze Amt Data.
	UPDATE iou SET 
	iou.wOtherIOUFreezeAmt = ISNULL(Freeze.wIOUFreezeAmt,0)
	,iou.wOtherIOUFreezeAmt_N = ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0)
	,iou.wOtherIOUFreezeAmt_OD = ISNULL(Freeze.wIOUFreezeAmt_OD,0)

	,iou.wOtherIOUFreezeAmt_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0)
	,iou.wOtherIOUFreezeAmt_N_Direct = ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)
	,iou.wOtherIOUFreezeAmt_OD_Direct = ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0)

	FROM #tmpAgentIOU iou
	LEFT JOIN #tmpAgentFreeze_Other Freeze
	ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
	AND iou.wMType = Freeze.wMType
	AND iou.wRollSource = Freeze.wRollSource

	-- INSERT MISSING FREEZE IOU
	INSERT INTO #tmpAgentIOU
	SELECT Freeze.wAgentCodeIn
	,Freeze.wAgentLevel
	,Freeze.wMType
	,Freeze.wRollSource

	, 0 AS wIOUFreezeAmt
	, 0 AS wIOUFreezeAmt_N
	, 0 AS wIOUFreezeAmt_OD

	, 0 AS wTTLIOUFreezeAmt
	, 0 AS wTTLIOUFreezeAmt_N
	, 0 AS wTTLIOUFreezeAmt_OD

	,ISNULL(Freeze.wIOUFreezeAmt,0) AS wOtherIOUFreezeAmt
	,ISNULL(Freeze.wIOUFreezeAmt,0) - ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wOtherIOUFreezeAmt_N
	,ISNULL(Freeze.wIOUFreezeAmt_OD,0) AS wOtherIOUFreezeAmt_OD
		
	-----------------------------------------------

	, 0 AS wIOUFreezeAmt_Direct
	, 0 AS wIOUFreezeAmt_N_Direct
	, 0 AS wIOUFreezeAmt_OD_Direct

	, 0 AS wTTLIOUFreezeAmt_Direct
	, 0 AS wTTLIOUFreezeAmt_N_Direct
	, 0 AS wTTLIOUFreezeAmt_OD_Direct

	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) AS wOtherIOUFreezeAmt_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_Direct,0) - ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wOtherIOUFreezeAmt_N_Direct
	,ISNULL(Freeze.wIOUFreezeAmt_OD_Direct,0) AS wOtherIOUFreezeAmt_OD_Direct

	,0 AS wOutstanding
	,0 AS wRealOutstanding

	,0 AS wOutstanding_N
	,0 AS wRealOutstanding_N
	
	,0 AS wOutstanding_OD		 
	,0 AS wRealOutstanding_OD

	,0 AS wOutstanding_loan
	,0 AS wOutStanding_N_loan
	,0 AS wOutstanding_OD_loan
	,0 AS wOutstanding_Store
	,0 AS wOutStanding_NSettle

	FROM #tmpAgentIOU iou
	RIGHT JOIN #tmpAgentFreeze_Other Freeze
	ON iou.wAgentCodeIn = Freeze.wAgentCodeIn
	AND iou.wMType = Freeze.wMType
	AND iou.wRollSource = Freeze.wRollSource
	WHERE iou.wAgentCodeIn IS null
	
	--SELECT N'IOU',* FROM #tmpAgentIOU
	--SELECT N'IOU',* FROM #tmpAgentIOU WHERE wAgentCodeIn = '2900020005' ORDER BY wAgentLevel desc--WHERE wMType = 'F'
	--SELECT DISTINCT wMType,wRollSource FROM #tmpAgentIOU 

	---------------------------------------------------------------------------------------------------------------------
	--Get Credit Tran with Convert to HKD

	CREATE TABLE #tmpAgentCredit(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditYellow_Type VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCreditAmt NUMERIC(18,4)
		,wFreezeAmt NUMERIC(18,4)
		,wIsDisplay	CHAR(1)
	)
	CREATE INDEX tmpAgentCredit_idx ON #tmpAgentCredit (wAgentCodeIn ASC,wAgentLevel ASC)
	
	--2019-09-16 15:38:47 OP#33487 wFreezeAmt改爲跟[spq].[GetAgentSummaryCredit_FreezeDtl], 因爲有日Rate/月Rate問題,dbo.mAgentBal的wFreezeAmt爲準
	;WITH cteAllIOUTran AS (
		  SELECT eit.RowID, eit.wRateType, eit.wFxRate, eit.wRefNo, eit.wCurrCode, eit.wSourceCurrCode, eit.wSourceFxRate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT vit.RowID, vit.wRateType, vit.wFxRate, vit.wRefNo, vit.wCurrCode, vit.wSourceCurrCode, vit.wSourceFxRate FROM arch.vwIOUTran AS vit
	),
	cteAllCapitalTranFreezeDtl AS (
		SELECT RowID, wIOUAgentCodeIn, wAgentCodeIn, wFreezeAmt, wSettleAmt, wIOURefNo, wIOURid, wCurrCode 
		FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
		UNION ALL
		SELECT RowID, wIOUAgentCodeIn, wAgentCodeIn, wFreezeAmt, wSettleAmt, wIOURefNo, wIOURid, wCurrCode  
		FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
	),
	cteAgentFreezeAmt AS (  
	  SELECT Dtl.wAgentCodeIn AS wAgentCodeIn
			,SUM((Dtl.wFreezeAmt - Dtl.wSettleAmt)
			* CASE WHEN ISNULL(iou.wRateType, spiou.wRateType) = 'D' THEN (1 / ISNULL(curr.wFxRate,spcurr.wFxRate)) ELSE (ISNULL(iou.wSourceFxRate,spiou.wSourceFxRate) * (1 / ISNULL(currSrc.wFxRate,spcurrSrc.wFxRate))) END) AS wFreezeAmt
		FROM cteAllCapitalTranFreezeDtl dtl
		INNER JOIN #tmpAgentLvl_ASCV2 al
		ON Dtl.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN dbo.mAgent ag 
		ON dtl.wAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN dbo.mAgent agiou
		ON dtl.wIOUAgentCodeIn = agiou.wAgentCodeIn	
		LEFT JOIN cteAllIOUTran iou
		ON Dtl.wIOURefNo = iou.wRefNo
		AND Dtl.wIOURid = iou.RowID 
	
		LEFT JOIN dbo.eSpecialIOUTran spiou
		ON Dtl.wIOURefNo = spiou.wRefNo
		AND Dtl.wIOURid = spiou.RowID 	
		LEFT JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode-- 'HKD'
		AND curr.wToCurrCode = iou.wCurrCode
	
		LEFT JOIN #tmpCurrRate spcurr
		ON spcurr.wCurrCode = @pCurrCode --'HKD'
		AND spcurr.wToCurrCode = spiou.wCurrCode 
	
		LEFT JOIN #tmpCurrRate currSrc
		ON currSrc.wCurrCode =  @pCurrCode--'HKD'
		AND currSrc.wToCurrCode = iou.wSourceCurrCode
	
		LEFT JOIN #tmpCurrRate spcurrSrc
		ON spcurrSrc.wCurrCode = @pCurrCode--'HKD'
		AND spcurrSrc.wToCurrCode = spiou.wSourceCurrCode 
	
		WHERE dtl.wSettleAmt < dtl.wFreezeAmt 
	    GROUP BY Dtl.wAgentCodeIn
	)
	SELECT wAgentCodeIn
		  ,wFreezeAmt 
	INTO #tmpAgentFreezeAmtTotal --取凍結金額, 將dbo.mAgentBal.wFreezeAmt替換爲新的凍結金額  OP#33487 wFreezeAmt改爲跟[spq].[GetAgentSummaryCredit_FreezeDtl]
	FROM cteAgentFreezeAmt;


	;WITH cte_AgentBal AS (
		SELECT al.wAgentCodeIn
		, ISNULL(SUM(ab.wCapitalAmt * (1/curr.wFxRate) + ab.wForeignCapitalAmt * (1/curr.wFxRate)),0) AS wCapitalAmt
		, ISNULL(SUM(ab.wMthInterestAmt * (1/curr.wFxRate)),0) AS wMthInterestAmt
		--, ISNULL(SUM(ab.wFreezeAmt * (1 / curr.wFxRate)),0) AS wFreezeAmt  --將dbo.mAgentBal.wFreezeAmt替換爲新的凍結金額, 跟[spq].[GetAgentSummaryCredit_FreezeDtl], 
		,ISNULL(MAX(afa.wFreezeAmt),0) AS wFreezeAmt --將dbo.mAgentBal.wFreezeAmt替換爲新的凍結金額 OP#33487 改爲跟[spq].[GetAgentSummaryCredit_FreezeDtl],因爲有日Rate/月Rate問題

		FROM #tmpAgentLvl_ASCV2 al
		LEFT JOIN dbo.mAgentBal ab
		ON al.wAgentCodeIn = ab.wAgentCodeIn
		LEFT JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode
		AND curr.wToCurrCode = ab.wCurrCode
		LEFT JOIN  #tmpAgentFreezeAmtTotal afa ON al.wAgentCodeIn = afa.wAgentCodeIn --OP#33487 wFreezeAmt改爲跟[spq].[GetAgentSummaryCredit_FreezeDtl]
		GROUP BY al.wAgentCodeIn
	), cte_AgentCreditFilter AS (
		SELECT ct.* FROM 
		dbo.eCreditTran ct
		WHERE (ct.wAgentCodeIn = @pAgentCodeIn OR @sTopAgentLevel = 1) AND ct.wStatus = 'O' 
	), cte_AgentCredit AS (
		SELECT al.wAgentCodeIn
		,al.wAgentLevel
		,al.wIsDirectCreditAcc
		, ISNULL(SUM(ct.wCreditAmt * (1/curr.wFxRate)),0) AS wCreditAmt
		, ISNULL(SUM(ct.wCapitalAmt * (1/curr.wFxRate)),0) AS wCapitalAmt
		, ISNULL(SUM(ct.wMthInterestAmt * (1/curr.wFxRate)),0) AS wMthInterestAmt 
		, ISNULL(SUM(ct.wCreditCapitalAmt * (1/curr.wFxRate)),0) AS wCreditCapitalAmt
		, ISNULL(SUM(ct.wCashLoanAmt * (1/curr.wFxRate)),0) AS wCashLoanAmt
		, ISNULL(SUM(ct.wMasterCasinoCreditAmt * (1/curr.wFxRate)),0) AS wMasterCasinoCreditAmt
		, ISNULL(SUM(ct.wCreditAmtYellow * (1/curr.wFxRate)),0) AS wCreditAmtYellow
		, CASE WHEN ISNULL(ct.wCreditYellow_Type,'') = '' THEN 1 ELSE ISNULL(ct.wCreditYellow_Type,'') END AS wCreditYellow_Type
		, ISNULL(SUM(ct.wCreditAmtForeign * (1/curr.wFxRate)),0) AS wCreditAmtForeign
		, ISNULL(SUM(ct.wPokerCreditAmt * (1/curr.wFxRate)),0) AS wPokerCreditAmt
		, MAX(ct.wCurrCode) AS wCurrCode
		FROM #tmpAgentLvl_ASCV2 al
		LEFT JOIN cte_AgentCreditFilter ct
		ON al.wAgentCodeIn = ct.wAgentCodeIn
		LEFT JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode
		AND curr.wToCurrCode = ct.wCurrCode
		GROUP BY al.wAgentCodeIn
		,al.wAgentLevel
		,CASE WHEN ISNULL(ct.wCreditYellow_Type,'') = '' THEN 1 ELSE ISNULL(ct.wCreditYellow_Type,'') END
		,al.wIsDirectCreditAcc
	), cte_AgentEXPCredit AS (
		SELECT emi.wAgentCodeIn, 
		SUM(emi.wConfrimInterestAmount + emi.wConfrimPoint) AS wEXPCreditAmt
		FROM eMonthlyInterest emi
		WHERE wStatus = 'A'
		AND emi.wAgentCodeIn = @pAgentCodeIn
		GROUP BY emi.wAgentCodeIn
	), cte_AgentIOU AS (
		SELECT wAgentCodeIn , 
		SUM(wOutstanding_OD) AS wOutstanding_OD 
		FROM #tmpAgentIOU
		GROUP BY wAgentCodeIn
	)


	INSERT INTO #tmpAgentCredit
	SELECT ac.wAgentCodeIn
	, ac.wAgentLevel
	, ac.wIsDirectCreditAcc
	, ac.wCreditAmt
	, ISNULL(ab.wCapitalAmt,0) AS wCapitalAmt
	, ISNULL(ab.wMthInterestAmt,0) AS wMthInterestAmt
	, ac.wCreditCapitalAmt
	, ac.wCashLoanAmt
	, ac.wMasterCasinoCreditAmt
	, EXPC.wEXPCreditAmt * (1/curr.wFxRate)
	, CASE WHEN wOutstanding_OD = 0 THEN (ISNULL(ab.wCapitalAmt,0) * 0.05) + (EXPC.wEXPCreditAmt * (1/curr.wFxRate))+ ((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) * 0.05)
	ELSE (((ac.wCreditAmt + ac.wCreditCapitalAmt + ac.wCreditAmtYellow) + ISNULL(ab.wCapitalAmt,0) + ISNULL(ab.wMthInterestAmt,0)) - iou.wOutstanding_OD) * 0.02 END 
	AS wTTLEXPCreditAmt
	, ac.wCreditAmtYellow
	, ac.wCreditYellow_Type
	, ac.wCreditAmtForeign
	, ac.wPokerCreditAmt
	, ISNULL(ab.wFreezeAmt,0) AS wFreezeAmt
	, CASE WHEN ac.wIsDirectCreditAcc = 'Y' AND NOT(@sTopAgentLevel = 1 AND @pAddToTop = 'N') THEN 'N' ELSE 'Y' END AS wIsDisplay
	--, CASE WHEN ac.wIsDirectCreditAcc = 'Y' THEN 'N' ELSE 'Y' END AS wIsDisplay
	FROM cte_AgentCredit ac
	LEFT JOIN cte_AgentBal ab 
	ON ac.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN cte_AgentIOU iou
	ON ac.wAgentCodeIn = iou.wAgentCodeIn
	LEFT JOIN cte_AgentEXPCredit EXPC
	ON EXPC.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN #tmpCurrRate curr
		ON curr.wCurrCode = @pCurrCode
		AND curr.wToCurrCode = ac.wCurrCode

	

	--SELECT N'股本,批額,月息,etc',* FROM #tmpAgentCredit 

	---------------------------------------------------------------------------------------------------------------------

	CREATE TABLE #tmpAgentCredit_Dtl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditYellow_Type VARCHAR(2)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCredit NUMERIC(18,4)
		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		---------------------------------------------

		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)

		,wOtherIOUFreezeAmt NUMERIC(18,4)
		,wOtherIOUFreezeAmt_OD NUMERIC(18,4)

		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		---------------------------------------------
		,wIOUFreezeAmt_CAP NUMERIC(18,4)
		,wIOUFreezeAmt_MTH NUMERIC(18,4)
		,wIOUFreezeAmt_MASTER NUMERIC(18,4)
		,wIOUFreezeAmt_CREDIT NUMERIC(18,4)
		,wIOUFreezeAmt_IOU NUMERIC(18,4)
		,wIOUFreezeAmt_CIO NUMERIC(18,4)
		,wIOUFreezeAmt_CH NUMERIC(18,4)
		,wIOUFreezeAmt_Y NUMERIC(18,4)
		,wIOUFreezeAmt_F NUMERIC(18,4)
		,wIOUFreezeAmt_POKER NUMERIC(18,4)

		--未過期
		,wIOUFreezeAmt_CAP_N NUMERIC(18,4)
		,wIOUFreezeAmt_MTH_N NUMERIC(18,4)
		,wIOUFreezeAmt_MASTER_N NUMERIC(18,4)
		,wIOUFreezeAmt_CREDIT_N NUMERIC(18,4)
		,wIOUFreezeAmt_IOU_N NUMERIC(18,4)
		,wIOUFreezeAmt_CIO_N NUMERIC(18,4)
		,wIOUFreezeAmt_CH_N NUMERIC(18,4)
		,wIOUFreezeAmt_Y_N NUMERIC(18,4)
		,wIOUFreezeAmt_F_N NUMERIC(18,4)
		,wIOUFreezeAmt_POKER_N NUMERIC(18,4)

		--已過期
		,wIOUFreezeAmt_CAP_OD NUMERIC(18,4)
		,wIOUFreezeAmt_MTH_OD NUMERIC(18,4)
		,wIOUFreezeAmt_MASTER_OD NUMERIC(18,4)
		,wIOUFreezeAmt_CREDIT_OD NUMERIC(18,4)
		,wIOUFreezeAmt_IOU_OD NUMERIC(18,4)
		,wIOUFreezeAmt_CIO_OD NUMERIC(18,4)
		,wIOUFreezeAmt_CH_OD NUMERIC(18,4)
		,wIOUFreezeAmt_Y_OD NUMERIC(18,4)
		,wIOUFreezeAmt_F_OD NUMERIC(18,4)
		,wIOUFreezeAmt_POKER_OD NUMERIC(18,4)

		---------------------------------------------
		--Freeze Other
		,wOtherIOUFreezeAmt_CAP NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MTH NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MASTER NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CREDIT NUMERIC(18,4)
		,wOtherIOUFreezeAmt_IOU NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CIO NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CH NUMERIC(18,4)
		,wOtherIOUFreezeAmt_Y NUMERIC(18,4)
		,wOtherIOUFreezeAmt_F NUMERIC(18,4)
		,wOtherIOUFreezeAmt_POKER NUMERIC(18,4)

		--未過期
		,wOtherIOUFreezeAmt_CAP_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MTH_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MASTER_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CREDIT_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_IOU_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CIO_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CH_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_Y_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_F_N NUMERIC(18,4)
		,wOtherIOUFreezeAmt_POKER_N NUMERIC(18,4)

		--已過期
		,wOtherIOUFreezeAmt_CAP_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MTH_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_MASTER_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CREDIT_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_IOU_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CIO_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_CH_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_Y_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_F_OD NUMERIC(18,4)
		,wOtherIOUFreezeAmt_POKER_OD NUMERIC(18,4)

		---------------------------------------------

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
	)
	CREATE INDEX tmpAgentCredit_Dtl_idx ON #tmpAgentCredit_Dtl (wAgentCodeIn ASC,wAgentLevel ASC)
	CREATE INDEX tmpAgentCredit_Dtl_idx2 ON #tmpAgentCredit_Dtl (wAgentLevel ASC)
		
	;WITH cte_AgentCredit AS (
		SELECT ac.wAgentCodeIn
		,ac.wAgentLevel
		,ac.wCreditAmt
		,ac.wCapitalAmt
		,ac.wMthInterestAmt
		,ac.wCreditCapitalAmt
		,ac.wCashLoanAmt
		,ac.wMasterCasinoCreditAmt
		,ac.wEXPCreditAmt
		,CASE WHEN ac.wTTLEXPCreditAmt < 0 THEN 0 ELSE ac.wTTLEXPCreditAmt END AS wTTLEXPCreditAmt
		,ac.wCreditAmtYellow
		,ac.wCreditYellow_Type
		,ac.wCreditAmtForeign
		,ac.wPokerCreditAmt
		,ac.wFreezeAmt
		,ac.wFreezeAmt AS wTTLFreezeAmt

		,ISNULL(iou.wIOUFreezeAmt,0) AS wIOUFreezeAmt
		,ISNULL(iou.wIOUFreezeAmt_OD,0) AS wIOUFreezeAmt_OD

		,ISNULL(iou.wOtherIOUFreezeAmt,0) AS wOtherIOUFreezeAmt
		,ISNULL(iou.wOtherIOUFreezeAmt_OD,0) AS wOtherIOUFreezeAmt_OD

		,ISNULL(iou.wTTLIOUFreezeAmt,0) AS wTTLIOUFreezeAmt
		,ISNULL(iou.wTTLIOUFreezeAmt_OD,0) AS wTTLIOUFreezeAmt_OD

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CAP
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_MTH
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CIO
		,CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_F
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_POKER
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wIOUFreezeAmt_Direct ELSE 0 END AS wIOUFreezeAmt_IOU
		

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CAP_N
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_MTH_N
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER_N
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT_N
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CIO_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_F_N
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_POKER_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wIOUFreezeAmt_N_Direct ELSE 0 END AS wIOUFreezeAmt_IOU_N
		

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CAP_OD
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_MTH_OD
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_MASTER_OD
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CREDIT_OD
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CIO_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_F_OD
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_POKER_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wIOUFreezeAmt_OD_Direct ELSE 0 END AS wIOUFreezeAmt_IOU_OD
		
		------------------------------------------------------------------------------------
		--Freeze Other
		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_POKER
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOtherIOUFreezeAmt_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU
		
		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP_N
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH_N
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER_N
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT_N
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F_N
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_POKER_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOtherIOUFreezeAmt_N_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU_N

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CAP_OD
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MTH_OD
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_MASTER_OD
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CREDIT_OD
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CIO_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_F_OD
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_POKER_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOtherIOUFreezeAmt_OD_Direct ELSE 0 END AS wOtherIOUFreezeAmt_IOU_OD
		
		------------------------------------------------------------------------------------

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CAP
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_MTH
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_MASTER
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CREDIT
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CIO
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_F
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wOutstanding_POKER
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding ELSE 0 END AS wOutstanding_IOU		

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CAP_N
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_MTH_N
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_MASTER_N
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CREDIT_N
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CIO_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_F_N
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_POKER_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding_N ELSE 0 END AS wOutstanding_IOU_N	

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CAP_OD
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_MTH_OD
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_MASTER_OD
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CREDIT_OD
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CIO_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_F_OD
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_POKER_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding_OD ELSE 0 END AS wOutstanding_IOU_OD
		

		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_loan ELSE 0 END AS wOutstanding_Y_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N_loan ELSE 0 END AS wOutstanding_Y_N_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wOutstanding_Y_OD_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_Store ELSE 0 END AS wOutstanding_Y_Store
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_NSettle ELSE 0 END AS wOutstanding_Y_NSettle

		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_loan ELSE 0 END AS wOutstanding_F_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N_loan ELSE 0 END AS wOutstanding_F_N_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wOutstanding_F_OD_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_Store ELSE 0 END AS wOutstanding_F_Store
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_NSettle ELSE 0 END AS wOutstanding_F_NSettle

		
		------------------------------------------------------------------------------

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CAP
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_MTH
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_MASTER
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CREDIT
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CIO
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_F
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_POKER
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding ELSE 0 END AS wTTLOutstanding_IOU
		

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CAP_N
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_MTH_N
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_MASTER_N
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CREDIT_N
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CIO_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_F_N
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_POKER_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding_N ELSE 0 END AS wTTLOutstanding_IOU_N

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CAP_OD
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_MTH_OD
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_MASTER_OD
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CREDIT_OD
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CIO_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_F_OD
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_POKER_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wOutstanding_OD ELSE 0 END AS wTTLOutstanding_IOU_OD

		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_loan ELSE 0 END AS wTTLOutstanding_Y_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_N_loan ELSE 0 END AS wTTLOutstanding_Y_N_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wTTLOutstanding_Y_OD_loan
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_Store ELSE 0 END AS wTTLOutstanding_Y_Store
		,CASE WHEN iou.wMType = 'Y' THEN iou.wOutstanding_NSettle ELSE 0 END AS wTTLOutstanding_Y_NSettle

		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_loan ELSE 0 END AS wTTLOutstanding_F_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_N_loan ELSE 0 END AS wTTLOutstanding_F_N_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_OD_loan ELSE 0 END AS wTTLOutstanding_F_OD_loan
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_Store ELSE 0 END AS wTTLOutstanding_F_Store
		,CASE WHEN iou.wMType = 'F' THEN iou.wOutstanding_NSettle ELSE 0 END AS wTTLOutstanding_F_NSettle
		
		------------------------------------------------------------------------------

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CAP
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_MTH
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_MASTER
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CREDIT
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CIO
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_CH
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_Y
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_F
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_POKER
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wRealOutstanding ELSE 0 END AS wRealOutstanding_IOU

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CAP_N
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_MTH_N
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_MASTER_N
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CREDIT_N
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CIO_N
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_CH_N
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_Y_N
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_F_N
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_POKER_N
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wRealOutstanding_N ELSE 0 END AS wRealOutstanding_IOU_N

		,CASE WHEN iou.wRollSource = 'CAPITAL' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CAP_OD
		,CASE WHEN iou.wRollSource = 'MTHINT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_MTH_OD
		,CASE WHEN iou.wRollSource = 'MASTER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_MASTER_OD
		,CASE WHEN iou.wRollSource = 'CREDIT' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CREDIT_OD
		,CASE WHEN iou.wRollSource = 'CIO' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CIO_OD
		,CASE WHEN iou.wMType = 'CH' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_CH_OD
		,CASE WHEN iou.wMType = 'Y' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_Y_OD
		,CASE WHEN iou.wMType = 'F' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_F_OD
		,CASE WHEN iou.wRollSource = 'POKER' AND iou.wMType = 'IOU' THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_POKER_OD
		,CASE WHEN iou.wMType = 'IOU' AND iou.wRollSource NOT IN ('CAPITAL','MTHINT','MASTER','CREDIT','CIO','POKER') THEN iou.wRealOutstanding_OD ELSE 0 END AS wRealOutstanding_IOU_OD

		FROM #tmpAgentCredit ac
		LEFT JOIN #tmpAgentIOU iou
		ON ac.wAgentCodeIn = iou.wAgentCodeIn
	)

	INSERT INTO #tmpAgentCredit_Dtl
	SELECT 
		ac.wAgentCodeIn
		,ac.wAgentLevel
		,ISNULL(ac.wCreditAmt,0) AS wCreditAmt
		,ISNULL(ac.wCapitalAmt,0) AS wCapitalAmt
		,ISNULL(ac.wMthInterestAmt,0) AS wMthInterestAmt
		,ISNULL(ac.wCreditCapitalAmt,0) AS wCreditCapitalAmt
		,ISNULL(ac.wCashLoanAmt,0) AS wCashLoanAmt
		,ISNULL(ac.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt
		,ISNULL(ac.wEXPCreditAmt,0) AS wEXPCreditAmt 
		,ISNULL(ac.wTTLEXPCreditAmt,0) AS wTTLEXPCreditAmt 
		,ISNULL(ac.wCreditAmtYellow,0) AS wCreditAmtYellow
		,ISNULL(ac.wCreditYellow_Type,1) AS wCreditYellow_Type
		,ISNULL(ac.wCreditAmtForeign,0) AS wCreditAmtForeign
		,ISNULL(ac.wPokerCreditAmt,0) AS wPokerCreditAmt
		,ISNULL(ac.wFreezeAmt,0) AS wFreezeAmt
		,ISNULL(ac.wFreezeAmt,0) AS wTTLFreezeAmt

		-----------------------------------------------------------------

		,SUM(wIOUFreezeAmt) AS wIOUFreezeAmt
		,SUM(wIOUFreezeAmt_OD) AS wIOUFreezeAmt_OD

		,SUM(wOtherIOUFreezeAmt) AS wOtherIOUFreezeAmt
		,SUM(wOtherIOUFreezeAmt_OD) AS wOtherIOUFreezeAmt_OD

		,SUM(wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt
		,SUM(wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD

		-----------------------------------------------------------------

		,SUM(wIOUFreezeAmt_CAP) AS wIOUFreezeAmt_CAP
		,SUM(wIOUFreezeAmt_MTH) AS wIOUFreezeAmt_MTH
		,SUM(wIOUFreezeAmt_MASTER) AS wIOUFreezeAmt_MASTER
		,SUM(wIOUFreezeAmt_CREDIT) AS wIOUFreezeAmt_CREDIT
		,SUM(wIOUFreezeAmt_IOU) AS wIOUFreezeAmt_IOU
		,SUM(wIOUFreezeAmt_CIO) AS wIOUFreezeAmt_CIO 
		,SUM(wIOUFreezeAmt_CH) AS wIOUFreezeAmt_CH
		,SUM(wIOUFreezeAmt_Y) AS wIOUFreezeAmt_Y 
		,SUM(wIOUFreezeAmt_F) AS wIOUFreezeAmt_F 
		,SUM(wIOUFreezeAmt_POKER) AS wIOUFreezeAmt_POKER 

		,SUM(wIOUFreezeAmt_CAP_N) AS wIOUFreezeAmt_CAP_N 
		,SUM(wIOUFreezeAmt_MTH_N) AS wIOUFreezeAmt_MTH_N
		,SUM(wIOUFreezeAmt_MASTER_N) AS wIOUFreezeAmt_MASTER_N
		,SUM(wIOUFreezeAmt_CREDIT_N) AS wIOUFreezeAmt_CREDIT_N
		,SUM(wIOUFreezeAmt_IOU_N) AS wIOUFreezeAmt_IOU_N
		,SUM(wIOUFreezeAmt_CIO_N) AS wIOUFreezeAmt_CIO_N 
		,SUM(wIOUFreezeAmt_CH_N) AS wIOUFreezeAmt_CH_N
		,SUM(wIOUFreezeAmt_Y_N) AS wIOUFreezeAmt_Y_N 
		,SUM(wIOUFreezeAmt_F_N) AS wIOUFreezeAmt_F_N 
		,SUM(wIOUFreezeAmt_POKER_N) AS wIOUFreezeAmt_POKER_N 

		,SUM(wIOUFreezeAmt_CAP_OD) AS wIOUFreezeAmt_CAP_OD
		,SUM(wIOUFreezeAmt_MTH_OD) AS wIOUFreezeAmt_MTH_OD
		,SUM(wIOUFreezeAmt_MASTER_OD) AS wIOUFreezeAmt_MASTER_OD
		,SUM(wIOUFreezeAmt_CREDIT_OD) AS wIOUFreezeAmt_CREDIT_OD  
		,SUM(wIOUFreezeAmt_IOU_OD) AS wIOUFreezeAmt_IOU_OD
		,SUM(wIOUFreezeAmt_CIO_OD) AS wIOUFreezeAmt_CIO_OD 
		,SUM(wIOUFreezeAmt_CH_OD) AS wIOUFreezeAmt_CH_OD
		,SUM(wIOUFreezeAmt_Y_OD) AS wIOUFreezeAmt_Y_OD 
		,SUM(wIOUFreezeAmt_F_OD) AS wIOUFreezeAmt_F_OD 
		,SUM(wIOUFreezeAmt_POKER_OD) AS wIOUFreezeAmt_POKER_OD 
		-------------------------------------------------------------------
		-- Freeze Other
		,SUM(wOtherIOUFreezeAmt_CAP) AS wOtherIOUFreezeAmt_CAP
		,SUM(wOtherIOUFreezeAmt_MTH) AS wOtherIOUFreezeAmt_MTH
		,SUM(wOtherIOUFreezeAmt_MASTER) AS wOtherIOUFreezeAmt_MASTER
		,SUM(wOtherIOUFreezeAmt_CREDIT) AS wOtherIOUFreezeAmt_CREDIT  
		,SUM(wOtherIOUFreezeAmt_IOU) AS wOtherIOUFreezeAmt_IOU
		,SUM(wOtherIOUFreezeAmt_CIO) AS wOtherIOUFreezeAmt_CIO 
		,SUM(wOtherIOUFreezeAmt_CH) AS wOtherIOUFreezeAmt_CH
		,SUM(wOtherIOUFreezeAmt_Y) AS wOtherIOUFreezeAmt_Y 
		,SUM(wOtherIOUFreezeAmt_F) AS wOtherIOUFreezeAmt_F 
		,SUM(ac.wOtherIOUFreezeAmt_POKER) AS wOtherIOUFreezeAmt_POKER

		,SUM(wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CAP_N
		,SUM(wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_MTH_N
		,SUM(wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_MASTER_N
		,SUM(wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CREDIT_N  
		,SUM(wOtherIOUFreezeAmt_IOU_N) AS wOtherIOUFreezeAmt_IOU_N
		,SUM(wOtherIOUFreezeAmt_CIO_N) AS wOtherIOUFreezeAmt_CIO_N 
		,SUM(wOtherIOUFreezeAmt_CH_N) AS wOtherIOUFreezeAmt_CH_N
		,SUM(wOtherIOUFreezeAmt_Y_N) AS wOtherIOUFreezeAmt_Y_N 
		,SUM(wOtherIOUFreezeAmt_F_N) AS wOtherIOUFreezeAmt_F_N 
		,SUM(wOtherIOUFreezeAmt_POKER_N) AS wOtherIOUFreezeAmt_POKER_N 

		,SUM(wOtherIOUFreezeAmt_CAP_OD) AS wOtherIOUFreezeAmt_CAP_OD
		,SUM(wOtherIOUFreezeAmt_MTH_OD) AS wOtherIOUFreezeAmt_MTH_OD
		,SUM(wOtherIOUFreezeAmt_MASTER_OD) AS wOtherIOUFreezeAmt_MASTER_OD
		,SUM(wOtherIOUFreezeAmt_CREDIT_OD) AS wOtherIOUFreezeAmt_CREDIT_OD  
		,SUM(wOtherIOUFreezeAmt_IOU_OD) AS wOtherIOUFreezeAmt_IOU_OD
		,SUM(wOtherIOUFreezeAmt_CIO_OD) AS wOtherIOUFreezeAmt_CIO_OD 
		,SUM(wOtherIOUFreezeAmt_CH_OD) AS wOtherIOUFreezeAmt_CH_OD
		,SUM(wOtherIOUFreezeAmt_Y_OD) AS wOtherIOUFreezeAmt_Y_OD 
		,SUM(wOtherIOUFreezeAmt_F_OD) AS wOtherIOUFreezeAmt_F_OD 
		,SUM(wOtherIOUFreezeAmt_POKER_OD) AS wOtherIOUFreezeAmt_POKER_OD 

		-------------------------------------------------------------------

		,SUM(wOutstanding_CAP) AS wOutstanding_CAP
		,SUM(wOutstanding_MTH) AS wOutstanding_MTH
		,SUM(wOutstanding_MASTER) AS wOutstanding_MASTER
		,SUM(wOutstanding_CREDIT) AS wOutstanding_CREDIT
		,SUM(wOutstanding_IOU) AS wOutstanding_IOU
		,SUM(wOutstanding_CIO) AS wOutstanding_CIO
		,SUM(wOutstanding_CH) AS wOutstanding_CH
		,SUM(wOutstanding_Y) AS wOutstanding_Y
		,SUM(wOutstanding_Y_loan) AS wOutstanding_Y_loan	
		,SUM(wOutstanding_Y_Store) AS wOutstanding_Y_Store
		,SUM(wOutstanding_Y_NSettle) AS wOutstanding_Y_NSettle
		,SUM(wOutstanding_F) AS wOutstanding_F
		,SUM(wOutstanding_F_loan) AS wOutstanding_F_loan		
		,SUM(wOutstanding_F_Store) AS wOutstanding_F_Store
		,SUM(wOutstanding_F_NSettle) AS wOutstanding_F_NSettle	
		,SUM(wOutstanding_POKER) AS wOutstanding_POKER	
	
		,SUM(wOutstanding_CAP_N) AS wOutstanding_CAP_N
		,SUM(wOutstanding_MTH_N) AS wOutstanding_MTH_N
		,SUM(wOutstanding_MASTER_N) AS wOutstanding_MASTER_N
		,SUM(wOutstanding_CREDIT_N) AS wOutstanding_CREDIT_N
		,SUM(wOutstanding_IOU_N) AS wOutstanding_IOU_N
		,SUM(wOutstanding_CIO_N) AS wOutstanding_CIO_N
		,SUM(wOutstanding_CH_N) AS wOutstanding_CH_N
		,SUM(wOutstanding_Y_N) AS wOutstanding_Y_N
		,SUM(wOutstanding_Y_N_loan) AS wOutstanding_Y_N_loan
		,SUM(wOutstanding_F_N) AS wOutstanding_F_N
		,SUM(wOutstanding_F_N_loan) AS wOutstanding_F_N_loan
		,SUM(wOutstanding_POKER_N) AS wOutstanding_POKER_N
	
		,SUM(wOutstanding_CAP_OD) AS wOutstanding_CAP_OD
		,SUM(wOutstanding_MTH_OD) AS wOutstanding_MTH_OD
		,SUM(wOutstanding_MASTER_OD) AS wOutstanding_MASTER_OD
		,SUM(wOutstanding_CREDIT_OD) AS wOutstanding_CREDIT_OD
		,SUM(wOutstanding_IOU_OD) AS wOutstanding_IOU_OD
		,SUM(wOutstanding_CIO_OD) AS wOutstanding_CIO_OD
		,SUM(wOutstanding_CH_OD) AS wOutstanding_CH_OD
		,SUM(wOutstanding_Y_OD) AS wOutstanding_Y_OD
		,SUM(wOutstanding_Y_OD_loan) AS wOutstanding_Y_OD_loan
		,SUM(wOutstanding_F_OD) AS wOutstanding_F_OD
		,SUM(wOutstanding_F_OD_loan) AS wOutstanding_F_OD_loan
		,SUM(ac.wOutstanding_POKER_OD) AS wOutstanding_POKER_OD
					
		--------------------------------------------------------------------------------------

		,SUM(wTTLOutstanding_CAP) AS wTTLOutstanding_CAP
		,SUM(wTTLOutstanding_MTH) AS wTTLOutstanding_MTH
		,SUM(wTTLOutstanding_MASTER) AS wTTLOutstanding_MASTER
		,SUM(wTTLOutstanding_CREDIT) AS wTTLOutstanding_CREDIT
		,SUM(wTTLOutstanding_IOU) AS wTTLOutstanding_IOU
		,SUM(wTTLOutstanding_CIO) AS wTTLOutstanding_CIO
		,SUM(wTTLOutstanding_CH) AS wTTLOutstanding_CH
		,SUM(wTTLOutstanding_Y) AS wTTLOutstanding_Y
		,SUM(wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan
		,SUM(wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store
		,SUM(wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle
		,SUM(wTTLOutstanding_F) AS wTTLOutstanding_F
		,SUM(wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan
		,SUM(wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store
		,SUM(wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle
		,SUM(wTTLOutstanding_POKER) AS wTTLOutstanding_POKER

		,SUM(wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N
		,SUM(wTTLOutstanding_MTH_N) AS wTTLOutstanding_MTH_N
		,SUM(wTTLOutstanding_MASTER_N) AS wTTLOutstanding_MASTER_N
		,SUM(wTTLOutstanding_CREDIT_N) AS wTTLOutstanding_CREDIT_N
		,SUM(wTTLOutstanding_IOU_N) AS wTTLOutstanding_IOU_N
		,SUM(wTTLOutstanding_CIO_N) AS wTTLOutstanding_CIO_N
		,SUM(wTTLOutstanding_CH_N) AS wTTLOutstanding_CH_N
		,SUM(wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N
		,SUM(wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan
		,SUM(wTTLOutstanding_F_N) AS wTTLOutstanding_F_N
		,SUM(wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan
		,SUM(wTTLOutstanding_POKER_N) AS wTTLOutstanding_POKER_N

		,SUM(wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD
		,SUM(wTTLOutstanding_MTH_OD) AS wTTLOutstanding_MTH_OD
		,SUM(wTTLOutstanding_MASTER_OD) AS wTTLOutstanding_MASTER_OD
		,SUM(wTTLOutstanding_CREDIT_OD) AS wTTLOutstanding_CREDIT_OD
		,SUM(wTTLOutstanding_IOU_OD) AS wTTLOutstanding_IOU_OD
		,SUM(wTTLOutstanding_CIO_OD) AS wTTLOutstanding_CIO_OD
		,SUM(wTTLOutstanding_CH_OD) AS wTTLOutstanding_CH_OD
		,SUM(wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD
		,SUM(wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan
		,SUM(wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD
		,SUM(wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan
		,SUM(wTTLOutstanding_POKER_OD) AS wTTLOutstanding_POKER_OD
		
		--------------------------------------------------------------------------------------
	
		,SUM(wRealOutstanding_CAP) AS wRealOutstanding_CAP
		,SUM(wRealOutstanding_MTH) AS wRealOutstanding_MTH
		,SUM(wRealOutstanding_MASTER) AS wRealOutstanding_MASTER
		,SUM(wRealOutstanding_CREDIT) AS wRealOutstanding_CREDIT
		,SUM(wRealOutstanding_IOU) AS wRealOutstanding_IOU
		,SUM(wRealOutstanding_CIO) AS wRealOutstanding_CIO
		,SUM(wRealOutstanding_CH) AS wRealOutstanding_CH
		,SUM(wRealOutstanding_Y) AS wRealOutstanding_Y
		,SUM(wRealOutstanding_F) AS wOutstanding_F
		,SUM(wRealOutstanding_POKER) AS wRealOutstanding_POKER

		,SUM(wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N
		,SUM(wRealOutstanding_MTH_N) AS wRealOutstanding_MTH_N
		,SUM(wRealOutstanding_MASTER_N) AS wRealOutstanding_MASTER_N
		,SUM(wRealOutstanding_CREDIT_N) AS wRealOutstanding_CREDIT_N
		,SUM(wRealOutstanding_IOU_N) AS wRealOutstanding_IOU_N
		,SUM(wRealOutstanding_CIO_N) AS wRealOutstanding_CIO_N
		,SUM(wRealOutstanding_CH_N) AS wRealOutstanding_CH_N
		,SUM(wRealOutstanding_Y_N) AS wRealOutstanding_Y_N
		,SUM(wRealOutstanding_F_N) AS wOutstanding_F_N
		,SUM(wRealOutstanding_POKER_N) AS wRealOutstanding_POKER_N

		,SUM(wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD
		,SUM(wRealOutstanding_MTH_OD) AS wRealOutstanding_MTH_OD
		,SUM(wRealOutstanding_MASTER_OD) AS wRealOutstanding_MASTER_OD
		,SUM(wRealOutstanding_CREDIT_OD) AS wRealOutstanding_CREDIT_OD
		,SUM(wRealOutstanding_IOU_OD) AS wRealOutstanding_IOU_OD
		,SUM(wRealOutstanding_CIO_OD) AS wRealOutstanding_CIO_OD
		,SUM(wRealOutstanding_CH_OD) AS wRealOutstanding_CH_OD
		,SUM(wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD
		,SUM(wRealOutstanding_F_OD) AS wOutstanding_F_OD
		,SUM(wRealOutstanding_POKER_OD) AS wRealOutstanding_POKER_OD

		--------------------------------------------------------------------------------------
	
	FROM cte_AgentCredit ac
	GROUP BY ac.wAgentCodeIn
		,ac.wAgentLevel
		,ac.wCreditAmt
		,ac.wCapitalAmt
		,ac.wMthInterestAmt
		,ac.wCreditCapitalAmt
		,ac.wCashLoanAmt
		,ac.wMasterCasinoCreditAmt
		,ac.wEXPCreditAmt
		,ac.wTTLEXPCreditAmt
		,ac.wCreditAmtYellow
		,ac.wCreditYellow_Type
		,ac.wCreditAmtForeign
		,ac.wPokerCreditAmt
		,ac.wFreezeAmt


	--SELECT * FROM #tmpAgentCredit_Dtl ORDER BY wAgentLevel

	--SELECT COUNT(*) FROM #tmpAgentLvl_ASCV2
	--SELECT COUNT(*) FROM #tmpAgentCredit_Dtl

	--Loop and Update Table
	DECLARE @sLoopCount INT = 12

	WHILE (@sLoopCount >= 0)
	BEGIN

		IF (SELECT COUNT(*) FROM #tmpAgentCredit_Dtl WHERE wAgentLevel = @sLoopCount OR wAgentLevel = @sLoopCount -1) > 0 
		BEGIN
					
			--SELECT N'原DATA',* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			--扣減凍M
			--扣減過期凍M
			UPDATE cd SET 
			cd.wRealOutstanding_CAP = wRealOutstanding_CAP - wIOUFreezeAmt_CAP 
			,cd.wRealOutstanding_MTH = wRealOutstanding_MTH - wIOUFreezeAmt_MTH 
			,cd.wRealOutstanding_MASTER = wRealOutstanding_MASTER - wIOUFreezeAmt_MASTER 
			,cd.wRealOutstanding_CREDIT = wRealOutstanding_CREDIT - wIOUFreezeAmt_CREDIT 
			,cd.wRealOutstanding_IOU = wRealOutstanding_IOU - wIOUFreezeAmt_IOU 
			,cd.wRealOutstanding_CIO = wRealOutstanding_CIO - wIOUFreezeAmt_CIO 
			,cd.wRealOutstanding_F = wRealOutstanding_F - wIOUFreezeAmt_F 
			,cd.wRealOutstanding_Y = wRealOutstanding_Y - wIOUFreezeAmt_Y 
			,cd.wRealOutstanding_CH = wRealOutstanding_CH - wIOUFreezeAmt_CH 
			,cd.wRealOutstanding_POKER = wRealOutstanding_POKER - wIOUFreezeAmt_POKER

			,cd.wRealOutstanding_CAP_OD = wRealOutstanding_CAP_OD - wIOUFreezeAmt_CAP_OD 
			,cd.wRealOutstanding_MTH_OD = wRealOutstanding_MTH_OD - wIOUFreezeAmt_MTH_OD 
			,cd.wRealOutstanding_MASTER_OD = wRealOutstanding_MASTER_OD - wIOUFreezeAmt_MASTER_OD 
			,cd.wRealOutstanding_CREDIT_OD = wRealOutstanding_CREDIT_OD - wIOUFreezeAmt_CREDIT_OD 
			,cd.wRealOutstanding_IOU_OD = wRealOutstanding_IOU_OD - wIOUFreezeAmt_IOU_OD
			,cd.wRealOutstanding_CIO_OD = wRealOutstanding_CIO_OD - wIOUFreezeAmt_CIO_OD 
			,cd.wRealOutstanding_F_OD = wRealOutstanding_F_OD - wIOUFreezeAmt_F_OD 
			,cd.wRealOutstanding_Y_OD = wRealOutstanding_Y_OD - wIOUFreezeAmt_Y_OD 
			,cd.wRealOutstanding_CH_OD = wRealOutstanding_CH_OD - wIOUFreezeAmt_CH_OD
			,cd.wIOUFreezeAmt_POKER_OD = wIOUFreezeAmt_POKER_OD - wIOUFreezeAmt_POKER_OD
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 
			OR cd.wRealOutstanding_MTH > 0
			OR cd.wRealOutstanding_MASTER > 0
			OR cd.wRealOutstanding_CREDIT > 0 
			OR cd.wRealOutstanding_IOU > 0
			OR cd.wRealOutstanding_CIO > 0 
			OR cd.wRealOutstanding_Y > 0 
			OR cd.wRealOutstanding_F > 0 
			OR cd.wRealOutstanding_CH > 0
			OR cd.wRealOutstanding_POKER > 0

			OR cd.wRealOutstanding_CAP_OD > 0 
			OR cd.wRealOutstanding_MTH_OD > 0
			OR cd.wRealOutstanding_MASTER_OD > 0
			OR cd.wRealOutstanding_CREDIT_OD > 0 
			OR cd.wRealOutstanding_IOU_OD > 0
			OR cd.wRealOutstanding_CIO_OD > 0 
			OR cd.wRealOutstanding_Y_OD > 0 
			OR cd.wRealOutstanding_F_OD > 0 
			OR cd.wRealOutstanding_CH_OD > 0
			OR cd.wRealOutstanding_POKER_OD > 0)
			
			------------------------------------------------------------------------------------------------------------------

			--SELECT N'對扣相同CREDIT 類前',wCapitalAmt,wRealOutstanding_CAP,wMthInterestAmt,wRealOutstanding_MTH,* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_MTH > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			--相同類Credit 對扣 (自己扣自己)
			UPDATE cd SET 
			--股本
			cd.wCapitalAmt = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN wCapitalAmt - wRealOutstanding_CAP ELSE 0 END
			,cd.wRealOutstanding_CAP = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wCapitalAmt END
			--月息
			,cd.wMthInterestAmt = CASE WHEN wMthInterestAmt >= wRealOutstanding_MTH THEN wMthInterestAmt - wRealOutstanding_MTH ELSE 0 END
			,cd.wRealOutstanding_MTH = CASE WHEN wMthInterestAmt >= wRealOutstanding_MTH THEN 0 ELSE wRealOutstanding_MTH - wMthInterestAmt END
			--娛樂場
			--批額			
			--IOU
			--海外
			,cd.wCreditAmtForeign = CASE WHEN wCreditAmtForeign >= wRealOutstanding_F THEN wCreditAmtForeign - wRealOutstanding_F ELSE 0 END
			,cd.wRealOutstanding_F = CASE WHEN wCreditAmtForeign >= wRealOutstanding_F THEN 0 ELSE wRealOutstanding_F - wCreditAmtForeign END
			--營運
			,cd.wCreditAmtYellow = CASE WHEN wCreditAmtYellow >= wRealOutstanding_Y THEN wCreditAmtYellow - wRealOutstanding_Y ELSE 0 END
			,cd.wRealOutstanding_Y = CASE WHEN wCreditAmtYellow >= wRealOutstanding_Y THEN 0 ELSE wRealOutstanding_Y - wCreditAmtYellow END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_MTH > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)
		
			--SELECT N'對扣相同CREDIT 類後',wCapitalAmt,wRealOutstanding_CAP,wMthInterestAmt,wRealOutstanding_MTH,* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_MTH > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			------------------------------------------------------------------------------------------------------------------
			--不同類扣數 次序為 股本>批額>月息>IOU
			DECLARE	@tmpAmt NUMERIC(18,4) = 0

			-- 股本
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wCapitalAmt >= (wRealOutstanding_CAP 
			+ wRealOutstanding_MTH 
			+ wRealOutstanding_MASTER 
			+ wRealOutstanding_CREDIT 
			+ wRealOutstanding_IOU
			+ wRealOutstanding_CIO 
			+ wRealOutstanding_F 
			+ CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END
			+ wRealOutstanding_POKER) 
			THEN wCapitalAmt - 
			(wRealOutstanding_CAP
			+ wRealOutstanding_MTH 
			+ wRealOutstanding_MASTER 
			+ wRealOutstanding_CREDIT  
			+ wRealOutstanding_IOU
			+ wRealOutstanding_CIO 
			+ wRealOutstanding_F 
			+ CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END
			+ wRealOutstanding_POKER) ELSE 0 END 
			,cd.wCapitalAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wCapitalAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wCapitalAmt END
			--月息
			,cd.wRealOutstanding_MTH = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP >= wRealOutstanding_MTH THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_MTH
				ELSE wRealOutstanding_MTH - (wCapitalAmt - wRealOutstanding_CAP ) END
			--娛樂場
			,cd.wRealOutstanding_MASTER = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH >= wRealOutstanding_MASTER THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH < 0 THEN wRealOutstanding_MASTER
				ELSE wRealOutstanding_MASTER - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH) END
			--批額			
			,cd.wRealOutstanding_CREDIT = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER >= wRealOutstanding_CREDIT THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER < 0 THEN wRealOutstanding_CREDIT
				ELSE wRealOutstanding_CREDIT - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER) END
			--IOU
			,cd.wRealOutstanding_IOU = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT >= wRealOutstanding_IOU THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT < 0 THEN wRealOutstanding_IOU
				ELSE wRealOutstanding_IOU - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT) END
			--CIOU
			,cd.wRealOutstanding_CIO = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU >= wRealOutstanding_CIO THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU < 0 THEN wRealOutstanding_CIO
				ELSE wRealOutstanding_CIO - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU) END
			--海外
			,cd.wRealOutstanding_F = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO >= wRealOutstanding_F THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO) END
			--營運
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F) END
			--POKER
			,cd.wRealOutstanding_POKER = CASE 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y >= wRealOutstanding_POKER THEN 0 
				WHEN wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y < 0 THEN wRealOutstanding_POKER
				ELSE wRealOutstanding_POKER - (wCapitalAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y) END
			
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 
			OR cd.wRealOutstanding_MTH > 0
			OR cd.wRealOutstanding_MASTER > 0
			OR cd.wRealOutstanding_CREDIT > 0
			OR cd.wRealOutstanding_IOU > 0
			OR cd.wRealOutstanding_CIO > 0 
			OR cd.wRealOutstanding_F > 0 
			OR cd.wRealOutstanding_Y > 0
			OR cd.wRealOutstanding_POKER > 0) 
			AND wCapitalAmt > 0

			SET @tmpAmt = 0
						
			------------------------------------------------------------------------------------------------------------------
			-- 月息
			UPDATE cd SET 
			@tmpAmt = CASE WHEN wMthInterestAmt >= (wRealOutstanding_CAP 
			+ wRealOutstanding_MTH 
			+ wRealOutstanding_MASTER 
			+ wRealOutstanding_CREDIT 
			+ wRealOutstanding_IOU
			+ wRealOutstanding_CIO 
			+ wRealOutstanding_F 
			+ CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END
			+ wRealOutstanding_POKER) 
			THEN wMthInterestAmt - 
			(wRealOutstanding_CAP 
			+ wRealOutstanding_MTH 
			+ wRealOutstanding_MASTER 
			+ wRealOutstanding_CREDIT 
			+ wRealOutstanding_IOU
			+ wRealOutstanding_CIO 
			+ wRealOutstanding_F 
			+ CASE WHEN wCreditYellow_Type = 2 THEN 0 ELSE wRealOutstanding_Y END
			+ wRealOutstanding_POKER) ELSE 0 END 
			,cd.wMthInterestAmt = @tmpAmt
		
			--股本
			,cd.wRealOutstanding_CAP = CASE WHEN wMthInterestAmt >= wRealOutstanding_CAP THEN 0 ELSE wRealOutstanding_CAP - wMthInterestAmt END
			--月息
			,cd.wRealOutstanding_MTH = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP >= wRealOutstanding_MTH THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP < 0 THEN wRealOutstanding_MTH
				ELSE wRealOutstanding_MTH - (wMthInterestAmt - wRealOutstanding_CAP ) END
			--娛樂場
			,cd.wRealOutstanding_MASTER = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH >= wRealOutstanding_MASTER THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH < 0 THEN wRealOutstanding_MASTER
				ELSE wRealOutstanding_MASTER - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH) END
			--批額			
			,cd.wRealOutstanding_CREDIT = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER >= wRealOutstanding_CREDIT THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER < 0 THEN wRealOutstanding_CREDIT
				ELSE wRealOutstanding_CREDIT - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER) END
			--IOU
			,cd.wRealOutstanding_IOU = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT >= wRealOutstanding_IOU THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT < 0 THEN wRealOutstanding_IOU
				ELSE wRealOutstanding_IOU - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT) END
			--CIOU
			,cd.wRealOutstanding_CIO = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU >= wRealOutstanding_CIO THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU < 0 THEN wRealOutstanding_CIO
				ELSE wRealOutstanding_CIO - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU) END
			--海外
			,cd.wRealOutstanding_F = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO >= wRealOutstanding_F THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO < 0 THEN wRealOutstanding_F
				ELSE wRealOutstanding_F - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO) END
			--營運
			,cd.wRealOutstanding_Y = CASE 
				WHEN wCreditYellow_Type = 2 THEN wRealOutstanding_Y
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F >= wRealOutstanding_Y THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F < 0 THEN wRealOutstanding_Y
				ELSE wRealOutstanding_Y - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F) END
			--POKER
			,cd.wRealOutstanding_POKER = CASE 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y>= wRealOutstanding_POKER THEN 0 
				WHEN wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y < 0 THEN wRealOutstanding_POKER
				ELSE wRealOutstanding_POKER - (wMthInterestAmt - wRealOutstanding_CAP - wRealOutstanding_MTH - wRealOutstanding_MASTER - wRealOutstanding_CREDIT - wRealOutstanding_IOU - wRealOutstanding_CIO - wRealOutstanding_F - wRealOutstanding_Y) END
			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount
			AND (cd.wRealOutstanding_CAP > 0 
			OR cd.wRealOutstanding_MTH > 0
			OR cd.wRealOutstanding_MASTER > 0
			OR cd.wRealOutstanding_CREDIT > 0
			OR cd.wRealOutstanding_IOU > 0
			OR cd.wRealOutstanding_CIO > 0 
			OR cd.wRealOutstanding_F > 0 
			OR cd.wRealOutstanding_Y > 0
			OR cd.wRealOutstanding_POKER > 0) 
			AND wMthInterestAmt > 0

		
			SET @tmpAmt = 0

			------------------------------------------------------------------------------------------------------------------
			
			--SELECT N'對扣不同類後',* FROM #tmpAgentCredit_Dtl cd 
			--WHERE wAgentLevel = @sLoopCount
			--AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)

			--UPDATE 未過期/過期數
			UPDATE cd SET
		
			--cd.wRealOutstanding_CAP_N = CASE WHEN cd.wRealOutstanding_CAP >= cd.wRealOutstanding_CAP_N THEN cd.wRealOutstanding_CAP_N ELSE cd.wRealOutstanding_CAP END 
			--,cd.wRealOutstanding_IOU_N = CASE WHEN cd.wRealOutstanding_IOU >= cd.wRealOutstanding_IOU_N THEN cd.wRealOutstanding_IOU_N ELSE cd.wRealOutstanding_IOU END
			--,cd.wRealOutstanding_CH_N = CASE WHEN cd.wRealOutstanding_CH >= cd.wRealOutstanding_CH_N THEN cd.wRealOutstanding_CH_N ELSE cd.wRealOutstanding_CH END
			--,cd.wRealOutstanding_Y_N = CASE WHEN cd.wRealOutstanding_Y >= cd.wRealOutstanding_Y_N THEN cd.wRealOutstanding_Y_N ELSE cd.wRealOutstanding_Y END
			--,cd.wRealOutstanding_F_N = CASE WHEN cd.wRealOutstanding_F >= cd.wRealOutstanding_F_N THEN cd.wRealOutstanding_F_N ELSE cd.wRealOutstanding_F END

			--,cd.wRealOutstanding_CAP_OD = CASE WHEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N > 0 THEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_N ELSE 0 END
			--,cd.wRealOutstanding_IOU_OD = CASE WHEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_N > 0 THEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_N ELSE 0 END
			--,cd.wRealOutstanding_CH_OD = CASE WHEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N > 0 THEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_N ELSE 0 END
			--,cd.wRealOutstanding_Y_OD = CASE WHEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N > 0 THEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_N ELSE 0 END
			--,cd.wRealOutstanding_F_OD = CASE WHEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N > 0 THEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_N ELSE 0 END

			cd.wRealOutstanding_CAP_OD = CASE WHEN cd.wRealOutstanding_CAP >= cd.wRealOutstanding_CAP_OD THEN cd.wRealOutstanding_CAP_OD ELSE cd.wRealOutstanding_CAP END
			,cd.wRealOutstanding_MTH_OD = CASE WHEN cd.wRealOutstanding_MTH >= cd.wRealOutstanding_MTH_OD THEN cd.wRealOutstanding_MTH_OD ELSE cd.wRealOutstanding_MTH END
			,cd.wRealOutstanding_MASTER_OD = CASE WHEN cd.wRealOutstanding_MASTER >= cd.wRealOutstanding_MASTER_OD THEN cd.wRealOutstanding_MASTER_OD ELSE cd.wRealOutstanding_MASTER END
			,cd.wRealOutstanding_CREDIT_OD = CASE WHEN cd.wRealOutstanding_CREDIT >= cd.wRealOutstanding_CREDIT_OD THEN cd.wRealOutstanding_CREDIT_OD ELSE cd.wRealOutstanding_CREDIT END
			,cd.wRealOutstanding_IOU_OD = CASE WHEN cd.wRealOutstanding_IOU >= cd.wRealOutstanding_IOU_OD THEN cd.wRealOutstanding_IOU_OD ELSE cd.wRealOutstanding_IOU END
			,cd.wRealOutstanding_CIO_OD = CASE WHEN cd.wRealOutstanding_CIO >= cd.wRealOutstanding_CIO_OD THEN cd.wRealOutstanding_CIO_OD ELSE cd.wRealOutstanding_CIO END
			,cd.wRealOutstanding_CH_OD = CASE WHEN cd.wRealOutstanding_CH >= cd.wRealOutstanding_CH_OD THEN cd.wRealOutstanding_CH_OD ELSE cd.wRealOutstanding_CH END
			,cd.wRealOutstanding_Y_OD = CASE WHEN cd.wRealOutstanding_Y >= cd.wRealOutstanding_Y_OD THEN cd.wRealOutstanding_Y_OD ELSE cd.wRealOutstanding_Y END
			,cd.wRealOutstanding_F_OD = CASE WHEN cd.wRealOutstanding_F >= cd.wRealOutstanding_F_OD THEN cd.wRealOutstanding_F_OD ELSE cd.wRealOutstanding_F END
			,cd.wRealOutstanding_POKER_OD = CASE WHEN cd.wRealOutstanding_POKER >= cd.wRealOutstanding_POKER_OD THEN cd.wRealOutstanding_POKER_OD ELSE cd.wRealOutstanding_POKER END

			,cd.wRealOutstanding_CAP_N = CASE WHEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_OD > 0 THEN cd.wRealOutstanding_CAP - cd.wRealOutstanding_CAP_OD ELSE 0 END 
			,cd.wRealOutstanding_MTH_N = CASE WHEN cd.wRealOutstanding_MTH - cd.wRealOutstanding_MTH_OD > 0 THEN cd.wRealOutstanding_MTH - cd.wRealOutstanding_MTH_OD ELSE 0 END 
			,cd.wRealOutstanding_MASTER_N = CASE WHEN cd.wRealOutstanding_MASTER - cd.wRealOutstanding_MASTER_OD > 0 THEN cd.wRealOutstanding_MASTER - cd.wRealOutstanding_MASTER_OD ELSE 0 END 
			,cd.wRealOutstanding_CREDIT_N = CASE WHEN cd.wRealOutstanding_CREDIT - cd.wRealOutstanding_CREDIT_OD > 0 THEN cd.wRealOutstanding_CREDIT - cd.wRealOutstanding_CREDIT_OD ELSE 0 END 
			,cd.wRealOutstanding_IOU_N = CASE WHEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_OD > 0 THEN cd.wRealOutstanding_IOU - cd.wRealOutstanding_IOU_OD ELSE 0 END
			,cd.wRealOutstanding_CIO_N = CASE WHEN cd.wRealOutstanding_CIO - cd.wRealOutstanding_CIO_OD > 0 THEN cd.wRealOutstanding_CIO - cd.wRealOutstanding_CIO_OD ELSE 0 END
			,cd.wRealOutstanding_CH_N = CASE WHEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_OD > 0 THEN cd.wRealOutstanding_CH - cd.wRealOutstanding_CH_OD ELSE 0 END
			,cd.wRealOutstanding_Y_N = CASE WHEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_OD > 0 THEN cd.wRealOutstanding_Y - cd.wRealOutstanding_Y_OD ELSE 0 END
			,cd.wRealOutstanding_F_N = CASE WHEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_OD > 0 THEN cd.wRealOutstanding_F - cd.wRealOutstanding_F_OD ELSE 0 END
			,cd.wRealOutstanding_POKER_N = CASE WHEN cd.wRealOutstanding_POKER - cd.wRealOutstanding_POKER_OD > 0 THEN cd.wRealOutstanding_POKER - cd.wRealOutstanding_POKER_OD ELSE 0 END

			FROM #tmpAgentCredit_Dtl cd 
			WHERE wAgentLevel = @sLoopCount

			------------------------------------------------------------------------------------------------------------------
			-- JOIN to up lv agent

			;WITH cte_downAgent AS (
				SELECT lv.wUpLvlAgentCodeIn, cd.* 
				FROM #tmpAgentCredit_Dtl cd 
				INNER JOIN #tmpAgentLvl_ASCV2 lv
				ON cd.wAgentCodeIn = lv.wAgentCodeIn
				WHERE cd.wAgentLevel = @sLoopCount
				AND (cd.wRealOutstanding_CAP > 0 
				OR cd.wRealOutstanding_MTH > 0 
				OR cd.wRealOutstanding_MASTER > 0 
				OR cd.wRealOutstanding_CREDIT > 0 
				OR cd.wRealOutstanding_IOU > 0
				OR cd.wRealOutstanding_CIO > 0 
				OR cd.wRealOutstanding_Y > 0 
				OR cd.wRealOutstanding_F > 0
				OR cd.wRealOutstanding_POKER > 0
				OR cd.wTTLOutstanding_CAP > 0 
				OR cd.wTTLOutstanding_MTH > 0 
				OR cd.wTTLOutstanding_MASTER > 0 
				OR cd.wTTLOutstanding_CREDIT > 0 
				OR cd.wTTLOutstanding_IOU > 0
				OR cd.wTTLOutstanding_CIO > 0 
				OR cd.wTTLOutstanding_Y > 0 
				OR cd.wTTLOutstanding_F > 0 
				OR cd.wTTLOutstanding_POKER > 0 
				OR cd.wTTLFreezeAmt > 0 
				OR cd.wTTLIOUFreezeAmt > 0 
				OR cd.wTTLIOUFreezeAmt_OD > 0)
				AND (lv.wIsDirectCreditAcc = 'N' OR (@sTopAgentLevel = 1 AND @pAddToTop = 'Y'))
			), cte_downAgent_Sum AS (
				SELECT wUpLvlAgentCodeIn
				, SUM(wTTLFreezeAmt) AS wTTLFreezeAmt

				, SUM(wTTLIOUFreezeAmt) AS wTTLIOUFreezeAmt
				, SUM(wTTLIOUFreezeAmt_OD) AS wTTLIOUFreezeAmt_OD

				------------------------------------------------------------
				
				, SUM(wOtherIOUFreezeAmt_CAP) AS wOtherIOUFreezeAmt_CAP
				, SUM(wOtherIOUFreezeAmt_MTH) AS wOtherIOUFreezeAmt_MTH
				, SUM(wOtherIOUFreezeAmt_MASTER) AS wOtherIOUFreezeAmt_MASTER
				, SUM(wOtherIOUFreezeAmt_CREDIT) AS wOtherIOUFreezeAmt_CREDIT
				, SUM(wOtherIOUFreezeAmt_IOU) AS wOtherIOUFreezeAmt_IOU
				, SUM(wOtherIOUFreezeAmt_CIO) AS wOtherIOUFreezeAmt_CIO
				, SUM(wOtherIOUFreezeAmt_CH) AS wOtherIOUFreezeAmt_CH 
				, SUM(wOtherIOUFreezeAmt_Y) AS wOtherIOUFreezeAmt_Y
				, SUM(wOtherIOUFreezeAmt_F) AS wOtherIOUFreezeAmt_F
				, SUM(wOtherIOUFreezeAmt_POKER) AS wOtherIOUFreezeAmt_POKER

				, SUM(wOtherIOUFreezeAmt_CAP_N) AS wOtherIOUFreezeAmt_CAP_N
				, SUM(wOtherIOUFreezeAmt_MTH_N) AS wOtherIOUFreezeAmt_MTH_N
				, SUM(wOtherIOUFreezeAmt_MASTER_N) AS wOtherIOUFreezeAmt_MASTER_N
				, SUM(wOtherIOUFreezeAmt_CREDIT_N) AS wOtherIOUFreezeAmt_CREDIT_N
				, SUM(wOtherIOUFreezeAmt_IOU_N) AS wOtherIOUFreezeAmt_IOU_N
				, SUM(wOtherIOUFreezeAmt_CIO_N) AS wOtherIOUFreezeAmt_CIO_N
				, SUM(wOtherIOUFreezeAmt_CH_N) AS wOtherIOUFreezeAmt_CH_N
				, SUM(wOtherIOUFreezeAmt_Y_N) AS wOtherIOUFreezeAmt_Y_N
				, SUM(wOtherIOUFreezeAmt_F_N) AS wOtherIOUFreezeAmt_F_N
				, SUM(wOtherIOUFreezeAmt_POKER_N) AS wOtherIOUFreezeAmt_POKER_N

				, SUM(wOtherIOUFreezeAmt_CAP_OD) AS wOtherIOUFreezeAmt_CAP_OD
				, SUM(wOtherIOUFreezeAmt_MTH_OD) AS wOtherIOUFreezeAmt_MTH_OD
				, SUM(wOtherIOUFreezeAmt_MASTER_OD) AS wOtherIOUFreezeAmt_MASTER_OD
				, SUM(wOtherIOUFreezeAmt_CREDIT_OD) AS wOtherIOUFreezeAmt_CREDIT_OD
				, SUM(wOtherIOUFreezeAmt_IOU_OD) AS wOtherIOUFreezeAmt_IOU_OD
				, SUM(wOtherIOUFreezeAmt_CIO_OD) AS wOtherIOUFreezeAmt_CIO_OD
				, SUM(wOtherIOUFreezeAmt_CH_OD) AS wOtherIOUFreezeAmt_CH_OD
				, SUM(wOtherIOUFreezeAmt_Y_OD) AS wOtherIOUFreezeAmt_Y_OD
				, SUM(wOtherIOUFreezeAmt_F_OD) AS wOtherIOUFreezeAmt_F_OD
				, SUM(wOtherIOUFreezeAmt_POKER_OD) AS wOtherIOUFreezeAmt_POKER_OD

				------------------------------------------------------------

				, SUM(wTTLOutstanding_CAP) AS wTTLOutstanding_CAP 
				, SUM(wTTLOutstanding_MTH) AS wTTLOutstanding_MTH 
				, SUM(wTTLOutstanding_MASTER) AS wTTLOutstanding_MASTER 
				, SUM(wTTLOutstanding_CREDIT) AS wTTLOutstanding_CREDIT
				, SUM(wTTLOutstanding_IOU) AS wTTLOutstanding_IOU
				, SUM(wTTLOutstanding_CIO) AS wTTLOutstanding_CIO
				, SUM(wTTLOutstanding_Y) AS wTTLOutstanding_Y
				, SUM(wTTLOutstanding_F) AS wTTLOutstanding_F
				, SUM(wTTLOutstanding_POKER) AS wTTLOutstanding_POKER
					   
				, SUM(wTTLOutstanding_CAP_N) AS wTTLOutstanding_CAP_N
				, SUM(wTTLOutstanding_MTH_N) AS wTTLOutstanding_MTH_N 
				, SUM(wTTLOutstanding_MASTER_N) AS wTTLOutstanding_MASTER_N
				, SUM(wTTLOutstanding_CREDIT_N) AS wTTLOutstanding_CREDIT_N 
				, SUM(wTTLOutstanding_IOU_N) AS wTTLOutstanding_IOU_N
				, SUM(wTTLOutstanding_CIO_N) AS wTTLOutstanding_CIO_N
				, SUM(wTTLOutstanding_Y_N) AS wTTLOutstanding_Y_N
				, SUM(wTTLOutstanding_F_N) AS wTTLOutstanding_F_N
				, SUM(wTTLOutstanding_POKER_N) AS wTTLOutstanding_POKER_N
					   
				, SUM(wTTLOutstanding_CAP_OD) AS wTTLOutstanding_CAP_OD
				, SUM(wTTLOutstanding_MTH_OD) AS wTTLOutstanding_MTH_OD 
				, SUM(wTTLOutstanding_MASTER_OD) AS wTTLOutstanding_MASTER_OD
				, SUM(wTTLOutstanding_CREDIT_OD) AS wTTLOutstanding_CREDIT_OD
				, SUM(wTTLOutstanding_IOU_OD) AS wTTLOutstanding_IOU_OD
				, SUM(wTTLOutstanding_CIO_OD) AS wTTLOutstanding_CIO_OD
				, SUM(wTTLOutstanding_Y_OD) AS wTTLOutstanding_Y_OD
				, SUM(wTTLOutstanding_F_OD) AS wTTLOutstanding_F_OD
				, SUM(wTTLOutstanding_POKER_OD) AS wTTLOutstanding_POKER_OD

				, SUM(wTTLOutstanding_Y_loan) AS wTTLOutstanding_Y_loan
				, SUM(wTTLOutstanding_Y_N_loan) AS wTTLOutstanding_Y_N_loan
				, SUM(wTTLOutstanding_Y_OD_loan) AS wTTLOutstanding_Y_OD_loan
				, SUM(wTTLOutstanding_Y_Store) AS wTTLOutstanding_Y_Store
				, SUM(wTTLOutstanding_Y_NSettle) AS wTTLOutstanding_Y_NSettle
				  
				, SUM(wTTLOutstanding_F_loan) AS wTTLOutstanding_F_loan
				, SUM(wTTLOutstanding_F_N_loan) AS wTTLOutstanding_F_N_loan
				, SUM(wTTLOutstanding_F_OD_loan) AS wTTLOutstanding_F_OD_loan
				, SUM(wTTLOutstanding_F_Store) AS wTTLOutstanding_F_Store
				, SUM(wTTLOutstanding_F_NSettle) AS wTTLOutstanding_F_NSettle	
				------------------------------------------------------------
				
				, SUM(wRealOutstanding_CAP) AS wRealOutstanding_CAP 
				, SUM(wRealOutstanding_MTH) AS wRealOutstanding_MTH
				, SUM(wRealOutstanding_MASTER) AS wRealOutstanding_MASTER
				, SUM(wRealOutstanding_CREDIT) AS wRealOutstanding_CREDIT
				, SUM(wRealOutstanding_IOU) AS wRealOutstanding_IOU
				, SUM(wRealOutstanding_CIO) AS wRealOutstanding_CIO
				, SUM(wRealOutstanding_Y) AS wRealOutstanding_Y
				, SUM(wRealOutstanding_F) AS wRealOutstanding_F
				, SUM(wRealOutstanding_POKER) AS wRealOutstanding_POKER

				, SUM(wRealOutstanding_CAP_N) AS wRealOutstanding_CAP_N
				, SUM(wRealOutstanding_MTH_N) AS wRealOutstanding_MTH_N
				, SUM(wRealOutstanding_MASTER_N) AS wRealOutstanding_MASTER_N
				, SUM(wRealOutstanding_CREDIT_N) AS wRealOutstanding_CREDIT_N
				, SUM(wRealOutstanding_IOU_N) AS wRealOutstanding_IOU_N
				, SUM(wRealOutstanding_CIO_N) AS wRealOutstanding_CIO_N
				, SUM(wRealOutstanding_Y_N) AS wRealOutstanding_Y_N
				, SUM(wRealOutstanding_F_N) AS wRealOutstanding_F_N
				, SUM(wRealOutstanding_POKER_N) AS wRealOutstanding_POKER_N

				, SUM(wRealOutstanding_CAP_OD) AS wRealOutstanding_CAP_OD
				, SUM(wRealOutstanding_MTH_OD) AS wRealOutstanding_MTH_OD
				, SUM(wRealOutstanding_MASTER_OD) AS wRealOutstanding_MASTER_OD
				, SUM(wRealOutstanding_CREDIT_OD) AS wRealOutstanding_CREDIT_OD
				, SUM(wRealOutstanding_IOU_OD) AS wRealOutstanding_IOU_OD
				, SUM(wRealOutstanding_CIO_OD) AS wRealOutstanding_CIO_OD
				, SUM(wRealOutstanding_Y_OD) AS wRealOutstanding_Y_OD
				, SUM(wRealOutstanding_F_OD) AS wRealOutstanding_F_OD
				, SUM(wRealOutstanding_POKER_OD) AS wRealOutstanding_POKER_OD
				FROM cte_downAgent
				GROUP BY wUpLvlAgentCodeIn
			)

			UPDATE cd SET 
			cd.wTTLFreezeAmt = cd.wTTLFreezeAmt + da.wTTLFreezeAmt

			,cd.wTTLIOUFreezeAmt = cd.wTTLIOUFreezeAmt + da.wTTLIOUFreezeAmt
			,cd.wTTLIOUFreezeAmt_OD = cd.wTTLIOUFreezeAmt_OD + da.wTTLIOUFreezeAmt_OD
			
			,cd.wOtherIOUFreezeAmt_CAP = cd.wOtherIOUFreezeAmt_CAP + da.wOtherIOUFreezeAmt_CAP
			,cd.wOtherIOUFreezeAmt_MTH = cd.wOtherIOUFreezeAmt_MTH + da.wOtherIOUFreezeAmt_MTH
			,cd.wOtherIOUFreezeAmt_MASTER = cd.wOtherIOUFreezeAmt_MASTER + da.wOtherIOUFreezeAmt_MASTER
			,cd.wOtherIOUFreezeAmt_CREDIT = cd.wOtherIOUFreezeAmt_CREDIT + da.wOtherIOUFreezeAmt_CREDIT
			,cd.wOtherIOUFreezeAmt_IOU = cd.wOtherIOUFreezeAmt_IOU + da.wOtherIOUFreezeAmt_IOU
			,cd.wOtherIOUFreezeAmt_CIO = cd.wOtherIOUFreezeAmt_CIO + da.wOtherIOUFreezeAmt_CIO
			,cd.wOtherIOUFreezeAmt_CH = cd.wOtherIOUFreezeAmt_CH + da.wOtherIOUFreezeAmt_CH
			,cd.wOtherIOUFreezeAmt_Y = cd.wOtherIOUFreezeAmt_Y + da.wOtherIOUFreezeAmt_Y
			,cd.wOtherIOUFreezeAmt_F = cd.wOtherIOUFreezeAmt_F + da.wOtherIOUFreezeAmt_F
			,cd.wOtherIOUFreezeAmt_POKER = cd.wOtherIOUFreezeAmt_POKER + da.wOtherIOUFreezeAmt_POKER

			,cd.wOtherIOUFreezeAmt_CAP_N = cd.wOtherIOUFreezeAmt_CAP_N + da.wOtherIOUFreezeAmt_CAP_N
			,cd.wOtherIOUFreezeAmt_MTH_N = cd.wOtherIOUFreezeAmt_MTH_N + da.wOtherIOUFreezeAmt_MTH_N
			,cd.wOtherIOUFreezeAmt_MASTER_N = cd.wOtherIOUFreezeAmt_MASTER_N + da.wOtherIOUFreezeAmt_MASTER_N
			,cd.wOtherIOUFreezeAmt_CREDIT_N = cd.wOtherIOUFreezeAmt_CREDIT_N + da.wOtherIOUFreezeAmt_CREDIT_N
			,cd.wOtherIOUFreezeAmt_IOU_N = cd.wOtherIOUFreezeAmt_IOU_N + da.wOtherIOUFreezeAmt_IOU_N
			,cd.wOtherIOUFreezeAmt_CIO_N = cd.wOtherIOUFreezeAmt_CIO_N + da.wOtherIOUFreezeAmt_CIO_N
			,cd.wOtherIOUFreezeAmt_CH_N = cd.wOtherIOUFreezeAmt_CH_N + da.wOtherIOUFreezeAmt_CH_N
			,cd.wOtherIOUFreezeAmt_Y_N = cd.wOtherIOUFreezeAmt_Y_N + da.wOtherIOUFreezeAmt_Y_N
			,cd.wOtherIOUFreezeAmt_F_N = cd.wOtherIOUFreezeAmt_F_N + da.wOtherIOUFreezeAmt_F_N
			,cd.wOtherIOUFreezeAmt_POKER_N = cd.wOtherIOUFreezeAmt_POKER_N + da.wOtherIOUFreezeAmt_POKER_N

			,cd.wOtherIOUFreezeAmt_CAP_OD = cd.wOtherIOUFreezeAmt_CAP_OD + da.wOtherIOUFreezeAmt_CAP_OD
			,cd.wOtherIOUFreezeAmt_MTH_OD = cd.wOtherIOUFreezeAmt_MTH_OD + da.wOtherIOUFreezeAmt_MTH_OD
			,cd.wOtherIOUFreezeAmt_MASTER_OD = cd.wOtherIOUFreezeAmt_MASTER_OD + da.wOtherIOUFreezeAmt_MASTER_OD
			,cd.wOtherIOUFreezeAmt_CREDIT_OD = cd.wOtherIOUFreezeAmt_CREDIT_OD + da.wOtherIOUFreezeAmt_CREDIT_OD
			,cd.wOtherIOUFreezeAmt_IOU_OD = cd.wOtherIOUFreezeAmt_IOU_OD + da.wOtherIOUFreezeAmt_IOU_OD
			,cd.wOtherIOUFreezeAmt_CIO_OD = cd.wOtherIOUFreezeAmt_CIO_OD + da.wOtherIOUFreezeAmt_CIO_OD
			,cd.wOtherIOUFreezeAmt_CH_OD = cd.wOtherIOUFreezeAmt_CH_OD + da.wOtherIOUFreezeAmt_CH_OD
			,cd.wOtherIOUFreezeAmt_Y_OD = cd.wOtherIOUFreezeAmt_Y_OD + da.wOtherIOUFreezeAmt_Y_OD
			,cd.wOtherIOUFreezeAmt_F_OD = cd.wOtherIOUFreezeAmt_F_OD + da.wOtherIOUFreezeAmt_F_OD
			,cd.wOtherIOUFreezeAmt_POKER_OD = cd.wOtherIOUFreezeAmt_POKER_OD + da.wOtherIOUFreezeAmt_POKER_OD

			------------------------------------------------------------

			,cd.wTTLOutstanding_CAP = cd.wTTLOutstanding_CAP + da.wTTLOutstanding_CAP
			,cd.wTTLOutstanding_MTH = cd.wTTLOutstanding_MTH + da.wTTLOutstanding_MTH
			,cd.wTTLOutstanding_MASTER = cd.wTTLOutstanding_MASTER + da.wTTLOutstanding_MASTER
			,cd.wTTLOutstanding_CREDIT = cd.wTTLOutstanding_CREDIT + da.wTTLOutstanding_CREDIT
			,cd.wTTLOutstanding_IOU = cd.wTTLOutstanding_IOU + da.wTTLOutstanding_IOU
			,cd.wTTLOutstanding_CIO = cd.wTTLOutstanding_CIO + da.wTTLOutstanding_CIO
			,cd.wTTLOutstanding_Y = cd.wTTLOutstanding_Y + da.wTTLOutstanding_Y
			,cd.wTTLOutstanding_F = cd.wTTLOutstanding_F + da.wTTLOutstanding_F
			,cd.wTTLOutstanding_POKER = cd.wTTLOutstanding_POKER + da.wTTLOutstanding_POKER
		
			,cd.wTTLOutstanding_CAP_N = cd.wTTLOutstanding_CAP_N + da.wTTLOutstanding_CAP_N
			,cd.wTTLOutstanding_MTH_N = cd.wTTLOutstanding_MTH_N + da.wTTLOutstanding_MTH_N
			,cd.wTTLOutstanding_MASTER_N = cd.wTTLOutstanding_MASTER_N + da.wTTLOutstanding_MASTER_N
			,cd.wTTLOutstanding_CREDIT_N = cd.wTTLOutstanding_CREDIT_N + da.wTTLOutstanding_CREDIT_N
			,cd.wTTLOutstanding_IOU_N = cd.wTTLOutstanding_IOU_N + da.wTTLOutstanding_IOU_N
			,cd.wTTLOutstanding_CIO_N = cd.wTTLOutstanding_CIO_N + da.wTTLOutstanding_CIO_N
			,cd.wTTLOutstanding_Y_N = cd.wTTLOutstanding_Y_N + da.wTTLOutstanding_Y_N
			,cd.wTTLOutstanding_F_N = cd.wTTLOutstanding_F_N + da.wTTLOutstanding_F_N
			,cd.wTTLOutstanding_POKER_N = cd.wTTLOutstanding_POKER_N + da.wTTLOutstanding_POKER_N

			,cd.wTTLOutstanding_CAP_OD = cd.wTTLOutstanding_CAP_OD + da.wTTLOutstanding_CAP_OD
			,cd.wTTLOutstanding_MTH_OD = cd.wTTLOutstanding_MTH_OD + da.wTTLOutstanding_MTH_OD
			,cd.wTTLOutstanding_MASTER_OD = cd.wTTLOutstanding_MASTER_OD + da.wTTLOutstanding_MASTER_OD
			,cd.wTTLOutstanding_CREDIT_OD = cd.wTTLOutstanding_CREDIT_OD + da.wTTLOutstanding_CREDIT_OD
			,cd.wTTLOutstanding_IOU_OD = cd.wTTLOutstanding_IOU_OD + da.wTTLOutstanding_IOU_OD
			,cd.wTTLOutstanding_CIO_OD = cd.wTTLOutstanding_CIO_OD + da.wTTLOutstanding_CIO_OD
			,cd.wTTLOutstanding_Y_OD = cd.wTTLOutstanding_Y_OD + da.wTTLOutstanding_Y_OD
			,cd.wTTLOutstanding_F_OD = cd.wTTLOutstanding_F_OD + da.wTTLOutstanding_F_OD
			,cd.wTTLOutstanding_POKER_OD = cd.wTTLOutstanding_POKER_OD + da.wTTLOutstanding_POKER_OD

			,cd.wTTLOutstanding_Y_loan = cd.wTTLOutstanding_Y_loan + da.wTTLOutstanding_Y_loan
			,cd.wTTLOutstanding_Y_N_loan = cd.wTTLOutstanding_Y_N_loan + da.wTTLOutstanding_Y_N_loan
			,cd.wTTLOutstanding_Y_OD_loan = cd.wTTLOutstanding_Y_OD_loan + da.wTTLOutstanding_Y_OD_loan
			,cd.wTTLOutstanding_Y_Store = cd.wTTLOutstanding_Y_Store + da.wTTLOutstanding_Y_Store
			,cd.wTTLOutstanding_Y_NSettle = cd.wTTLOutstanding_Y_NSettle + da.wTTLOutstanding_Y_NSettle
								
			,cd.wTTLOutstanding_F_loan = cd.wTTLOutstanding_F_loan + da.wTTLOutstanding_F_loan
			,cd.wTTLOutstanding_F_N_loan = cd.wTTLOutstanding_F_N_loan + da.wTTLOutstanding_F_N_loan
			,cd.wTTLOutstanding_F_OD_loan = cd.wTTLOutstanding_F_OD_loan + da.wTTLOutstanding_F_OD_loan
			,cd.wTTLOutstanding_F_Store = cd.wTTLOutstanding_F_Store + da.wTTLOutstanding_F_Store
			,cd.wTTLOutstanding_F_NSettle = cd.wTTLOutstanding_F_NSettle + da.wTTLOutstanding_F_NSettle

			,cd.wRealOutstanding_CAP = cd.wRealOutstanding_CAP + da.wRealOutstanding_CAP
			,cd.wRealOutstanding_MTH = cd.wRealOutstanding_MTH + da.wRealOutstanding_MTH
			,cd.wRealOutstanding_MASTER = cd.wRealOutstanding_MASTER + da.wRealOutstanding_MASTER
			,cd.wRealOutstanding_CREDIT = cd.wRealOutstanding_CREDIT + da.wRealOutstanding_CREDIT
			,cd.wRealOutstanding_IOU = cd.wRealOutstanding_IOU + da.wRealOutstanding_IOU
			,cd.wRealOutstanding_CIO = cd.wRealOutstanding_CIO + da.wRealOutstanding_CIO
			,cd.wRealOutstanding_Y = cd.wRealOutstanding_Y + da.wRealOutstanding_Y
			,cd.wRealOutstanding_F = cd.wRealOutstanding_F + da.wRealOutstanding_F
			,cd.wRealOutstanding_POKER = cd.wRealOutstanding_POKER + da.wRealOutstanding_POKER

			,cd.wRealOutstanding_CAP_N = cd.wRealOutstanding_CAP_N + da.wRealOutstanding_CAP_N
			,cd.wRealOutstanding_MTH_N = cd.wRealOutstanding_MTH_N + da.wRealOutstanding_MTH_N
			,cd.wRealOutstanding_MASTER_N = cd.wRealOutstanding_MASTER_N + da.wRealOutstanding_MASTER_N
			,cd.wRealOutstanding_CREDIT_N = cd.wRealOutstanding_CREDIT_N + da.wRealOutstanding_CREDIT_N
			,cd.wRealOutstanding_IOU_N = cd.wRealOutstanding_IOU_N + da.wRealOutstanding_IOU_N
			,cd.wRealOutstanding_CIO_N = cd.wRealOutstanding_CIO_N + da.wRealOutstanding_CIO_N
			,cd.wRealOutstanding_Y_N = cd.wRealOutstanding_Y_N + da.wRealOutstanding_Y_N
			,cd.wRealOutstanding_F_N = cd.wRealOutstanding_F_N + da.wRealOutstanding_F_N
			,cd.wRealOutstanding_POKER_N = cd.wRealOutstanding_POKER_N + da.wRealOutstanding_POKER_N

			,cd.wRealOutstanding_CAP_OD = cd.wRealOutstanding_CAP_OD + da.wRealOutstanding_CAP_OD
			,cd.wRealOutstanding_MTH_OD = cd.wRealOutstanding_MTH_OD + da.wRealOutstanding_MTH_OD
			,cd.wRealOutstanding_MASTER_OD = cd.wRealOutstanding_MASTER_OD + da.wRealOutstanding_MASTER_OD
			,cd.wRealOutstanding_CREDIT_OD = cd.wRealOutstanding_CREDIT_OD + da.wRealOutstanding_CREDIT_OD
			,cd.wRealOutstanding_IOU_OD = cd.wRealOutstanding_IOU_OD + da.wRealOutstanding_IOU_OD
			,cd.wRealOutstanding_CIO_OD = cd.wRealOutstanding_CIO_OD + da.wRealOutstanding_CIO_OD
			,cd.wRealOutstanding_Y_OD = cd.wRealOutstanding_Y_OD + da.wRealOutstanding_Y_OD
			,cd.wRealOutstanding_F_OD = cd.wRealOutstanding_F_OD + da.wRealOutstanding_F_OD
			,cd.wRealOutstanding_POKER_OD = cd.wRealOutstanding_POKER_OD + da.wRealOutstanding_POKER_OD
			FROM cte_downAgent_Sum da
			INNER JOIN #tmpAgentCredit_Dtl cd
			ON da.wUpLvlAgentCodeIn = cd.wAgentCodeIn

			--已扣減----------------------------------------------------------------------------------------------------------------------

			INSERT INTO #GetAgentSummaryCredit_Dtl_V2_ResultData_After
					(	wAgentCodeIn ,
						wAgentCode ,
						wAgentCode_Display ,
						wAgentCName ,
						wAgentLevel ,

						wUpLvlAgentCodeIn ,
						wUpLvlAgentCode_Display ,
						wUpLvlCName ,
						  	
						wCreditAmt ,
						wCapitalAmt ,
						wMthInterestAmt ,
						wCreditCapitalAmt ,
						wCashLoanAmt ,
						wMasterCasinoCreditAmt ,
						wEXPCreditAmt ,
						wTTLEXPCreditAmt ,
						wCreditAmtYellow ,
						wCreditAmtForeign ,
						wPokerCreditAmt,
						  
						wFreezeAmt ,
						wTTLFreezeAmt,
						  
						wIOUFreezeAmt ,
						wIOUFreezeAmt_OD ,

						wTTLIOUFreezeAmt ,
						wTTLIOUFreezeAmt_OD ,
						  
						wOutstanding_CAP ,
						wOutstanding_MTH ,
						wOutstanding_MASTER ,
						wOutstanding_CREDIT ,
						wOutstanding_IOU ,
						wOutstanding_CIO ,
						wOutstanding_CH ,
						wOutstanding_Y ,
						wOutstanding_Y_loan ,
						wOutstanding_Y_Store ,
						wOutstanding_Y_NSettle ,
						wOutstanding_F ,
						wOutstanding_F_loan ,
						wOutstanding_F_Store ,
						wOutstanding_F_NSettle ,
						wOutstanding_POKER,

						wOutstanding_CAP_N ,
						wOutstanding_MTH_N ,
						wOutstanding_MASTER_N ,
						wOutstanding_CREDIT_N ,
						wOutstanding_IOU_N ,
						wOutstanding_CIO_N ,
						wOutstanding_CH_N ,
						wOutstanding_Y_N ,
						wOutstanding_Y_N_loan ,
						wOutstanding_F_N ,
						wOutstanding_F_N_loan ,
						wOutstanding_POKER_N ,

						wOutstanding_CAP_OD ,
						wOutstanding_MTH_OD ,
						wOutstanding_MASTER_OD ,
						wOutstanding_CREDIT_OD ,
						wOutstanding_IOU_OD ,
						wOutstanding_CIO_OD ,
						wOutstanding_CH_OD ,
						wOutstanding_Y_OD ,
						wOutstanding_Y_OD_loan ,
						wOutstanding_F_OD ,
						wOutstanding_F_OD_loan ,
						wOutstanding_POKER_OD ,

						----------------------------------

						wTTLOutstanding_CAP ,
						wTTLOutstanding_MTH ,
						wTTLOutstanding_MASTER ,
						wTTLOutstanding_CREDIT ,
						wTTLOutstanding_IOU ,
						wTTLOutstanding_CIO ,
						wTTLOutstanding_CH ,
						wTTLOutstanding_Y ,
						wTTLOutstanding_Y_loan ,
						wTTLOutstanding_Y_Store ,
						wTTLOutstanding_Y_NSettle ,
						wTTLOutstanding_F ,
						wTTLOutstanding_F_loan ,
						wTTLOutstanding_F_Store ,
						wTTLOutstanding_F_NSettle ,
						wTTLOutstanding_POKER ,

						wTTLOutstanding_CAP_N ,
						wTTLOutstanding_MTH_N ,
						wTTLOutstanding_MASTER_N ,
						wTTLOutstanding_CREDIT_N ,
						wTTLOutstanding_IOU_N ,
						wTTLOutstanding_CIO_N ,
						wTTLOutstanding_CH_N ,
						wTTLOutstanding_Y_N ,
						wTTLOutstanding_Y_N_loan ,
						wTTLOutstanding_F_N ,
						wTTLOutstanding_F_N_loan ,
						wTTLOutstanding_POKER_N ,

						wTTLOutstanding_CAP_OD ,
						wTTLOutstanding_MTH_OD ,
						wTTLOutstanding_MASTER_OD ,
						wTTLOutstanding_CREDIT_OD ,
						wTTLOutstanding_IOU_OD ,
						wTTLOutstanding_CIO_OD ,
						wTTLOutstanding_CH_OD ,
						wTTLOutstanding_Y_OD ,
						wTTLOutstanding_Y_OD_loan ,
						wTTLOutstanding_F_OD ,
						wTTLOutstanding_F_OD_loan ,
						wTTLOutstanding_POKER_OD ,

						----------------------------------

						wRealOutstanding_CAP ,
						wRealOutstanding_MTH ,
						wRealOutstanding_MASTER ,
						wRealOutstanding_CREDIT ,
						wRealOutstanding_IOU ,
						wRealOutstanding_CIO ,
						wRealOutstanding_CH ,
						wRealOutstanding_Y ,
						wRealOutstanding_F ,
						wRealOutstanding_POKER ,

						wRealOutstanding_CAP_N ,
						wRealOutstanding_MTH_N ,
						wRealOutstanding_MASTER_N ,
						wRealOutstanding_CREDIT_N ,
						wRealOutstanding_IOU_N ,
						wRealOutstanding_CIO_N ,
						wRealOutstanding_CH_N ,
						wRealOutstanding_Y_N ,
						wRealOutstanding_F_N ,
						wRealOutstanding_POKER_N ,

						wRealOutstanding_CAP_OD ,
						wRealOutstanding_MTH_OD ,
						wRealOutstanding_MASTER_OD ,
						wRealOutstanding_CREDIT_OD ,
						wRealOutstanding_IOU_OD ,
						wRealOutstanding_CIO_OD ,
						wRealOutstanding_CH_OD ,
						wRealOutstanding_Y_OD ,
						wRealOutstanding_F_OD ,
						wRealOutstanding_POKER_OD 
					)
			
			SELECT 
			cd.wAgentCodeIn	
			,ag.wAgentCode
			,ag.wAgentCode_Display	 	
			,ag.wCName
			,cd.wAgentLevel		

			,ag.wUpLvlAgentCodeIn 
			,lvag.wAgentCode_Display AS wUpLvlAgentCode_Display
			,lvag.wCName AS wUpLvlCName
			 	
			,cd.wCreditAmt 
			,cd.wCapitalAmt 
			,cd.wMthInterestAmt 
			,cd.wCreditCapitalAmt
			,cd.wCashLoanAmt
			,cd.wMasterCasinoCreditAmt 
			,cd.wEXPCreditAmt
			,cd.wTTLEXPCreditAmt
			,cd.wCreditAmtYellow 
			,cd.wCreditAmtForeign  	
			,cd.wPokerCredit

			,cd.wFreezeAmt
			,cd.wTTLFreezeAmt
				
			,cd.wIOUFreezeAmt + cd.wOtherIOUFreezeAmt
			,cd.wIOUFreezeAmt_OD + cd.wOtherIOUFreezeAmt_OD

			,cd.wTTLIOUFreezeAmt + cd.wOtherIOUFreezeAmt
			,cd.wTTLIOUFreezeAmt_OD + cd.wOtherIOUFreezeAmt_OD
				
			,cd.wOutstanding_CAP 
			,cd.wOutstanding_MTH 
			,cd.wOutstanding_MASTER 
			,cd.wOutstanding_CREDIT	
			,cd.wOutstanding_IOU
			,cd.wOutstanding_CIO
			,cd.wOutstanding_CH 		
			,cd.wOutstanding_Y 
			,cd.wOutstanding_Y_loan 
			,cd.wOutstanding_Y_Store 
			,cd.wOutstanding_Y_NSettle
			,cd.wOutstanding_F 
			,cd.wOutstanding_F_loan 
			,cd.wOutstanding_F_Store 
			,cd.wOutstanding_F_NSettle
			,cd.wOutstanding_POKER

			,cd.wOutstanding_CAP_N 
			,cd.wOutstanding_MTH_N 
			,cd.wOutstanding_MASTER_N
			,cd.wOutstanding_CREDIT_N
			,cd.wOutstanding_IOU_N 
			,cd.wOutstanding_CIO_N
			,cd.wOutstanding_CH_N 
			,cd.wOutstanding_Y_N 
			,cd.wOutstanding_Y_N_loan 
			,cd.wOutstanding_F_N 
			,cd.wOutstanding_F_N_loan 
			,cd.wOutstanding_POKER_N 
				
			,cd.wOutstanding_CAP_OD
			,cd.wOutstanding_MTH_OD 
			,cd.wOutstanding_MASTER_OD 
			,cd.wOutstanding_CREDIT_OD 
			,cd.wOutstanding_IOU_OD
			,cd.wOutstanding_CIO_OD 
			,cd.wOutstanding_CH_OD 
			,cd.wOutstanding_Y_OD
			,cd.wOutstanding_Y_OD_loan 
			,cd.wOutstanding_F_OD 
			,cd.wOutstanding_F_OD_loan
			,cd.wOutstanding_POKER_OD

			------------------------------------

			,cd.wTTLOutstanding_CAP
			,cd.wTTLOutstanding_MTH
			,cd.wTTLOutstanding_MASTER
			,cd.wTTLOutstanding_CREDIT		
			,cd.wTTLOutstanding_IOU
			,cd.wTTLOutstanding_CIO
			,cd.wTTLOutstanding_CH 		
			,cd.wTTLOutstanding_Y
			,cd.wTTLOutstanding_Y_loan 
			,cd.wTTLOutstanding_Y_Store 
			,cd.wTTLOutstanding_Y_NSettle  		
			,cd.wTTLOutstanding_F
			,cd.wTTLOutstanding_F_loan 
			,cd.wTTLOutstanding_F_Store 
			,cd.wTTLOutstanding_F_NSettle 
			,cd.wTTLOutstanding_POKER

			,cd.wTTLOutstanding_CAP_N 
			,cd.wTTLOutstanding_MTH_N
			,cd.wTTLOutstanding_MASTER_N
			,cd.wTTLOutstanding_CREDIT_N
			,cd.wTTLOutstanding_IOU_N
			,cd.wTTLOutstanding_CIO_N 
			,cd.wTTLOutstanding_CH_N 
			,cd.wTTLOutstanding_Y_N 
			,cd.wTTLOutstanding_Y_N_loan 
			,cd.wTTLOutstanding_F_N 
			,cd.wTTLOutstanding_F_N_loan 
			,cd.wTTLOutstanding_POKER_N
				
			,cd.wTTLOutstanding_CAP_OD
			,cd.wTTLOutstanding_MTH_OD
			,cd.wTTLOutstanding_MASTER_OD
			,cd.wTTLOutstanding_CREDIT_OD 
			,cd.wTTLOutstanding_IOU_OD
			,cd.wTTLOutstanding_CIO_OD 
			,cd.wTTLOutstanding_CH_OD 
			,cd.wTTLOutstanding_Y_OD
			,cd.wTTLOutstanding_Y_OD_loan 
			,cd.wTTLOutstanding_F_OD 
			,cd.wTTLOutstanding_F_OD_loan
			,cd.wTTLOutstanding_POKER_OD

			------------------------------------
			
			,cd.wRealOutstanding_CAP		
			,cd.wRealOutstanding_MTH		
			,cd.wRealOutstanding_MASTER		
			,cd.wRealOutstanding_CREDIT		
			,cd.wRealOutstanding_IOU		
			,cd.wRealOutstanding_CIO		
			,cd.wRealOutstanding_CH			
			,cd.wRealOutstanding_Y			
			,cd.wRealOutstanding_F		
			,cd.wRealOutstanding_POKER
			,cd.wRealOutstanding_CAP_N		
			,cd.wRealOutstanding_MTH_N		
			,cd.wRealOutstanding_MASTER_N	
			,cd.wRealOutstanding_CREDIT_N	
			,cd.wRealOutstanding_IOU_N		
			,cd.wRealOutstanding_CIO_N		
			,cd.wRealOutstanding_CH_N		
			,cd.wRealOutstanding_Y_N		
			,cd.wRealOutstanding_F_N	
			,cd.wRealOutstanding_POKER_N	
			,cd.wRealOutstanding_CAP_OD		
			,cd.wRealOutstanding_MTH_OD		
			,cd.wRealOutstanding_MASTER_OD	
			,cd.wRealOutstanding_CREDIT_OD	
			,cd.wRealOutstanding_IOU_OD		
			,cd.wRealOutstanding_CIO_OD		
			,cd.wRealOutstanding_CH_OD		
			,cd.wRealOutstanding_Y_OD		
			,cd.wRealOutstanding_F_OD
			,cd.wRealOutstanding_POKER_OD

			FROM #tmpAgentCredit_Dtl cd 
			INNER JOIN dbo.mAgent ag
			ON cd.wAgentCodeIn = ag.wAgentCodeIn
			LEFT JOIN dbo.mAgent lvag
			ON ag.wUpLvlAgentCodeIn = lvag.wAgentCodeIn
			WHERE cd.wAgentLevel = @sLoopCount

			--未扣減----------------------------------------------------------------------------------------------------------------------

			INSERT INTO #GetAgentSummaryCredit_Dtl_V2_ResultData
					( wAgentCodeIn ,
						wAgentCode ,
						wAgentCode_Display ,
						wAgentCName ,
						wAgentLevel ,

						wUpLvlAgentCodeIn ,
						wUpLvlAgentCode_Display ,
						wUpLvlCName ,
						  	
						wCreditAmt ,
						wCapitalAmt ,
						wMthInterestAmt ,
						wCreditCapitalAmt ,
						wCashLoanAmt ,
						wMasterCasinoCreditAmt ,
						wEXPCreditAmt ,
						wTTLEXPCreditAmt ,
						wCreditAmtYellow ,
						wCreditAmtForeign ,
						wPokerCreditAmt,
						  
						wFreezeAmt ,
						wTTLFreezeAmt,
						  
						wIOUFreezeAmt ,
						wIOUFreezeAmt_OD ,

						wTTLIOUFreezeAmt ,
						wTTLIOUFreezeAmt_OD ,
						  
						wOutstanding_CAP ,
						wOutstanding_MTH ,
						wOutstanding_MASTER ,
						wOutstanding_CREDIT ,
						wOutstanding_IOU ,
						wOutstanding_CIO ,
						wOutstanding_CH ,
						wOutstanding_Y ,
						wOutstanding_Y_loan ,
						wOutstanding_Y_Store ,
						wOutstanding_Y_NSettle ,
						wOutstanding_F ,
						wOutstanding_F_loan ,
						wOutstanding_F_Store ,
						wOutstanding_F_NSettle ,
						wOutstanding_POKER ,

						wOutstanding_CAP_N ,
						wOutstanding_MTH_N ,
						wOutstanding_MASTER_N ,
						wOutstanding_CREDIT_N ,
						wOutstanding_IOU_N ,
						wOutstanding_CIO_N ,
						wOutstanding_CH_N ,
						wOutstanding_Y_N ,
						wOutstanding_Y_N_loan ,
						wOutstanding_F_N ,
						wOutstanding_F_N_loan ,
						wOutstanding_POKER_N ,

						wOutstanding_CAP_OD ,
						wOutstanding_MTH_OD ,
						wOutstanding_MASTER_OD ,
						wOutstanding_CREDIT_OD ,
						wOutstanding_IOU_OD ,
						wOutstanding_CIO_OD ,
						wOutstanding_CH_OD ,
						wOutstanding_Y_OD ,
						wOutstanding_Y_OD_loan ,
						wOutstanding_F_OD ,
						wOutstanding_F_OD_loan ,
						wOutstanding_POKER_OD ,

						----------------------------------

						wTTLOutstanding_CAP ,
						wTTLOutstanding_MTH ,
						wTTLOutstanding_MASTER ,
						wTTLOutstanding_CREDIT ,
						wTTLOutstanding_IOU ,
						wTTLOutstanding_CIO ,
						wTTLOutstanding_CH ,
						wTTLOutstanding_Y ,
						wTTLOutstanding_Y_loan ,
						wTTLOutstanding_Y_Store ,
						wTTLOutstanding_Y_NSettle ,
						wTTLOutstanding_F ,
						wTTLOutstanding_F_loan ,
						wTTLOutstanding_F_Store ,
						wTTLOutstanding_F_NSettle ,
						wTTLOutstanding_POKER ,

						wTTLOutstanding_CAP_N ,
						wTTLOutstanding_MTH_N ,
						wTTLOutstanding_MASTER_N ,
						wTTLOutstanding_CREDIT_N ,
						wTTLOutstanding_IOU_N ,
						wTTLOutstanding_CIO_N ,
						wTTLOutstanding_CH_N ,
						wTTLOutstanding_Y_N ,
						wTTLOutstanding_Y_N_loan ,
						wTTLOutstanding_F_N ,
						wTTLOutstanding_F_N_loan ,
						wTTLOutstanding_POKER_N ,

						wTTLOutstanding_CAP_OD ,
						wTTLOutstanding_MTH_OD ,
						wTTLOutstanding_MASTER_OD ,
						wTTLOutstanding_CREDIT_OD ,
						wTTLOutstanding_IOU_OD ,
						wTTLOutstanding_CIO_OD ,
						wTTLOutstanding_CH_OD ,
						wTTLOutstanding_Y_OD ,
						wTTLOutstanding_Y_OD_loan ,
						wTTLOutstanding_F_OD ,
						wTTLOutstanding_F_OD_loan ,
						wTTLOutstanding_POKER_OD ,

						----------------------------------

						wRealOutstanding_CAP ,
						wRealOutstanding_MTH ,
						wRealOutstanding_MASTER ,
						wRealOutstanding_CREDIT ,
						wRealOutstanding_IOU ,
						wRealOutstanding_CIO ,
						wRealOutstanding_CH ,
						wRealOutstanding_Y ,
						wRealOutstanding_F ,
						wRealOutstanding_POKER ,

						wRealOutstanding_CAP_N ,
						wRealOutstanding_MTH_N ,
						wRealOutstanding_MASTER_N ,
						wRealOutstanding_CREDIT_N ,
						wRealOutstanding_IOU_N ,
						wRealOutstanding_CIO_N ,
						wRealOutstanding_CH_N ,
						wRealOutstanding_Y_N ,
						wRealOutstanding_F_N ,
						wRealOutstanding_POKER_N ,

						wRealOutstanding_CAP_OD ,
						wRealOutstanding_MTH_OD ,
						wRealOutstanding_MASTER_OD ,
						wRealOutstanding_CREDIT_OD ,
						wRealOutstanding_IOU_OD ,
						wRealOutstanding_CIO_OD ,
						wRealOutstanding_CH_OD ,
						wRealOutstanding_Y_OD ,
						wRealOutstanding_F_OD,
						wRealOutstanding_POKER_OD 
					)
			
			SELECT 
			cd.wAgentCodeIn	
			,ag.wAgentCode
			,ag.wAgentCode_Display	 	
			,ag.wCName
			,cd.wAgentLevel		

			,ag.wUpLvlAgentCodeIn 
			,lvag.wAgentCode_Display AS wUpLvlAgentCode_Display
			,lvag.wCName AS wUpLvlCName
			 	
			,cd.wCreditAmt 
			,cd.wCapitalAmt 
			,cd.wMthInterestAmt 
			,cd.wCreditCapitalAmt
			,cd.wCashLoanAmt
			,cd.wMasterCasinoCreditAmt 
			,cd.wEXPCreditAmt
			,cd.wTTLEXPCreditAmt
			,cd.wCreditAmtYellow 
			,cd.wCreditAmtForeign  	
			,cd.wPokerCredit

			,cd.wFreezeAmt
			,cd.wTTLFreezeAmt
				
			,cd.wIOUFreezeAmt + cd.wOtherIOUFreezeAmt
			,cd.wIOUFreezeAmt_OD + cd.wOtherIOUFreezeAmt_OD

			,cd.wTTLIOUFreezeAmt + cd.wOtherIOUFreezeAmt
			,cd.wTTLIOUFreezeAmt_OD + cd.wOtherIOUFreezeAmt_OD
				
			,cd.wOutstanding_CAP 
			,cd.wOutstanding_MTH 
			,cd.wOutstanding_MASTER 
			,cd.wOutstanding_CREDIT	
			,cd.wOutstanding_IOU
			,cd.wOutstanding_CIO
			,cd.wOutstanding_CH 		
			,cd.wOutstanding_Y 
			,cd.wOutstanding_Y_loan 
			,cd.wOutstanding_Y_Store 
			,cd.wOutstanding_Y_NSettle
			,cd.wOutstanding_F 
			,cd.wOutstanding_F_loan 
			,cd.wOutstanding_F_Store 
			,cd.wOutstanding_F_NSettle
			,cd.wOutstanding_POKER

			,cd.wOutstanding_CAP_N 
			,cd.wOutstanding_MTH_N 
			,cd.wOutstanding_MASTER_N
			,cd.wOutstanding_CREDIT_N
			,cd.wOutstanding_IOU_N 
			,cd.wOutstanding_CIO_N
			,cd.wOutstanding_CH_N 
			,cd.wOutstanding_Y_N 
			,cd.wOutstanding_Y_N_loan 
			,cd.wOutstanding_F_N 
			,cd.wOutstanding_F_N_loan 
			,cd.wOutstanding_POKER_N
				
			,cd.wOutstanding_CAP_OD
			,cd.wOutstanding_MTH_OD 
			,cd.wOutstanding_MASTER_OD 
			,cd.wOutstanding_CREDIT_OD 
			,cd.wOutstanding_IOU_OD
			,cd.wOutstanding_CIO_OD 
			,cd.wOutstanding_CH_OD 
			,cd.wOutstanding_Y_OD
			,cd.wOutstanding_Y_OD_loan 
			,cd.wOutstanding_F_OD 
			,cd.wOutstanding_F_OD_loan
			,cd.wOutstanding_POKER_OD

			------------------------------------

			,cd.wTTLOutstanding_CAP
			,cd.wTTLOutstanding_MTH
			,cd.wTTLOutstanding_MASTER
			,cd.wTTLOutstanding_CREDIT		
			,cd.wTTLOutstanding_IOU
			,cd.wTTLOutstanding_CIO
			,cd.wTTLOutstanding_CH 		
			,cd.wTTLOutstanding_Y
			,cd.wTTLOutstanding_Y_loan 
			,cd.wTTLOutstanding_Y_Store 
			,cd.wTTLOutstanding_Y_NSettle  		
			,cd.wTTLOutstanding_F
			,cd.wTTLOutstanding_F_loan 
			,cd.wTTLOutstanding_F_Store 
			,cd.wTTLOutstanding_F_NSettle 
			,cd.wTTLOutstanding_POKER

			,cd.wTTLOutstanding_CAP_N 
			,cd.wTTLOutstanding_MTH_N
			,cd.wTTLOutstanding_MASTER_N
			,cd.wTTLOutstanding_CREDIT_N
			,cd.wTTLOutstanding_IOU_N
			,cd.wTTLOutstanding_CIO_N 
			,cd.wTTLOutstanding_CH_N 
			,cd.wTTLOutstanding_Y_N 
			,cd.wTTLOutstanding_Y_N_loan 
			,cd.wTTLOutstanding_F_N 
			,cd.wTTLOutstanding_F_N_loan
			,cd.wTTLOutstanding_POKER_N 
				
			,cd.wTTLOutstanding_CAP_OD
			,cd.wTTLOutstanding_MTH_OD
			,cd.wTTLOutstanding_MASTER_OD
			,cd.wTTLOutstanding_CREDIT_OD 
			,cd.wTTLOutstanding_IOU_OD
			,cd.wTTLOutstanding_CIO_OD 
			,cd.wTTLOutstanding_CH_OD 
			,cd.wTTLOutstanding_Y_OD
			,cd.wTTLOutstanding_Y_OD_loan 
			,cd.wTTLOutstanding_F_OD 
			,cd.wTTLOutstanding_F_OD_loan
			,cd.wTTLOutstanding_POKER_OD

			------------------------------------
			
			,cd.wRealOutstanding_CAP		- cd.wIOUFreezeAmt_CAP			- cd.wOtherIOUFreezeAmt_CAP
			,cd.wRealOutstanding_MTH		- cd.wIOUFreezeAmt_MTH			- cd.wOtherIOUFreezeAmt_MTH
			,cd.wRealOutstanding_MASTER		- cd.wIOUFreezeAmt_MASTER		- cd.wOtherIOUFreezeAmt_MASTER
			,cd.wRealOutstanding_CREDIT		- cd.wIOUFreezeAmt_CREDIT		- cd.wOtherIOUFreezeAmt_CREDIT 
			,cd.wRealOutstanding_IOU		- cd.wIOUFreezeAmt_IOU			- cd.wOtherIOUFreezeAmt_IOU
			,cd.wRealOutstanding_CIO		- cd.wIOUFreezeAmt_CIO			- cd.wOtherIOUFreezeAmt_CIO
			,cd.wRealOutstanding_CH			- cd.wIOUFreezeAmt_CH 			- cd.wOtherIOUFreezeAmt_CH 
			,cd.wRealOutstanding_Y			- cd.wIOUFreezeAmt_Y			- cd.wOtherIOUFreezeAmt_Y
			,cd.wRealOutstanding_F			- cd.wIOUFreezeAmt_F			- cd.wOtherIOUFreezeAmt_F
			,cd.wRealOutstanding_POKER		- cd.wIOUFreezeAmt_POKER		- cd.wOtherIOUFreezeAmt_POKER
			,cd.wRealOutstanding_CAP_N		- cd.wIOUFreezeAmt_CAP_N 		- cd.wOtherIOUFreezeAmt_CAP_N 
			,cd.wRealOutstanding_MTH_N		- cd.wIOUFreezeAmt_MTH_N		- cd.wOtherIOUFreezeAmt_MTH_N
			,cd.wRealOutstanding_MASTER_N	- cd.wIOUFreezeAmt_MASTER_N		- cd.wOtherIOUFreezeAmt_MASTER_N
			,cd.wRealOutstanding_CREDIT_N	- cd.wIOUFreezeAmt_CREDIT_N		- cd.wOtherIOUFreezeAmt_CREDIT_N
			,cd.wRealOutstanding_IOU_N		- cd.wIOUFreezeAmt_IOU_N		- cd.wOtherIOUFreezeAmt_IOU_N
			,cd.wRealOutstanding_CIO_N		- cd.wIOUFreezeAmt_CIO_N		- cd.wOtherIOUFreezeAmt_CIO_N
			,cd.wRealOutstanding_CH_N		- cd.wIOUFreezeAmt_CH_N			- cd.wOtherIOUFreezeAmt_CH_N
			,cd.wRealOutstanding_Y_N		- cd.wIOUFreezeAmt_Y_N			- cd.wOtherIOUFreezeAmt_Y_N
			,cd.wRealOutstanding_F_N		- cd.wIOUFreezeAmt_F_N			- cd.wOtherIOUFreezeAmt_F_N
			,cd.wRealOutstanding_POKER_N	- cd.wIOUFreezeAmt_POKER_N		- cd.wOtherIOUFreezeAmt_POKER_N
			,cd.wRealOutstanding_CAP_OD		- cd.wIOUFreezeAmt_CAP_OD		- cd.wOtherIOUFreezeAmt_CAP_OD
			,cd.wRealOutstanding_MTH_OD		- cd.wIOUFreezeAmt_MTH_OD		- cd.wOtherIOUFreezeAmt_MTH_OD
			,cd.wRealOutstanding_MASTER_OD	- cd.wIOUFreezeAmt_MASTER_OD	- cd.wOtherIOUFreezeAmt_MASTER_OD
			,cd.wRealOutstanding_CREDIT_OD	- cd.wIOUFreezeAmt_CREDIT_OD	- cd.wOtherIOUFreezeAmt_CREDIT_OD 
			,cd.wRealOutstanding_IOU_OD		- cd.wIOUFreezeAmt_IOU_OD		- cd.wOtherIOUFreezeAmt_IOU_OD
			,cd.wRealOutstanding_CIO_OD		- cd.wIOUFreezeAmt_CIO_OD		- cd.wOtherIOUFreezeAmt_CIO_OD
			,cd.wRealOutstanding_CH_OD		- cd.wIOUFreezeAmt_CH_OD		- cd.wOtherIOUFreezeAmt_CH_OD
			,cd.wRealOutstanding_Y_OD		- cd.wIOUFreezeAmt_Y_OD			- cd.wOtherIOUFreezeAmt_Y_OD
			,cd.wRealOutstanding_F_OD		- cd.wIOUFreezeAmt_F_OD			- cd.wOtherIOUFreezeAmt_F_OD
			,cd.wRealOutstanding_POKER_OD	- cd.wIOUFreezeAmt_POKER_OD		- cd.wOtherIOUFreezeAmt_POKER_OD

			FROM #tmpAgentCredit_Dtl cd 
			INNER JOIN dbo.mAgent ag
			ON cd.wAgentCodeIn = ag.wAgentCodeIn
			LEFT JOIN dbo.mAgent lvag
			ON ag.wUpLvlAgentCodeIn = lvag.wAgentCodeIn
			WHERE cd.wAgentLevel = @sLoopCount - 1		
			
			------------------------------------------------------------------------------------------------------------------------

			----扣減自己CREDIT 前 Agent Only
			--IF	(SELECT TOP 1 wAgentCodeIn FROM #tmpAgentCredit_Dtl cd WHERE wAgentLevel = @sLoopCount - 1) = @pAgentCodeIn
			--BEGIN

			--	SELECT N'扣減自己CREDIT 前',
			--	@sLoopCount 
			--	,wAgentCodeIn		 	
			--	,wAgentLevel		 	

			--	,wCreditAmt = wCreditAmt / 10000
			--	,wCapitalAmt = wCapitalAmt / 10000
			--	,wMthInterestAmt = wMthInterestAmt / 10000
			--	,wCreditCapitalAmt = wCreditCapitalAmt / 10000
			--	,wCashLoanAmt = wCashLoanAmt / 10000
			--	,wMasterCasinoCreditAmt = wMasterCasinoCreditAmt / 10000
			--	,wCreditAmtYellow = wCreditAmtYellow / 10000
			--	,wCreditAmtForeign = wCreditAmtForeign / 10000 	
		
			--	,(wRealOutstanding_CAP + wRealOutstanding_IO) / 10000 AS wRealOutstanding
			--	,wRealOutstanding_CAP = wRealOutstanding_CAP / 10000 		
			--	,wRealOutstanding_IO = wRealOutstanding_IO / 10000		
			--	,wRealOutstanding_Y = wRealOutstanding_Y / 10000 		
			--	,wRealOutstanding_F = wRealOutstanding_F / 10000

			--	FROM #tmpAgentCredit_Dtl cd 
			--	WHERE wAgentLevel = @sLoopCount - 1		
			--	AND (cd.wRealOutstanding_CAP > 0 OR cd.wRealOutstanding_IO > 0 OR cd.wRealOutstanding_Y > 0 OR cd.wRealOutstanding_F > 0)
			
			--END
	
			------------------------------------------------------------------------------------------------------------------------

		END

		SET @sLoopCount = @sLoopCount -1
	END

	-- Not Display Up level is Direct Credit Acc

	DECLARE @sAgentLevel INT
	SELECT @sAgentLevel = wAgentLevel FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn 

	UPDATE tac SET tac.wIsDisplay = 'N'
	FROM #tmpAgentCredit tac
	INNER JOIN dbo.mAgentLevel mal 
	ON mal.wAgentCodeIn = tac.wAgentCodeIn
	AND mal.wAgentLevel < tac.wAgentLevel
	AND mal.wAgentLevel > @sAgentLevel
	AND ISNULL(mal.wExpireYearMth,'') = ''
	LEFT JOIN #tmpAgentLvl_ASCV2 tal
	ON mal.wLvlAgentCodeIn = tal.wAgentCodeIn
	WHERE tal.wIsDirectCreditAcc = 'Y'
	AND NOT(@sTopAgentLevel = 1	AND @pAddToTop = 'N')

	------------------------------------------------------------------------------------------------------------------------
	
	SELECT rd.wAgentCodeIn ,
           rd.wAgentCode ,
           rd.wAgentCode_Display ,
           rd.wAgentCName ,
           rd.wAgentLevel ,
           rd.wUpLvlAgentCodeIn ,
           rd.wUpLvlAgentCode_Display ,
           rd.wUpLvlCName ,
           ac.wCreditAmt ,
           ac.wCapitalAmt ,
           ac.wMthInterestAmt ,
           ac.wCreditCapitalAmt ,
           rd.wCashLoanAmt ,
           ac.wMasterCasinoCreditAmt ,
           rd.wEXPCreditAmt ,
           rd.wTTLEXPCreditAmt ,
           ac.wCreditAmtYellow ,
           ac.wCreditAmtForeign ,
		   ac.wPokerCreditAmt,
           rd.wFreezeAmt ,
           rd.wTTLFreezeAmt ,
           rd.wIOUFreezeAmt ,
		   rd.wIOUFreezeAmt_OD ,
		   rd.wTTLIOUFreezeAmt ,
		   rd.wTTLIOUFreezeAmt_OD ,
           rd.wOutstanding_CAP ,
		   rd.wOutstanding_MTH ,
		   rd.wOutstanding_MASTER ,
		   rd.wOutstanding_CREDIT ,
           rd.wOutstanding_IOU ,
		   rd.wOutstanding_CIO ,
           rd.wOutstanding_CH ,
           rd.wOutstanding_Y ,
           rd.wOutstanding_Y_loan ,
           rd.wOutstanding_Y_Store ,
           rd.wOutstanding_Y_NSettle ,
           rd.wOutstanding_F ,
           rd.wOutstanding_F_loan ,
           rd.wOutstanding_F_Store ,
           rd.wOutstanding_F_NSettle ,
		   rd.wOutstanding_POKER ,
           rd.wOutstanding_CAP_N ,
		   rd.wOutstanding_MTH_N ,
		   rd.wOutstanding_MASTER_N ,
		   rd.wOutstanding_CREDIT_N ,
           rd.wOutstanding_IOU_N ,
		   rd.wOutstanding_CIO_N ,
           rd.wOutstanding_CH_N ,
           rd.wOutstanding_Y_N ,
           rd.wOutstanding_Y_N_loan ,
           rd.wOutstanding_F_N ,
           rd.wOutstanding_F_N_loan ,
		   rd.wOutstanding_POKER_N ,
           rd.wOutstanding_CAP_OD ,
		   rd.wOutstanding_MTH_OD ,
		   rd.wOutstanding_MASTER_OD ,
		   rd.wOutstanding_CREDIT_OD ,
           rd.wOutstanding_IOU_OD ,
		   rd.wOutstanding_CIO_OD ,
           rd.wOutstanding_CH_OD ,
           rd.wOutstanding_Y_OD ,
           rd.wOutstanding_Y_OD_loan ,
           rd.wOutstanding_F_OD ,
           rd.wOutstanding_F_OD_loan ,
		   rd.wOutstanding_POKER_OD ,
           rd.wTTLOutstanding_CAP ,
		   rd.wTTLOutstanding_MTH ,
		   rd.wTTLOutstanding_MASTER ,
		   rd.wTTLOutstanding_CREDIT ,
           rd.wTTLOutstanding_IOU ,
		   rd.wTTLOutstanding_CIO ,
           rd.wTTLOutstanding_CH ,
           rd.wTTLOutstanding_Y ,
           rd.wTTLOutstanding_Y_loan ,
           rd.wTTLOutstanding_Y_Store ,
           rd.wTTLOutstanding_Y_NSettle ,
           rd.wTTLOutstanding_F ,
           rd.wTTLOutstanding_F_loan ,
           rd.wTTLOutstanding_F_Store ,
           rd.wTTLOutstanding_F_NSettle ,
		   rd.wTTLOutstanding_POKER ,
           rd.wTTLOutstanding_CAP_N ,
		   rd.wTTLOutstanding_MTH_N ,
		   rd.wTTLOutstanding_MASTER_N ,
		   rd.wTTLOutstanding_CREDIT_N ,
           rd.wTTLOutstanding_IOU_N ,
		   rd.wTTLOutstanding_CIO_N ,
           rd.wTTLOutstanding_CH_N ,
           rd.wTTLOutstanding_Y_N ,
           rd.wTTLOutstanding_Y_N_loan ,
           rd.wTTLOutstanding_F_N ,
           rd.wTTLOutstanding_F_N_loan ,
		   rd.wTTLOutstanding_POKER_N ,
           rd.wTTLOutstanding_CAP_OD ,
		   rd.wTTLOutstanding_MTH_OD ,
		   rd.wTTLOutstanding_MASTER_OD ,
		   rd.wTTLOutstanding_CREDIT_OD ,
           rd.wTTLOutstanding_IOU_OD ,
		   rd.wTTLOutstanding_CIO_OD ,
           rd.wTTLOutstanding_CH_OD ,
           rd.wTTLOutstanding_Y_OD ,
           rd.wTTLOutstanding_Y_OD_loan ,
           rd.wTTLOutstanding_F_OD ,
           rd.wTTLOutstanding_F_OD_loan ,
		   rd.wTTLOutstanding_POKER_OD ,
           rd.wRealOutstanding_CAP ,
		   rd.wRealOutstanding_MTH ,
		   rd.wRealOutstanding_MASTER ,
		   rd.wRealOutstanding_CREDIT ,
           rd.wRealOutstanding_IOU ,
		   rd.wRealOutstanding_CIO ,
           rd.wRealOutstanding_CH ,
           rd.wRealOutstanding_Y ,
           rd.wRealOutstanding_F ,
		   rd.wRealOutstanding_POKER ,
           rd.wRealOutstanding_CAP_N ,
		   rd.wRealOutstanding_MTH_N ,
		   rd.wRealOutstanding_MASTER_N ,
		   rd.wRealOutstanding_CREDIT_N ,
           rd.wRealOutstanding_IOU_N ,
		   rd.wRealOutstanding_CIO_N ,
           rd.wRealOutstanding_CH_N ,
           rd.wRealOutstanding_Y_N ,
           rd.wRealOutstanding_F_N ,
		   rd.wRealOutstanding_POKER_N ,
           rd.wRealOutstanding_CAP_OD ,
		   rd.wRealOutstanding_MTH_OD ,
		   rd.wRealOutstanding_MASTER_OD ,
		   rd.wRealOutstanding_CREDIT_OD ,
           rd.wRealOutstanding_IOU_OD ,
		   rd.wRealOutstanding_CIO_OD ,
           rd.wRealOutstanding_CH_OD ,
           rd.wRealOutstanding_Y_OD ,
           rd.wRealOutstanding_F_OD,
		   rd.wRealOutstanding_POKER_OD 
	FROM #GetAgentSummaryCredit_Dtl_V2_ResultData rd 
	INNER JOIN #tmpAgentCredit ac
		ON ac.wAgentCodeIn = rd.wAgentCodeIn
	WHERE (rd.wRealOutstanding_CAP > 0 
		OR rd.wRealOutstanding_MTH > 0 
		OR rd.wRealOutstanding_MASTER > 0 
		OR rd.wRealOutstanding_CREDIT > 0 
		OR rd.wRealOutstanding_IOU > 0
		OR rd.wRealOutstanding_CIO > 0 
		OR rd.wRealOutstanding_Y > 0 
		OR rd.wRealOutstanding_F > 0
		OR rd.wRealOutstanding_POKER > 0
		OR rd.wTTLOutstanding_CAP > 0 
		OR rd.wTTLOutstanding_MTH > 0 
		OR rd.wTTLOutstanding_MASTER > 0 
		OR rd.wTTLOutstanding_CREDIT > 0 
		OR rd.wTTLOutstanding_IOU > 0
		OR rd.wTTLOutstanding_CIO > 0 
		OR rd.wTTLOutstanding_Y > 0 
		OR rd.wTTLOutstanding_F > 0 
		OR rd.wTTLOutstanding_POKER > 0 
		OR rd.wTTLFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt_OD > 0
		OR (@sTopAgentLevel = 1	AND @pAddToTop = 'N'))
	AND rd.wAgentCodeIn = @pAgentCodeIn
	
	UNION	

	SELECT rd.wAgentCodeIn ,
           rd.wAgentCode ,
           rd.wAgentCode_Display ,
           rd.wAgentCName ,
           rd.wAgentLevel ,
           rd.wUpLvlAgentCodeIn ,
           rd.wUpLvlAgentCode_Display ,
           rd.wUpLvlCName ,
           ac.wCreditAmt ,
           ac.wCapitalAmt ,
           ac.wMthInterestAmt ,
           ac.wCreditCapitalAmt ,
           rd.wCashLoanAmt ,
           ac.wMasterCasinoCreditAmt ,
           rd.wEXPCreditAmt ,
           rd.wTTLEXPCreditAmt ,
           ac.wCreditAmtYellow ,
           ac.wCreditAmtForeign ,
		   ac.wPokerCreditAmt,
           rd.wFreezeAmt ,
           rd.wTTLFreezeAmt ,
           rd.wIOUFreezeAmt ,
		   rd.wIOUFreezeAmt_OD ,
		   rd.wTTLIOUFreezeAmt ,
		   rd.wTTLIOUFreezeAmt_OD ,
           rd.wOutstanding_CAP ,
		   rd.wOutstanding_MTH ,
		   rd.wOutstanding_MASTER ,
		   rd.wOutstanding_CREDIT ,
           rd.wOutstanding_IOU ,
		   rd.wOutstanding_CIO ,
           rd.wOutstanding_CH ,
           rd.wOutstanding_Y ,
           rd.wOutstanding_Y_loan ,
           rd.wOutstanding_Y_Store ,
           rd.wOutstanding_Y_NSettle ,
           rd.wOutstanding_F ,
           rd.wOutstanding_F_loan ,
           rd.wOutstanding_F_Store ,
           rd.wOutstanding_F_NSettle ,
		   rd.wOutstanding_POKER ,
           rd.wOutstanding_CAP_N ,
		   rd.wOutstanding_MTH_N ,
		   rd.wOutstanding_MASTER_N ,
		   rd.wOutstanding_CREDIT_N ,
           rd.wOutstanding_IOU_N ,
		   rd.wOutstanding_CIO_N ,
           rd.wOutstanding_CH_N ,
           rd.wOutstanding_Y_N ,
           rd.wOutstanding_Y_N_loan ,
           rd.wOutstanding_F_N ,
           rd.wOutstanding_F_N_loan ,
		   rd.wOutstanding_POKER_N ,
           rd.wOutstanding_CAP_OD ,
		   rd.wOutstanding_MTH_OD ,
		   rd.wOutstanding_MASTER_OD ,
		   rd.wOutstanding_CREDIT_OD ,
           rd.wOutstanding_IOU_OD ,
		   rd.wOutstanding_CIO_OD ,
           rd.wOutstanding_CH_OD ,
           rd.wOutstanding_Y_OD ,
           rd.wOutstanding_Y_OD_loan ,
           rd.wOutstanding_F_OD ,
           rd.wOutstanding_F_OD_loan ,
		   rd.wOutstanding_POKER_OD ,
           rd.wTTLOutstanding_CAP ,
		   rd.wTTLOutstanding_MTH ,
		   rd.wTTLOutstanding_MASTER ,
		   rd.wTTLOutstanding_CREDIT ,
           rd.wTTLOutstanding_IOU ,
		   rd.wTTLOutstanding_CIO ,
           rd.wTTLOutstanding_CH ,
           rd.wTTLOutstanding_Y ,
           rd.wTTLOutstanding_Y_loan ,
           rd.wTTLOutstanding_Y_Store ,
           rd.wTTLOutstanding_Y_NSettle ,
           rd.wTTLOutstanding_F ,
           rd.wTTLOutstanding_F_loan ,
           rd.wTTLOutstanding_F_Store ,
           rd.wTTLOutstanding_F_NSettle ,
		   rd.wTTLOutstanding_POKER ,
           rd.wTTLOutstanding_CAP_N ,
		   rd.wTTLOutstanding_MTH_N ,
		   rd.wTTLOutstanding_MASTER_N ,
		   rd.wTTLOutstanding_CREDIT_N ,
           rd.wTTLOutstanding_IOU_N ,
		   rd.wTTLOutstanding_CIO_N ,
           rd.wTTLOutstanding_CH_N ,
           rd.wTTLOutstanding_Y_N ,
           rd.wTTLOutstanding_Y_N_loan ,
           rd.wTTLOutstanding_F_N ,
           rd.wTTLOutstanding_F_N_loan ,
		   rd.wTTLOutstanding_POKER_N ,
           rd.wTTLOutstanding_CAP_OD ,
		   rd.wTTLOutstanding_MTH_OD ,
		   rd.wTTLOutstanding_MASTER_OD ,
		   rd.wTTLOutstanding_CREDIT_OD ,
           rd.wTTLOutstanding_IOU_OD ,
		   rd.wTTLOutstanding_CIO_OD ,
           rd.wTTLOutstanding_CH_OD ,
           rd.wTTLOutstanding_Y_OD ,
           rd.wTTLOutstanding_Y_OD_loan ,
           rd.wTTLOutstanding_F_OD ,
           rd.wTTLOutstanding_F_OD_loan ,
		   rd.wTTLOutstanding_POKER_OD ,
           rd.wRealOutstanding_CAP ,
		   rd.wRealOutstanding_MTH ,
		   rd.wRealOutstanding_MASTER ,
		   rd.wRealOutstanding_CREDIT ,
           rd.wRealOutstanding_IOU ,
		   rd.wRealOutstanding_CIO ,
           rd.wRealOutstanding_CH ,
           rd.wRealOutstanding_Y ,
           rd.wRealOutstanding_F ,
		   rd.wRealOutstanding_POKER ,
           rd.wRealOutstanding_CAP_N ,
		   rd.wRealOutstanding_MTH_N ,
		   rd.wRealOutstanding_MASTER_N ,
		   rd.wRealOutstanding_CREDIT_N ,
           rd.wRealOutstanding_IOU_N ,
		   rd.wRealOutstanding_CIO_N ,
           rd.wRealOutstanding_CH_N ,
           rd.wRealOutstanding_Y_N ,
           rd.wRealOutstanding_F_N ,
		   rd.wRealOutstanding_POKER_N ,
           rd.wRealOutstanding_CAP_OD ,
		   rd.wRealOutstanding_MTH_OD ,
		   rd.wRealOutstanding_MASTER_OD ,
		   rd.wRealOutstanding_CREDIT_OD ,
           rd.wRealOutstanding_IOU_OD ,
		   rd.wRealOutstanding_CIO_OD ,
           rd.wRealOutstanding_CH_OD ,
           rd.wRealOutstanding_Y_OD ,
           rd.wRealOutstanding_F_OD,
		   rd.wRealOutstanding_POKER_OD 
	FROM #GetAgentSummaryCredit_Dtl_V2_ResultData rd 
	INNER JOIN #tmpAgentCredit ac
		ON ac.wAgentCodeIn = rd.wAgentCodeIn
	WHERE (rd.wRealOutstanding_CAP > 0 
		OR rd.wRealOutstanding_MTH > 0 
		OR rd.wRealOutstanding_MASTER > 0 
		OR rd.wRealOutstanding_CREDIT > 0 
		OR rd.wRealOutstanding_IOU > 0
		OR rd.wRealOutstanding_CIO > 0 
		OR rd.wRealOutstanding_Y > 0 
		OR rd.wRealOutstanding_F > 0
		OR rd.wRealOutstanding_POKER > 0
		OR rd.wTTLOutstanding_CAP > 0 
		OR rd.wTTLOutstanding_MTH > 0 
		OR rd.wTTLOutstanding_MASTER > 0 
		OR rd.wTTLOutstanding_CREDIT > 0 
		OR rd.wTTLOutstanding_IOU > 0
		OR rd.wTTLOutstanding_CIO > 0 
		OR rd.wTTLOutstanding_Y > 0 
		OR rd.wTTLOutstanding_F > 0 
		OR rd.wTTLOutstanding_POKER > 0 
		OR rd.wTTLFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt_OD > 0
		OR (@sTopAgentLevel = 1	AND @pAddToTop = 'N'))
	AND rd.wAgentCodeIn != @pAgentCodeIn
	AND @pDeduction = 'N'
	AND ac.wIsDisplay = 'Y'

	UNION	

	SELECT rd.wAgentCodeIn ,
           rd.wAgentCode ,
           rd.wAgentCode_Display ,
           rd.wAgentCName ,
           rd.wAgentLevel ,
           rd.wUpLvlAgentCodeIn ,
           rd.wUpLvlAgentCode_Display ,
           rd.wUpLvlCName ,
           ac.wCreditAmt ,
           ac.wCapitalAmt ,
           ac.wMthInterestAmt ,
           ac.wCreditCapitalAmt ,
           rd.wCashLoanAmt ,
           ac.wMasterCasinoCreditAmt ,
           rd.wEXPCreditAmt ,
           rd.wTTLEXPCreditAmt ,
           ac.wCreditAmtYellow ,
           ac.wCreditAmtForeign ,
		   ac.wPokerCreditAmt,
           rd.wFreezeAmt ,
           rd.wTTLFreezeAmt ,
           rd.wIOUFreezeAmt ,
		   rd.wIOUFreezeAmt_OD ,
		   rd.wTTLIOUFreezeAmt ,
		   rd.wTTLIOUFreezeAmt_OD ,
           rd.wOutstanding_CAP ,
		   rd.wOutstanding_MTH ,
		   rd.wOutstanding_MASTER ,
		   rd.wOutstanding_CREDIT ,
           rd.wOutstanding_IOU ,
		   rd.wOutstanding_CIO ,
           rd.wOutstanding_CH ,
           rd.wOutstanding_Y ,
           rd.wOutstanding_Y_loan ,
           rd.wOutstanding_Y_Store ,
           rd.wOutstanding_Y_NSettle ,
           rd.wOutstanding_F ,
           rd.wOutstanding_F_loan ,
           rd.wOutstanding_F_Store ,
           rd.wOutstanding_F_NSettle ,
		   rd.wOutstanding_POKER ,
           rd.wOutstanding_CAP_N ,
		   rd.wOutstanding_MTH_N ,
		   rd.wOutstanding_MASTER_N ,
		   rd.wOutstanding_CREDIT_N ,
           rd.wOutstanding_IOU_N ,
		   rd.wOutstanding_CIO_N ,
           rd.wOutstanding_CH_N ,
           rd.wOutstanding_Y_N ,
           rd.wOutstanding_Y_N_loan ,
           rd.wOutstanding_F_N ,
           rd.wOutstanding_F_N_loan ,
		   rd.wOutstanding_POKER_N ,
           rd.wOutstanding_CAP_OD ,
		   rd.wOutstanding_MTH_OD ,
		   rd.wOutstanding_MASTER_OD ,
		   rd.wOutstanding_CREDIT_OD ,
           rd.wOutstanding_IOU_OD ,
		   rd.wOutstanding_CIO_OD ,
           rd.wOutstanding_CH_OD ,
           rd.wOutstanding_Y_OD ,
           rd.wOutstanding_Y_OD_loan ,
           rd.wOutstanding_F_OD ,
           rd.wOutstanding_F_OD_loan ,
		   rd.wOutstanding_POKER_OD ,
           rd.wTTLOutstanding_CAP ,
		   rd.wTTLOutstanding_MTH ,
		   rd.wTTLOutstanding_MASTER ,
		   rd.wTTLOutstanding_CREDIT ,
           rd.wTTLOutstanding_IOU ,
		   rd.wTTLOutstanding_CIO ,
           rd.wTTLOutstanding_CH ,
           rd.wTTLOutstanding_Y ,
           rd.wTTLOutstanding_Y_loan ,
           rd.wTTLOutstanding_Y_Store ,
           rd.wTTLOutstanding_Y_NSettle ,
           rd.wTTLOutstanding_F ,
           rd.wTTLOutstanding_F_loan ,
           rd.wTTLOutstanding_F_Store ,
           rd.wTTLOutstanding_F_NSettle ,
		   rd.wTTLOutstanding_POKER ,
           rd.wTTLOutstanding_CAP_N ,
		   rd.wTTLOutstanding_MTH_N ,
		   rd.wTTLOutstanding_MASTER_N ,
		   rd.wTTLOutstanding_CREDIT_N ,
           rd.wTTLOutstanding_IOU_N ,
		   rd.wTTLOutstanding_CIO_N ,
           rd.wTTLOutstanding_CH_N ,
           rd.wTTLOutstanding_Y_N ,
           rd.wTTLOutstanding_Y_N_loan ,
           rd.wTTLOutstanding_F_N ,
           rd.wTTLOutstanding_F_N_loan ,
		   rd.wTTLOutstanding_POKER_N ,
           rd.wTTLOutstanding_CAP_OD ,
		   rd.wTTLOutstanding_MTH_OD ,
		   rd.wTTLOutstanding_MASTER_OD ,
		   rd.wTTLOutstanding_CREDIT_OD ,
           rd.wTTLOutstanding_IOU_OD ,
		   rd.wTTLOutstanding_CIO_OD ,
           rd.wTTLOutstanding_CH_OD ,
           rd.wTTLOutstanding_Y_OD ,
           rd.wTTLOutstanding_Y_OD_loan ,
           rd.wTTLOutstanding_F_OD ,
           rd.wTTLOutstanding_F_OD_loan ,
		   rd.wTTLOutstanding_POKER_OD ,
           rd.wRealOutstanding_CAP ,
		   rd.wRealOutstanding_MTH ,
		   rd.wRealOutstanding_MASTER ,
		   rd.wRealOutstanding_CREDIT ,
           rd.wRealOutstanding_IOU ,
		   rd.wRealOutstanding_CIO ,
           rd.wRealOutstanding_CH ,
           rd.wRealOutstanding_Y ,
           rd.wRealOutstanding_F ,
		   rd.wRealOutstanding_POKER ,
           rd.wRealOutstanding_CAP_N ,
		   rd.wRealOutstanding_MTH_N ,
		   rd.wRealOutstanding_MASTER_N ,
		   rd.wRealOutstanding_CREDIT_N ,
           rd.wRealOutstanding_IOU_N ,
		   rd.wRealOutstanding_CIO_N ,
           rd.wRealOutstanding_CH_N ,
           rd.wRealOutstanding_Y_N ,
           rd.wRealOutstanding_F_N ,
		   rd.wRealOutstanding_POKER_N ,
           rd.wRealOutstanding_CAP_OD ,
		   rd.wRealOutstanding_MTH_OD ,
		   rd.wRealOutstanding_MASTER_OD ,
		   rd.wRealOutstanding_CREDIT_OD ,
           rd.wRealOutstanding_IOU_OD ,
		   rd.wRealOutstanding_CIO_OD ,
           rd.wRealOutstanding_CH_OD ,
           rd.wRealOutstanding_Y_OD ,
           rd.wRealOutstanding_F_OD,
		   rd.wRealOutstanding_POKER_OD 
	FROM #GetAgentSummaryCredit_Dtl_V2_ResultData_After rd 
	INNER JOIN #tmpAgentCredit ac
		ON ac.wAgentCodeIn = rd.wAgentCodeIn
	WHERE (rd.wRealOutstanding_CAP > 0 
		OR rd.wRealOutstanding_MTH > 0 
		OR rd.wRealOutstanding_MASTER > 0 
		OR rd.wRealOutstanding_CREDIT > 0 
		OR rd.wRealOutstanding_IOU > 0
		OR rd.wRealOutstanding_CIO > 0 
		OR rd.wRealOutstanding_Y > 0 
		OR rd.wRealOutstanding_F > 0
		OR rd.wRealOutstanding_POKER > 0
		OR rd.wTTLOutstanding_CAP > 0 
		OR rd.wTTLOutstanding_MTH > 0 
		OR rd.wTTLOutstanding_MASTER > 0 
		OR rd.wTTLOutstanding_CREDIT > 0 
		OR rd.wTTLOutstanding_IOU > 0
		OR rd.wTTLOutstanding_CIO > 0 
		OR rd.wTTLOutstanding_Y > 0 
		OR rd.wTTLOutstanding_F > 0 
		OR rd.wTTLOutstanding_POKER > 0 
		OR rd.wTTLFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt > 0 
		OR rd.wTTLIOUFreezeAmt_OD > 0
		OR (@sTopAgentLevel = 1	AND @pAddToTop = 'N'))
	AND rd.wAgentCodeIn != @pAgentCodeIn
	AND @pDeduction = 'Y'
	AND ac.wIsDisplay = 'Y'
	ORDER BY rd.wAgentLevel
   

	-----------------------------------------------------------------------------CHECKING --------------------------------------------------------------------------------

	--DECLARE @base int = 10000
	
	--SELECT N'全線Credit'	
	--,FORMAT(SUM(wFreezeAmt) / @base,'0.##') AS wFreezeAmt
	--,FORMAT(SUM(wOutstanding_CAP) / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(SUM(wOutstanding_IO) / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(SUM(wOutstanding_CAP + wOutstanding_IO) / @base,'0.##') AS wOutstanding_TTL
	--,FORMAT(SUM(wOutstanding_CAP + wOutstanding_IO - wMthInterestAmt) / @base,'0.##') AS wOutstanding_TTL_Mth
	--,FORMAT(SUM(wOutstanding_CH) / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(SUM(wOutstanding_Y) / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(SUM(wOutstanding_F) / @base,'0.##') AS wOutstanding_F
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 

	--SELECT N'本人Credit'
	--,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
	--,FORMAT(wCapitalAmt / @base,'0.##') AS wCapitalAmt
	--,FORMAT(wMthInterestAmt / @base,'0.##') AS wMthInterestAmt
	--,FORMAT(wFreezeAmt / @base,'0.##') AS wFreezeAmt
	--,FORMAT(wMasterCasinoCreditAmt / @base,'0.##') AS wMasterCasinoCreditAmt
	--,FORMAT(wCreditAmt / @base,'0.##') AS wCreditAmt
	--,FORMAT(wCreditCapitalAmt / @base,'0.##') AS wCreditCapitalAmt
	--,FORMAT(wCashLoanAmt / @base,'0.##') AS wCashLoanAmt
	--,FORMAT(wCreditAmtYellow / @base,'0.##') AS wCreditAmtYellow
	--,FORMAT(wCreditAmtForeign / @base,'0.##') AS wCreditAmtForeign
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'本人M數'
	--,FORMAT(wOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F

	--,FORMAT(wOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'全線M數'
	--,FORMAT(wTTLOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wTTLOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wTTLOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F

	--,FORMAT(wTTLOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wTTLOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wTTLOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wTTLOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wTTLOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wTTLOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT N'全線M數(已扣)'
	--,FORMAT(wRealOutstanding_CAP / @base,'0.##') AS wOutstanding_CAP
	--,FORMAT(wRealOutstanding_IO / @base,'0.##') AS wOutstanding_IO
	--,FORMAT(wRealOutstanding_CH / @base,'0.##') AS wOutstanding_CH
	--,FORMAT(wRealOutstanding_Y / @base,'0.##') AS wOutstanding_Y
	--,FORMAT(wRealOutstanding_F / @base,'0.##') AS wOutstanding_F
	
	--,FORMAT(wRealOutstanding_CAP_N / @base,'0.##') AS wOutstanding_CAP_N
	--,FORMAT(wRealOutstanding_IO_N / @base,'0.##') AS wOutstanding_IO_N
	--,FORMAT(wRealOutstanding_CH_N / @base,'0.##') AS wOutstanding_CH_N
	--,FORMAT(wRealOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N
	--,FORMAT(wRealOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N

	--,FORMAT(wRealOutstanding_CAP_OD / @base,'0.##') AS wOutstanding_CAP_OD
	--,FORMAT(wRealOutstanding_IO_OD / @base,'0.##') AS wOutstanding_IO_OD
	--,FORMAT(wRealOutstanding_CH_OD / @base,'0.##') AS wOutstanding_CH_OD
	--,FORMAT(wRealOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wRealOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'個人 海外'
	--,FORMAT(wOutstanding_F / @base,'0.##') AS wOutstanding_F 
	--,FORMAT(wOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
	--,FORMAT(wOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
	--,FORMAT(wOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

	--,FORMAT(wOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
	--,FORMAT(wOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

	--,FORMAT(wOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
	--,FORMAT(wOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'全線 海外'
	--,FORMAT(wTTLOutstanding_F / @base,'0.##') AS wOutstanding_F 
	--,FORMAT(wTTLOutstanding_F_loan / @base,'0.##') AS wOutstanding_F_loan 
	--,FORMAT(wTTLOutstanding_F_Store / @base,'0.##') AS wOutstanding_F_Store 
	--,FORMAT(wTTLOutstanding_F_NSettle / @base,'0.##') AS wOutstanding_F_NSettle

	--,FORMAT(wTTLOutstanding_F_N / @base,'0.##') AS wOutstanding_F_N 
	--,FORMAT(wTTLOutstanding_F_N_loan / @base,'0.##') AS wOutstanding_F_N_loan 

	--,FORMAT(wTTLOutstanding_F_OD / @base,'0.##') AS wOutstanding_F_OD 
	--,FORMAT(wTTLOutstanding_F_OD_loan / @base,'0.##') AS wOutstanding_F_OD_loan
	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'個人 營運'
	--,FORMAT(wOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
	--,FORMAT(wOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
	--,FORMAT(wOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
	--,FORMAT(wOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

	--,FORMAT(wOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
	--,FORMAT(wOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

	--,FORMAT(wOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	--SELECT  N'全線 營運'
	--,FORMAT(wTTLOutstanding_Y / @base,'0.##') AS wOutstanding_Y 
	--,FORMAT(wTTLOutstanding_Y_loan / @base,'0.##') AS wOutstanding_Y_loan 
	--,FORMAT(wTTLOutstanding_Y_Store / @base,'0.##') AS wOutstanding_Y_Store 
	--,FORMAT(wTTLOutstanding_Y_NSettle / @base,'0.##') AS wOutstanding_Y_NSettle

	--,FORMAT(wTTLOutstanding_Y_N / @base,'0.##') AS wOutstanding_Y_N 
	--,FORMAT(wTTLOutstanding_Y_N_loan / @base,'0.##') AS wOutstanding_Y_N_loan 

	--,FORMAT(wTTLOutstanding_Y_OD / @base,'0.##') AS wOutstanding_Y_OD
	--,FORMAT(wTTLOutstanding_Y_OD_loan / @base,'0.##') AS wOutstanding_Y_OD_loan 

	--FROM #GetAgentSummaryCredit_Dtl_V2_ResultData 
	--WHERE wAgentCodeIn = @pAgentCodeIn

	-----------------------------------------------------------------------------End CHECKING --------------------------------------------------------------------------------

	IF object_id('tempdb..#GetAgentSummaryCredit_Dtl_V2_ResultData') IS NOT NULL
		DROP TABLE #GetAgentSummaryCredit_Dtl_V2_ResultData

	IF object_id('tempdb..#GetAgentSummaryCredit_Dtl_V2_ResultData_After') IS NOT NULL
		DROP TABLE #GetAgentSummaryCredit_Dtl_V2_ResultData_After

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#tmpAgentLvl_ASCV2') IS NOT NULL
		DROP TABLE #tmpAgentLvl_ASCV2

	IF object_id('tempdb..#tmpAgentUPLvl') IS NOT NULL
		DROP TABLE #tmpAgentUPLvl

	IF object_id('tempdb..#tmpAgentIOU') IS NOT NULL
		DROP TABLE #tmpAgentIOU

	IF object_id('tempdb..#tmpmAgentIOU') IS NOT NULL
		DROP TABLE #tmpmAgentIOU

	IF object_id('tempdb..#tmpAgentCredit') IS NOT NULL
		DROP TABLE #tmpAgentCredit
	
	IF object_id('tempdb..#tmpAgentCredit_Dtl') IS NOT NULL
		DROP TABLE #tmpAgentCredit_Dtl

	IF object_id('tempdb..#tmpAgentFreeze_Source') IS NOT NULL
		DROP TABLE #tmpAgentFreeze_Source

	IF object_id('tempdb..#tmpAgentFreeze') IS NOT NULL
		Drop TABLE #tmpAgentFreeze
    
	IF object_id('tempdb..#tmpAgentFreeze_Other') IS NOT NULL
		DROP TABLE #tmpAgentFreeze_Other
    
	IF object_id('tempdb..#tmpDownLineAgent_ASCV2') IS NOT NULL
		DROP TABLE #tmpDownLineAgent_ASCV2
    
	IF object_id('tempdb..#tmpMaxIOUHold') IS NOT NULL
		DROP TABLE #tmpMaxIOUHold

	IF object_id('tempdb..#sMaxIOUHold') IS NOT NULL
		DROP TABLE #sMaxIOUHold

	IF OBJECT_ID('tempdb..#tmpAgentFreezeAmtTotal') IS NOT NULL
		DROP TABLE #tmpAgentFreezeAmtTotal;
END












GO
