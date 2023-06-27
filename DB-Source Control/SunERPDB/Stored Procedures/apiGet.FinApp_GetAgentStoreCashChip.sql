SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentStoreCashChip]
(

	/*
		Finance App
		8.1 Get Agent StoreCashChip 轉賬-戶口存卡結餘

		EXEC [apiGet].[FinApp_GetAgentStoreCashChip]  '10000000015857' , '', ''
		EXEC [apiGet].[FinApp_GetAgentStoreCashChip] '10000000015857' , 'macau','CNY'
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

	DECLARE  @sRtnLst AS TABLE
	( 
	    StoreCashChipHKD NUMERIC(18,4) NOT NULL
    );

	--FOR DBML 
	
	  --Select * from @sRtnLst
	  --RETURN
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #RtnDataApps_GetAgentStoreCashChip
	 (  
	    StoreCashChipHKD NUMERIC(18,4)    
      )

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
	 
	INSERT INTO #RtnDataApps_GetAgentStoreCashChip
	(
	    StoreCashChipHKD
	)
	SELECT 
		--AppType Handle
		SUM((mb.wChip_S_Cash_New + mb.wChip_S_CashChip_New + mb.wChip_S_Cheque_New + mb.wChip_W_Remittance_New + mb.wChip_W_Comm_New + mb.wChip_W_Win_New) * (1 / ISNULL(curr.wFxRate,1)))
	FROM Rollsmary.dbo.mAgentBal mb
	INNER JOIN @sCompList scl
		ON scl.wCompNo = mb.wCompNo
	LEFT JOIN RollsMary.dbo.mCompany AS mcomp 
		ON mcomp.wCompNo = mb.wCompNo
	LEFT JOIN #tmpCurrRate curr 
		ON mb.wCurrCode = curr.wCurrCode 
	WHERE mb.wAgentCodeIn = @sAgentCodeIn 
		AND (mcomp.wLocation = @pLocation  OR ISNULL(@pLocation, '') = '')
		AND (mb.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
	GROUP by mb.wAgentCodeIn	 
    
	SELECT ISNULL(StoreCashChipHKD,0) AS StoreCashChipHKD 
	FROM #RtnDataApps_GetAgentStoreCashChip

	IF OBJECT_ID('tempdb..#RtnDataApps_GetAgentStoreCashChip') IS NOT NULL
		DROP TABLE #RtnDataApps_GetAgentStoreCashChip


END




GO
