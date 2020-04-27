SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_FreezeDtl] (
/*
	EXEC [spq].[GetCreditControl_FreezeDtl] '1000048718','1000048718','HKD','N','N',20, 1
*/
	@pAgentCodeIn			VARCHAR(14),
	@pIOUAgentCodeIn		VARCHAR(14),
	@pCurrCode				VARCHAR(3),
    @pIncludeDownLine		CHAR(1) = 'N',
	@pIsFreezed				CHAR(1) = 'N',
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
			@sIOUAgentCodeIn		VARCHAR(14) = @pIOUAgentCodeIn,
			@sCurrCode				VARCHAR(3) = @pCurrCode,
			@sIncludeDownLine		CHAR(1) = @pIncludeDownLine,
			@sIsFreezed				CHAR(1) = @pIsFreezed,
			@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) = 0 THEN 10 WHEN @pPageSize = -1 THEN 999 ELSE @pPageSize END,
			@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	/*
		CREATE TABLE #resultTable (

			CurrCode VARCHAR(3),
			FreezeAmt NUMERIC(18, 6),
			RefNo VARCHAR(15),
			StartDate DATE,
			IOUAgentCodeIn VARCHAR(14),
			IOUAgentCode NVARCHAR(20),
			IOUAgentCode_Display NVARCHAR(30),
			IOUCName NVARCHAR(50),
			AgentCodeIn VARCHAR(14),
			AgentCode NVARCHAR(20),
			AgentCode_Display NVARCHAR(30),
			CName NVARCHAR(50),
			RecordCount INT,

		)
		select * from #resultTable
		RETURN;
	*/
	CREATE TABLE #tAgentCodeIn
	(
		wAgentCodeIn		VARCHAR(14) PRIMARY KEY NOT NULL
	)
	

	--DECLARE @tAgentCodeIn TABLE (
 --   	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
 --   )
    
    IF @sIncludeDownLine = 'Y' BEGIN
    	INSERT INTO #tAgentCodeIn (wAgentCodeIn) 
        SELECT wAgentCodeIn FROM RollsMary.dbo.mAgentLevel WHERE wLvlAgentCodeIn = @sAgentCodeIn AND wExpireYearMth = '' GROUP BY wAgentCodeIn
    END
    ELSE
    	INSERT INTO #tAgentCodeIn (wAgentCodeIn) VALUES (@sAgentCodeIn)
        
	-- 被凍
	IF @sIsFreezed = 'Y' BEGIN

		;WITH cteCapitalTranFreezeDtl AS (
			SELECT 
				ectfd.RowID, 
				ectfd.wCurrCode, 
				ectfd.wFreezeAmt, 
				ectfd.wSettleAmt, 
				ectfd.wIOURefNo, 
				ectfd.wStartDate, 
				ectfd.wIOUAgentCodeIn, 
				ectfd.wAgentCodeIn 
			FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock) WHERE
				ectfd.wIOUAgentCodeIn = @sIOUAgentCodeIn
				AND ectfd.wCurrCode = @sCurrCode
				AND (ectfd.wFreezeAmt - ectfd.wSettleAmt) > 0
			UNION ALL
			SELECT 
				vctfd.RowID, 
				vctfd.wCurrCode, 
				vctfd.wFreezeAmt,
				vctfd.wSettleAmt, 
				vctfd.wIOURefNo, 
				vctfd.wStartDate, 
				vctfd.wIOUAgentCodeIn, 
				vctfd.wAgentCodeIn  
			FROM RollsMary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
			WHERE
				vctfd.wIOUAgentCodeIn = @sIOUAgentCodeIn
				AND vctfd.wCurrCode = @sCurrCode
				AND (vctfd.wFreezeAmt - vctfd.wSettleAmt) > 0
		), cteData AS (
			SELECT 
			
			ISNULL(crf.wCurrCode, '') AS CurrCode,
			ISNULL((crf.wFreezeAmt - crf.wSettleAmt), 0)  AS FreezeAmt,
			crf.wIOURefNo AS RefNo,
			crf.wStartDate AS StartDate,
			ag.wAgentCodeIn AS IOUAgentCodeIn,
			ag.wAgentCode AS IOUAgentCode,
			ISNULL(ag.wAgentCode_Display, '') AS IOUAgentCode_Display,
			ISNULL(ag.wCName, '') AS IOUCName,
			ag2.wAgentCodeIn AS AgentCodeIn,
			ag2.wAgentCode AS AgentCode,
			ISNULL(ag2.wAgentCode_Display, '') AS AgentCode_Display,
			ISNULL(ag2.wCName, '') AS AgentCName
			
			FROM cteCapitalTranFreezeDtl crf
			INNER JOIN RollsMary.dbo.mAgent ag 
			ON crf.wIOUAgentCodeIn = ag.wAgentCodeIn

			INNER JOIN RollsMary.dbo.mAgent ag2
			ON crf.wAgentCodeIn = ag2.wAgentCodeIn

			INNER JOIN
            	#tAgentCodeIn AS fil ON crf.wIOUAgentCodeIn = fil.wAgentCodeIn
			

		), cteCnt AS (
			SELECT COUNT(*) AS RecordCount FROM cteData cd
		)
    
		SELECT 
			   cd.CurrCode,
               cd.FreezeAmt,
               cd.RefNo,
               cd.StartDate,
               cd.IOUAgentCodeIn,
               cd.IOUAgentCode,
               cd.IOUAgentCode_Display,
               cd.IOUCName,
               cd.AgentCodeIn,
               cd.AgentCode,
               cd.AgentCode_Display,
               cd.AgentCName,
               cc.RecordCount

		FROM cteData cd, cteCnt cc
		ORDER BY StartDate Desc
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY


    END
    ELSE
	BEGIN
		;WITH cteCapitalTranFreezeDtl AS (
			SELECT 
				ectfd.RowID, 
				ectfd.wCurrCode, 
				ectfd.wFreezeAmt, 
				ectfd.wSettleAmt, 
				ectfd.wIOURefNo, 
				ectfd.wStartDate, 
				ectfd.wIOUAgentCodeIn, 
				ectfd.wAgentCodeIn 
			FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			WHERE
				ectfd.wIOUAgentCodeIn = @sIOUAgentCodeIn
				AND ectfd.wCurrCode = @sCurrCode
				AND (ectfd.wFreezeAmt - ectfd.wSettleAmt) > 0
			UNION ALL
			SELECT 
				vctfd.RowID, 
				vctfd.wCurrCode,
				vctfd.wFreezeAmt, 
				vctfd.wSettleAmt, 
				vctfd.wIOURefNo, 
				vctfd.wStartDate, 
				vctfd.wIOUAgentCodeIn, 
				vctfd.wAgentCodeIn  
			FROM RollsMary.arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
			WHERE
				vctfd.wIOUAgentCodeIn = @sIOUAgentCodeIn
				AND vctfd.wCurrCode = @sCurrCode
				AND (vctfd.wFreezeAmt - vctfd.wSettleAmt) > 0
		), cteData AS (
			SELECT 
			
			ISNULL(crf.wCurrCode, '') AS CurrCode,
			ISNULL((crf.wFreezeAmt - crf.wSettleAmt), 0)  AS FreezeAmt,
			crf.wIOURefNo AS RefNo,
			crf.wStartDate AS StartDate,
			ag.wAgentCodeIn AS IOUAgentCodeIn,
			ag.wAgentCode AS IOUAgentCode,
			ISNULL(ag.wAgentCode_Display, '') AS IOUAgentCode_Display,
			ISNULL(ag.wCName, '') AS IOUCName,
			ag2.wAgentCodeIn AS AgentCodeIn,
			ag2.wAgentCode AS AgentCode,
			ISNULL(ag2.wAgentCode_Display, '') AS AgentCode_Display,
			ISNULL(ag2.wCName, '') AS AgentCName

			FROM cteCapitalTranFreezeDtl crf
			INNER JOIN RollsMary.dbo.mAgent ag 
			ON crf.wIOUAgentCodeIn = ag.wAgentCodeIn

			INNER JOIN RollsMary.dbo.mAgent ag2
			ON crf.wAgentCodeIn = ag2.wAgentCodeIn

			INNER JOIN
            	#tAgentCodeIn AS fil ON crf.wAgentCodeIn = fil.wAgentCodeIn

			

		), cteCnt AS (
			SELECT COUNT(*) AS RecordCount FROM cteData cd
		)
    
		SELECT 
			   cd.CurrCode,
               cd.FreezeAmt,
               cd.RefNo,
               cd.StartDate,
               cd.IOUAgentCodeIn,
               cd.IOUAgentCode,
               cd.IOUAgentCode_Display,
               cd.IOUCName,
               cd.AgentCodeIn,
               cd.AgentCode,
               cd.AgentCode_Display,
               cd.AgentCName,
               cc.RecordCount

		FROM cteData cd, cteCnt cc
		ORDER BY StartDate Desc
		OFFSET @sPageSize * (@sPageNum - 1) ROWS
		FETCH NEXT @sPageSize ROWS ONLY
	END
    
    IF OBJECT_ID('tempdb..#tAgentCodeIn') IS NOT NULL
		DROP TABLE #tAgentCodeIn

    
    
END


GO
