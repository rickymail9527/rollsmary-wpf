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
		EXEC [apiGet].[FinApp_GetAgentStoreCashChip]  '1000010180' , '','CNY'
	*/

	@pAgentCodeIn	VARCHAR(14),
	@pLocation		VARCHAR(50) = '',
	@pCurrCode		VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @sRtnLst AS TABLE
	( 
	    StoreCashChipHKD NUMERIC(18,4) NOT NULL,
		StoreCashChip    NUMERIC(18,4) NOT NULL
    );

	--FOR DBML 
	IF 1 = 0 BEGIN 
	  Select * from @sRtnLst
	  RETURN
	END


    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	----------CREATE TABLE  --------------
	CREATE TABLE #RtnDataUEApps_GetAgentStoreCashChip
	(  
		StoreCashChipHKD	 NUMERIC(18,4),
		StoreCashChip		NUMERIC(18,4)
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
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('HKD', '', NULL, '')
	----------CREATE TABLE END --------------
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
		
	;WITH cteAgentStoreCashChip AS (
		SELECT 
				SUM(ISNULL(mb.wStoreCashChip,0) * (1 / ISNULL(curr.wFxRate,1))) AS wAmountHKD,
				SUM(ISNULL(mb.wStoreCashChip,0)) AS wAmount
		FROM Rollsmary.dbo.mAgentBal mb
		LEFT JOIN (SELECT mc.wLocation, mc.wCompNo FROM RollsMary.dbo.mCompany mc) AS mcomp ON mcomp.wCompNo = mb.wCompNo
		LEFT JOIN #tmpCurrRate curr ON mb.wCurrCode = curr.wToCurrCode 
		WHERE mb.wAgentCodeIn = @sAgentCodeIn 
				AND (mcomp.wLocation = @pLocation  OR ISNULL(@pLocation, '') = '')
				AND (mb.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
		GROUP by mb.wAgentCodeIn 
	)
	INSERT INTO #RtnDataUEApps_GetAgentStoreCashChip(StoreCashChipHKD, StoreCashChip)
	SELECT ISNULL(cascc.wAmountHKD,0), ISNULL(cascc.wAmount,0)
	FROM cteAgentStoreCashChip cascc
	
    
	SELECT ISNULL(StoreCashChipHKD,0) AS StoreCashChipHKD , ISNULL(StoreCashChip,0) AS StoreCashChip FROM  #RtnDataUEApps_GetAgentStoreCashChip

	IF OBJECT_ID('tempdb..#RtnDataUEApps_GetAgentStoreCashChip') IS NOT NULL
		DROP TABLE #RtnDataUEApps_GetAgentStoreCashChip


END


GO
