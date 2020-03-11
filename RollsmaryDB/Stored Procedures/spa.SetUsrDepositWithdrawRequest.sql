SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/**** eUsrDepositWithdrawRequest ****/
CREATE PROCEDURE [spa].[SetUsrDepositWithdrawRequest]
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
		DECLARE
			@sThisTableName VARCHAR(50) = 'eUsrDepositWithdrawRequest', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT;
	        
		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  eUsrDepositWithdrawRequest
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			*
		INTO
			#sUsrDepoWithReq_DataSet
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wCounter VARCHAR(2), wTranType VARCHAR(2), wUsrRid BIGINT, wRefNo VARCHAR(200), wOrgDate DATETIME2, wAmount NUMERIC, wCurrCode VARCHAR(3), wFxRate NUMERIC, 
            wRemark NVARCHAR(1500), wStatus CHAR(1), wIsVoid CHAR(1), wCurDateTime DATETIME2, wUpdBy BIGINT, wUpdDt DATETIME2
	    );
	    
        --SELECT dbo.fnGetAllFieldNameInTable('eUsrDepositWithdrawRequest','','Y','N','N','')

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
				-- Set RowID by Sequence
					UPDATE
						#sUsrDepoWithReq_DataSet
					SET	
						RowID = 0;
					SELECT
						@sRecCount = COUNT(*)
					FROM
						#sUsrDepoWithReq_DataSet;
					WHILE @sRuningIndex <= @sRecCount
						BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
							UPDATE
								#sUsrDepoWithReq_DataSet
							SET	
								RowID = @sRowID
							WHERE
								wRowNum = @sRuningIndex;
							SET @sRuningIndex = @sRuningIndex + 1;
						END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eUsrDepositWithdrawRequest
					INSERT	INTO dbo.eUsrDepositWithdrawRequest
							( RowID,
							  wCompNo,
							  wCageCodeIn,
							  wCounter,
							  wTranType,
							  wUsrRid,
							  wRefNo,
							  wOrgDate,
							  wAmount,
							  wCurrCode,
							  wFxRate,
							  wRemark,
							  wStatus,
							  wIsVoid,
							  wCurDateTime,
							  wUpdBy,
							  wUpdDt )
							SELECT
								sudwrds.RowID,
								sudwrds.wCompNo,
								sudwrds.wCageCodeIn,
								sudwrds.wCounter,
								sudwrds.wTranType,
								sudwrds.wUsrRid,
								sudwrds.wRefNo,
								sudwrds.wOrgDate,
								sudwrds.wAmount,
								sudwrds.wCurrCode,
								sudwrds.wFxRate,
								sudwrds.wRemark,
								sudwrds.wStatus,
								sudwrds.wIsVoid,
								sudwrds.wCurDateTime,
								sudwrds.wUpdBy,
								sudwrds.wUpdDt
							FROM
								#sUsrDepoWithReq_DataSet AS sudwrds;
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE
							dp
						SET	-- Can use dbo.fnGetAllFieldNameInTable('eUsrDepositWithdrawRequest','','N','N','Y','tmp') to get below string
							dp.wCompNo = tmp.wCompNo,
							dp.wCageCodeIn = tmp.wCageCodeIn,
							dp.wCounter = tmp.wCounter,
							dp.wTranType = tmp.wTranType,
							dp.wUsrRid = tmp.wUsrRid,
							dp.wAmount = tmp.wAmount,
							dp.wCurrCode = tmp.wCurrCode,
							dp.wFxRate = tmp.wFxRate,
							dp.wRemark = tmp.wRemark,
							dp.wIsVoid = tmp.wIsVoid,
							dp.wCurDateTime = tmp.wCurDateTime,
							dp.wUpdBy = tmp.wUpdBy,
							dp.wUpdDt = tmp.wUpdDt,
                            dp.wOrgDate = tmp.wOrgDate,
                            dp.wStatus = tmp.wStatus,
                            dp.wRefNo = tmp.wRefNo
						FROM
							dbo.eUsrDepositWithdrawRequest dp
							INNER JOIN #sUsrDepoWithReq_DataSet tmp
							ON dp.RowID = tmp.RowID;
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN
							UPDATE
								dp
							SET	-- Can use dbo.fnGetAllFieldNameInTable('eUsrDepositWithdrawRequest','','N','N','Y','tmp') to get below string
								dp.wIsVoid = 'Y'
							FROM
								dbo.eUsrDepositWithdrawRequest dp
								INNER JOIN #sUsrDepoWithReq_DataSet tmp
								ON dp.RowID = tmp.RowID;
						END;
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sUsrDepoWithReq_DataSet
	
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
	
		EXEC sys.sp_xml_removedocument @sDocHandle;
	END;
GO
