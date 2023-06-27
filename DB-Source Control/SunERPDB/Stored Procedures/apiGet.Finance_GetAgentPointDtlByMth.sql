SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[Finance_GetAgentPointDtlByMth]
(	
	/*
		Finance App
		2.9 Get Agent Current Month Detail Summary 戶口概況-戶口(本月)積分明細
	*/

	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '2100031732', '201601',  'HKD', 0	
	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '1000010017', '201404',  'HKD', 1
	-- exec  [apiGet].[Finance_GetAgentPointDtlByMth] '1000010180', '202008',  'HKD', 0
	
	@pAgentCodeIn		varchar(14),
	@pYearMth			varchar(6),
	@pCurrCode			varchar(3),
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(
		wCompNo					INT,
		wCompCName				nvarchar(30),	
		wAgentCodeIn			varchar(14),
		wAgentCode				nvarchar(20),
		wAgentCode_Display	    NVARCHAR(30),
		wAgentCName				nvarchar(50),		
		wCurrCode				VARCHAR(3),							-- 貨幣
		wDrinkAmt				numeric(18,4),
		wRollAmt				numeric(18,4),
		wYearMth				varchar(6)
	);
	select * from @sRtnLst
	return
	--*/

	--hardCode
	--SET @pYearMth = '202008'

	DECLARE @sTempDataLst AS TABLE
	(	
		wCompNo					INT,
		wCurrCode				VARCHAR(3),
		wAgentCodeIn			VARCHAR(14),
		wDrinkAmt				NUMERIC(18, 4),
		wRollAmt				NUMERIC(18, 4)
	);
	DECLARE  
		@sAgentCode				nvarchar(20),
		@sAgentCode_Display	    NVARCHAR(30),
		@sAgentCName			nvarchar(50)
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
	
	--匯率
	INSERT INTO #tmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------
	EXEC Rollsmary.spa.CalAgentCurrRollComm @pYearMth, @pAgentCodeIn, 0 , ''

	---------------------------------------------------------------------------------------------------
	INSERT INTO @sTempDataLst
	(
	    wCompNo,
	    wCurrCode,
	    wAgentCodeIn,
	    wDrinkAmt,
	    wRollAmt
	)
	SELECT 
		eacdd.wCompNo,
		eacdd.wCurr, 
		eacdd.wAgentCodeIn, 
		SUM(eacdd.wDrinkShareOrg+eacdd.wDrinkNonShareOrg),
		SUM(eacdd.wRollingOrg)
	FROM RollsMary.dbo.eAgentCommDrinkDtl eacdd
	INNER JOIN @sCompList scl
		ON scl.wCompNo = eacdd.wCompNo
	WHERE eacdd.wAgentCodeIn = @pAgentCodeIn
		AND eacdd.wYearMth = @pYearMth
	GROUP BY eacdd.wCompNo, eacdd.wCurr, eacdd.wAgentCodeIn
	
	---------------------------------------------------------------------------------------------------
	-- Handle MACAU Data to HKD only
	IF (@pAppType = 'MACAU')
	BEGIN
		UPDATE stdl
		SET stdl.wCurrCode = 'HKD', 
			stdl.wDrinkAmt = stdl.wDrinkAmt * tcr.wFxRate,
			stdl.wRollAmt = stdl.wRollAmt * tcr.wFxRate
		--SELECT * 
		FROM @sTempDataLst stdl
		INNER JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = stdl.wCurrCode
		WHERE stdl.wCurrCode <> 'HKD'
	END

	---------------------------------------------------------------------------------------------------
	SELECT @sAgentCode = ma.wAgentCode,
		@sAgentCode_Display = ma.wAgentCode_Display,
		@sAgentCName = ma.wCName 
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	SELECT 
		stdl.wCompNo AS wCompNo, 
		mc.wCName AS wCompCName,
		stdl.wAgentCodeIn AS wAgentCodeIn,
		@sAgentCode AS wAgentCode,
		@sAgentCode_Display AS wAgentCode_Display,
		@sAgentCName AS wAgentCName,
		stdl.wCurrCode AS wCurrCode, 
		SUM(stdl.wDrinkAmt) AS wDrinkAmt,
		SUM(stdl.wRollAmt) AS wRollAmt,
		@pYearMth AS wYearMth
	FROM @sTempDataLst stdl
	INNER JOIN RollsMary.dbo.mCompany mc
		ON mc.wCompNo = stdl.wCompNo
	WHERE (stdl.wCurrCode = @pCurrCode OR @pCurrCode = '')
	GROUP BY stdl.wCompNo, 
		mc.wCName, 
		stdl.wCurrCode, 
		stdl.wAgentCodeIn
				
end



GO
