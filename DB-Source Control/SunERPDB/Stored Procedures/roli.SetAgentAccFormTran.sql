SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetAgentAccFormTran]
	@pXML			XML,
	@pActionType	CHAR(1),
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'AgentAccFormTran', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	CREATE TABLE #sSetAgentAccFormTran 
	(
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		CompNo INT,
		SeqNo INT,
		CrtTimestamp DATETIME2(7),
		CrtBy BIGINT,
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		FormNumber VARCHAR(20),
		AgentType VARCHAR(10),
		AgentCodeOld NVARCHAR(20),
		AgentCodeIn VARCHAR(14),
		RecStatus CHAR(1),
		AgentXML NVARCHAR(MAX),
		UsrSMSTelXML NVARCHAR(MAX),
		UsrSMSGroupSetXML NVARCHAR(MAX),
		AuthAccessXML NVARCHAR(MAX),
		SunAppsPermissionXML NVARCHAR(MAX), -- added on 26/11/2019 
		TermsVer INT, -- added on 19/07/2019
		UsrSMSLog nvarchar(2000) -- added on 15/07/2021 OP#44509

	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


INSERT INTO #sSetAgentAccFormTran
(
    RowID,
    CompNo,
    SeqNo,
    CrtTimestamp,
    CrtBy,
    UpdBy,
    UpdDT,
    FormNumber,
    AgentType,
    AgentCodeOld,
	AgentCodeIn,
    RecStatus,
    AgentXML,
    UsrSMSTelXML,
    UsrSMSGroupSetXML,
    AuthAccessXML,
	SunAppsPermissionXML,
	TermsVer, -- added on 19/07/2019
	UsrSMSLog  -- added on 15/07/2021 OP#44509
)
SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
       CompNo = T.tmp.value('@CompNo', 'INT'),
       SeqNo = T.tmp.value('@SeqNo', 'INT'),
       CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
       CrtBy = T.tmp.value('@CrtBy', 'BIGINT'),
       UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
       UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
       FormNumber = T.tmp.value('@FormNumber', 'VARCHAR(20)'),
       AgentType = T.tmp.value('@AgentType', 'VARCHAR(10)'),
       AgentCodeOld = T.tmp.value('@AgentCodeOld', 'NVARCHAR(20)'),
	   AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
       RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
       AgentXML = T.tmp.value('@AgentXML', 'NVARCHAR(MAX)'),
       UsrSMSTelXML = T.tmp.value('@UsrSMSTelXML', 'NVARCHAR(MAX)'),
       UsrSMSGroupSetXML = T.tmp.value('@UsrSMSGroupSetXML', 'NVARCHAR(MAX)'),
       AuthAccessXML = T.tmp.value('@AuthAccessXML', 'NVARCHAR(MAX)'),
	   SunAppsPermissionXML = T.tmp.value('@SunAppsPermissionXML', 'NVARCHAR(MAX)'),
	   TermsVer = T.tmp.value('@TermsVer', 'INT'), -- added on 19/07/2019
	   UsrSMSLog = T.tmp.value('@UsrSMSLog', 'NVARCHAR(MAX)')  -- added on 15/07/2021 OP#44509
	   
FROM @pXML.nodes('/DataSet/Record') T(tmp)
WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sSetAgentAccFormTran))
			BEGIN

				IF @pActionType = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.AgentAccFormTran
					(
					    RowID,
					    CompNo,
					    SeqNo,
					    CrtTimestamp,
					    CrtBy,
					    UpdBy,
					    UpdDT,
					    FormNumber,
					    AgentType,
					    AgentCodeOld,
						AgentCodeIn,
					    RecStatus,
					    AgentXML,
					    UsrSMSTelXML,
					    UsrSMSGroupSetXML,
					    AuthAccessXML,
						SunAppsPermissionXML, -- added on 26/11/2019
						TermsVer, -- added on 19/07/2019
						UsrSMSLog  -- added on 15/07/2021 OP#44509
					)
			        SELECT 
                           @sRowID,
                           CompNo,
                           SeqNo,
                           CrtTimestamp,
                           CrtBy,
                           UpdBy,
                           UpdDT,
                           FormNumber,
                           AgentType,
                           AgentCodeOld,
						   AgentCodeIn,
                           RecStatus,
                           AgentXML,
                           UsrSMSTelXML,
                           UsrSMSGroupSetXML,
                           AuthAccessXML,
						   SunAppsPermissionXML, -- added on 26/11/2019
						   TermsVer, -- added on 19/07/2019
						   UsrSMSLog  -- added on 15/07/2021 OP#44509
					FROM
						#sSetAgentAccFormTran 
					WHERE 
						wRowNum = @sLoopStart

						UPDATE #sSetAgentAccFormTran SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF @pActionType = 'U' BEGIN						

					UPDATE 
						aaft
					SET SeqNo = tmp.SeqNo,
						UpdBy = tmp.UpdBy,
                        UpdDT = @sUpdDt,
						FormNumber = tmp.FormNumber,						
						AgentType = tmp.AgentType,
						AgentCodeOld = tmp.AgentCodeOld,
						AgentCodeIn  = tmp.AgentCodeIn,
						RecStatus = tmp.RecStatus,
						AgentXML = tmp.AgentXML,
						UsrSMSTelXML = tmp.UsrSMSTelXML,
						UsrSMSGroupSetXML = tmp.UsrSMSGroupSetXML,
						AuthAccessXML = tmp.AuthAccessXML,
						SunAppsPermissionXML = tmp.SunAppsPermissionXML, -- added on 26/11/2019
						TermsVer = tmp.TermsVer, -- added on 19/07/2019
						UsrSMSLog = tmp.UsrSMSLog -- added on 15/07/2021 OP#44509
					FROM dbo.AgentAccFormTran aaft
					INNER JOIN #sSetAgentAccFormTran tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = aaft.RowID

				END
				ELSE IF @pActionType = 'D' BEGIN
											
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END
	


	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		----------------------
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sSetAgentAccFormTran') IS NOT NULL
        DROP TABLE #sSetAgentAccFormTran;		   

END













GO
