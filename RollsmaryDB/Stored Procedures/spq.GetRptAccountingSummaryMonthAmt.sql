SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*會計總表*/
CREATE PROCEDURE [spq].[GetRptAccountingSummaryMonthAmt]
	(
	    @pDate date,
		@pYearMth VARCHAR(6),
		@pCurrCode VARCHAR(3)
	)
AS
	BEGIN
		SET NOCOUNT ON;

		
		--DECLARE @Result TABLE (
		--	wCompNo INT,
		--	wCompCName NVARCHAR(50),
		--	wIsForeign NVARCHAR(50),
		--	wWinLossAmt DECIMAL(18,4),
		--	wRollingAmt DECIMAL(18,4)
		--)

		--SELECT * FROM @Result
		--RETURN;


		CREATE TABLE #DailyResult
		(
			wCompNo INT,
			wDate NVARCHAR(50),
			wIsForeign NVARCHAR(50),
			wWinLossAmt DECIMAL(18,4),
			wRollingAmt DECIMAL(18,4),
			wIsDisplay CHAR(1)
		)
		INSERT #DailyResult
        EXEC [spq].[GetRptAccountingSummaryDailyAmt] @pDate, @pYearMth, @pCurrCode

		SELECT CP.wCompNo, CP.wCName AS wCompCName, 
				CASE WHEN CP.wLocation = 'macau' THEN 'N' ELSE 'Y' END AS wIsForeign,
				ISNULL(SUM(DR.wWinLossAmt), 0) as wWinLossAmt,
				ISNULL(SUM(DR.wRollingAmt), 0) as wRollingAmt
		FROM mCompany CP
		LEFT JOIN #DailyResult DR
		ON CP.wCompNo = DR.wCompNo
		WHERE DR.wIsDisplay ='Y'
		GROUP BY CP.wCompNo, CP.wCName , CP.wLocation
		ORDER BY CP.wCompNo

		DROP TABLE #DailyResult

		
	END;
GO
