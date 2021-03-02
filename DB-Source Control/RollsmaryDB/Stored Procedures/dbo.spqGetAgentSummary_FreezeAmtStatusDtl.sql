SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentSummary_FreezeAmtStatusDtl] (
	-- this is use for 查數易, IOU Detail Popup		
	/*				
		exec spqGetAgentSummary_FreezeAmtStatusDtl '1000010180','Y'
		exec spqGetAgentSummary_FreezeAmtStatusDtl '1000010180','N'		
	*/
	@pAgentCodeIn AS VARCHAR(14), 
	@pShowLineAmt AS VARCHAR(1), --if Y show Line Amount
	@pMType		AS VARCHAR(10)='IOU'
	)
AS
BEGIN
	SET NOCOUNT ON
	IF @pMType = '' BEGIN 
		SET @pMType = 'IOU'
	END 
	DECLARE
	-- @pTDate DATETIME = '2014-01-13',
		@pTDate DATETIME = getdate(),
		@pCompNo INT = '0'

	-- SHR_MODE ----------------------------------------------------------------
	CREATE TABLE #sAgentCodeIn (wAgentCodeIn varchar(14))

	IF ISNULL(@pAgentCodeIn, '') != ''
	BEGIN
		DECLARE @sYearMth VARCHAR(6)

		SELECT @sYearMth = CAST(YEAR(@pTDate) AS VARCHAR(4)) + CASE WHEN MONTH(@pTDate) < 10 THEN '0' ELSE '' END + CAST(MONTH(@pTDate) AS VARCHAR(2))

		IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y' OR @pShowLineAmt = 'Y'
		BEGIN
			INSERT INTO #sAgentCodeIn
			SELECT wAgentCodeIn
			FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, '0', 'Y')
		END
		ELSE
		BEGIN
			INSERT INTO #sAgentCodeIn
			SELECT @pAgentCodeIn
		END
	END
			--select * from #sAgentCodeIn;
			--return;
			--SELECT * FROM #sAgentCodeIn;
			--RETURN;
			----------------------------------------------------------------------------
			;

	WITH ChipSum
	AS (
		SELECT ct.wAgentCodeIn, SUM((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END) * isnull(ct.wAmount, 0)) AS wTranAmt, CAST(0 AS DECIMAL) AS wRate, 
			getdate() AS wSaveDate, cast(0 AS SMALLINT) AS wDayIssueInterest, '' AS wRemark, '' AS wRefNo, ct.wIOUType, ct.wIOURefNo
		FROM eCapitalTran ct
		WHERE ct.wCurDateTime <= @pTDate AND ct.wType = 'F' and ct.wMType = @pMType
			And ct.wAgentCodeIn IN (SELECT wAgentCodeIn	FROM #sAgentCodeIn) 
		GROUP BY ct.wAgentCodeIn, ct.wIOUType, ct.wIOURefNo 
		having round(sum((CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE - 1 END) * isnull(ct.wAmount, 0)), 6) <> 0
		)
	--SELECT * FROM ChipSum
	--RETURN;
	--/*
	SELECT ROW_NUMBER() OVER (ORDER BY cs.wAgentCodeIN) AS RowId, 
		a.wAgentCode AS wAgentCode, a.wCName AS wCName, cs.wIOURefNo, ma.wAgentCode AS iouAgentCode, ma.wAgentCode_Display AS iouAgentName, cs.wTranAmt AS wFreezeAmt
	FROM ChipSum cs
	LEFT JOIN mAgent a ON cs.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN eIOUTran AS EIOU ON EIOU.wRefNo = cs.wIOURefNo AND wTranType like '%O'
	LEFT JOIN mAgent AS ma ON EIOU.wAgentCodeIn = ma.wAgentCodeIn
	--WHERE cs.wAgentCodeIn IN (SELECT wAgentCodeIn	FROM #sAgentCodeIn) 
	--	AND round(cs.wTranAmt, 6) <> 0

	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
END




GO
