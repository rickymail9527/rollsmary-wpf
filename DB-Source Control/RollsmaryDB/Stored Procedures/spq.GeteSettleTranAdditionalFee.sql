SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GeteSettleTranAdditionalFee]
(
/*
	-- 2020-01-28 , SUNERP-6508 OP#42456,月結加入額外支出 -- 

	/****** Sample  ******/
	EXEC [spq].[GeteSettleTranAdditionalFee] 0, '' ,'' ,'' ,99999,1,99999
	EXEC [spq].[GeteSettleTranAdditionalFee] 0, '202101' ,'' ,'10000000015857' ,1,1,1

*/
	@pRowID			BIGINT = 0,
	@pYearMth		VARCHAR(6) = '',
	@pCurrCode		VARCHAR(3) = '',
	@pAgentCodeIn	VARCHAR(14) = '',

	@pTop			BIGINT = 99999,
	@pPageNum		INT = 1,
	@pPageSize		INT = 99999
)
AS
BEGIN

	DECLARE @sRecordCount BIGINT = 0; 

	---------------------------------------------------------------------------------------------------------------------

	DECLARE @sRtnLst AS TABLE
	( 
		wRecordCount 		BIGINT, 
		RowID				BIGINT,
		wYearMth			VARCHAR(6),
		wAgentCodeIn		VARCHAR(14),
		wAgentCode			NVARCHAR(20),
		wAgentCode_Old		NVARCHAR(20),
		wAgentCode_Display	NVARCHAR(30),
		wAgentCode_Src		NVARCHAR(20),
		wAgentType			VARCHAR(15),
		wCName				NVARCHAR(50),
		wCurrCode			VARCHAR(3),
		wAmount				NUMERIC(18,4),
		wTotSetAmt			NUMERIC(18,4),
		wUpdBy				BIGINT,
		wUpdByCName			NVARCHAR(30),
		wUpdDt				DATETIME2(7),
		wAdditionalFee		NUMERIC(18,4),
		wTotAdditionalFee	NUMERIC(18,4)
	);

	IF 1 = 0
	BEGIN
		SELECT * FROM @sRtnLst srt RETURN; --dbml
	END
	---------------------------------------------------------------------------------------------------------------------
	--匯率
	DECLARE @stmpCurrRate AS TABLE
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
	
	INSERT INTO @stmpCurrRate        
	SELECT * FROM Rollsmary.[dbo].[fnGetCurrList_All]('', 'HKD', NULL, '')

	---------------------------------------------------------------------------------------------------------------------

	SET @sRecordCount = (SELECT count (estaf.RowID) FROM RollsMary.dbo.eSettleTranAdditionalFee estaf 
								WHERE (estaf.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
								AND  (estaf.wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
								AND  (estaf.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
								AND  (estaf.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = ''))
	---------------------------------------------------------------------------------------------------------------------
	
	INSERT INTO @sRtnLst 
	SELECT TOP(@pTop) 
			@sRecordCount AS wRecordCount,
			estaf.RowID,
			ISNULL(estaf.wYearMth,'') AS wYearMth,
			ISNULL(estaf.wAgentCodeIn,'') AS wAgentCodeIn,
			ISNULL(ma.wAgentCode,'') AS wAgentCode,
			ISNULL(ma.wAgentCode_Old,'') AS wAgentCode_Old,
			ISNULL(ma.wAgentCode_Display,'') AS wAgentCode_Display,
			ISNULL(ma.wAgentCode_Src,'') AS wAgentCode_Src,
			ISNULL(ma.wAgentType,'') AS wAgentType,
			ISNULL(ma.wCName,'') AS wCName,
			ISNULL(estaf.wCurrCode,'') AS wCurrCode,
			ISNULL(estaf.wAmount,0) AS wAmount,
			ISNULL(estaf.wTotSetAmt,0) AS wTotSetAmt,
			estaf.wUpdBy,
			mu.wCName AS wUpdByCName,
			estaf.wUpdDt,
			(estaf.wAmount - estaf.wTotSetAmt) AS wAdditionalFee,
			0 AS wTotAdditionalFee
	FROM RollsMary.dbo.eSettleTranAdditionalFee	estaf
	LEFT JOIN RollsMary.dbo.mAgent ma ON estaf.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = estaf.wUpdBy
	WHERE (estaf.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
		AND  (estaf.wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
		AND  (estaf.wCurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
		AND  (estaf.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

	---------------------------------------------------------------------------------------------------------------------

	UPDATE @sRtnLst
	SET wTotAdditionalFee = (SELECT SUM((srt.wAmount - srt.wTotSetAmt) * curr.wFxRate) 
								FROM @sRtnLst srt LEFT JOIN @stmpCurrRate curr ON srt.wCurrCode = curr.wCurrCode);

	---------------------------------------------------------------------------------------------------------------------

	SELECT * FROM @sRtnLst srt
	ORDER BY srt.RowID DESC
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY  

	---------------------------------------------------------------------------------------------------------------------


END
 
GO
