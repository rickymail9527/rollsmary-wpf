SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/**** 部門通知清單 ****/
CREATE PROCEDURE [spa].[SetDeptNotification]
	(
	  @pXML XML,
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	
	)
AS
	BEGIN
		SET NOCOUNT ON;
		SET FMTONLY OFF;

		DECLARE
			@sThisTableName VARCHAR(50) = 'eDeptNotification', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sDeptNotRowID BIGINT = 0,
			@sNow DATETIME2,
			@sFmDeptRid INT = 0,
			@sToDeptRid INT = 0,
			@sDocHandle INT;
	        
		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );
		DECLARE	@sMappingTbl TABLE
			(
			  wFunctionCd VARCHAR(50),
			  wFmDept VARCHAR(50),
			  wFmLineGrp NVARCHAR(10),
			  wToDept VARCHAR(50),
			  wToLineGrp NVARCHAR(10)
			);

		INSERT	INTO @sMappingTbl
				( wFunctionCd, wFmDept, wFmLineGrp, wToDept, wToLineGrp )
		VALUES
				( 'REMITTANCETRAN_EXLST', 'ACCOUNT', N'', 'CAGE', N'' ),
				( 'REMITTANCETRANLST', 'CAGE', N'', 'ACCOUNT', N'' ),
				( 'REMITTANCETRAN_EXLST', 'IT', N'', 'CAGE', N'' ),
				( 'REMITTANCETRANLST', 'IT', N'', 'ACCOUNT', N'' );

		--SELECT RowID from @sReturnRowID
		--RETURN 
	   
		SET @sNow = dbo.fnUTC8Now();     

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCurrency
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			*
		INTO
			#sDataSet_SetDeptNotification
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wFunctionCd VARCHAR(50), wCompNo INT, wToCompNo VARCHAR(100), wAgentCodeIn VARCHAR(14), wRefNo VARCHAR(50), wRefRid BIGINT, wRefTable VARCHAR(50), wFmDeptRid BIGINT, wToDeptRid BIGINT, 
			wStatus CHAR(1), wData NVARCHAR(MAX), wCurDateTime DATETIME2, wUpdDt DATETIME2, wUpdBy BIGINT, wCreateBy BIGINT
	    );

	   --SELECT
		  --dbo.fnGetAllFieldNameInTable('eDeptNotification', '', 'Y', 'N', 'N', 'tmp');
	    
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF @pActionType = 'I'
				BEGIN

					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sDeptNotRowID OUTPUT;

					UPDATE
						sds
					SET	
						sds.RowID = @sDeptNotRowID
					FROM
						#sDataSet_SetDeptNotification AS sds;

					SELECT
						@sFmDeptRid = md.RowID,
						@sToDeptRid = md2.RowID
					FROM
						dbo.mUsr AS mu
						INNER JOIN dbo.mDepartment AS md
						ON mu.wDept = md.wCode
						   AND md.wUserLineGrp = mu.wLineGrp
						INNER JOIN @sMappingTbl AS smt
						ON md.wCode = smt.wFmDept
						INNER JOIN dbo.mDepartment AS md2
						ON md2.wCode = smt.wToDept
						   AND md2.wUserLineGrp = mu.wLineGrp
						INNER JOIN #sDataSet_SetDeptNotification AS sds
						ON mu.RowID = sds.wUpdBy
						   AND sds.wFunctionCd = smt.wFunctionCd
					WHERE
						md.wActive = 'A'
						AND md2.wActive = 'A';

				-- Return when no Dept can be matched
					IF ( @sFmDeptRid = 0
						 OR @sToDeptRid = 0 )
						BEGIN
							SET @pErrCode = 0;

							DECLARE
								@sPdName VARCHAR(100),
								@sErrMsg NVARCHAR(MAX);

							SET @sErrMsg = CAST(@pXML AS NVARCHAR(MAX));
	        
							SELECT
								@sPdName = OBJECT_NAME(@@PROCID);

							EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sPdName, @sErrMsg, '', '';

							RETURN;
						END;
				
				-- MAIN Logic here, example here is inserting dataset to mCurrency
					INSERT	INTO dbo.eDeptNotification
							( RowID,
							  wFunctionCd,
							  wCompNo,
                              wToCompNo,
							  wAgentCodeIn,
							  wRefNo,
							  wRefRid,
							  wRefTable,
							  wFmDeptRid,
							  wToDeptRid,
							  wStatus,
							  wData,
							  wCurDateTime,
							  wUpdDt,
							  wUpdBy,
							  wCreateBy )
							SELECT
								RowID,
								wFunctionCd,
								wCompNo,
                                ISNULL(wToCompNo, ''),
								wAgentCodeIn,
								wRefNo,
								wRefRid,
								wRefTable,
								wFmDeptRid = @sFmDeptRid,
								wToDeptRid = @sToDeptRid,
								wStatus,
								wData,
								wCurDateTime = @sNow,
								wUpdDt = @sNow,
								wUpdBy,
								wCreateBy
							FROM
								#sDataSet_SetDeptNotification;
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN

						UPDATE
							edn
						SET	
							wStatus = tmp.wStatus, -- 'O' > 'C'
							wUpdDt = @sNow,
							wUpdBy = tmp.wUpdBy
						FROM
							[dbo].eDeptNotification AS edn
							INNER JOIN #sDataSet_SetDeptNotification tmp
							ON edn.RowID = tmp.RowID
						WHERE edn.wStatus = 'O';
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN
							SET @pErrCode = 1;
							RAISERROR ('Deleted operation is not allowed', 16, 1);
						END;
	
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

		  -- Return Result set
			SELECT
				--sdssdn.wRowNum,
				sdssdn.RowID,
				sdssdn.wFunctionCd,
				sdssdn.wCompNo,
                sdssdn.wToCompNo,
				sdssdn.wAgentCodeIn,
				sdssdn.wRefNo,
				sdssdn.wRefRid,
				sdssdn.wRefTable,
				sdssdn.wFmDeptRid,
				sdssdn.wToDeptRid,
				sdssdn.wStatus,
				sdssdn.wData,
				sdssdn.wCurDateTime,
				sdssdn.wUpdDt,
				sdssdn.wUpdBy,
				sdssdn.wCreateBy
			FROM
				#sDataSet_SetDeptNotification AS sdssdn;
			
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
			
		  --IF ISNULL(@pErrCode, 0) = 0
			 --BEGIN
				--SET @pErrCode = 999;
			 --END;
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
