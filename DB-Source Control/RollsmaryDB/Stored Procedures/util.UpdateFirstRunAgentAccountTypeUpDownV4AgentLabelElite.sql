SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [util].[UpdateFirstRunAgentAccountTypeUpDownV4AgentLabelElite](
/*
  Remark, 更新2019-10-31新會籍wAgentLabelElite, 按照BatchNo，更新eAgentAccountTypeTranV2.wAgentLabelElite 字段
2019-10-31_16:44:31 Update 


EXEC [util].[UpdateFirstRunAgentAccountTypeUpDownV4AgentLabelElite] 1522,1
EXEC [util].[UpdateFirstRunAgentAccountTypeUpDownV4AgentLabelElite] 4175 ,0
*/
    @pBatchNo INT,
	@pTestMode INT = 0	-- 0:commit, 1: Test,
)
AS
BEGIN
	SET NOCOUNT ON;
     
	 DECLARE	@sBeginTranCount INT = 0

	CREATE TABLE #UpdateAccountTypeLabel
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel VARCHAR(30)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
	)

	CREATE TABLE #UpdateAccountTypeLabelText
	(
		wAgentCodeIn VARCHAR(14),
		wAgentLabelElite NVARCHAR(200)
	)

	DECLARE @pAgentList NVARCHAR(max);
	SELECT @pAgentList=(SELECT DISTINCT wAgentCodeIn FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv  WHERE eaattv.wBatchNo = @pBatchNo FOR JSON PATH);

	INSERT INTO #UpdateAccountTypeLabel
	EXEC Rollsmary.[spq].[GetAgentLabelEliteByAgentList] @pAgentList

	INSERT INTO #UpdateAccountTypeLabelText(wAgentCodeIn,wAgentLabelElite)
		SELECT atl.wAgentCodeIn, 
			   wAgentLabelElite = STRING_AGG(CONVERT(NVARCHAR(200), CONVERT(VARCHAR, atl.wSeq) + '.' + atl.wTitle + ' ') ,'') WITHIN GROUP(ORDER BY atl.wSeq) 
		FROM #UpdateAccountTypeLabel  atl
		GROUP BY wAgentCodeIn

	SET @sBeginTranCount = @@trancount;
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
		UPDATE Rollsmary.dbo.eAgentAccountTypeTranV2 SET wAgentLabelElite = att.wAgentLabelElite 
		FROM Rollsmary.dbo.eAgentAccountTypeTranV2 at
		INNER JOIN #UpdateAccountTypeLabelText att ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wBatchNo = @pBatchNo

		IF @pTestMode = 1 BEGIN
		    SELECT * FROM #UpdateAccountTypeLabelText

			SELECT at.* FROM Rollsmary.dbo.eAgentAccountTypeTranV2 at 
			INNER JOIN #UpdateAccountTypeLabelText att ON at.wAgentCodeIn = att.wAgentCodeIn AND at.wBatchNo = @pBatchNo
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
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
