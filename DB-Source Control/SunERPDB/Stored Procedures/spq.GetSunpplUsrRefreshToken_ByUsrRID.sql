SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSunpplUsrRefreshToken_ByUsrRID]
/*
	Description:
	************
	This SP is used to get valid tokens for a SunPeople User

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetSunpplUsrRefreshToken_ByUsrRID] 10000000015318
	*/
    @pUsrRID	BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE 
		@sUsrRID							BIGINT = ISNULL(@pUsrRID,0),
		@sNow								DATETIME2(7) = dbo.fnUTC8Now(),
		@sJWTAccessTokenValidPeriod_OS		INT = 1, -- in minutes , for runtime, one time
		@sJWTAccessTokenValidPeriod			INT = 15, -- in minutes , for non-runtime
		@sJWTRefreshTokenValidPeriod		INT = 24; -- in hours , for non-runtime, 24 hours
	/*
	DECLARE @sResult TABLE
	(
		RowID		BIGINT,
		UsrRID		BIGINT,
		Token		VARCHAR(100),
		IsRunTime	CHAR(1)
	)
	*/

	--WITH cteSunpplUsrRefreshToken AS (
	--	SELECT 
	--	ROW_NUMBER() OVER (PARTITION BY surt.UsrRID ORDER BY surt.CrtTimestamp DESC, surt.RowID DESC) AS RowNum,
	--	surt.RowID,
 --       surt.CrtTimestamp,
 --       surt.UsrRID,
 --       surt.Token,
 --       surt.IsRuntime,
 --       surt.UpdDT
	--	FROM dbo.SunpplUsrRefreshToken surt
	--	WHERE 
	--	(@sUsrRID = 0 OR surt.UsrRID = @sUsrRID)
	--),
	--cteSunpplUsrRefreshTokenFil AS (
	--	SELECT 
	--	csurt.RowNum,
 --       csurt.RowID,
 --       csurt.CrtTimestamp,
 --       csurt.UsrRID,
 --       csurt.Token,
 --       csurt.IsRuntime,
 --       csurt.UpdDT
	--	FROM cteSunpplUsrRefreshToken csurt
	--	LEFT JOIN cteSunpplUsrRefreshToken csurt2
	--		ON csurt2.UsrRID = csurt.UsrRID
	--		AND csurt2.RowNum = csurt.RowNum - 1
	--	WHERE
	--	(
	--	(csurt.IsRuntime = 'Y' AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod_SUNPPL, csurt.CrtTimestamp) > @sNow)
	--	OR 
	--	(
	--		-- 跟番GO REDIS 最後 個TOKEN 係REALTIME , 之前個TOKEN EXPIRETIME 跟最後 個 EXPIRETIME
	--		(csurt.IsRuntime = 'N' AND ISNULL(csurt2.IsRuntime,'N') = 'N' AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod, csurt.CrtTimestamp) > @sNow)
	--		OR 
	--		(csurt.IsRuntime = 'N' AND ISNULL(csurt2.IsRuntime,'N') = 'Y' AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod_SUNPPL, csurt2.CrtTimestamp) > @sNow AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod, csurt.CrtTimestamp) > @sNow)
	--	)
	--	)
        
	--)
	--SELECT 
	---- csurt.RowNum, -- for testing
	--csurt.RowID, 
 --   csurt.UsrRID,
 --   csurt.Token,
 --   csurt.IsRuntime
	--FROM cteSunpplUsrRefreshTokenFil AS csurt
	--WHERE  
	--(
	--	csurt.RowNum = 1 
	--	OR 
	--	(csurt.RowNum = 2 AND csurt.IsRuntime = 'N')
	--)
	--ORDER BY 
	--csurt.UsrRID, csurt.RowID 
	
	
	;WITH cteSunpplUsrRefreshToken AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY surt.UsrRID, surt.TokenType ORDER BY surt.CrtTimestamp DESC, surt.RowID DESC) AS RowNum,
			surt.RowID,
			surt.CrtTimestamp,
			surt.UsrRID,
			surt.Token,
			surt.TokenType,
			surt.IsRuntime,
			surt.UpdDT
		FROM dbo.SunpplUsrRefreshToken surt
		WHERE 
			(@sUsrRID = 0 OR surt.UsrRID = @sUsrRID)
	),
	cteGetUrlList AS (
		-- one time, must Refresh Token, 拎最後runtime
		SELECT 
			csurt.RowNum,
			csurt.RowID,
			csurt.CrtTimestamp,
			csurt.UsrRID,
			csurt.Token,
			csurt.TokenType,
			csurt.IsRuntime,
			csurt.UpdDT
		FROM cteSunpplUsrRefreshToken csurt
		WHERE 
			csurt.IsRuntime = 'Y'
			AND csurt.TokenType = 'REFRESH'
			AND csurt.RowNum = 1
	),
	cteSunpplUsrRefreshTokenList AS (
		-- Access Token, 最多拎2條only
		SELECT 
			csurt.RowNum,
			csurt.RowID,
			csurt.CrtTimestamp,
			csurt.UsrRID,
			csurt.Token,
			csurt.TokenType,
			csurt.IsRuntime,
			csurt.UpdDT
		FROM cteSunpplUsrRefreshToken csurt		
		WHERE 
			csurt.IsRuntime = 'N'
			AND csurt.TokenType = 'ACCESS'
			AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod, csurt.CrtTimestamp) > @sNow
			AND csurt.RowNum = 1

		UNION ALL

		-- Refresh Token, 拎1條only
		SELECT 
			csurt.RowNum,
			csurt.RowID,
			csurt.CrtTimestamp,
			csurt.UsrRID,
			csurt.Token,
			csurt.TokenType,
			csurt.IsRuntime,
			csurt.UpdDT
		FROM cteSunpplUsrRefreshToken csurt		
		WHERE
			csurt.TokenType = 'REFRESH'			
			AND csurt.RowNum = 1
			AND (
				(csurt.IsRuntime = 'N' AND DATEADD(HOUR, @sJWTRefreshTokenValidPeriod, csurt.CrtTimestamp) > @sNow)
				OR (csurt.IsRuntime = 'Y' AND DATEADD(MINUTE, @sJWTAccessTokenValidPeriod_OS, csurt.CrtTimestamp) > @sNow))
	)
	SELECT 
		-- csurt.RowNum, -- for testing
		csurt.RowID, 
		csurt.UsrRID,
		csurt.Token,
		csurt.TokenType,
		csurt.IsRuntime
	FROM cteSunpplUsrRefreshTokenList csurt	
	LEFT JOIN cteGetUrlList cgul
		ON cgul.UsrRID = csurt.UsrRID
	WHERE 
		cgul.RowID IS NULL
		OR csurt.CrtTimestamp >= cgul.CrtTimestamp
	ORDER BY 
		csurt.UsrRID, 
		csurt.RowID
	
END
GO
