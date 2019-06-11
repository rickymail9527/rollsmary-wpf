SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[TestRollBackSP1]
/*
	-- EXEC [test].[TestRollBackSP2]
	EXEC [test].[TestRollBackSP1]
*/
AS
BEGIN TRY
	BEGIN transaction
	-----
	SELECT
    	wCompNo
	INTO
    	#sTestTemp
	FROM dbo.mCompany	
	-----
	EXEC [test].[TestRollBackSP2]
	-----
	--UPDATE s SET wCompNo='A' FROM #sTestTemp s		-- create error 
	COMMIT
    SELECT 'SP1-commit',* FROM #sTestTemp
END TRY
BEGIN CATCH  					
	SELECT 'SP1-before rollback',* FROM #sTestTemp
	--IF object_id('tempdb..#sTestTemp') IS NOT NULL
	--	DROP TABLE #sTestTemp

	ROLLBACK
	SELECT 'SP1-Error', ERROR_MESSAGE()
	IF object_id('tempdb..#sTestTemp') IS NOT NULL
		SELECT 'SP1-after rollback',* FROM #sTestTemp
END CATCH

	IF object_id('tempdb..#sTestTemp') IS NOT NULL
		DROP TABLE #sTestTemp
SELECT 'SP1', OBJECT_ID('tempdb..#sTestTemp')
SELECT 'SP2', OBJECT_ID('tempdb..#sTestTempSP2')
GO
