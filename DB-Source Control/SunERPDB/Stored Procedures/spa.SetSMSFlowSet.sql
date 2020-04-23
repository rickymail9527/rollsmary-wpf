SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetSMSFlowSet]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
		@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'SMSFlowSet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
		DECLARE @vDataSetSMSFlowSet TABLE
        (
			wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT,
			SMSType VARCHAR(50),
			TemplateType VARCHAR(50),
			FlowType VARCHAR(10),
			RecStatus CHAR(1),
			FollowTeamStatus CHAR(1),
			FollowUsrStatus CHAR(1),
			LineGrp NVARCHAR(10),
			DeptCode VARCHAR(30),
			RecipientType INT,
			FollowIsMain CHAR(1),
			Sender VARCHAR(50),
			RecordState VARCHAR(1)
		)
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, 
			   @pErrMsg = '';

		INSERT INTO @vDataSetSMSFlowSet
		(
		    RowID,
			SMSType,
		    TemplateType,
		    FlowType,
		    RecStatus,
		    FollowTeamStatus,
		    FollowUsrStatus,
		    LineGrp,
		    DeptCode,
		    RecipientType,
			FollowIsMain,
			Sender,
			RecordState
		)
		SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
			SMSType = T.tmp.value('@SMSType', 'VARCHAR(50)'),
		    TemplateType = T.tmp.value('@TemplateType', 'VARCHAR(50)'),
		    FlowType = T.tmp.value('@FlowType', 'VARCHAR(10)'),
		    RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
		    FollowTeamStatus = T.tmp.value('@FollowTeamStatus', 'CHAR(1)'),
		    FollowUsrStatus = T.tmp.value('@FollowUsrStatus', 'CHAR(1)'),
		    LineGrp = T.tmp.value('@LineGrp', 'NVARCHAR(10)'),
		    DeptCode = T.tmp.value('@DeptCode', 'VARCHAR(30)'),
		    RecipientType = T.tmp.value('@RecipientType', 'INT'),
			FollowIsMain = T.tmp.value('@FollowIsMain', 'CHAR(1)'),
			Sender = T.tmp.value('@Sender', 'VARCHAR(50)'),
			RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
		FROM @pXML.nodes('/DataSet/Record') T(tmp)
		WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
		BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSetSMSFlowSet))
				BEGIN

					IF (SELECT RecordState FROM @vDataSetSMSFlowSet WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						INSERT INTO dbo.SMSFlowSet
						(
						    RowID,
							SMSType,
						    TemplateType,
						    FlowType,
						    RecStatus,
						    FollowTeamStatus,
						    FollowUsrStatus,
						    LineGrp,
						    DeptCode,
						    RecipientType,
							FollowIsMain,
							Sender
						)
						SELECT @sRowID,
							SMSType,
							TemplateType,
						    FlowType,
						    RecStatus,
						    FollowTeamStatus,
						    FollowUsrStatus,
						    LineGrp,
						    DeptCode,
						    RecipientType,
							FollowIsMain,
							Sender
						FROM @vDataSetSMSFlowSet
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM @vDataSetSMSFlowSet where wRowNum = @sLoopStart) = 'U' BEGIN

						UPDATE 
							sfs
						SET
							SMSType = tmp.SMSType,
							TemplateType = tmp.TemplateType,
						    FlowType = tmp.FlowType,
						    RecStatus = tmp.RecStatus,
						    FollowTeamStatus = tmp.FollowTeamStatus,
						    FollowUsrStatus = tmp.LineGrp,
						    LineGrp = tmp.LineGrp,
						    DeptCode = tmp.DeptCode,
						    RecipientType = tmp.RecipientType,
							FollowIsMain = tmp.FollowIsMain,
							Sender = tmp.Sender
						FROM
	            			dbo.SMSFlowSet AS sfs
						INNER JOIN
	            			@vDataSetSMSFlowSet tmp ON tmp.wRowNum = @sLoopStart AND sfs.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM @vDataSetSMSFlowSet where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						DELETE sfs
						FROM 							
	            			dbo.SMSFlowSet sfs
						INNER JOIN
	            			@vDataSetSMSFlowSet tmp ON tmp.wRowNum = @sLoopStart AND tmp.RowID = tmp.RowID

					END

					Set @sLoopStart = @sLoopStart + 1
	
				END


			---- Return RowID affected
			--IF (@pRtnTable = 'Y')
			--BEGIN
			--	SELECT
	  --      		RowID = RowID
			--	FROM
	  --      		#sDataSet_SetUsrSMSTel
			--END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
	        	COMMIT;
	        END;
			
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
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			PRINT @sErrorNum
			PRINT @sCatchErrorMessage

	        IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
						       
        -- Write Log
                  EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;
	END





GO
