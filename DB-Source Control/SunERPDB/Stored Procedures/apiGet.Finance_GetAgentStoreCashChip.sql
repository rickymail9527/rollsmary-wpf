SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentStoreCashChip]
(
    @pAgentCodeIn VARCHAR(14)
	/*
		Finance App
       8.1 Get Agent StoreCashChip 轉賬-戶口結餘

	   EXEC [apiGet].[Finance_GetAgentStoreCashChip]  '1000023465'
	*/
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
	CREATE TABLE #RtnDataUEApps_GetAgentStoreCashChip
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
		SELECT SUM(ISNULL(mb.wStoreCashChip,0)* ISNULL(curr.wFxRate,0)) AS wAmount	
		FROM Rollsmary.dbo.mAgentBal mb
		LEFT JOIN #tmpCurrRate curr ON mb.wCurrCode = curr.wCurrCode 
		WHERE mb.wAgentCodeIn = @sAgentCodeIn 
		GROUP by mb.wAgentCodeIn 
	)
	INSERT INTO #RtnDataUEApps_GetAgentStoreCashChip(StoreCashChipHKD)
	SELECT ISNULL(cascc.wAmount,0)
	FROM cteAgentStoreCashChip cascc
	
    
	SELECT * FROM  #RtnDataUEApps_GetAgentStoreCashChip

	IF OBJECT_ID('tempdb..#RtnDataUEApps_GetAgentStoreCashChip') IS NOT NULL
		DROP TABLE #RtnDataUEApps_GetAgentStoreCashChip


END


GO
