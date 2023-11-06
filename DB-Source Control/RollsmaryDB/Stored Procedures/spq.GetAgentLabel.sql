SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLabel] 
--	/*
--	 版面: 查數易, 信貸V2, 信貸V3, Remark Popup

--	 2019-05-27 OP#28416 查數易加上 "永利特批積分" Label
--	 2019-05-29 OP#28413,月結按XXX，轉移到積分概況顯示，這裡去掉這個類型Label
--	 2019-05-30 當狀態為失效時,當月最後一天前 查數易加上 "永利特批積分" Label
--	 2019-05-31 當狀態為失效時,當月最後一天早上8:00 查數易加上 "永利特批積分" Label
--	 EXEC [spq].[GetAgentLabel] '', 'CREDITCONTROL', 'zh-TW'
--	 EXEC [spq].[GetAgentLabel] ''
--	 EXEC [spq].[GetAgentLabel] '1000049275'
--	 EXEC [spq].[GetAgentLabel] '1000010180','AGENTSUMMARY'
--	 EXEC [spq].[GetAgentLabel] '1000010180','CREDITCONTROL'
--	*/

--DECLARE 
	@pAgentCodeIn VARCHAR(14) 
	,@pType VARCHAR(20) = ''  -- ALL | CREDITCONTROL | AGENTSUMMARY
	,@pLang VARCHAR(10) = 'zh-TW'
	,@pDept VARCHAR(30) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	--DECLARE @ResultData TABLE
	-- (
	--  wAgentCodeIn VARCHAR(14)
	--  ,wLabel NVARCHAR(20)
	--  ,wSeq INT
	--  ,wColorA VARCHAR(20)
	--  ,wColorB VARCHAR(20)
	--  ,wTitle NVARCHAR(100) 
	--  ,wTextColor VARCHAR(20)
	--  ,wRemark NVARCHAR(2000) DEFAULT ('')
	-- )

	--SELECT * FROM @ResultData
	--RETURN;


	-- Need to handle Type = 'All' and AgentCodeIn = '' for Credit Control search

	
	CREATE TABLE #LabelList (
		wLabel VARCHAR(30),
		wSeq INT,
		wColorA VARCHAR(20),
		wColorB VARCHAR(20),
		wTitle NVARCHAR(100),
		wTextColor VARCHAR(20)
	)
	CREATE CLUSTERED INDEX PI_LabelList_01 ON #LabelList (wLabel);

	CREATE TABLE #ShowLabel(
		wLabel NVARCHAR(30)
		,wShowType VARCHAR(20)
	)

	CREATE TABLE #sMDAgentList(
	    wAgentCodeIn VARCHAR(14),
		wUpdDt DATETIME2
	)


	INSERT INTO #LabelList (
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor
	)

	SELECT mal.wLabelCode,
		mal.wSeqNo,
		mal.wBackGroundColorA,
		mal.wBackGroundColorB,
		mal.wLabelTitle,
		mal.wForeGroundColor
	FROM dbo.mAgentLabel mal
	WHERE mal.wLang = @pLang AND (mal.wLabelCode <> 'EXP_BOSS_SPECIAL' OR (mal.wLabelCode = 'EXP_BOSS_SPECIAL' AND mal.wDepartmentCD = 'ROOM'))
	ORDER BY wLabelCode;

	--OP 42620 [自動轉帳] 標籤設定為只有會籍部、信貸部、客戶服務部才可看到
	DELETE #LabelList
	WHERE wLabel = 'AUTOPAY'
	AND @pDept NOT IN ('MEMBER', 'ROOM', 'CENTRALCREDIT')

	
	INSERT INTO #ShowLabel SELECT 'DIRECTCREDITACC', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'HASIVRPWD','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'INACTIVE','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'AUTOPAY','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'STOPM','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MTHINTRELATE','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MARKERHOLDCOMM',	'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MARKERTIMELY',	'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'SMALL_CREDIT', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'CREDITEXPIRE', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'LVL2CREDIT', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'AGENTNAMECHANGE', 'AGENTSUMMARY'


	INSERT INTO #ShowLabel SELECT 'CASHSECRETPLAY', 'AGENTSUMMARY'			--偷食現金
	INSERT INTO #ShowLabel SELECT 'CREDITSECRETPLAY', 'AGENTSUMMARY'		--偷食批額
	INSERT INTO #ShowLabel SELECT 'SECRETPLAY', 'AGENTSUMMARY'				--兩者皆偷食
	INSERT INTO #ShowLabel SELECT 'FREEMARGIN_UP', 'AGENTSUMMARY'			--免保證金-上線
	--INSERT INTO #ShowLabel SELECT 'FREEMARGIN_DN', 'AGENTSUMMARY'			--免保證金-下線
	INSERT INTO #ShowLabel SELECT 'COMPANY_ACCT', 'AGENTSUMMARY'			--公司戶口
	INSERT INTO #ShowLabel SELECT 'MD_CLIENT', 'AGENTSUMMARY'				--MD客戶
	INSERT INTO #ShowLabel SELECT 'EXP_BOSS_SPECIAL', 'AGENTSUMMARY'		--消費特批

	INSERT INTO #ShowLabel SELECT 'STATUS_RECOVER', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'NO_FOLLOW', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'DENY_CONTACT', 'AGENTSUMMARY'			--VIP拒絕接觸
	INSERT INTO #ShowLabel SELECT 'FIELD_SERVICE', 'AGENTSUMMARY'           --只提供現場服務
	INSERT INTO #ShowLabel SELECT 'LANGUAGE_SERVICE', 'AGENTSUMMARY'        --語言不通可接觸

	INSERT INTO #ShowLabel SELECT 'SPECIALCREATE_UNQUALIFIED', 'AGENTSUMMARY' --開戶條件不達標停用

	INSERT INTO #ShowLabel SELECT 'MD_RECOVER', 'AGENTSUMMARY_MD'
	INSERT INTO #ShowLabel SELECT '90DAY_INACTIVE', 'AGENTSUMMARY_MD'
	INSERT INTO #ShowLabel SELECT '180DAY_INACTIVE', 'AGENTSUMMARY_MD'
	INSERT INTO #ShowLabel SELECT 'MONTH_ACCOUNT_TYPE1', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MONTH_ACCOUNT_TYPE2', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MONTH_ACCOUNT_TYPE3', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MONTH_ACCOUNT_TYPE4', 'AGENTSUMMARY'

	INSERT INTO #ShowLabel SELECT 'WYNN_POINT_SPECIAL', 'AGENTSUMMARY'  --2019-05-27 查數易加上 "永利特批積分" Label

	INSERT INTO #ShowLabel SELECT 'EXCLUDEPOKERCOMM','AGENTSUMMARY' -- Poker 出碼不抽成

	INSERT INTO #ShowLabel SELECT 'NOTTOSTANDARD','AGENTSUMMARY' -- 不達標 (2019-10-01號至2020-07-01號沒有轉碼超過10萬HK的戶口為不達標戶口)
	INSERT INTO #ShowLabel SELECT 'FUNDS_NON_STANDARD','AGENTSUMMARY' -- 不達標 (2019-10-01號至2020-07-01號沒有轉碼超過10萬HK的戶口為不達標戶口)

	INSERT INTO #ShowLabel SELECT 'CF_INACTIVE','AGENTSUMMARY' -- 合資不活躍
	INSERT INTO #ShowLabel SELECT 'CF_NON_STANDARD','AGENTSUMMARY' -- 合資不達標

	/*
		如 **不是** 以下條件即為 現金客
		股東
		股東下線
		有批額
		直接授信
		直接授信下線
	*/
	INSERT INTO #ShowLabel SELECT 'CASHCUST','AGENTSUMMARY' -- 現金客
	INSERT INTO #ShowLabel SELECT 'CASHCUST_MTH','AGENTSUMMARY' -- 現金客-可月結

	INSERT INTO #ShowLabel SELECT 'REFFERER','AGENTSUMMARY' -- 推薦人


	---------------------------------------------------



	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	CREATE TABLE #GetAgentLabel_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel VARCHAR(30)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
		,wRemark NVARCHAR(2000) DEFAULT ('')
	)

	CREATE TABLE #AgentSummaryCreditData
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

		,wDnLvlAgentCodeIn VARCHAR(14)

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)

	Create table #AgentSummaryCreditData_ALL
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wAgentCName NVARCHAR(100)
		,wAgentLevel INT
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)
		
		,wCreditAmt NUMERIC(18,4)					NOT NULL
		,wCapitalAmt NUMERIC(18,4)					NOT NULL
		,wMthInterestAmt NUMERIC(18,4)				NOT NULL
		,wCreditCapitalAmt NUMERIC(18,4)			NOT NULL
		,wCashLoanAmt NUMERIC(18,4)					NOT NULL
		,wMasterCasinoCreditAmt NUMERIC(18,4)		NOT NULL
		,wEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wTTLEXPCreditAmt NUMERIC(18,4)				NOT NULL
		,wCreditAmtYellow NUMERIC(18,4)				NOT NULL
		,wCreditAmtForeign NUMERIC(18,4)			NOT NULL
		,wPokerCreditAmt NUMERIC(18,4)				NOT NULL

		,wFreezeAmt NUMERIC(18,4)					NOT NULL
		,wTTLFreezeAmt NUMERIC(18,4)				NOT NULL

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wIOUFreezeAmt_OD NUMERIC(18,4)				NOT NULL
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)				NOT NULL
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)				NOT NULL
		,wOutstanding_MTH NUMERIC(18,4)				NOT NULL
		,wOutstanding_MASTER NUMERIC(18,4)			NOT NULL
		,wOutstanding_CREDIT NUMERIC(18,4)			NOT NULL
		,wOutstanding_IOU NUMERIC(18,4)				NOT NULL
		,wOutstanding_CIO NUMERIC(18,4)				NOT NULL
		,wOutstanding_CH NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_F NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_loan NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_Store NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_NSettle NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_N NUMERIC(18,4)				NOT NULL
		,wOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_N NUMERIC(18,4)			NOT NULL

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MTH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_MASTER_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_CREDIT_OD NUMERIC(18,4)		NOT NULL
		,wOutstanding_IOU_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CIO_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_CH_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_Y_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wOutstanding_F_OD_loan NUMERIC(18,4)		NOT NULL
		,wOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	--------------------------------------------	--------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_Store NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wTTLOutstanding_Y_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_F_OD NUMERIC(18,4)			NOT NULL
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)	NOT NULL
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MTH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_MASTER NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CREDIT NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_IOU NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CIO NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_CH NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_Y NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER NUMERIC(18,4)		NOT NULL
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_N NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_F_N NUMERIC(18,4)			NOT NULL
		,wRealOutstanding_POKER_N NUMERIC(18,4)		NOT NULL

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MTH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)	NOT NULL
		,wRealOutstanding_IOU_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CIO_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_CH_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_Y_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_F_OD NUMERIC(18,4)		NOT NULL
		,wRealOutstanding_POKER_OD NUMERIC(18,4)		NOT NULL

	)

	CREATE TABLE #sLineGrpAgentLst (
		RowNum INT,
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		mAgentLevel int
	)

	CREATE TABLE #sAgentLabelSnapShot (
	AgentCodeIn		VARCHAR(14),
	LabelCode		varchar(30)
	)

	
	SELECT ag.wAgentCodeIn
	INTO #sAgentList
	FROM dbo.mAgent ag WHERE wType IN ('AGENT', 'STORE') AND (ag.wAgentCodeIn = @pAgentCodeIn	OR ISNULL(@pAgentCodeIn, '') = '')

	--方案不達標, 建議停M, 失聯, 月息綑綁, 黑名單, 例會, 約見不成功, HOLD佣出M
	INSERT INTO #sAgentLabelSnapShot 
	( 
	AgentCodeIn ,
	LabelCode 
	)		
	SELECT 
	alss.AgentCodeIn ,
    alss.LabelCode  
	FROM SUNERP.dbo.AgentLabelSnapshot alss
	WHERE alss.LabelCode IN ('FAILSOLUTION','SUGGESTSTOPM','DISCONNECT','MTHINTRELATE','BLACKLIST','REGULARMEETING','NOAPPOINTMENT', 'MARKERHOLDCOMM','MARKERTIMELY','NOTTOSTANDARD')
    AND (alss.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

	

	--PRINT N'CREDITOVER' + FORMAT(GETDATE(),'hh:mm:ss ffffff')

	IF (@pAgentCodeIn ='' and (@pType ='ALL' or @pType ='CREDITCONTROL'))  --  ALL Agent and Type
	BEGIN
		--DECLARE	@sDate DATE, @sYearMth VARCHAR(6)		
		--SET @sDate = CONVERT(DATE, DATEADD(day,-1,dbo.fnUTC8Now()));    
		--SET @sYearMth = CONVERT(VARCHAR(4), DATEPART(YEAR,CONVERT(DATE, @sDate))) + CONVERT(VARCHAR(2), DATEPART(MONTH,CONVERT(DATE, @sDate)));   
	
		--Insert into @sLineGrpAgentLst
		--SELECT 
		--	ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS RowNum,
		--	vs.wAgentCodeIn, 
		--	vs.wLvlAgentCodeIn, 
		--	vs.wShareLevel, 
		--	0 as mAgentLevel
		--From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','','',1,'Y') vs 
		--where
		--	vs.wAgentCodeIn = vs.wLvlAgentCodeIn

		----Group top agent level
		--SELECT ROW_NUMBER() OVER (ORDER BY mal.wLvlAgentCodeIn) AS RowNum,
		--mal.wLvlAgentCodeIn AS wAgentCodeIn
		--INTO #topAgentLst
		--FROM @sLineGrpAgentLst al
		--INNER JOIN dbo.mAgentLevel mal
		--ON al.wAgentCodeIn = mal.wAgentCodeIn
		--AND mal.wAgentLevel = 1
		--GROUP BY mal.wLvlAgentCodeIn

		--DECLARE @sLoopCount INT = 0,
		--		@sLoopEnd INT = 0,
		--		@sUpAgentCodeIn VARCHAR(14) 

		--SELECT @sLoopEnd = COUNT(wAgentCodeIn) FROM #topAgentLst		
		
		--WHILE (@sLoopCount < @sLoopEnd)
		--	BEGIN
		
		--	SELECT @sUpAgentCodeIn = wAgentCodeIn FROM #topAgentLst WHERE RowNum = @sLoopCount +1
			
		--	INSERT INTO @AgentSummaryCreditData_ALL	    
		--	EXEC [spq].[GetAgentSummaryCredit_Dtl_V2] @sUpAgentCodeIn,'Y','A','N'
			
		--	SET @sLoopCount = @sLoopCount + 1
		--END	

		--INSERT INTO #AgentSummaryCreditData_ALL
		WITH cteAgentSummaryCreditData_ALL AS 
		(
			SELECT wAgentCodeIn, wPokerCreditAmt, wRealOutstanding_POKER, wCreditAmtForeign, wRealOutstanding_F, wCreditAmtYellow, wRealOutstanding_Y, 
			wCapitalAmt , wMthInterestAmt , wCreditAmt , wCreditCapitalAmt , wMasterCasinoCreditAmt, 
			wRealOutstanding_CAP , wRealOutstanding_IOU , wRealOutstanding_CIO , wOutstanding_CH
		FROM dbo.mAgentCredit WITH (nolock) WHERE wType = 'LIVE'
		), cteCreditOver AS (
			SELECT wAgentCodeIn,
			CASE WHEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) < 0 THEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) ELSE 0 END AS POKERShareIOU,
			CASE WHEN (0.9 * wCreditAmtForeign - wRealOutstanding_F) < 0 THEN(0.9 * wCreditAmtForeign - wRealOutstanding_F) ELSE 0 END AS FShareIOU,
			CASE WHEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) < 0 THEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) ELSE 0 END AS YShareIOU
			 FROM cteAgentSummaryCreditData_ALL
		)
		INSERT INTO #GetAgentLabel_ResultData
		(
		    wAgentCodeIn,
		    wLabel,
		    wSeq,
		    wColorA,
		    wColorB,
		    wTitle,
		    wTextColor,
		    wRemark
		)
		SELECT  
			scc.wAgentCodeIn, ll.wLabel, ll.wSeq, ll.wColorA,ll.wColorB,ll.wTitle ,ll.wTextColor,''
		FROM 
			cteAgentSummaryCreditData_ALL scc
		INNER JOIN #LabelList ll
			ON ll.wLabel = 'CREDITOVER'
		INNER JOIN cteCreditOver cco ON cco.wAgentCodeIn = scc.wAgentCodeIn
		--INNER JOIN @sLineGrpAgentLst al
		--ON al.wAgentCodeIn = scc.wAgentCodeIn
		where 0.9 * (wCapitalAmt + wMthInterestAmt + wCreditAmt +wCreditCapitalAmt + wMasterCasinoCreditAmt + cco.POKERShareIOU + cco.FShareIOU + cco.YShareIOU) - (wRealOutstanding_CAP + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH) < 0
		--0.9 * 總信貸 - 已簽 < 0 -->overCredit
	END
	ELSE IF (@pType = 'CREDITCONTROL' AND @pAgentCodeIn <> '') BEGIN
		INSERT INTO #AgentSummaryCreditData	        
		EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn, 'N','A','HKD'

		--IF (
		--SELECT 
		--	(wRealOutstanding_CAP + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) -- wRealOutstanding_Sum 已簽
		--	/ CASE WHEN (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow + wPokerCreditAmt) = 0 THEN 1 ELSE 
		--	(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow + wPokerCreditAmt ) END -- wCredit_Sum 總信貸
		--FROM #AgentSummaryCreditData) > 0.9
		--BEGIN
		--	INSERT INTO #GetAgentLabel_ResultData
		--	SELECT  @pAgentCodeIn, ll.wLabel, ll.wSeq, ll.wColorA,ll.wColorB,ll.wTitle ,ll.wTextColor
		--	FROM #LabelList ll
		--	WHERE ll.wLabel = 'CREDITOVER'
		--END 

		;WITH cteCreditOver2 AS (
			SELECT wAgentCodeIn,
			CASE WHEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) < 0 THEN (0.9 * wPokerCreditAmt - wRealOutstanding_POKER) ELSE 0 END AS POKERShareIOU, --POKER拎左幾多普通額
			CASE WHEN (0.9 * wCreditAmtForeign - wRealOutstanding_F) < 0 THEN(0.9 * wCreditAmtForeign - wRealOutstanding_F) ELSE 0 END AS FShareIOU,
			CASE WHEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) < 0 THEN (0.9 * wCreditAmtYellow - wRealOutstanding_Y) ELSE 0 END AS YShareIOU
			 FROM #AgentSummaryCreditData
			)

			INSERT INTO #GetAgentLabel_ResultData
			(
		    wAgentCodeIn,
		    wLabel,
		    wSeq,
		    wColorA,
		    wColorB,
		    wTitle,
		    wTextColor,
		    wRemark
			)
			SELECT  @pAgentCodeIn, ll.wLabel, ll.wSeq, ll.wColorA,ll.wColorB,ll.wTitle ,ll.wTextColor,''
			FROM #LabelList ll
			INNER JOIN #AgentSummaryCreditData ascd ON ascd.wAgentCodeIn = @pAgentCodeIn
			INNER JOIN cteCreditOver2 cco2 ON cco2.wAgentCodeIn = ascd.wAgentCodeIn
			WHERE ll.wLabel = 'CREDITOVER'
			AND 0.9 * (ascd.wCapitalAmt + ascd.wMthInterestAmt + ascd.wCreditAmt +ascd.wCreditCapitalAmt + ascd.wMasterCasinoCreditAmt + cco2.POKERShareIOU + cco2.FShareIOU + cco2.YShareIOU) - (ascd.wRealOutstanding_CAP + ascd.wRealOutstanding_IOU + ascd.wRealOutstanding_CIO + ascd.wOutstanding_CH) < 0
			--0.9 * 總信貸 - 已簽 < 0 -->overCredit
		/*
		--Check 二級授信 		
		if ((Select Top 1 wIsDirectCreditAcc from @AgentSummaryCreditData)='N')
		begin
			
			if (exists (Select RowID from dbo.mAgent with (nolock) 
							where wAgentCodeIn=@pAgentCodeIn 
								and wType='AGENT' and wStatus='A' and isnull(wLvl2CreditContractNo,'')<>''))
			begin			
				INSERT  INTO #GetAgentLabel_ResultData
					SELECT  @pAgentCodeIn, 'LVL2CREDIT', '150', 'LimeGreen', 'LimeGreen', 'LVL2CREDIT', 'White'
			end
		end
		*/
	end

	--PRINT N'批額到期' + FORMAT(GETDATE(),'hh:mm:ss ffffff')

	-- 批額到期
	DECLARE @sCreditExpire VARCHAR(1) = '';
	DECLARE @sExpiryDay INT;
    SELECT  @sExpiryDay = CAST(wValue AS INT) FROM dbo.mSysTable WITH (nolock) WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY' AND wType = 'SYS';

	IF (@pAgentCodeIn ='' and (@pType ='ALL' or @pType ='CREDITCONTROL') )  --  ALL Agent and Type
	BEGIN
		;with cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCreditExpiryDate FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurDateTime, wStatus, wCreditExpiryDate FROM arch.vwCreditTran AS vct WITH (nolock)
		), cteLastCredit as (
			SELECT 
				(ROW_NUMBER() OVER(PARTITION BY ec.wAgentCodeIn ORDER BY ec.wAgentCodeIn ASC)) AS wRID,				
				ec.wAgentCodeIn,			
				max(ec.wCurDateTime) as wCurDateTime
			FROM 
				cteAllCreditTran ec with (nolock)
			INNER JOIN 
				dbo.mAgent ma with (nolock) ON ma.wAgentCodeIn = ec.wAgentCodeIn
			WHERE 
				ec.wStatus = 'O'
				AND ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
			group by 
				ec.wAgentCodeIn
		),
		cteCredit as (
			SELECT 
				ec.wAgentCodeIn
				,wCreditExpire = CASE WHEN DATEDIFF(DAY, ISNULL(ec.wCreditExpiryDate, DATEADD(DAY, @sExpiryDay, ec.wCurDateTime)), CONVERT(DATE, dbo.fnUTC8Now())) > 0 THEN 'Y' ELSE 'N' END
			FROM 
				cteAllCreditTran ec with (nolock)
			INNER JOIN 
				cteLastCredit cr WITH (nolock) ON cr.wAgentCodeIn = ec.wAgentCodeIn and ec.wCurDateTime=cr.wCurDateTime and cr.wRID=1
		)

		INSERT  INTO #GetAgentLabel_ResultData
		(
			wAgentCodeIn,
			wLabel,
			wSeq,
			wColorA,
			wColorB,
			wTitle,
			wTextColor,
			wRemark
		)
		SELECT  
			wAgentCodeIn, ll.wLabel, ll.wSeq, ll.wColorA,ll.wColorB,ll.wTitle ,ll.wTextColor,''
		FROM
			cteCredit WITH (nolock) 
		INNER JOIN
			#LabelList ll 
			ON ll.wLabel = 'CREDITEXPIRE'
		where
			wCreditExpire='Y'
	END
	ELSE
	BEGIN
		;WITH cteAllCreditTran AS (
			SELECT RowID, wAgentCodeIn, wStatus, wCurDateTime, wCreditExpiryDate FROM dbo.eCreditTran AS ect WITH (nolock)
			-- UNION ALL
			-- SELECT RowID, wAgentCodeIn, wStatus, wCurDateTime, wCreditExpiryDate FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		SELECT TOP 1
			@sCreditExpire = CASE WHEN DATEDIFF(DAY, ISNULL(ec.wCreditExpiryDate, DATEADD(DAY, @sExpiryDay, ec.wCurDateTime)), CONVERT(DATE, dbo.fnUTC8Now())) > 0 THEN 'Y' ELSE 'N' END
		FROM cteAllCreditTran ec
		INNER JOIN dbo.mAgent ma WITH (nolock) 
			ON ma.wAgentCodeIn = ec.wAgentCodeIn
		WHERE 
			ec.wAgentCodeIn = @pAgentCodeIn
			AND ec.wStatus = 'O'
			AND ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
		ORDER BY wCurDateTime DESC;

		IF (@sCreditExpire = 'Y')
		BEGIN
			INSERT  INTO #GetAgentLabel_ResultData
			(
		    wAgentCodeIn,
		    wLabel,
		    wSeq,
		    wColorA,
		    wColorB,
		    wTitle,
		    wTextColor,
		    wRemark
			)
			SELECT  @pAgentCodeIn, ll.wLabel, ll.wSeq, ll.wColorA,ll.wColorB,ll.wTitle ,ll.wTextColor,''
			FROM #LabelList ll
			WHERE ll.wLabel = 'CREDITEXPIRE'
		END
	END
	------------------------------------------------------------------------------------------
	
	-- V2
	--INSERT INTO @Labellst VALUES ('SOLUTION') -- 達標
	--INSERT INTO @Labellst VALUES ('FAILSOLUTION') -- 不達標
	--INSERT INTO @Labellst VALUES ('NoResponse') -- 沒有方案
	--INSERT INTO @Labellst VALUES ('60Return') -- 60天無回款
	--INSERT INTO @Labellst VALUES ('NoAppointment') -- 約見不成功
	--INSERT INTO @Labellst VALUES ('SUGGESTSTOPM') -- 建議停M
	--INSERT INTO @Labellst VALUES ('DISCONNECT') -- 失聯
	--INSERT INTO @Labellst VALUES ('BLACKLIST') -- 黑名單
	--INSERT INTO @Labellst VALUES ('REALLOCATE') -- 資產處理中
	--INSERT INTO @Labellst VALUES ('RESTRUCTURING') -- 分期還款
	--INSERT INTO @Labellst VALUES ('CREDITOVER') -- 額度屆滿
	--INSERT INTO @Labellst VALUES ('HOLDCOMM') -- 出佣回M
	--INSERT INTO @Labellst VALUES ('MTHINTRELATE') -- 月息綑綁
	--INSERT INTO @Labellst VALUES ('SmallAmount') -- 小額
		

	

	--之前用dbo.eCreditControlContact Table的LABEL轉用SUNERP.dbo.AgentLabelSnapShot 11/12/2019
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn ,
	                                        wLabel ,
	                                        wSeq ,
	                                        wColorA ,
	                                        wColorB ,
	                                        wTitle ,
	                                        wTextColor,
											wRemark )
	 SELECT salss.AgentCodeIn ,
            ll.wLabel ,
            ll.wSeq ,
            ll.wColorA ,
            ll.wColorB ,
            ll.wTitle ,
            ll.wTextColor,
			'' 
	 FROM #sAgentLabelSnapShot salss
	 INNER JOIN #LabelList ll 
	 ON salss.LabelCode = ll.wLabel

	 
	;WITH cteAgentData AS (
		SELECT ag.wAgentCodeIn, ag.wType, ag.wIVRPwd, ag.wStatus, ag.wIsDirectCreditAcc, ext.wExpAutoPay, ag.wLvl2CreditContractNo,
			ext.wStopM,ext.wCreditBlackList,ext.wSmallAmount,ext.wLabelCashSecretPlay,ext.wLabelCreditSecretPlay,ext.wLabelIsFreeMargin,ext.wStopSettleTran,ext.wStatusRecoverCount,
			ISNULL(pa.ExcludePokerComm,'N') AS wExcludePokerComm, ext.wIsAgentNameChanged
		--INTO #tmpAgentData
		FROM #sAgentList al
		INNER JOIN dbo.mAgent ag WITH (nolock) 
			ON al.wAgentCodeIn = ag.wAgentCodeIn
		INNER JOIN dbo.mAgentExt ext WITH (nolock) 
			ON ag.wAgentCodeIn = ext.wAgentCodeIn
		LEFT JOIN SUNERP.dbo.PokerAgent pa ON pa.AgentCodeIn=ag.wAgentCodeIn
	)

	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ag.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,CASE WHEN ll.wLabel = 'STATUS_RECOVER' THEN CONCAT(ll.wTitle, ag.wStatusRecoverCount) ELSE ll.wTitle END 
	,ll.wTextColor
	,''
	FROM cteAgentData ag 
	JOIN #LabelList ll 
	ON 1 = 1
	WHERE (ag.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ag.wType IN ('AGENT', 'STORE')
	AND (
	(ll.wLabel = 'HASIVRPWD' AND ISNULL(ag.wIVRPwd, '') = '' AND @pType IN ('ALL','AGENTSUMMARY'))
	OR (ll.wLabel = 'INACTIVE' AND ag.wStatus = 'I' AND @pType IN ('ALL','AGENTSUMMARY'))
	OR (ll.wLabel = 'STOPSETTLETRAN' AND ISNULL(ag.wStopSettleTran, 'N') = 'Y' AND @pType IN ('ALL','AGENTSUMMARY'))
	OR (ll.wLabel = 'DIRECTCREDITACC' AND ISNULL(ag.wIsDirectCreditAcc, 'N') = 'Y' )	
	OR (ll.wLabel = 'STOPM' AND ISNULL(ag.wStopM, 'N') = 'Y')-- AND ISNULL(ag.wCreditBlackList, 'N') = 'N')
	OR (ll.wLabel = 'SMALL_CREDIT' AND ISNULL(ag.wSmallAmount, 'N') = 'Y')	
	OR (ll.wLabel = 'AUTOPAY' AND ISNULL(ag.wExpAutoPay,'N') = 'Y' AND @pType IN ('ALL','AGENTSUMMARY'))
	OR (ll.wLabel = 'LVL2CREDIT' AND ISNULL(ag.wLvl2CreditContractNo,'')<>'' AND ISNULL(ag.wIsDirectCreditAcc, 'N') = 'N' )
	OR (ll.wLabel = 'CASHSECRETPLAY' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'N' AND @pType IN ('ALL','AGENTSUMMARY'))	
	OR (ll.wLabel = 'CREDITSECRETPLAY' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'N' AND @pType IN ('ALL','AGENTSUMMARY'))	
	OR (ll.wLabel = 'SECRETPLAY' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'Y' AND @pType IN ('ALL','AGENTSUMMARY'))	
	OR (ll.wLabel = 'FREEMARGIN_UP' AND ISNULL(ag.wLabelIsFreeMargin, 'N') = 'Y' AND @pType IN ('ALL','AGENTSUMMARY'))	
	OR (ll.wLabel = 'BLACKLIST' AND ISNULL(ag.wCreditBlackList, 'N') = 'Y' AND @pType IN ('ALL','CREDITCONTROL'))
	OR (ll.wLabel = 'STATUS_RECOVER' AND ISNULL(ag.wStatusRecoverCount, 0) > 0 AND @pType IN ('ALL','AGENTSUMMARY'))	
	OR (ll.wLabel = 'EXCLUDEPOKERCOMM' AND ISNULL(ag.wExcludePokerComm, 'N') = 'Y')
	OR (ll.wLabel = 'AGENTNAMECHANGE' AND ISNULL(ag.wIsAgentNameChanged, 'N') = 'Y')
	)
	

	--公司戶口
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,''
	FROM dbo.mAgentIdentity ai WITH (nolock) 
	JOIN #LabelList ll
	ON ll.wLabel = 'COMPANY_ACCT'
	WHERE ai.wType = 'COMPANY_ACCT' AND wValue = 'Y' AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	
	-- 資金不達標 | 合資不活躍 | 合資不達標
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,CASE WHEN ai.wType IN ('REFFERER') THEN ai.wRemark ELSE '' END
	FROM dbo.mAgentIdentity ai WITH (nolock) 
	JOIN #LabelList ll
	ON ll.wLabel = ai.wType
	WHERE ai.wType IN ('FUNDS_NON_STANDARD','CF_INACTIVE','CF_NON_STANDARD','CASHCUST_MTH','REFFERER') 
	AND wValue = 'Y' AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')


	--消費特批
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,''
	FROM dbo.mAgentIdentity ai WITH (nolock) 
	JOIN #LabelList ll
	ON ll.wLabel = 'EXP_BOSS_SPECIAL'
	JOIN dbo.mDepartment md ON ai.wDeptRid = md.RowID AND md.wActive = 'A' AND md.wUserLineGrp = ''
	WHERE ai.wType = 'EXP_BOSS_SPECIAL' AND wValue = 'Y' AND md.wCode = 'ROOM' AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
	@pType <> 'AGENTSUMMARY'

	----------------------------------------------
	-- Get MD Agent List
	/*
	INSERT INTO #sMDAgentList (wAgentCodeIn, wUpdDt)
	--EXEC [spq].[GetMDAgentServeLst] @pAgentCodeIn
	SELECT * 
	--INTO #sMDAgentList
	FROM dbo.fnGetMDAgentLst()
	WHERE (wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	*/

	--/*
	;WITH cteInLine AS (
		SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_LINE'
	), cteExLine AS (
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wUpLvlAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_LINE'
	), cteLine AS (
		SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInLine il
		LEFT JOIN cteExLine el
		ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE el.wAgentCodeIn IS NULL
	), cteInAgent AS (
		SELECT il.wAgentCodeIn, il.wUpdDt FROM cteLine il
		UNION ALL
		SELECT ma.wAgentCodeIn, CASE WHEN md.wUpdDt > ISNULL(ma.wUpdDt,ma.wCreateDate) THEN md.wUpdDt ELSE ISNULL(ma.wUpdDt,ma.wCreateDate) END AS wUpdDt
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'INCLUDE_AGENT'
	), cteInAgent_Group AS (
		SELECT il.wAgentCodeIn, MAX(il.wUpdDt) AS wUpdDt FROM cteInAgent il GROUP BY il.wAgentCodeIn
	), cteExAgent AS (
		SELECT ma.wAgentCodeIn
		FROM dbo.mAgent ma WITH (NOLOCK)
		INNER JOIN mAgentMD md WITH (NOLOCK)
		ON ma.wAgentCodeIn = md.wAgentCodeIn
		AND md.wStatus = 'A'
		WHERE ma.wType IN ('AGENT', 'STORE')
			AND ma.wStatus = 'A'
			AND md.wType = 'EXCLUDE_AGENT'
	), cteAgent AS (
		SELECT il.wAgentCodeIn, il.wUpdDt FROM cteInAgent_Group il
		LEFT JOIN cteExAgent el
		ON il.wAgentCodeIn = el.wAgentCodeIn
		WHERE el.wAgentCodeIn IS NULL
	)	
	INSERT INTO #sMDAgentList (wAgentCodeIn, wUpdDt)
	SELECT * FROM cteAgent
		WHERE @pAgentCodeIn = '' OR wAgentCodeIn = @pAgentCodeIn
	--*/
	----------------------------------------------

	--MD客
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,''
	FROM #sMDAgentList ai
	INNER JOIN #LabelList ll
	ON ll.wLabel = 'MD_CLIENT'
	INNER JOIN #ShowLabel sl
	ON ll.wLabel = sl.wLabel
	WHERE @pType IN ('ALL','AGENTSUMMARY') AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

	--MD 客NO FOLLOW
	;WITH cteMDFollow AS (
		SELECT rd.wAgentCodeIn, ISNULL(mf.wStatus,'T') AS wStatus
		FROM #GetAgentLabel_ResultData rd 
		LEFT JOIN mAgentFollow mf WITH (nolock) 
		ON rd.wAgentCodeIn = mf.wAgentCodeIn
		WHERE rd.wLabel = 'MD_CLIENT'
		AND mf.wYearMth = ''
		AND mf.wStatus = 'A'
	),
	cteRollList AS (
		SELECT DISTINCT smal.wAgentCodeIn FROM #sMDAgentList smal
		INNER JOIN dbo.eRollTran ert WITH (nolock) 
			ON ert.wAgentCodeIn = smal.wAgentCodeIn
	)
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT distinct mda.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,''
	FROM #sMDAgentList mda
	INNER JOIN #LabelList ll
	ON ll.wLabel = 'NO_FOLLOW'
	LEFT JOIN cteMDFollow mf WITH (nolock) 
		ON mf.wAgentCodeIn = mda.wAgentCodeIn
	LEFT JOIN cteRollList cr WITH (nolock) 
		ON cr.wAgentCodeIn = mda.wAgentCodeIn
	WHERE @pType IN ('ALL','AGENTSUMMARY') 
	AND mf.wAgentCodeIn IS NULL
	AND cr.wAgentCodeIn IS NULL

	--MD復甦x
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle + CAST(ai.wRecovery AS VARCHAR(18))
	,ll.wTextColor
	,''
	FROM dbo.mAgentLossRecover ai
	INNER JOIN #LabelList ll
	ON ll.wLabel = 'MD_RECOVER'
	INNER JOIN #ShowLabel sl
	ON ll.wLabel = sl.wLabel
	WHERE @pType IN ('ALL','AGENTSUMMARY_MD') AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ai.wRecovery > 0;

	--不活躍-90日流x
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle + CAST(ai.w90DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 90 AND ai.wDaysPassAfterLastRoll < 180, 1, 0) AS VARCHAR(18))
	,ll.wTextColor
	,''
	FROM dbo.mAgentLossRecover ai
	INNER JOIN #LabelList ll
	ON ll.wLabel = '90DAY_INACTIVE'
	INNER JOIN #ShowLabel sl
	ON ll.wLabel = sl.wLabel
	WHERE @pType IN ('ALL','AGENTSUMMARY_MD') AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ai.w90DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 90 AND ai.wDaysPassAfterLastRoll < 180, 1, 0) > 0;

	--不活躍-180日流失x
	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT ai.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle + CAST(ai.w180DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 180, 1, 0) AS VARCHAR(18))
	,ll.wTextColor
	,''
	FROM dbo.mAgentLossRecover ai
	INNER JOIN #LabelList ll
	ON ll.wLabel = '180DAY_INACTIVE'
	INNER JOIN #ShowLabel sl
	ON ll.wLabel = sl.wLabel
	WHERE @pType IN ('ALL','AGENTSUMMARY_MD') AND
	(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ai.w180DaysLost + IIF(ai.wDaysPassAfterLastRoll >= 180, 1, 0) > 0;
	

	--Up Level Agent-----------------------------------------------------------------------------------------------

	SELECT ma.wAgentCodeIn
	,SUM(CASE WHEN mae.wLabelCashSecretPlay = 'Y' THEN 1 ELSE 0 END) AS wLabelCashSecretPlay
	,SUM(CASE WHEN mae.wLabelCreditSecretPlay = 'Y' THEN 1 ELSE 0 END) AS wLabelCreditSecretPlay
	,SUM(CASE WHEN mae.wLabelIsFreeMargin = 'Y' THEN 1 ELSE 0 END) AS wLabelIsFreeMargin
	INTO #UpLevelCheck
	FROM dbo.mAgent ma WITH (nolock) 
	INNER JOIN dbo.mAgentLevel mal WITH (nolock) 
	ON ma.wAgentCodeIn = mal.wAgentCodeIn
	AND ma.wAgentCodeIn != mal.wLvlAgentCodeIn
	AND ISNULL(mal.wExpireYearMth,'') = '' 
	INNER JOIN dbo.mAgentExt mae WITH (nolock) 
	ON mal.wLvlAgentCodeIn = mae.wAgentCodeIn
	WHERE ma.wType IN ('AGENT', 'STORE')
	AND (mae.wLabelCashSecretPlay = 'Y' OR mae.wLabelCreditSecretPlay = 'Y' OR mae.wLabelIsFreeMargin = 'Y')
	AND (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	GROUP BY ma.wAgentCodeIn

	INSERT INTO #GetAgentLabel_ResultData
	(
		wAgentCodeIn,
		wLabel,
		wSeq,
		wColorA,
		wColorB,
		wTitle,
		wTextColor,
		wRemark
	)
	SELECT uc.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wTitle
	,ll.wTextColor
	,''
	FROM #UpLevelCheck uc
	JOIN #LabelList ll 
	ON 1 = 1
	WHERE 
	(ll.wLabel = 'CASHSECRETPLAY'  AND uc.wLabelCreditSecretPlay = 0 AND uc.wLabelCashSecretPlay > 0)
	OR (ll.wLabel = 'CREDITSECRETPLAY' AND uc.wLabelCreditSecretPlay > 0 AND uc.wLabelCashSecretPlay = 0)	
	OR (ll.wLabel = 'SECRETPLAY' AND uc.wLabelCreditSecretPlay > 0 AND uc.wLabelCashSecretPlay > 0)
	--OR (ll.wLabel = 'FREEMARGIN_DN' AND uc.wLabelIsFreeMargin > 0)

	---------------------------------------------------------------------------------------------------------------

	--2018-07-23 OP#20576,會計開戶條件，特批開戶
	IF EXISTS(SELECT 1 FROM dbo.mSysTable WITH(NOLOCK) WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
	BEGIN
		IF @pType IN ('ALL','AGENTSUMMARY')
		BEGIN
			DECLARE @sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00'

			SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
			FROM dbo.mSysTable mst WITH(NOLOCK)
			WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

			INSERT INTO #GetAgentLabel_ResultData
			(
				wAgentCodeIn,
				wLabel,
				wSeq,
				wColorA,
				wColorB,
				wTitle,
				wTextColor,
				wRemark
			)
			SELECT mae.wAgentCodeIn
			,ll.wLabel
			,ll.wSeq
			,ll.wColorA
			,ll.wColorB
			,ll.wTitle
			,ll.wTextColor
			,''
			FROM dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
			JOIN #LabelList ll
			ON ll.wLabel = 'SPECIALCREATE_UNQUALIFIED'
			WHERE (ma.wCreateDate > = @sAgentCreateCheckStartDateTime) AND
				  (mae.wIsSpecialCreateQualified = 'F') AND
				 (mae.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		END
	END

	--VIP拒絕接觸
	IF @pType IN ('ALL','AGENTSUMMARY')
	BEGIN
		INSERT INTO #GetAgentLabel_ResultData
		SELECT ai.wAgentCodeIn
		,ll.wLabel
		,ll.wSeq
		,ll.wColorA
		,ll.wColorB
		,ll.wTitle
		,ll.wTextColor
		,''
		FROM dbo.mAgentIdentity ai WITH (nolock) 
		JOIN #LabelList ll
		ON ll.wLabel = ai.wType
		WHERE ai.wType IN('FIELD_SERVICE' ,'DENY_CONTACT' ,'LANGUAGE_SERVICE') AND wValue = 'Y' AND
		(ai.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	END

	--OP#28413,月結按XXX，轉移到積分概況顯示，這裡去掉
	--OP#25439,2019-02-22 月結按卡類型
	--IF @pType IN ('ALL','AGENTSUMMARY')
	--BEGIN
	--    DECLARE @sNowYearMonth VARCHAR(6) =  '';
	--	SET @sNowYearMonth =CONVERT(VARCHAR(4), YEAR(@sNow)) + CASE WHEN MONTH(@sNow)<10 THEN '0' ELSE '' END  + CONVERT(VARCHAR(4), MONTH(@sNow))

	--    INSERT INTO #GetAgentLabel_ResultData
	--	SELECT ma.wAgentCodeIn
	--	,ll.wLabel
	--	,ll.wSeq
	--	,ll.wColorA
	--	,ll.wColorB
	--	,ll.wTitle
	--	,ll.wTextColor
	--	FROM dbo.mAgent ma WITH (nolock) 
	--	INNER JOIN SUNERP.dbo.AgentAccTypeSnapshot aats ON ma.wAgentCodeIn = aats.AgentCodeIn AND aats.YearMth = @sNowYearMonth
	--	INNER JOIN #LabelList ll ON 1=1
	--	WHERE ma.wStatus = 'A' AND ma.wAccountType <> aats.AccountType 
	--	 AND LEFT(ma.wAccountType,1) = 'G'   --2019-05-28 由尊悅轉為其他會 Label才會出現
	--	 AND (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	--	 AND ll.wLabel = CASE WHEN aats.AccountType IN ('G01','G02','G03') THEN 'MONTH_ACCOUNT_TYPE2' 
	--	                      WHEN aats.AccountType IN ('A01','A02','A03') THEN 'MONTH_ACCOUNT_TYPE3'
	--						  WHEN aats.AccountType IN ('S01','S02') THEN 'MONTH_ACCOUNT_TYPE4'
	--						  ELSE 'MONTH_ACCOUNT_TYPE1' END
	--END

	--2019-05-27 OP#28416 查數易加上 "永利特批積分" Label
	IF @pType IN ('ALL','AGENTSUMMARY')
	BEGIN
		DECLARE @sDate			DATE = DATEADD(DAY, -1, dbo.fnUTC8Now()),
				@sYearMth		VARCHAR(6) = '';

		SET @sYearMth = CAST(YEAR(@sDate) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(@sDate) AS VARCHAR(2)), 2)
		INSERT INTO #GetAgentLabel_ResultData
		(
		    wAgentCodeIn,
		    wLabel,
		    wSeq,
		    wColorA,
		    wColorB,
		    wTitle,
		    wTextColor,
		    wRemark
		)
		SELECT 
			awpss.AgentCodeIn
			,ll.wLabel
			,ll.wSeq
			,ll.wColorA
			,ll.wColorB
			,ll.wTitle
			,ll.wTextColor
			,''
		FROM SUNERP.dbo.AgentWynnPointSpecialSet awpss
		INNER JOIN #LabelList ll ON 1=1
		WHERE 
			awpss.RecStatus = 'ACTIVE'
			 AND (awpss.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
			  AND ll.wLabel = 'WYNN_POINT_SPECIAL'
			AND (awpss.EffectYearMth <= @sYearMth AND (awpss.ExpiredYearMth >= @sYearMth OR awpss.ExpiredYearMth = ''))
		--2019-05-31 當狀態為失效時,當月最後一天早上8:00前 查數易加上 "永利特批積分" Label
		DECLARE @sCount INT =0;
		SELECT @sCount=COUNT(*) FROM #GetAgentLabel_ResultData WHERE wLabel='WYNN_POINT_SPECIAL'
		IF @sCount=0
		   BEGIN
		    INSERT INTO #GetAgentLabel_ResultData
			(
				wAgentCodeIn,
				wLabel,
				wSeq,
				wColorA,
				wColorB,
				wTitle,
				wTextColor,
				wRemark
			)
			SELECT 
				awpss.AgentCodeIn
				,ll.wLabel
				,ll.wSeq
				,ll.wColorA
				,ll.wColorB
				,ll.wTitle
				,ll.wTextColor
				,''
			FROM SUNERP.dbo.AgentWynnPointSpecialSet awpss
			INNER JOIN #LabelList ll ON 1=1
			WHERE 
				awpss.RecStatus = 'EXPIRED'
					AND (awpss.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
					AND ll.wLabel = 'WYNN_POINT_SPECIAL'
				AND (awpss.EffectYearMth <= @sYearMth AND (awpss.ExpiredYearMth >= @sYearMth OR awpss.ExpiredYearMth = ''))				
				AND ISNULL(awpss.EffectYearMth,'') <> ''
				AND  DATEDIFF(day,dbo.fnUTC8Now(),
					DATEADD(DAY,-1,DATEADD(MONTH,1,CAST((LEFT(awpss.EffectYearMth,4)+'-'+SUBSTRING(awpss.EffectYearMth,5,LEN(awpss.EffectYearMth))+'-'+'01 8:00') AS DATETIME)))
				)>0
		   END
           
	END	
	---------------------------------------------------------------------------------------------------------------
	-- OP#42212, 存款回贈更改 20201228
	;WITH cteAgentChipIntType AS  
	(
		SELECT TOP 1 
		acit.AgentCodeIn AS wAgentCodeIn,
		acit.ChipIntType AS wLabel,
		0 AS wSeq ,
		( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN '#FBE900'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN '#555555'
			END 
		) AS wColorA,
		( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN '#FBE900'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN '#555555'
				 END 
		 ) AS wColorB,
		 ( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN N'保留日息'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN N'暫停日息'
					--WHEN acit.ChipIntType = 'CUR_INT'
					--THEN N'本月日息'
				END 
			) AS  wTitle,
			( CASE
				WHEN acit.ChipIntType = 'HOLD_INT'
					THEN '#B63A49'
				WHEN acit.ChipIntType = 'EXPIRE_INT'
					THEN '#FFFFFF'
				 END 
			 )  AS wTextColor
		FROM SUNERP.dbo.AgentChipIntType acit 
		WHERE acit.AgentCodeIn = @pAgentCodeIn 
		ORDER BY acit.YearMth DESC
	)
	INSERT INTO #GetAgentLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wColorA, wColorB, wTitle, wTextColor, wRemark )
	SELECT caci.wAgentCodeIn,
           caci.wLabel,
           caci.wSeq,
           caci.wColorA,
           caci.wColorB,
           caci.wTitle,
           caci.wTextColor,
		   ''
	FROM cteAgentChipIntType caci
	WHERE caci.wLabel = 'HOLD_INT' OR caci.wLabel = 'EXPIRE_INT'
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	--現金客
	IF	(ISNULL(@pAgentCodeIn,'')) != '' AND @pType = 'AGENTSUMMARY'
	BEGIN
		DECLARE @sIsCashCustomer VARCHAR(1) = 'Y'

		SELECT @sIsCashCustomer = dbo.fnGetCashCustByAgent(@pAgentCodeIn)

		--;WITH cteAgent AS (
		--	SELECT ma.wAgentCodeIn, 
		--	ma.wIsDirectCreditAcc
		--	FROM dbo.mAgentLevel mal 
		--	INNER JOIN dbo.mAgent ma
		--	ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
		--	WHERE mal.wAgentCodeIn = @pAgentCodeIn 
		--	AND mal.wExpireYearMth = ''
		--), cteCapital AS (
		--	SELECT ma.wAgentCodeIn, 
		--	SUM(ISNULL(mab.wCapitalAmt,0)) AS wCapitalAmt 
		--	FROM cteAgent ma
		--	LEFT JOIN dbo.mAgentBal mab
		--	ON ma.wAgentCodeIn = mab.wAgentCodeIn
		--	AND mab.wCapitalAmt > 0	
		--	GROUP BY ma.wAgentCodeIn
		--), cteCredit AS (
		--	SELECT ma.wAgentCodeIn, 
		--	SUM(ISNULL(ect.wCreditAmt,0) + ISNULL(ect.wCreditCapitalAmt,0)) AS wCreditAmt
		--	FROM cteAgent ma
		--	LEFT JOIN dbo.eCreditTran ect
		--	ON ma.wAgentCodeIn = ect.wAgentCodeIn
		--	AND ect.wStatus = 'O'
		--	GROUP BY ma.wAgentCodeIn
		--)

		--SELECT @sIsCashCustomer = 'N'
		--FROM cteAgent ma
		--INNER JOIN cteCapital cp
		--ON ma.wAgentCodeIn = cp.wAgentCodeIn
		--INNER JOIN cteCredit ct
		--ON ma.wAgentCodeIn = ct.wAgentCodeIn
		--WHERE ma.wIsDirectCreditAcc = 'Y'
		--OR wCapitalAmt > 0
		--OR ct.wCreditAmt > 0

		INSERT INTO #GetAgentLabel_ResultData
		(
		    wAgentCodeIn,
		    wLabel,
		    wSeq,
		    wColorA,
		    wColorB,
		    wTitle,
		    wTextColor,
			wRemark
		)
		SELECT @pAgentCodeIn AS wAgentCodeIn,
               mal.wLabelCode AS wLabel,
               mal.wSeqNo AS wSeq,
			   mal.wBackGroundColorA AS wColorA,
               mal.wBackGroundColorB AS wColorB,
               mal.wLabelTitle AS wTitle,              
               mal.wForeGroundColor AS wTextColor ,
			   ''
		FROM dbo.mAgentLabel mal 
		INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = @pAgentCodeIn
		WHERE mal.wLabelCode = 'CASHCUST'
		AND ma.wType = 'AGENT'
		AND @sIsCashCustomer = 'Y'
	END

-------------------------------------------------------------------------------------

	--INSERT INTO #GetAgentLabel_ResultData
	--SELECT ect.wAgentCodeIn
	--,ll.wLabel
	--,ll.wSeq
	--,ll.wColorA
	--,ll.wColorB
	--,ll.wLabel AS wTitle 
	--FROM dbo.eCreditTran ect 
	--JOIN @Labellst ll 
	--ON 1 = 1
	--WHERE ect.wAgentCodeIn = @pAgentCodeIn
	--AND ect.wStatus = 'O'
	--AND (ll.wLabel = 'STOPM' AND ect.wURemark like '%PAUSE%')
	--GROUP BY ect.wAgentCodeIn
	--,ll.wLabel
	--,ll.wSeq
	--,ll.wColorA
	--,ll.wColorB
	--,ll.wLabel 
	
	--Convert Lang
	--UPDATE rd SET wTitle = lu.wTitle
	--FROM #GetAgentLabel_ResultData rd
	--INNER JOIN dbo.mLookUp lu
	--ON rd.wLabel = lu.wCode
	--AND lu.wType IN ('CCCONTACTLABEL','AGENTLABEL')

	--Update Color when null
	UPDATE rd SET rd.wColorA = '#E51400'
	FROM #GetAgentLabel_ResultData rd
	WHERE ISNULL(wColorA,'') = ''

	UPDATE rd SET rd.wColorB = '#D61300'
	FROM #GetAgentLabel_ResultData rd
	WHERE ISNULL(wColorB,'') = ''

	UPDATE rd SET rd.wTextColor = 'White'
	FROM #GetAgentLabel_ResultData rd
	WHERE ISNULL(wTextColor,'') = ''
	

	SELECT DISTINCT wAgentCodeIn,
                    wLabel,
                    wSeq,
                    wColorA,
                    wColorB,
                    wTitle,
                    wTextColor,
                    wRemark 
	INTO #FinalResultData FROM #GetAgentLabel_ResultData;

	IF @pType IN ('AGENTSUMMARY', 'AGENTSUMMARY_MD')
	BEGIN
		SELECT rd.wAgentCodeIn,
               rd.wLabel,
               rd.wSeq,
               rd.wColorA,
               rd.wColorB,
               rd.wTitle,
               rd.wTextColor,
			   rd.wRemark 
		FROM #FinalResultData rd 
		INNER JOIN #ShowLabel sl 
		ON rd.wLabel = sl.wLabel
		AND sl.wShowType = @pType  
		ORDER BY rd.wSeq
	END
	ELSE
	BEGIN
		SELECT wAgentCodeIn,
               wLabel,
               wSeq,
               wColorA,
               wColorB,
               wTitle,
               wTextColor,
			   wRemark 
		FROM #FinalResultData ORDER BY wSeq
	END

	IF object_id('tempdb..#LabelList') IS NOT NULL
	DROP TABLE #LabelList
	IF object_id('tempdb..#sLastAssess') IS NOT NULL
	DROP TABLE #sLastAssess
	IF object_id('tempdb..#GetAgentLabel_ResultData') IS NOT NULL
	DROP TABLE #GetAgentLabel_ResultData
	IF object_id('tempdb..#ShowLabel') IS NOT NULL
	DROP TABLE #ShowLabel
	IF object_id('tempdb..#topAgentLst') IS NOT NULL
	DROP TABLE #topAgentLst
	IF object_id('tempdb..#AgentSummaryCreditData') IS NOT NULL
	DROP TABLE #AgentSummaryCreditData
	IF object_id('tempdb..#AgentSummaryCreditData_ALL') IS NOT NULL
	DROP TABLE #AgentSummaryCreditData_ALL
	IF object_id('tempdb..#sLineGrpAgentLst') IS NOT NULL
	DROP TABLE #sLineGrpAgentLst
	IF object_id('tempdb..#UpLevelCheck') IS NOT NULL
	DROP TABLE #UpLevelCheck
	IF object_id('tempdb..#FinalResultData') IS NOT NULL
	DROP TABLE #FinalResultData
	IF object_id('tempdb..#tmpAgentData') IS NOT NULL
	DROP TABLE #tmpAgentData
	IF object_id('tempdb..#sAllCreditControlContact') IS NOT NULL
	DROP TABLE #sAllCreditControlContact
	IF object_id('tempdb..#sAgentList') IS NOT NULL
	DROP TABLE #sAgentList
	IF object_id('tempdb..#sMDAgentList') IS NOT NULL
	DROP TABLE #sMDAgentList	
	IF object_id('tempdb..#sAgentLabelSnapShot') IS NOT NULL
	DROP TABLE #sAgentLabelSnapShot	
END









GO
