SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spzRecalRollTranDailyAndMonthlyBal]
(
	-- exec spzRecalRollTranDailyAndMonthlyBal_Test '09/12/2012', 10, '1000031430', NULL, 0
	@pFRollDateTime AS			DATETIME = '2012-06-01',
    @pCompNo AS					INT = 0,
    @pAgentCodeIn AS 			VARCHAR(15) = '',
    @pRun	AS					BIT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	CREATE TABLE #sRollTranDtl (
		RowID  			BIGINT,
	    wDailyBal 		FLOAT,
    	wMthBal 		FLOAT,
		wCageDailyBal	NUMERIC(18,4),
		wCageMthBal		NUMERIC(18,4)
	)

	INSERT INTO 
    	#sRollTranDtl
		(	RowID  			,
			wDailyBal 		,
			wMthBal 		,
			wCageDailyBal	,
			wCageMthBal		)
    SELECT 
		rtd.RowID,
        wDailyBal = 
		(	SELECT 
				SUM(b.wRolling) 
			FROM 
				eRollTran a WITH (NOLOCK)
			INNER JOIN
				eRollTranDtl b WITH (NOLOCK) ON a.wTranNo = b.wTranNo
			WHERE 
				a.wAgentCodeIn = rt.wAgentCodeIn
			AND
				a.wCardCode = rt.wCardCode
			AND 
				b.wDate=rtd.wDate 
			AND 
				b.wRollDateTime<=rtd.wRollDateTime),
		wMthBal =
		(	SELECT 
				SUM(b.wRolling) 
			FROM 
				eRollTran a WITH (NOLOCK)
			INNER JOIN
				eRollTranDtl b WITH (NOLOCK) ON a.wTranNo = b.wTranNo
			WHERE 
				a.wAgentCodeIn = rt.wAgentCodeIn
			AND
				a.wCardCode = rt.wCardCode        
			AND 
				b.wYear + b.wMonth = rtd.wYear + rtd.wMonth 
			AND 
				b.wRollDateTime<=rtd.wRollDateTime),
        wCageDailyBal = 
		(	SELECT 
				SUM(b.wRolling) 
			FROM 
				eRollTran a WITH (NOLOCK)
			INNER JOIN
				eRollTranDtl b WITH (NOLOCK) ON a.wTranNo = b.wTranNo
			WHERE 
				b.wCompNo = rtd.wCompNo 
			AND
				a.wAgentCodeIn = rt.wAgentCodeIn
			AND
				a.wCardCode = rt.wCardCode
			AND 
				b.wDate=rtd.wDate 
			AND 
				b.wRollDateTime<=rtd.wRollDateTime),
        wCageMthBal = 
		(	SELECT 
				SUM(b.wRolling) 
			FROM 
				eRollTran a WITH (NOLOCK)
			INNER JOIN
				eRollTranDtl b WITH (NOLOCK) ON a.wTranNo = b.wTranNo
			WHERE 
				b.wCompNo = rtd.wCompNo 
			AND
				a.wAgentCodeIn = rt.wAgentCodeIn
			AND
				a.wCardCode = rt.wCardCode        
			AND 
				b.wYear + b.wMonth = rtd.wYear + rtd.wMonth 
			AND 
				b.wRollDateTime<=rtd.wRollDateTime)
    FROM 
        eRollTran rt WITH (NOLOCK)
    INNER JOIN
        eRollTranDtl rtd WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
    WHERE 
        rtd.wRollDateTime>=@pFRollDateTime
	AND
		(@pCompNo=0 OR rtd.wCompNo = @pCompNo)
    AND
        (rt.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

SELECT
	*
FROM
	eRollTranDtl rtd WITH (NOLOCK)
INNER JOIN
	#sRollTranDtl t ON rtd.rowid = t.rowid
WHERE
	ISNULL(rtd.wDailyBal, 0) != ISNULL(t.wDailyBal, 0)
OR
	ISNULL(rtd.wMthBal, 0) != ISNULL(t.wMthBal, 0)
OR
	ISNULL(rtd.wCageDailyBal, 0) != ISNULL(t.wCageDailyBal, 0)
OR
	ISNULL(rtd.wCageMthBal, 0) != ISNULL(t.wCageMthBal, 0)

--Update Daily Balance
IF (@pRun = 1) BEGIN
    UPDATE
        rtd
    SET
        wDailyBal = ISNULL(t.wDailyBal, 0),
        wMthBal = ISNULL(t.wMthBal, 0),
		wCageDailyBal = ISNULL(t.wCageDailyBal, 0),
		wCageMthBal = ISNULL(t.wCageMthBal, 0)
    FROM
        eRollTranDtl rtd WITH (NOLOCK)
    INNER JOIN
    	#sRollTranDtl t ON rtd.RowId = t.RowId
    WHERE
		ISNULL(rtd.wDailyBal, 0) != ISNULL(t.wDailyBal, 0)
	OR
		ISNULL(rtd.wMthBal, 0) != ISNULL(t.wMthBal, 0)
	OR
		ISNULL(rtd.wCageDailyBal, 0) != ISNULL(t.wCageDailyBal, 0)
	OR
		ISNULL(rtd.wCageMthBal, 0) != ISNULL(t.wCageMthBal, 0)
    END


	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl

END



GO
