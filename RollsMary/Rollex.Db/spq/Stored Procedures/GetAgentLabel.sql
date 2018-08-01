
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentLabel] 
	/*
	 版面: 查數易, 信貸V2, 信貸V3, Remark Popup

	 EXEC [spq].[GetAgentLabel] '', 'ALL'
	 EXEC [spq].[GetAgentLabel] ''
	 EXEC [spq].[GetAgentLabel] '1000049275'
	*/

	@pAgentCodeIn VARCHAR(14)
	,@pType VARCHAR(20) = 'CREDITCONTROL'  -- ALL | CREDITCONTROL | AGENTSUMMARY
	,@pLang VARCHAR(10) = 'zh-TW'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Need to handle Type = 'All' and AgentCodeIn = '' for Credit Control search


	CREATE TABLE #ShowLabel(
		wLabel NVARCHAR(20)
		,wShowType VARCHAR(20)
	)

	INSERT INTO #ShowLabel SELECT 'DIRECTCREDITACC', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'HASIVRPWD','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'INACTIVE','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'AUTOPAY','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'STOPM','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MTHINTRELATE','AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'MARKERHOLDCOMM',	'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'SMALLAMOUNT', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'CREDITEXPIRE', 'AGENTSUMMARY'
	INSERT INTO #ShowLabel SELECT 'LVL2CREDIT', 'AGENTSUMMARY'

	--INSERT INTO #ShowLabel SELECT 'CASHSECRETPLAY', 'AGENTSUMMARY'			--偷食現金
	--INSERT INTO #ShowLabel SELECT 'CREDITSECRETPLAY', 'AGENTSUMMARY'		--偷食批額
	--INSERT INTO #ShowLabel SELECT 'SECRETPLAY', 'AGENTSUMMARY'				--兩者皆偷食
	--INSERT INTO #ShowLabel SELECT 'FREEMARGIN_UP', 'AGENTSUMMARY'			--免保證金-上線
	--INSERT INTO #ShowLabel SELECT 'FREEMARGIN_DN', 'AGENTSUMMARY'			--免保證金-下線
		
	---------------------------------------------------

	--DECLARE @ResultData TABLE
	-- (
	--  wAgentCodeIn VARCHAR(14)
	--  ,wLabel NVARCHAR(20)
	--  ,wSeq INT
	--  ,wColorA VARCHAR(20)
	--  ,wColorB VARCHAR(20)
	--  ,wTitle NVARCHAR(100) 
	--	,wTextColor VARCHAR(20)
	-- )

	--SELECT * FROM @ResultData
	--RETURN;

	CREATE TABLE #GetAgentLabel_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel NVARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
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

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)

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

	)

	CREATE TABLE #sLineGrpAgentLst (
		RowNum INT,
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		mAgentLevel int
	)

	-- CreditControl ------------------------------------------------------------------------------------------
	;WITH cteLastSeq AS(
		SELECT wAgentCodeIn, wSeq = MAX(wSeq)
		FROM eCreditControlContact
		WHERE wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = ''
		GROUP BY wAgentCodeIn
	)


	SELECT ccc.wAgentCodeIn, ccc.RowID
	INTO #sLastContact
	FROM eCreditControlContact ccc
	INNER JOIN cteLastSeq cls ON ccc.wSeq = cls.wSeq
		
	
	;WITH  cteLastAssessDate AS (
		SELECT ca.wAgentCodeIn, wDate = MAX(ca.wDate)
		FROM eCreditControlAssess ca
		INNER JOIN dbo.eCreditControlCase cCase
		ON ca.wRefNo = cCase.wRefNo
		WHERE (ca.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') 
		AND ca.wDept = 'CENTRALCREDIT' -- 只睇信貸部
		AND cCase.wStatus = 'A'
		AND ca.wStatus = 'A'
		GROUP BY ca.wAgentCodeIn
	)

	SELECT cca.wAgentCodeIn, cca.RowID
	INTO #sLastAssess
	FROM eCreditControlAssess cca
	INNER JOIN cteLastAssessDate cla ON cca.wDate = cla.wDate
	

	INSERT INTO #GetAgentLabel_ResultData
	SELECT cCase.wAgentCodeIn, wLabel, '130', 'SlateBlue', 'SlateBlue',wLabel AS wTitle, 'White'
	FROM eCreditControlContact ccc
	INNER JOIN dbo.eCreditControlCase cCase
		ON ccc.wRefNo = cCase.wRefNo
	INNER JOIN dbo.eCreditControlContactDtl cccd
		ON ccc.RowID = cccd.wContactRID
	INNER JOIN #sLastContact lc 
		ON ccc.RowID = lc.RowID 
		AND ccc.wAgentCodeIn = lc.wAgentCodeIn
	WHERE cCase.wStatus = 'A'
		AND ccc.wStatus = 'A'
		AND cccd.wLabel != ''
	
	
	-- 資產配置中
	INSERT INTO #GetAgentLabel_ResultData
	SELECT cCase.wAgentCodeIn, 'REALLOCATE', '120', 'SlateBlue', 'SlateBlue','REALLOCATE', 'White'
	FROM RollsMary_Doc.dbo.eDocument doc
	INNER JOIN eCreditControlCase cCase
		ON doc.wRefRID = cCase.wAgentCodeIn
	INNER JOIN #sLastContact lc 
		ON doc.wRefRID = lc.wAgentCodeIn
	WHERE cCase.wStatus = 'A'
		AND doc.wStatus = 'A'
		AND doc.wType = 'ASSET'
	GROUP BY cCase.wAgentCodeIn


	-- 未評估戶口
	INSERT INTO #GetAgentLabel_ResultData
	SELECT Ext.wAgentCodeIn, 'NON_ASSESS', '120', 'SlateBlue', 'SlateBlue','NON_ASSESS', 'White'
	FROM dbo.mAgentExt Ext
	INNER JOIN #sLastContact lc 
		ON Ext.wAgentCodeIn = lc.wAgentCodeIn
	INNER JOIN dbo.eCreditControlAssess ca
		ON lc.wAgentCodeIn = ca.wAgentCodeIn
	INNER JOIN #sLastAssess cla
		ON ca.RowID = cla.RowID
		AND cla.wAgentCodeIn = lc.wAgentCodeIn
	WHERE Ext.wStopM = 'Y' AND ISNULL(ca.wRemark,'') = ''
	GROUP BY Ext.wAgentCodeIn


	-- HOLD佣出M


	if (@pAgentCodeIn ='' and (@pType ='ALL' or @pType ='CREDITCONTROL') )  --  ALL Agent and Type
	begin		
		;with cteMarkerHold as 
		(
			SELECT 
				wAgentCodeIn	
			FROM 
				dbo.eIOUTran with (nolock) WHERE RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'	AND wRollSource = 'HOLD_COMM'
			UNION ALL
			SELECT 
				wAgentCodeIn	
			FROM 
				dbo.eSpecialIOUTran with (nolock) WHERE RIGHT(wTranType, 1) = 'O' AND wStatus = 'O'	AND wRollSource = 'HOLD_COMM'
		)

		INSERT  INTO #GetAgentLabel_ResultData
		SELECT  
			wAgentCodeIn, 'MARKERHOLDCOMM', '140', '#167C08', '#167C08', 'MARKERHOLDCOMM', 'White'
		FROM 
			cteMarkerHold
	end
	else
	begin 
		IF ((SELECT COUNT(1)
				FROM dbo.eIOUTran
				WHERE wAgentCodeIn = @pAgentCodeIn
					AND RIGHT(wTranType, 1) = 'O'
					AND wStatus = 'O'
					AND wRollSource = 'HOLD_COMM') > 0 OR
						(SELECT COUNT(1)
							FROM dbo.eSpecialIOUTran
							WHERE wAgentCodeIn = @pAgentCodeIn
							AND RIGHT(wTranType, 1) = 'O'
							AND wStatus = 'O'
							AND wRollSource = 'HOLD_COMM') > 0 )
		BEGIN
			INSERT  INTO #GetAgentLabel_ResultData
			SELECT  @pAgentCodeIn, 'MARKERHOLDCOMM', '140', '#167C08', '#167C08', 'MARKERHOLDCOMM', 'White';
		END
	end

	PRINT N'60天無回款' + FORMAT(GETDATE(),'hh:mm:ss ffffff')
	-- 60天無回款
	IF (@pAgentCodeIn ='' and (@pType ='ALL' or @pType ='CREDITCONTROL') )  --  ALL Agent and Type
	BEGIN

		DECLARE @s60Days DATETIME2 = DATEADD(DAY,-61,dbo.fnUTC8Now())

		;WITH cteIOUDtl
		AS ( 
			SELECT
				miou.wAgentCodein,
				max(wCurDateTime) as wCurDateTime
			FROM dbo.eIOUTran miou
			WHERE miou.wCurDateTime > @s60Days
				AND RIGHT(wTranType, 1) = 'R'					
				AND ISNULL(wIsVoid, 'N') != 'Y'
				AND wAmount > 0
			GROUP BY 
				miou.wAgentCodein
			UNION ALL
			SELECT 
				miou.wAgentCodein,
				max(wCurDateTime) as wCurDateTime
			FROM dbo.eSpecialIOUTran miou
			WHERE miou.wCurDateTime > @s60Days
				AND RIGHT(wTranType, 1) = 'R'					
				AND ISNULL(wIsVoid, 'N') != 'Y'
				AND wAmount > 0
			GROUP BY 
				miou.wAgentCodein				
		),
		cteIOU as (
		Select 
			wAgentCodeIn, 
			max(wCurDateTime) as wCurDateTime
		from 
			cteIOUDtl
		group by
			wAgentCodeIn
		)
		INSERT  INTO #GetAgentLabel_ResultData
		SELECT  
			wAgentCodeIn, '60RETURN', '130', 'Brown', 'Brown', '60RETURN', 'White'
		from 
			cteIOU
		where
			DATEDIFF(DAY, wCurDateTime, dbo.fnUTC8Now()) >= 60
	END
	ELSE
	BEGIN
		DECLARE @sIsShowReturn VARCHAR(1) = '';
		WITH cteIOU
		AS ( 
			SELECT
				wCurDateTime
			FROM dbo.eIOUTran miou
			WHERE RIGHT(wTranType, 1) = 'R'
					AND wAgentCodeIn = @pAgentCodeIn
					AND ISNULL(wIsVoid, 'N') != 'Y'
					AND wAmount > 0
			UNION ALL
			SELECT 
				wCurDateTime
			FROM dbo.eSpecialIOUTran miou
			WHERE RIGHT(wTranType, 1) = 'R'
					AND wAgentCodeIn = @pAgentCodeIn
					AND ISNULL(wIsVoid, 'N') != 'Y'
					AND wAmount > 0)
		SELECT TOP 1
			@sIsShowReturn = CASE when DATEDIFF(DAY, wCurDateTime, dbo.fnUTC8Now()) >= 60 THEN 'Y' ELSE '' END
		FROM cteIOU
		ORDER BY wCurDateTime DESC

		IF (@sIsShowReturn = 'Y')
		BEGIN
			INSERT  INTO #GetAgentLabel_ResultData
			SELECT  @pAgentCodeIn, '60RETURN', '130', 'Brown', 'Brown', '60RETURN', 'White';
		END
	END
	

	PRINT N'CREDITOVER' + FORMAT(GETDATE(),'hh:mm:ss ffffff')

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

		INSERT INTO #AgentSummaryCreditData_ALL	    
		SELECT wAgentCodeIn
			,wAgentCode
			,wAgentCode_Display
			,wAgentCName
			,wAgentLevel
			,wUpLvlAgentCodeIn
			,wUpLvlAgentCode_Display
			,wUpLvlCName
			,wCreditAmt
			,wCapitalAmt
			,wMthInterestAmt
			,wCreditCapitalAmt
			,wCashLoanAmt
			,wMasterCasinoCreditAmt
			,wEXPCreditAmt
			,wTTLEXPCreditAmt
			,wCreditAmtYellow
			,wCreditAmtForeign
			,wFreezeAmt
			,wTTLFreezeAmt
			,wIOUFreezeAmt
			,wIOUFreezeAmt_OD
			,wTTLIOUFreezeAmt
			,wTTLIOUFreezeAmt_OD
			,wOutstanding_CAP
			,wOutstanding_MTH
			,wOutstanding_MASTER
			,wOutstanding_CREDIT
			,wOutstanding_IOU
			,wOutstanding_CIO
			,wOutstanding_CH
			,wOutstanding_Y
			,wOutstanding_Y_loan
			,wOutstanding_Y_Store
			,wOutstanding_Y_NSettle
			,wOutstanding_F
			,wOutstanding_F_loan
			,wOutstanding_F_Store
			,wOutstanding_F_NSettle
			,wOutstanding_CAP_N
			,wOutstanding_MTH_N
			,wOutstanding_MASTER_N
			,wOutstanding_CREDIT_N
			,wOutstanding_IOU_N
			,wOutstanding_CIO_N
			,wOutstanding_CH_N
			,wOutstanding_Y_N
			,wOutstanding_Y_N_loan
			,wOutstanding_F_N
			,wOutstanding_F_N_loan
			,wOutstanding_CAP_OD
			,wOutstanding_MTH_OD
			,wOutstanding_MASTER_OD
			,wOutstanding_CREDIT_OD
			,wOutstanding_IOU_OD
			,wOutstanding_CIO_OD
			,wOutstanding_CH_OD
			,wOutstanding_Y_OD
			,wOutstanding_Y_OD_loan
			,wOutstanding_F_OD
			,wOutstanding_F_OD_loan
			,wTTLOutstanding_CAP
			,wTTLOutstanding_MTH
			,wTTLOutstanding_MASTER
			,wTTLOutstanding_CREDIT
			,wTTLOutstanding_IOU
			,wTTLOutstanding_CIO
			,wTTLOutstanding_CH
			,wTTLOutstanding_Y
			,wTTLOutstanding_Y_loan
			,wTTLOutstanding_Y_Store
			,wTTLOutstanding_Y_NSettle
			,wTTLOutstanding_F
			,wTTLOutstanding_F_loan
			,wTTLOutstanding_F_Store
			,wTTLOutstanding_F_NSettle
			,wTTLOutstanding_CAP_N
			,wTTLOutstanding_MTH_N
			,wTTLOutstanding_MASTER_N
			,wTTLOutstanding_CREDIT_N
			,wTTLOutstanding_IOU_N
			,wTTLOutstanding_CIO_N
			,wTTLOutstanding_CH_N
			,wTTLOutstanding_Y_N
			,wTTLOutstanding_Y_N_loan
			,wTTLOutstanding_F_N
			,wTTLOutstanding_F_N_loan
			,wTTLOutstanding_CAP_OD
			,wTTLOutstanding_MTH_OD
			,wTTLOutstanding_MASTER_OD
			,wTTLOutstanding_CREDIT_OD
			,wTTLOutstanding_IOU_OD
			,wTTLOutstanding_CIO_OD
			,wTTLOutstanding_CH_OD
			,wTTLOutstanding_Y_OD
			,wTTLOutstanding_Y_OD_loan
			,wTTLOutstanding_F_OD
			,wTTLOutstanding_F_OD_loan
			,wRealOutstanding_CAP
			,wRealOutstanding_MTH
			,wRealOutstanding_MASTER
			,wRealOutstanding_CREDIT
			,wRealOutstanding_IOU
			,wRealOutstanding_CIO
			,wRealOutstanding_CH
			,wRealOutstanding_Y
			,wRealOutstanding_F
			,wRealOutstanding_CAP_N
			,wRealOutstanding_MTH_N
			,wRealOutstanding_MASTER_N
			,wRealOutstanding_CREDIT_N
			,wRealOutstanding_IOU_N
			,wRealOutstanding_CIO_N
			,wRealOutstanding_CH_N
			,wRealOutstanding_Y_N
			,wRealOutstanding_F_N
			,wRealOutstanding_CAP_OD
			,wRealOutstanding_MTH_OD
			,wRealOutstanding_MASTER_OD
			,wRealOutstanding_CREDIT_OD
			,wRealOutstanding_IOU_OD
			,wRealOutstanding_CIO_OD
			,wRealOutstanding_CH_OD
			,wRealOutstanding_Y_OD
			,wRealOutstanding_F_OD
		FROM dbo.mAgentCredit WHERE wType = 'LIVE'

		INSERT INTO #GetAgentLabel_ResultData
		  SELECT  
				scc.wAgentCodeIn, 'CREDITOVER', '130', 'IndianRed', 'IndianRed', 'CREDITOVER', 'White'
			FROM 
				#AgentSummaryCreditData_ALL scc
			--INNER JOIN @sLineGrpAgentLst al
			--ON al.wAgentCodeIn = scc.wAgentCodeIn
			WHERE
				(
				(wRealOutstanding_CAP + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y) -- wRealOutstanding_Sum 已簽
					/ CASE WHEN (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow ) = 0 THEN 1 ELSE 
					(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow ) END -- wCredit_Sum 總信貸
				)>0.9

	END
	ELSE IF (@pType = 'CREDITCONTROL' AND @pAgentCodeIn <> '') BEGIN
		INSERT INTO #AgentSummaryCreditData	        
		EXEC [spq].[GetAgentSummaryCredit_UpLvl_V2] @pAgentCodeIn, 'N'

		IF (
		SELECT 
			(wRealOutstanding_CAP + wRealOutstanding_IOU + wRealOutstanding_CIO + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y) -- wRealOutstanding_Sum 已簽
			/ CASE WHEN (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow ) = 0 THEN 1 ELSE 
			(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow ) END -- wCredit_Sum 總信貸
		FROM #AgentSummaryCreditData) > 0.9
		BEGIN
			INSERT INTO #GetAgentLabel_ResultData
			SELECT  @pAgentCodeIn, 'CREDITOVER', '130', 'IndianRed', 'IndianRed', 'CREDITOVER', 'White';
		END 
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

	PRINT N'批額到期' + FORMAT(GETDATE(),'hh:mm:ss ffffff')

	-- 批額到期
	DECLARE @sCreditExpire VARCHAR(1) = '';
	DECLARE @sExpiryDay INT;
    SELECT  @sExpiryDay = CAST(wValue AS INT) FROM dbo.mSysTable WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY' AND wType = 'SYS';

	IF (@pAgentCodeIn ='' and (@pType ='ALL' or @pType ='CREDITCONTROL') )  --  ALL Agent and Type
	BEGIN
		;with cteLastCredit as (
			SELECT 
				(ROW_NUMBER() OVER(PARTITION BY ec.wAgentCodeIn ORDER BY ec.wAgentCodeIn ASC)) AS wRID,				
				ec.wAgentCodeIn,			
				max(ec.wCurDateTime) as wCurDateTime
			FROM 
				dbo.eCreditTran ec with (nolock)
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
				dbo.eCreditTran ec with (nolock)
			INNER JOIN 
				cteLastCredit cr ON cr.wAgentCodeIn = ec.wAgentCodeIn and ec.wCurDateTime=cr.wCurDateTime and cr.wRID=1
		)
		INSERT  INTO #GetAgentLabel_ResultData
			SELECT  
				wAgentCodeIn, 'CREDITEXPIRE', '104', '#E51400', '#D61300', 'CREDITEXPIRE', 'White'
			FROM
				cteCredit
			where
				wCreditExpire='Y'
	END
	ELSE
	BEGIN
		SELECT TOP 1
			@sCreditExpire = CASE WHEN DATEDIFF(DAY, ISNULL(ec.wCreditExpiryDate, DATEADD(DAY, @sExpiryDay, ec.wCurDateTime)), CONVERT(DATE, dbo.fnUTC8Now())) > 0 THEN 'Y' ELSE 'N' END
		FROM dbo.eCreditTran ec
		INNER JOIN dbo.mAgent ma 
			ON ma.wAgentCodeIn = ec.wAgentCodeIn
		WHERE 
			ec.wAgentCodeIn = @pAgentCodeIn
			AND ec.wStatus = 'O'
			AND ISNULL(ma.wIsDirectCreditAcc, 'N') = 'Y'
		ORDER BY wCurDateTime DESC;

		IF (@sCreditExpire = 'Y')
		BEGIN
			INSERT  INTO #GetAgentLabel_ResultData
			SELECT  @pAgentCodeIn, 'CREDITEXPIRE', '104', '#E51400', '#D61300', 'CREDITEXPIRE', 'White';
		END
	END
	------------------------------------------------------------------------------------------

	DECLARE @Labellst TABLE(
		wLabel VARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTextColor VARCHAR(20)
	)

	DECLARE @CreditControlLabellst TABLE(
		wLabel VARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTextColor VARCHAR(20)
	)

	INSERT INTO @Labellst SELECT 'HASIVRPWD', '100', '#E51400', '#D61300', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')							-- 未設密碼
	INSERT INTO @Labellst SELECT 'DIRECTCREDITACC', '101', '#E51400', '#D61300', 'White' WHERE @pType IN ('ALL','CREDITCONTROL','AGENTSUMMARY')		-- 直接授信
	INSERT INTO @Labellst SELECT 'INACTIVE', '102', '#E51400', '#D61300', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')								-- 不活躍
	INSERT INTO @Labellst SELECT 'STOPSETTLETRAN', '103', '#E51400', '#D61300', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')						-- 停佣	
	INSERT INTO @Labellst SELECT 'AUTOPAY', '104', '#E51400', '#D61300', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')								-- 自動轉帳
	
	INSERT INTO @Labellst SELECT 'STOPM', '110', 'Black', 'Black', 'White'																			-- 停M

	INSERT INTO @Labellst SELECT 'SMALLAMOUNT', '130', 'Fuchsia', 'Fuchsia', 'White'																	-- 小額
	INSERT INTO @CreditControlLabellst SELECT 'NORESPONSE', '130', 'MediumVioletRed', 'MediumVioletRed', 'White'										-- 沒有方案
	INSERT INTO @CreditControlLabellst SELECT 'NOAPPOINTMENT', '130', 'Blue', 'Blue', 'White'														-- 約見不成功

	INSERT INTO @Labellst SELECT 'LVL2CREDIT', '150', 'LimeGreen', 'LimeGreen', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY','CREDITCONTROL')		-- 二級授信

	INSERT INTO @Labellst SELECT 'CASHSECRETPLAY', '160', 'LimeGreen', 'LimeGreen', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')					-- 偷食現金
	INSERT INTO @Labellst SELECT 'CREDITSECRETPLAY', '160', '#FCC909', '#FCC909', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')					-- 偷食批額
	INSERT INTO @Labellst SELECT 'SECRETPLAY', '160', '#D61300', '#D61300', 'White' WHERE @pType IN ('ALL','AGENTSUMMARY')						-- 兩者皆偷食
	INSERT INTO @Labellst SELECT 'FREEMARGIN_UP', '170', '#95D4E7', '#95D4E7', 'Black' WHERE @pType IN ('ALL','AGENTSUMMARY')					-- 免保證金 - 上線
	INSERT INTO @Labellst SELECT 'FREEMARGIN_DN', '170', '#ABE518', '#ABE518', 'Black' WHERE @pType IN ('ALL','AGENTSUMMARY')					-- 免保證金 - 下線
	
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
		

	PRINT N'沒有方案, 約見不成功' + FORMAT(GETDATE(),'hh:mm:ss ffffff')
	-- 沒有方案, 約見不成功
	INSERT INTO #GetAgentLabel_ResultData
	SELECT ccc.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wLabel AS wTitle  
	,ll.wTextColor
	FROM eCreditControlContact ccc	
	INNER JOIN #sLastContact lc 
		ON ccc.RowID = lc.RowID 
		AND ccc.wAgentCodeIn = lc.wAgentCodeIn
	JOIN @CreditControlLabellst ll 
	ON 1 = 1
	WHERE 
		ccc.wStatus = 'A'
		AND (
			(ll.wLabel = 'NORESPONSE' AND ISNULL(ccc.wSolution, '') = '')
			OR (ll.wLabel = 'NOAPPOINTMENT' AND CASE WHEN ( 
										 wAppointmentStatus = 'INPROGRESS'
                                         AND wAppointmentDate IS NULL
                                       )
                                       OR ( wAppointmentStatus = 'NONE'
                                            OR wAppointmentStatus = 'SUGGEST'
                                            OR wAppointmentStatus = 'SUCCESS'
                                          ) THEN 'Y'
                                  ELSE ''
								  END = '')
		)

	
	
	SELECT ag.wAgentCodeIn, ag.wType, ag.wIVRPwd, ag.wStatus, ag.wIsDirectCreditAcc, ag.wExpAutoTransfer, ag.wLvl2CreditContractNo,
		ext.wStopM,ext.wCreditBlackList,ext.wSmallAmount,ext.wLabelCashSecretPlay,ext.wLabelCreditSecretPlay,ext.wLabelIsFreeMargin,ext.wStopSettleTran
	INTO #tmpAgentData
	FROM dbo.mAgent ag
	INNER JOIN dbo.mAgentExt ext
		ON ag.wAgentCodeIn = ext.wAgentCodeIn
	WHERE (ag.wAgentCodeIn = @pAgentCodeIn	OR ISNULL(@pAgentCodeIn, '') = '')


	INSERT INTO #GetAgentLabel_ResultData
	SELECT ag.wAgentCodeIn
	,ll.wLabel
	,ll.wSeq
	,ll.wColorA
	,ll.wColorB
	,ll.wLabel AS wTitle  
	,ll.wTextColor
	FROM #tmpAgentData ag 
	JOIN @Labellst ll 
	ON 1 = 1
	WHERE (ag.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ag.wType = 'AGENT'
	AND (
	(ll.wLabel = 'HASIVRPWD' AND ISNULL(ag.wIVRPwd, '') = '')
	OR (ll.wLabel = 'INACTIVE' AND ag.wStatus = 'I')
	OR (ll.wLabel = 'STOPSETTLETRAN' AND ISNULL(ag.wStopSettleTran, 'N') = 'Y')
	OR (ll.wLabel = 'DIRECTCREDITACC' AND ISNULL(ag.wIsDirectCreditAcc, 'N') = 'Y')	
	OR (ll.wLabel = 'STOPM' AND ISNULL(ag.wStopM, 'N') = 'Y' AND ISNULL(ag.wCreditBlackList, 'N') = 'N')
	OR (ll.wLabel = 'SMALLAMOUNT' AND ISNULL(ag.wSmallAmount, 'N') = 'Y')	
	OR (ll.wLabel = 'AUTOPAY' AND ISNULL(ag.wExpAutoTransfer,'N') = 'Y')
	OR (ll.wLabel = 'LVL2CREDIT' AND ISNULL(ag.wLvl2CreditContractNo,'')<>'' AND ISNULL(ag.wIsDirectCreditAcc, 'N') = 'N')
	OR (ll.wLabel = 'CASHSECRETPLAY' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'N')	
	OR (ll.wLabel = 'CREDITSECRETPLAY' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'N')	
	OR (ll.wLabel = 'SECRETPLAY' AND ISNULL(ag.wLabelCashSecretPlay, 'N') = 'Y' AND ISNULL(ag.wLabelCreditSecretPlay, 'N') = 'Y')	
	OR (ll.wLabel = 'FREEMARGIN_UP' AND ISNULL(ag.wLabelIsFreeMargin, 'N') = 'Y')	
	)
	

	--Up Level Agent-----------------------------------------------------------------------------------------------

	--SELECT ma.wAgentCodeIn
	--,SUM(CASE WHEN mae.wLabelCashSecretPlay = 'Y' THEN 1 ELSE 0 END) AS wLabelCashSecretPlay
	--,SUM(CASE WHEN mae.wLabelCreditSecretPlay = 'Y' THEN 1 ELSE 0 END) AS wLabelCreditSecretPlay
	--,SUM(CASE WHEN mae.wLabelIsFreeMargin = 'Y' THEN 1 ELSE 0 END) AS wLabelIsFreeMargin
	--INTO #UpLevelCheck
	--FROM dbo.mAgent ma 
	--INNER JOIN dbo.mAgentLevel mal
	--ON ma.wAgentCodeIn = mal.wAgentCodeIn
	--AND ma.wAgentCodeIn != mal.wLvlAgentCodeIn
	--AND ISNULL(mal.wExpireYearMth,'') = '' 
	--INNER JOIN dbo.mAgentExt mae
	--ON mal.wLvlAgentCodeIn = mae.wAgentCodeIn
	--WHERE ma.wType = 'AGENT'
	--AND (mae.wLabelCashSecretPlay = 'Y' OR mae.wLabelCreditSecretPlay = 'Y' OR mae.wLabelIsFreeMargin = 'Y')
	--AND (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	--GROUP BY ma.wAgentCodeIn

	--INSERT INTO #GetAgentLabel_ResultData
	--SELECT uc.wAgentCodeIn
	--,ll.wLabel
	--,ll.wSeq
	--,ll.wColorA
	--,ll.wColorB
	--,ll.wLabel AS wTitle  
	--,ll.wTextColor
	--FROM #UpLevelCheck uc
	--JOIN @Labellst ll 
	--ON 1 = 1
	--WHERE 
	--(ll.wLabel = 'CASHSECRETPLAY'  AND uc.wLabelCreditSecretPlay = 0 AND uc.wLabelCashSecretPlay > 0)
	--OR (ll.wLabel = 'CREDITSECRETPLAY' AND uc.wLabelCreditSecretPlay > 0 AND uc.wLabelCashSecretPlay = 0)	
	--OR (ll.wLabel = 'SECRETPLAY' AND uc.wLabelCreditSecretPlay > 0 AND uc.wLabelCashSecretPlay > 0)
	--OR (ll.wLabel = 'FREEMARGIN_DN' AND uc.wLabelIsFreeMargin > 0)

	---------------------------------------------------------------------------------------------------------------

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
	UPDATE rd SET wTitle = lu.wTitle
	FROM #GetAgentLabel_ResultData rd
	INNER JOIN dbo.mLookUp lu
	ON rd.wLabel = lu.wCode
	AND lu.wType IN ('CCCONTACTLABEL','AGENTLABEL')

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
	

	SELECT DISTINCT * INTO #FinalResultData FROM #GetAgentLabel_ResultData

	IF @pType = 'AGENTSUMMARY'
	BEGIN
		SELECT rd.* 
		FROM #FinalResultData rd 
		INNER JOIN #ShowLabel sl 
		ON rd.wLabel = sl.wLabel
		AND sl.wShowType = @pType      
		ORDER BY rd.wSeq
	END
	ELSE
	BEGIN
		SELECT * FROM #FinalResultData ORDER BY wSeq
	END


	IF object_id('tempdb..#sLastContact') IS NOT NULL
	DROP TABLE #sLastContact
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
END