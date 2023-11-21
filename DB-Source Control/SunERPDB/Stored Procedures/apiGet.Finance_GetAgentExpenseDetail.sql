SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentExpenseDetail] ( 
	/*
		Finance App
		2.7 Get Agent Expense Detail 戶口概況-戶口消費明細

		-- exec apiGet.Finance_GetAgentExpenseDetail '1000010180', '', '201510','Exp'
		-- exec apiGet.Finance_GetAgentExpenseDetail '1000010180', '', '201510'

	*/
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)='',
	@pYearMth	VARCHAR(6)='',
	@pExpType	VARCHAR(7)='',		--  exp_type: Exp,CardExp   -- API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示: 把本月消費拆開消費/卡消費顯示 20180223
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON


	DECLARE @sRtnLst AS TABLE (
		wTotalAmt		NUMERIC(18, 4),
		wTotalCardExpAmt NUMERIC(18, 4),
		wTotalExpAmt	NUMERIC(18, 4),
		wCurDateTime    DATETIME2(7),   --	日期時間		
		wCustName       NVARCHAR(30),   --	消費者
		wCompNo_TT      VARCHAR(50),    --  wCompNo translate type
		wCompNo         INT,            --	公司No.
		wCompCName      NVARCHAR(30),   --	公司
		wCageCodeIn_TT  VARCHAR(50),    --  wCageCodeIn translate type
		wCageCodeIn     VARCHAR(14),    --	CageCodeIn
		wCageCName      NVARCHAR(30),   --  Cage
		wVoucherNo      NVARCHAR(400),  --	單號 (Voucher No)
		wCurrCode_TT    VARCHAR(50),    --	wCurrCode translate type
		wCurrCode       VARCHAR(3),     --  交易貨幣	
		wAmount         NUMERIC(18, 4), --	金額
		wExpTypeCode_TT VARCHAR(50),    --	wExpTypeCode translate type
		wExpTypeCode    VARCHAR(30),    --	消費類型Code
		wExpTypeDesc    NVARCHAR(30),   --	消費類型
		wShopName       NVARCHAR(30),   --	商店名稱
		wBonusPtType_TT VARCHAR(50),    --	wBonusPtType translate type
		wBonusPtType    INT,             --  0 for 扣減共通積分, 1 for 扣減永利積分
		wExpType		VARCHAR(2)
	);

	--FOR DBML
	--SELECT *
	--FROM @sRtnLst;
	--RETURN;
	

	declare @sYearMth varchar(6)
	declare @sStartDate datetime
	declare	@sEndDate	DATETIME
    --DECLARE @sExpType VARCHAR(2)

	If @pYearMth !=''	
		-- User Assigned YYYYMM
		Set @sYearMth = @pYearMth
	ELSE
		-- Get Current Date of Shift
		SET @sYearMth = CONVERT(VARCHAR(6), GETDATE(),112)
	
	--SET @sExpType = IIF(@pExpType = 'CardExp','UO','');
	--hardCode
	--Set @sYearMth = '202008'

	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)	

	---------------------------------------------------------------------------------------------------------------------

	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	
	---------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')

	---------------------------------------------------------------------------------------------------------------------

	----######Testing purpose
	--IF @@SERVERNAME = 'V2-DB01'
	--BEGIN
	--	SET @sYearMth = '201510'
	--END

	--AppType kim
	;WITH cteTran AS(
		SELECT 
		   (CASE WHEN (e.wExpGroup = 'UO' AND e.wExpType In ('E')) THEN 'CardExp' ELSE 'Exp' END) AS wExpType,  -- 返回wExpType 20180313
			e.wAgentCodeIn,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurDateTime,
			e.wCustName,
			e.wVoucherNo,
			e.wCurCode AS wCurrCode,
			e.wAmount,
			e.wExpTypeCode,
			CASE WHEN e.wExpGroup = 'UO' THEN e.wShopName ELSE '' END AS wShopName
		FROM 
			RollsMary.dbo.eExpTran e WITH (NOLOCK) 
		INNER JOIN @sCompList scl
			ON scl.wCompNo = e.wCompNo
		INNER JOIN 
			RollsMary.dbo.mSettlePeriod m WITH (NOLOCK) ON m.wPeriodCodeIn=e.wPeriodCodeIn
		WHERE 
			wAgentCodeIn = @pAgentCodeIn		
			AND (wCurCode=@pCurrCode OR @pCurrCode='')
			AND m.wYear+m.wMonth=@sYearMth
			AND ((@pExpType = 'CardExp' AND  e.wExpGroup = 'UO' AND e.wExpType = 'E') 
				  OR (@pExpType = 'Exp' AND (ISNULL(e.wExpGroup,'') <> 'UO' OR (e.wExpGroup = 'UO' AND e.wExpType = 'I')))
				  OR (ISNULL(@pExpType,'') = ''))			-- @pExpType 可選填或全部 20180312  API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示
	)
	
	SELECT 
		(CASE WHEN ISNULL(@pCurrCode,'') = ''
			THEN
				ISNULL((SELECT SUM(c.wAmount * curr.wFxRate) FROM cteTran c LEFT JOIN #tmpCurrRate curr ON c.wCurrCode = curr.wCurrCode),0)
			ELSE
				ISNULL((SELECT SUM(c.wAmount) FROM cteTran c ),0)
			END) AS wTotalAmt,

		 (CASE WHEN ISNULL(@pCurrCode,'') = ''
			THEN
				ISNULL((SELECT SUM(c.wAmount * curr.wFxRate) FROM cteTran c LEFT JOIN #tmpCurrRate curr ON c.wCurrCode = curr.wCurrCode WHERE wExpType = 'CardExp'),0)
			ELSE
				ISNULL((SELECT SUM(c.wAmount) FROM cteTran c WHERE wExpType = 'CardExp'),0)
			END) AS wTotalCardExpAmt,

		 (CASE WHEN ISNULL(@pCurrCode,'') = ''
			THEN
				ISNULL((SELECT SUM(c.wAmount * curr.wFxRate) FROM cteTran c LEFT JOIN #tmpCurrRate curr ON c.wCurrCode = curr.wCurrCode WHERE wExpType ='EXP'),0)
			ELSE
				ISNULL((SELECT SUM(c.wAmount) FROM cteTran c WHERE wExpType ='EXP'),0)
			END) AS wTotalExpAmt,



		c.wCurDateTime,								-- 日期時間	
		(CASE WHEN ISNULL(c.wCustName,'')<>'' THEN 
					c.wCustName 
				ELSE 
					m.wCName END) AS wCustName,		--消費者
		'TT_COMPANY' AS wCompNo_TT,
		comp.wCompNo,
		comp.wCName AS wCompCName,					--公司
		'TT_CAGE' AS wCageCodeIn_TT,
		mc.wCageCodeIn,
		mc.wCName AS wCageCName,
		c.wVoucherNo,								--單號 (Voucher No)
		'TT_CURRENCY' AS wCurrCode_TT,
		c.wCurrCode,		
		c.wAmount,
		'TT_EXPENSE_TYPE' AS wExpTypeCode_TT,
		ISNULL(c.wExpTypeCode,'EXPENSE_CARD') AS wExpTypeCode,
		ISNULL(ex.wCName,N'消費卡') AS wExpTypeDesc,
		c.wShopName,
		'TT_BONUS_PT_TYPE' AS wBonusPtType_TT,
		comp.wDrinkGrp AS wBonusPtType,
		c.wExpType									-- 返回wExpType 20180313
	FROM 
		cteTran c
	INNER JOIN 
		RollsMary.dbo.mAgent m WITH (NOLOCK) ON m.wAgentCodeIn=c.wAgentCodeIn
	INNER JOIN 
		RollsMary.dbo.mCompany comp WITH (NOLOCK) ON comp.wCompNo=c.wCompNo 
	LEFT JOIN 
		RollsMary.dbo.mExpense ex WITH (NOLOCK) ON ex.wExpTypeCode=c.wExpTypeCode AND ex.wCompNo=10 AND ex.wLevel=0 AND ex.wType='TYPE'
	INNER JOIN 
		RollsMary.dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = c.wCageCodeIn
	ORDER BY 
		c.wExpType,c.wCurrCode, c.wCurDateTime DESC



	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END








GO
