SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentStoreCashChipByLocation]
(
	/*
	   Finance App
	   8.8 Get Agent Store Cash Chip By Location 轉賬-戶口地區存卡結餘

	   EXEC [apiGet].[FinApp_GetAgentStoreCashChipByLocation]  '1000010180', '', ''
	   EXEC [apiGet].[FinApp_GetAgentStoreCashChipByLocation]  '10000000015857', 'macau', 'CNY'
	*/

	@pAgentCodeIn	VARCHAR(14),
	@pLocation		VARCHAR(50) = '',
	@pCurrCode		VARCHAR(3) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
    DECLARE @sAgentCodeIn varchar(14);
	SET @sAgentCodeIn = @pAgentCodeIn;

	------DBML-----
	IF 1 = 0
	BEGIN
		SELECT mab.wAgentCodeIn,
			mab.wCurrCode,
			SUM(ISNULL(mab.wStoreCashChip,0)) AS wAmount,  
			SUM(ISNULL(mab.wStoreCashChip,0)) AS wAmountHKD, 
			mcomp.wLocation
		FROM Rollsmary.dbo.mAgentBal mab
		LEFT JOIN (SELECT mc.wLocation, mc.wCompNo FROM RollsMary.dbo.mCompany mc) AS mcomp ON mcomp.wCompNo = mab.wCompNo
		GROUP by mab.wAgentCodeIn, mab.wCurrCode, mcomp.wLocation
		RETURN
	END
	------DBML-----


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

		
	SELECT mab.wAgentCodeIn,
		   mab.wCurrCode,
		   SUM(ISNULL(mab.wStoreCashChip,0)) AS wAmount,  
		   SUM(ISNULL(mab.wStoreCashChip,0) * (1 / ISNULL(curr.wFxRate,1))) AS wAmountHKD, 
		   mcomp.wLocation
	FROM Rollsmary.dbo.mAgentBal mab
	LEFT JOIN (SELECT mc.wLocation, mc.wCompNo FROM RollsMary.dbo.mCompany mc) AS mcomp ON mcomp.wCompNo = mab.wCompNo
	LEFT JOIN #tmpCurrRate curr ON mab.wCurrCode = curr.wToCurrCode 
	WHERE mab.wAgentCodeIn = @sAgentCodeIn 
			AND (mcomp.wLocation = @pLocation  OR ISNULL(@pLocation, '') = '')
			AND (mab.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
	GROUP by mab.wAgentCodeIn, mab.wCurrCode, mcomp.wLocation
	ORDER BY wAmount DESC
		


END







GO
