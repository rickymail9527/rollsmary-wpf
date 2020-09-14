SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSunPosExpTranDtl]
(
	/*
		版面：查數易-->SUNPOS消費-->消費額popup
		exec spq.GetSunPosExpTranDtl '1000010180','', 'E', '202008', '', 0, '', 1, 20
		Remark: OP#39200,新會機SunPos消費, 參考sp:GetExpTran_Dtl
	*/
	@pAgentCodeIn			AS VARCHAR(14) = '',
	@pAgentCodeInAuth		AS VARCHAR(14) = '',
	@pExpType				AS VARCHAR(2) = '',
	@pYearMth				AS VARCHAR(6),
	@pLineGrp				AS NVARCHAR(10),
	@pCompNo			    AS INT= 0,
	@pCurrCode              AS VARCHAR(3),
	@pPageNum				AS INT,
	@pPageSize				AS INT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	/*
		--dbml
		DECLARE @sRtn TABLE(
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wAgentCodeIn_Auth VARCHAR(14),
			wCurDateTime DATETIME2(7),
			wCompNo INT,
			wCompCName NVARCHAR(30),
			wCurCode VARCHAR(3),
			wAmount NUMERIC(18,6),
			wAmountHKD NUMERIC(18,6),
			wRemark NVARCHAR(500),
			wExpType VARCHAR(2),
			wRecordCount INT
		)

		SELECT *
		FROM @sRtn

		RETURN;
	*/

	-----------------------------------------------------------------------------

	SET @pPageSize = ISNULL(@pPageSize, 20);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	-----------------------------------------------------------------------------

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

    ----------------------------------------------------------------------------

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;With cteAllExpTran AS(
		SELECT eet.RowID, eet.wAgentCodeIn, eet.wAgentCodeIn_Auth, eet.wCurDateTime, eet.wPeriodCodeIn, eet.wCompNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wExpGroup, eet.wRemark
		FROM dbo.eExpTran eet WITH (NOLOCK)

		UNION ALL

		SELECT vet.RowID, vet.wAgentCodeIn, vet.wAgentCodeIn_Auth, vet.wCurDateTime, vet.wPeriodCodeIn, vet.wCompNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wExpGroup, vet.wRemark
		FROM arch.vwExpTran AS vet WITH (NOLOCK)
		WHERE @sUseArcheExpTran = 'Y'
	),cteSettlePeriod AS(
		SELECT sp.wYear, sp.wMonth,sp.wPeriodCodeIn
		FROM dbo.mSettlePeriod sp WITH(NOLOCK)
		WHERE sp.wYear = LEFT(@pYearMth, 4) AND
			  sp.wMonth = RIGHT(@pYearMth, 2)
	),cteData AS(
		SELECT e.RowID, 
			   e.wAgentCodeIn, 
			   e.wAgentCodeIn_Auth, 
			   e.wCurDateTime, 
			   e.wCompNo, 
			   mc.wCName AS wCompCName, 
			   e.wCurCode, 
			   e.wAmount, 
			   (ISNULL(e.wAmount,0) * ISNULL(curr.wFxRate,0)) AS wAmountHKD, 
			   e.wRemark, 
			   e.wExpType
		FROM cteAllExpTran e
		INNER JOIN cteSettlePeriod csp ON csp.wPeriodCodeIn = e.wPeriodCodeIn
		LEFT JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = e.wCompNo
		LEFT JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN #tmpCurrRate curr ON curr.wCurrCode = e.wCurCode
		WHERE e.wAgentCodeIn = @pAgentCodeIn AND
			  e.wAgentCodeIn_Auth = @pAgentCodeInAuth AND
			  (@pExpType = ''  OR (@pExpType = 'E'  AND  (e.wExpType = ''  OR  e.wExpType = 'E')) OR  (e.wExpType = @pExpType)) AND
			  (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) AND
			  (ISNULL(@pCompNo,0) = 0 OR e.wCompNo = @pCompNo) AND
			  (ISNULL(@pCurrCode,'') = '' OR e.wCurCode = @pCurrCode) AND
			  e.wExpGroup = 'SUNPOS'
	),cteCnt AS (
		SELECT COUNT(cd.RowID) AS wRecordCount
		FROM cteData cd
	)
	SELECT * 
	FROM cteData cd,
		 cteCnt cc 
	ORDER BY cd.wCurDateTime DESC
	OFFSET (@pPageNum -1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
END
GO
