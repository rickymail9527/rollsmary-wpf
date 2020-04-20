SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****128- eSpecialSMS ****/
CREATE PROCEDURE [spa].[SetSpecialSMS] (
	 @pXML XML,
	 @pMainCompNo INT,
	 @pNonceToken VARCHAR(64),
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;

		-- for dbml
		--DECLARE	@sRtn TABLE (
		--	 RowID BIGINT,
		--	 wDate DATE,
		--	 wSMSType VARCHAR(50),
		--	 wSMSGrp VARCHAR(50),
		--	 wUserType VARCHAR(10),
		--	 wAgentCodeIn VARCHAR(14),
		--	 wMessage NVARCHAR(4000),
		--	 wSendDateTime DATETIME2(7),
		--	 wStatus CHAR(1),
		--	 wUpdBy BIGINT,
		--	 wUpdDt DATETIME2(7),
		--	 RecordState VARCHAR(1)
		--	);
		--SELECT
		--	*
		--FROM
		--	@sRtn AS sr;
		--RETURN;

		DECLARE
			@sThisTableName VARCHAR(50) = 'eSpecialSMS', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT;

		DECLARE
			@sLoopStart INT = 1,
			@sUpdDt DATETIME2 = dbo.fnUTC8Now();
	        
		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );
	        
		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  eIOUWarn
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			*
		INTO
			#sDataSet_SetSpecialSMS
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wDate DATE,wSMSType VARCHAR(50),wSMSGrp VARCHAR(50),wUserType VARCHAR(10), wAgentCodeIn VARCHAR(14),
	        wMessage NVARCHAR(4000),wSendDateTime DATETIME2(7),wStatus CHAR(1),wUpdBy BIGINT,wUpdDt DATETIME2(7),RecordState VARCHAR(1)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
			SET @sLoopStart = 1;
			WHILE ( @sLoopStart <= (
									 SELECT
										COUNT(*)
									 FROM
										#sDataSet_SetSpecialSMS
								   ) )
				BEGIN

					IF ((SELECT COUNT(*) FROM
								[dbo].[eSpecialSMS] ct
								INNER JOIN #sDataSet_SetSpecialSMS tmp ON tmp.wRowNum = @sLoopStart
							WHERE
								ct.wDate = tmp.wDate
								AND ct.wSMSGrp = tmp.wSMSGrp
								AND ct.wSMSType = tmp.wSMSType
								AND ct.wStatus = 'S') > 0)
						BEGIN
						    SET @pErrMsg = N'SMS已發送，不能再生成/修改';
							RAISERROR(@pErrMsg, 16, 1);
						END

					IF (
						 SELECT
							RecordState
						 FROM
							#sDataSet_SetSpecialSMS
						 WHERE
							wRowNum = @sLoopStart
					   ) = 'I'
						BEGIN
					
							EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;					
				
							UPDATE
								ct
							SET	
								ct.wStatus = 'T'
							FROM
								[dbo].[eSpecialSMS] ct
								INNER JOIN #sDataSet_SetSpecialSMS tmp ON tmp.wRowNum = @sLoopStart
							WHERE
								ct.wDate = tmp.wDate
								AND ct.wSMSGrp = tmp.wSMSGrp
								AND ct.wSMSType = tmp.wSMSType;

							INSERT	INTO [dbo].[eSpecialSMS]
									( RowID,
									  wDate,
									  wSMSType,
									  wSMSGrp,
									  wUserType,
									  wAgentCodeIn,
									  wMessage,
									  wSendDateTime,
									  wStatus,
									  wUpdBy,
									  wUpdDt,
									  wCurrDateTime )
							SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUWarn','','N','N','N','') to get below string
								@sRowID,
								wDate,
								wSMSType,
								wSMSGrp,
								wUserType,
								wAgentCodeIn,
								wMessage,
								wSendDateTime,
								wStatus,
								wUpdBy,
								wUpdDt,
								@sUpdDt
							FROM
								#sDataSet_SetSpecialSMS
							WHERE
								wRowNum = @sLoopStart;

							UPDATE
								ds
							SET	
								RowID = @sRowID
							FROM
								#sDataSet_SetSpecialSMS ds
							WHERE
								wRowNum = @sLoopStart;

						END;
					ELSE
						IF (
							 SELECT
								RecordState
							 FROM
								#sDataSet_SetSpecialSMS
							 WHERE
								wRowNum = @sLoopStart
						   ) = 'U'
							BEGIN

       				
								UPDATE
									ct
								SET	-- Can use dbo.fnGetAllFieldNameInTable('eIOUWarn','','N','N','Y','tmp') to get below string
									wDate = tmp.wDate,
									wSMSType = tmp.wSMSType,
									wSMSGrp = tmp.wSMSGrp,
									wUserType = tmp.wUserType,
									wAgentCodeIn = tmp.wAgentCodeIn,
									wMessage = tmp.wMessage,
									wSendDateTime = tmp.wSendDateTime,
									wStatus = tmp.wStatus,
									wUpdBy = tmp.wUpdBy,
									wUpdDt = @sUpdDt
								FROM
									[dbo].[eSpecialSMS] ct
									INNER JOIN #sDataSet_SetSpecialSMS tmp ON tmp.wRowNum = @sLoopStart
																AND ct.RowID = tmp.RowID
								WHERE
									ct.wMessage <> tmp.wMessage
									OR ct.wStatus <> tmp.wStatus
									OR ct.wSendDateTime <> tmp.wSendDateTime;
						-- OR 
						--ct.wNeedNotSend <> tmp.wNeedNotSend


							END;
					--ELSE IF (SELECT RecordState FROM #sDataSet_SetSpecialSMS where wRowNum = @sLoopStart) = 'D' BEGIN

					--	--Delete mean update wExpireDate to now

					--	DELETE ct
					--	FROM 							
	    --        			[dbo].[eSpecialSMS] ct 
					--	INNER JOIN
	    --        			#sDataSet_SetSpecialSMS tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID

					--END

					SET @sLoopStart = @sLoopStart + 1;
	
				END;
	        
			-- Return RowID affected
				SELECT
					RowID = RowID
				FROM
					#sDataSet_SetSpecialSMS

			--SELECT
			--	sds.RowID,
			--	sds.wDate,
			--	sds.wSMSType,
			--	sds.wSMSGrp,
			--	sds.wUserType,
			--	sds.wAgentCodeIn,
			--	sds.wMessage,
			--	sds.wSendDateTime,
			--	sds.wStatus,
			--	sds.wUpdBy,
			--	sds.wUpdDt,
			--	sds.RecordState
			--FROM
			--	#sDataSet_SetSpecialSMS AS sds;
	
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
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
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
	
		EXEC sp_xml_removedocument @sDocHandle;
	END;


GO
