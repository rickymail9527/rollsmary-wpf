SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentStoreCashChipByLocation]
(
	/*
	   Finance App
	   8.8 Get Agent Store Cash Chip By Location 轉賬-戶口地區存卡結餘

	   EXEC [apiGet].[Finance_GetAgentStoreCashChipByLocation]  '1000010180', '', ''
	   EXEC [apiGet].[Finance_GetAgentStoreCashChipByLocation]  '10000000015857', 'macau', 'CNY'
	*/

	@pAgentCodeIn	VARCHAR(14),
	@pLocation		VARCHAR(50) = '',
	@pCurrCode		VARCHAR(3) = '',
	@pAppType		VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	DECLARE @sTempDataLst AS TABLE
	( 
		CurrCode			VARCHAR(3),
		Location			VARCHAR(50),
		Amt					NUMERIC(18, 4)
	);

	------DBML-----
	--SELECT mab.wAgentCodeIn,
	--	   mab.wCurrCode,
	--	   SUM(ISNULL(mab.wStoreCashChip,0)) AS wAmount,  
	--	   SUM(ISNULL(mab.wStoreCashChip,0)) AS wAmountHKD, 
	--	   mcomp.wLocation
	--FROM Rollsmary.dbo.mAgentBal mab
	--LEFT JOIN (SELECT mc.wLocation, mc.wCompNo FROM RollsMary.dbo.mCompany mc) AS mcomp ON mcomp.wCompNo = mab.wCompNo
	--GROUP by mab.wAgentCodeIn, mab.wCurrCode, mcomp.wLocation
	--RETURN
	------DBML-----
	---------------------------------------------------------------------------------------------------
	--匯率
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate NUMERIC(18,6),
		wFxRateDivide NUMERIC(18,6),
		wFxRate_Mth NUMERIC(18,6),
		wFxRateDivide_Mth NUMERIC(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')
	----------CREATE TABLE END --------------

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
		
	---------------------------------------------------------------------------------------------------
    DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10);

	SELECT  @sAgentCode =  ma.wAgentCode,
	        @sType = ma.wType 
	FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	IF (@sType != 'AGENT') BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM Rollsmary.dbo.mAgent ma WITH (NOLOCK) 
		WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	END

	-------------------------------------------------------------------------------
	INSERT INTO @sTempDataLst
	(
	    CurrCode,
		Location,
	    Amt
	)
	SELECT mab.wCurrCode, 
		mcomp.wLocation,
		SUM(mab.wChip_S_Cash_New + mab.wChip_S_CashChip_New + mab.wChip_S_Cheque_New + mab.wChip_W_Remittance_New + mab.wChip_W_Comm_New + mab.wChip_W_Win_New)
	FROM Rollsmary.dbo.mAgentBal mab 
	INNER JOIN RollsMary.dbo.mCompany AS mcomp 
		ON mcomp.wCompNo = mab.wCompNo
	INNER JOIN @sCompList scl
		ON scl.wCompNo = mab.wCompNo
	WHERE mab.wAgentCodeIn = @sAgentCodeIn 
		AND (mcomp.wLocation = @pLocation  OR ISNULL(@pLocation, '') = '')
		AND (mab.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
		AND mcomp.wLocation <> 'philippines'--OP#45020
	GROUP BY mab.wCurrCode, mcomp.wLocation
	
	-------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.CurrCode = 'HKD', stdl.Amt = stdl.Amt * tcr.wFxRate
		--SELECT * 
		FROM @sTempDataLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.CurrCode
		WHERE stdl.CurrCode <> 'HKD'
	END
		
	-------------------------------------------------------------------------------
	SELECT @sAgentCodeIn AS wAgentCodeIn, 
		stdl.CurrCode AS wCurrCode, 
		SUM(ISNULL(stdl.Amt,0)) AS wAmount,  
		SUM(ISNULL(stdl.Amt,0) * curr.wFxRate) AS wAmountHKD, 
		stdl.Location AS wLocation
	FROM @sTempDataLst stdl
	INNER JOIN #tmpCurrRate curr 
		ON stdl.CurrCode = curr.wCurrCode 
	GROUP BY stdl.CurrCode, 
		stdl.Location


END











GO
