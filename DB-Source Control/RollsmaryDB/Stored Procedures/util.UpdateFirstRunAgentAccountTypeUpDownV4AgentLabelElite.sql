SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [util].[UpdateFirstRunAgentAccountTypeUpDownV4AgentLabelElite](
/*
說明：按照BatchNo，更新eAgentAccountTypeTranV2.wAgentLabelElite 字段
      2019-11-28 用回原先 [spq].[GetAgentTypeLabelElite]
EXEC [util].[UpdateFirstRunAgentAccountTypeUpDownV4AgentLabelElite] 1522,1
*/
    @pBatchNo INT,
	@pTestMode INT = 0	-- 0:commit, 1: Test,
)
AS
BEGIN
SET NOCOUNT ON;
     
	CREATE TABLE #UpdateAccountTypeLabel
	(
		wAgentCodeIn VARCHAR(14)
		,wLabelCode VARCHAR(30)
		,wSeqNo INT
		,wLabelTitle NVARCHAR(100)
	)

	CREATE TABLE #UpdateAccountTypeLabelText
	(
		wAgentCodeIn VARCHAR(14),
		wAgentLabelElite NVARCHAR(200)
	)

	DECLARE @pAgentList NVARCHAR(max);
	SELECT @pAgentList=(SELECT DISTINCT wAgentCodeIn FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv  WHERE eaattv.wBatchNo = @pBatchNo FOR JSON PATH);

	INSERT INTO #UpdateAccountTypeLabel
	EXEC Rollsmary.[spq].[GetAgentTypeLabelElite] @pAgentList

	INSERT INTO #UpdateAccountTypeLabelText
	SELECT atl.wAgentCodeIn, wAgentLabelElite = CONVERT(NVARCHAR(200),(SELECT CONVERT(VARCHAR, wSeqNo) + '.' + wLabelTitle + ' ' FROM #UpdateAccountTypeLabel WHERE wAgentCodeIn = atl.wAgentCodeIn ORDER BY wSeqNo FOR XML PATH(''))) 
	FROM #UpdateAccountTypeLabel  atl
	GROUP BY wAgentCodeIn

	BEGIN TRY
		BEGIN TRAN
		UPDATE Rollsmary.dbo.eAgentAccountTypeTranV2 SET wAgentLabelElite = att.wAgentLabelElite 
		FROM Rollsmary.dbo.eAgentAccountTypeTranV2 at
		INNER JOIN #UpdateAccountTypeLabelText att ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wBatchNo = @pBatchNo

		IF @pTestMode =1 BEGIN
		    SELECT * FROM #UpdateAccountTypeLabelText

			SELECT at.* FROM Rollsmary.dbo.eAgentAccountTypeTranV2 at 
			INNER JOIN #UpdateAccountTypeLabelText att ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wBatchNo = @pBatchNo
		END

		IF @pTestMode = 1
			ROLLBACK;
		ELSE
			COMMIT;
	END TRY
	BEGIN CATCH
	  ROLLBACK;
	END CATCH

	IF OBJECT_ID('tempdb..#UpdateAccountTypeLabel') IS NOT NULL
        DROP TABLE #UpdateAccountTypeLabel;
	IF OBJECT_ID('tempdb..#UpdateAccountTypeLabelText') IS NOT NULL
		DROP TABLE  #UpdateAccountTypeLabelText;

END
GO
