SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_eMDContactNotes_To_AgentActivies]
(
/*
 Remark: Sync eMDContactNotes的數據到eAgentActivities Bind Trip, 數據量大速度有些慢

 exec [util].[Sync_eMDContactNotes_To_AgentActivies] 1000

  exec [util].[Sync_eMDContactNotes_To_AgentActivies] 5
*/
  @pTop  INT  = 1000000000
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT;
	DECLARE @sIndex INT = 1;
	DECLARE @sCount INT;
	DECLARE @sRowID BIGINT;
	DECLARE @sActivitiesXMLStr NVARCHAR(MAX),
			@pFlowGuid  AS uniqueidentifier = NEWID(),
			@sErrCode INT,
			@sErrMsg NVARCHAR(MAX)

	CREATE TABLE #sRtn (
		wRowNum	INT,
		RowID	BIGINT,
		wAgentCodeIn	VARCHAR(14),
		wLocationGrp	VARCHAR(15),
		wFromType	VARCHAR(10),
		wTableName	VARCHAR(30),
		wTableRid	BIGINT,
		wStartDateTime	DATETIME2,
		wEndDateTime	DATETIME2,
		wStatus	CHAR(1),
		wCreateDateTime	DATETIME2,
		wCreateBy	BIGINT,
		wCreateSrc	NVARCHAR(200),
		wUpdBy	BIGINT,
		wUpdDt	DATETIME2,
		wExpCategory	NVARCHAR(40),
		wWholeDay	CHAR(1),
		wReminder	CHAR(1),
		wReminderDt	DATETIME2
	)


	SET @sBeginTranCount = @@trancount;

	BEGIN TRY

	    --IF @sBeginTranCount = 0 BEGIN
	    --    BEGIN TRAN
	    --END

		INSERT INTO #sRtn
				( wRowNum, wAgentCodeIn ,wLocationGrp ,wFromType ,wTableName ,wTableRid ,wStartDateTime ,wEndDateTime ,wStatus ,wCreateDateTime ,wCreateBy ,wCreateSrc ,wUpdBy ,wUpdDt ,wExpCategory ,wWholeDay ,wReminder ,wReminderDt)
		SELECT TOP(@pTop) ROW_NUMBER()OVER(ORDER BY c.RowID),rt.wAgentCodeIn,cm.wLocationGrp,'MARY','eMDContactNotes',c.RowID,rt.wInDateTime,rt.wOutDateTime,'A',GETDATE(),0,'apiSet.SUNMD_SetProcessMDContactNotes',0,GETDATE(),'TRAVEL','N','N',NULL
		FROM dbo.eMDContactNotes  AS c 
		LEFT JOIN dbo.eRollTran AS rt ON c.wRollTranNo = rt.wTranNo
		LEFT JOIN dbo.mCompany AS cm ON rt.wCompNo = cm.wCompNo
		LEFT JOIN dbo.eAgentActivities AS aa ON c.RowID = aa.wTableRid AND aa.wTableName = 'eMDContactNotes'
		WHERE aa.RowID IS NULL AND ISNULL(rt.wTranNo,'') <> '' 
	
		SELECT @sCount = COUNT(0) FROM #sRtn;

		IF NOT EXISTS(SELECT 1
						FROM #sRtn taa
						INNER JOIN dbo.eAgentActivities aa ON aa.wFromType = taa.wFromType AND aa.wTableName = taa.wTableName AND aa.wTableRid = taa.wTableRid )
		BEGIN
			PRINT('Start insert to eAgentActivies')
			SELECT CONCAT('Sync Record Count: ',@sCount), 'begin',GETDATE();
			ALTER TABLE [dbo].[eAgentActivities] DISABLE TRIGGER ALL

			SELECT @sActivitiesXMLStr =
								(SELECT 0 AS RowID,wAgentCodeIn,wFromType, IIF(ISNULL(wLocationGrp,'') = '','mac01',wLocationGrp) AS wLocationGrp, wTableName,wTableRid, wStartDateTime,wEndDateTime,wStatus,ISNULL(wCreateDateTime,wUpdDt) AS wCreateDateTime, 
									ISNULL(wCreateBy,wUpdBy) AS wCreateBy,wUpdBy, ISNULL(wExpCategory,'') AS wExpCategory, ISNULL(wWholeDay,'N') AS wWholeDay, ISNULL(wReminder,'N') AS wReminder, wReminderDt,wCreateSrc, wUpdDt,'I' AS RecordState
									FROM #sRtn
									FOR XML RAW('Record'),ROOT('DataSet'));

			EXEC [spa].[SetProcessTripActionFlow] @sActivitiesXMLStr,0,0,'','N','','','',@sErrCode OUTPUT,@sErrMsg OUTPUT			
			IF ISNULL(@sErrMsg,'') <> ''
			BEGIN
				RAISERROR(@sErrMsg,16,1);
			END

			ALTER TABLE [dbo].[eAgentActivities] ENABLE TRIGGER ALL
			SELECT CONCAT('Sync Record Count: ',@sCount),'end',GETDATE();
			PRINT('End insert to eAgentActivies')
	

		END


		--IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	 --       COMMIT
	 --   END
	 --ROLLBACK;

	END TRY
	BEGIN CATCH
	DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)		


  --      IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
  --          ROLLBACK;
		--END

		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'ß\ÐÐÓÐError' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL 
			DROP TABLE #sRtn


END
GO
