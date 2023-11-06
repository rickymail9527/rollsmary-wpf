SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Austin.Wu
-- Description:	OP#530 欠M信息
-- =============================================
CREATE PROCEDURE [spq].[GetSMSIOUWarnV2]

	@pAgentCodeIn VARCHAR(14), 
	@pUpdDT DATETIME2(7)

	-- EXEC [SUNERP].[spq].[GetSMSIOUWarnV2] '33000000010575', 'Oct 11 2023 1:51PM'
	-- EXEC [SUNERP].[spq].[GetSMSIOUWarnV2] '55000000010947', 'Oct 24 2023 1:51PM' -- HA7788
AS
BEGIN
	

	SET NOCOUNT ON;

    DECLARE
	
		@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
		@sCreditDay INT = 3,	
		@sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),@pUpdDT, 112);--YYYYMM

	DECLARE
		--sAfterThreeDays 到期時間 今天後推三天
		@sAfterThreeDays VARCHAR(10) = CONVERT(VARCHAR(10), (DATEADD(DAY, @sCreditDay,  CONVERT(DATETIME, @pUpdDT, 120))), 120); 
	
 	--SELECT @sAfterThreeDays,@sUpDT;
	--RETURN;

	CREATE TABLE #tempIouWarnReturn
    (       
		DueLoan NUMERIC (18, 4) DEFAULT 0,
		LineLoan NUMERIC (18, 4) DEFAULT 0,
		LineExpired NUMERIC (18, 4) DEFAULT 0,
		PersonalLoan NUMERIC (18, 4) DEFAULT 0,
		PersonalExpired NUMERIC (18, 4)	DEFAULT 0	
    );
	--For DBML
	--SELECT * FROM #tempIouWarnReturn;
	--RETURN; 



	
------------------------------------------------------------------------------
	/*取所有下線*/
	SELECT al.wAgentCodeIn
	INTO #tmpAgentlst
	FROM RollsMary.dbo.fnGetLevelListWithFilter
		(NULL, @sYearMth, 'N', 'N', '', @sAgentCodeIn, 0, 'N') al
	
	--SELECT * FROM #tmpAgentlst;
	--RETURN;
	-------------------------------------------------------------------------
	INSERT INTO #tempIouWarnReturn
	(
	    DueLoan,
	    LineLoan,
	    LineExpired,
	    PersonalLoan,
	    PersonalExpired
	)	
	SELECT	
		-- 取出即將到期的總數
		-- 用到期日去比對三天後的日期(@sAfterThreeDays)
		-- 到期日 = wCreditDay + wCurDateTime
		CAST(SUM(IIF((CONVERT(VARCHAR(10),DATEADD(DAY, mai.wCreditDay,mai.wCurDateTime), 120) = @sAfterThreeDays AND mai.wAgentCodeIn = @sAgentCodeIn),mai.wOutstandingHKD, 0)) AS NUMERIC(22, 0)) AS N'DueLoan',
		CAST(SUM(mai.wOutstandingHKD) AS NUMERIC(18, 4)) AS N'LineLoan',
		CAST(SUM(IIF(mai.wOverdue = 'Y',mai.wOutstandingHKD, 0)) AS NUMERIC(18, 4)) AS N'LineExpired',
		CAST(SUM(IIF(mai.wAgentCodeIn = @pAgentCodeIn ,mai.wOutstandingHKD, 0)) AS NUMERIC(18, 4)) AS N'PersonalLoan',
		CAST(SUM(IIF(mai.wAgentCodeIn = @pAgentCodeIn AND mai.wOverdue = 'Y',mai.wOutstandingHKD, 0)) AS NUMERIC(18, 4)) AS N'PersonalExpired'
	FROM RollsMary.dbo.mAgentIOU mai
	INNER JOIN #tmpAgentlst tmpal 
	ON tmpal.wAgentCodeIn = mai.wAgentCodeIn

	---------------------------------------------------------------------------------------------

	SELECT * FROM #tempIouWarnReturn;

	----------------------------------------------------------------------------------------------
	--DROP TABLE
	DROP TABLE IF EXISTS #tempIouWarnReturn
	DROP TABLE IF EXISTS #tmpAgentlst
	
	
END
GO
