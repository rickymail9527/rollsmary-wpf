SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentLabelTryRun] 
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	CREATE TABLE #sAgentLabel (
			wAgentCodeIn	VARCHAR(14),
			wLabel			NVARCHAR(50),
			wSeq			INT,
			wTextColor		VARCHAR(20),
			wBGColor		VARCHAR(20),
			wTitle			NVARCHAR(100)
		)

	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	EXEC [spq].[GetAgentCreditLabel] 'ALL'

	-- MD Label
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	EXEC [spq].[GetAgentMDLabel] 'ALL'


	-- MD Contact Label OP#14056
	INSERT INTO #sAgentLabel ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )		
	EXEC [spq].[GetAgentMDContactLabel]


	IF (SELECT COUNT(*) FROM #sAgentLabel sal) > 0 BEGIN
	
		TRUNCATE TABLE dbo.mAgentLabel_TryRun; 
	
		INSERT INTO dbo.mAgentLabel_TryRun ( wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle )
		SELECT sal.wAgentCodeIn, sal.wLabel, sal.wSeq, sal.wTextColor, sal.wBGColor, sal.wTitle 
		FROM #sAgentLabel sal
		WHERE sal.wAgentCodeIn != ''
		GROUP BY sal.wAgentCodeIn, sal.wLabel, sal.wSeq, sal.wTextColor, sal.wBGColor, sal.wTitle 
	END

	SELECT * FROM #sAgentLabel sal

	IF OBJECT_ID('tempdb..#sAgentLabel') IS NOT NULL
		DROP TABLE #sAgentLabel
END
GO
