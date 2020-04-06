SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControl_FreezeDtl] (
	@pAgentCodeIn			VARCHAR(14),
	@pIOUAgentCodeIn		VARCHAR(14),
	@pCurrCode				VARCHAR(3),
    @pShowSubsidiary		CHAR(1) = 'N',
	@pIsFreezed				CHAR(1) = 'N',
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @pPageSize = -1 BEGIN
    	SET @pPageSize = 9999999;
    END

	DECLARE @sAgentCodeIn TABLE (
    	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
    )
    
    IF @pShowSubsidiary = 'D' BEGIN
    	INSERT INTO @sAgentCodeIn (wAgentCodeIn) 
        SELECT wAgentCodeIn FROM mAgentLevel WHERE wLvlAgentCodeIn = @pAgentCodeIn AND wExpireYearMth = '' GROUP BY wAgentCodeIn
    END
    ELSE
    	INSERT INTO @sAgentCodeIn (wAgentCodeIn) VALUES (@pAgentCodeIn)
        
	-- 被凍
	IF @pIsFreezed = 'Y' BEGIN

		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOURefNo, wStartDate, wIOUAgentCodeIn, wAgentCodeIn 
			FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOURefNo, wStartDate, wIOUAgentCodeIn, wAgentCodeIn  
			FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		), cteData AS (
			SELECT 
			
			crf.wCurrCode,
			wFreezeAmt = (crf.wFreezeAmt - crf.wSettleAmt),
			wRefNo = crf.wIOURefNo,
			crf.wStartDate,

			wIOUAgentCodeIn = ag.wAgentCodeIn,
			wIOUAgentCode = ag.wAgentCode,
			wIOUAgentCode_Display = ag.wAgentCode_Display,
			wIOUCName = ag.wCName,

			ag2.wAgentCodeIn,
			ag2.wAgentCode,
			ag2.wAgentCode_Display,
			ag2.wCName AS wAgentCName
			
			FROM cteAllCapitalTranFreezeDtl crf
			INNER JOIN dbo.mAgent ag 
			ON crf.wIOUAgentCodeIn = ag.wAgentCodeIn

			INNER JOIN dbo.mAgent ag2
			ON crf.wAgentCodeIn = ag2.wAgentCodeIn

			INNER JOIN
            	@sAgentCodeIn AS fil ON crf.wIOUAgentCodeIn = fil.wAgentCodeIn
			WHERE
				crf.wIOUAgentCodeIn = @pIOUAgentCodeIn
				AND crf.wCurrCode = @pCurrCode
				AND (crf.wFreezeAmt - crf.wSettleAmt) > 0

		), cteCnt AS (
			SELECT COUNT(*) AS wCnt FROM cteData cd
		)
    
		SELECT *
		FROM cteData cd, cteCnt cc
		ORDER BY wStartDate Desc
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY


    END
    ELSE
	BEGIN
		;WITH cteAllCapitalTranFreezeDtl AS (
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOURefNo, wStartDate, wIOUAgentCodeIn, wAgentCodeIn 
			FROM dbo.eCapitalTranFreezeDtl AS ectfd WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wFreezeAmt, wSettleAmt, wIOURefNo, wStartDate, wIOUAgentCodeIn, wAgentCodeIn  
			FROM arch.vwCapitalTranFreezeDtl AS vctfd WITH (nolock) 
		), cteData AS (
			SELECT 
			
			crf.wCurrCode,
			wFreezeAmt = (crf.wFreezeAmt - crf.wSettleAmt),
			wRefNo = crf.wIOURefNo,
			crf.wStartDate,

			wIOUAgentCodeIn = ag.wAgentCodeIn,
			wIOUAgentCode = ag.wAgentCode,
			wIOUAgentCode_Display = ag.wAgentCode_Display,
			wIOUCName = ag.wCName,

			ag2.wAgentCodeIn,
			ag2.wAgentCode,
			ag2.wAgentCode_Display,
			ag2.wCName AS wAgentCName

			FROM cteAllCapitalTranFreezeDtl crf
			INNER JOIN dbo.mAgent ag 
			ON crf.wIOUAgentCodeIn = ag.wAgentCodeIn

			INNER JOIN dbo.mAgent ag2
			ON crf.wAgentCodeIn = ag2.wAgentCodeIn

			INNER JOIN
            	@sAgentCodeIn AS fil ON crf.wAgentCodeIn = fil.wAgentCodeIn

			WHERE
				crf.wIOUAgentCodeIn = @pIOUAgentCodeIn
				AND crf.wCurrCode = @pCurrCode
				AND (crf.wFreezeAmt - crf.wSettleAmt) > 0

		), cteCnt AS (
			SELECT COUNT(*) AS wCnt FROM cteData cd
		)
    
		SELECT *
		FROM cteData cd, cteCnt cc
		ORDER BY wStartDate Desc
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
	END
    
    

    
    
END


GO
