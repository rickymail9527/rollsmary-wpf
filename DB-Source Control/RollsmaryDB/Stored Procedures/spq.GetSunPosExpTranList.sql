SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSunPosExpTranList]
(
    /*
		版面：查數易-->SUNPOS消費
		exec [spq].[GetSunPosExpTranList] '1000050200', '2020', '08', '', 1, 20
		Remark: OP#39200,新會機SunPos消費, 參考sp:GetAgentCardInfo
	*/
	@pAgentCodeIn	VARCHAR(14),
    @pYear			VARCHAR(4) ,
    @pMonth			VARCHAR(2) ,
    @pSort			VARCHAR(200) ,
    @pPageNum		INT ,
    @pPageSize		INT
)
AS
BEGIN
    SET NOCOUNT ON;
	/*
		--dbml
		DECLARE @sRtn TABLE(
			wAgentCodeIn VARCHAR(14),
			wAgentCodeIn_Auth VARCHAR(14),
			wCName NVARCHAR(50),
			wSunPosExpAmt_Int NUMERIC(18,6),
			wSunPosExpAmt_Ext NUMERIC(18,6),
			wRecordCount INT
		)

		SELECT *
		FROM @sRtn

		RETURN;
	*/

	--Get Currency Rate------------------------------------------------------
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

	INSERT INTO #tmpCurrRate
	(
	    wCurrCode,
	    wCName,
	    wEName,
	    wFxRate,
	    wFxRateDivide,
	    wFxRate_Mth,
	    wFxRateDivide_Mth,
	    wToCurrCode,
	    wCurrCodeAvailable
	)
	SELECT wCurrCode,
		   wCName,
	       wEName,
	       wFxRate,
	       wFxRateDivide,
	       wFxRate_Mth,
	       wFxRateDivide_Mth,
	       wToCurrCode,
	       wCurrCodeAvailable
	FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

	------------------------------------------------------------------------------------------------------------

	--default sorting
    IF ISNULL(@pSort, '') = ''
    BEGIN
        SET @pSort = ( 
			SELECT TOP 1 mfs.wDefaultSort
			FROM dbo.mFunctionSort mfs
			WHERE mfs.wFunctionCd = 'AGENT_SUMMARY' AND 
				  mfs.wDataType = 'GetSunPosExpTranList'
        )
    END

    SET @pPageSize = ISNULL(@pPageSize, 0);
    SET @pPageNum = ISNULL(@pPageNum, 1);

    IF @pPageSize <= 0
	BEGIN
        SET @pPageSize = 0;
	END

	------------------------------------------------------------------------------------------------------------

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchExpTran VARCHAR(1);							

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                @pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)
    
    ;WITH cteAllExpTran AS (
		SELECT wAgentCodeIn, wAgentCodeIn_Auth, wAmount, wExpType, wPeriodCodeIn, wCurCode, wExpGroup FROM dbo.eExpTran AS eet WITH(NOLOCK)
		UNION ALL
		SELECT wAgentCodeIn, wAgentCodeIn_Auth, wAmount, wExpType, wPeriodCodeIn, wCurCode, wExpGroup FROM arch.vwExpTran AS vet WITH(NOLOCK) WHERE @sUseArchExpTran = 'Y'
	),cteSettlePeriod AS (
		SELECT msp.wPeriodCodeIn
        FROM dbo.mSettlePeriod msp WITH(NOLOCK)
        WHERE msp.wYear = @pYear AND
              msp.wMonth = @pMonth
	),cteThisMonthExp AS ( 
		SELECT et.wAgentCodeIn,
			   et.wAgentCodeIn_Auth,
               SUM((CASE WHEN et.wExpType = 'I' THEN (et.wAmount * curr.wFxRate) ELSE 0 END)) AS wSunPosExpAmt_Int ,
               SUM((CASE WHEN et.wExpType = 'E' THEN (et.wAmount * curr.wFxRate) ELSE 0 END)) AS wSunPosExpAmt_Ext
        FROM cteAllExpTran et
        INNER JOIN cteSettlePeriod csp ON et.wPeriodCodeIn = csp.wPeriodCodeIn
		INNER JOIN #tmpCurrRate curr ON curr.wCurrCode = et.wCurCode
        WHERE et.wExpGroup = 'SUNPOS' AND
              et.wAgentCodeIn = @pAgentCodeIn
        GROUP BY et.wAgentCodeIn, et.wAgentCodeIn_Auth
     ),cteData AS (
        SELECT  ctme.wAgentCodeIn,
				ctme.wAgentCodeIn_Auth,
				IIF(auth.wAgentCodeIn IS NULL,ma.wCName,auth.wCName) AS wCName,
                ISNULL(ctme.wSunPosExpAmt_Int, 0) AS wSunPosExpAmt_Int,
                ISNULL(ctme.wSunPosExpAmt_Ext, 0) AS wSunPosExpAmt_Ext
        FROM cteThisMonthExp ctme
        LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ctme.wAgentCodeIn
        LEFT JOIN dbo.mAgent auth ON auth.wAgentCodeIn = ctme.wAgentCodeIn_Auth
    ),cteCnt AS ( 
		SELECT COUNT(1) AS wRecordCount
        FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
         cteCnt cc
    ORDER BY 
	CASE WHEN CHARINDEX('|wCName_DESC|', @pSort) = 1
        THEN cd.wCName
    END DESC ,
    CASE WHEN CHARINDEX('|wCName|', @pSort) = 1
        THEN cd.wCName
    END,
	CASE WHEN CHARINDEX('|wSunPosExpAmt_Int_DESC|', @pSort) = 1
        THEN cd.wSunPosExpAmt_Int
    END DESC ,
    CASE WHEN CHARINDEX('|wSunPosExpAmt_Int|', @pSort) = 1
        THEN cd.wSunPosExpAmt_Int
    END,
	CASE WHEN CHARINDEX('|wSunPosExpAmt_Ext_DESC|', @pSort) = 1
        THEN cd.wSunPosExpAmt_Ext
    END DESC ,
    CASE WHEN CHARINDEX('|wSunPosExpAmt_Ext|', @pSort) = 1
        THEN cd.wSunPosExpAmt_Ext
    END,
			 
	--More than One
    CASE WHEN CHARINDEX('|wCName_DESC|', @pSort) > 1
        THEN cd.wCName
    END DESC ,
    CASE WHEN CHARINDEX('|wCName|', @pSort) > 1
        THEN cd.wCName
    END,
	CASE WHEN CHARINDEX('|wSunPosExpAmt_Int_DESC|', @pSort) > 1
        THEN cd.wSunPosExpAmt_Int
    END DESC ,
    CASE WHEN CHARINDEX('|wSunPosExpAmt_Int|', @pSort) > 1
        THEN cd.wSunPosExpAmt_Int
    END,
	CASE WHEN CHARINDEX('|wSunPosExpAmt_Ext_DESC|', @pSort) > 1
        THEN cd.wSunPosExpAmt_Ext
    END DESC ,
    CASE WHEN CHARINDEX('|wSunPosExpAmt_Ext|', @pSort) > 1
        THEN cd.wSunPosExpAmt_Ext
    END
    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION  ( RECOMPILE )
			
END
GO
