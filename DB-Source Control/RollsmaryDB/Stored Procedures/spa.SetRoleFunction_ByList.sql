SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRoleFunction_ByList]
	@pXML		    XML,
	@pCompNo		int,
	@pCageCodeIn	varchar(14),
	@pRoleCd		varchar(15),
	@pRoleRid		bigint,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mRoleFunction', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
			@sCnt					INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sDtCur					DATETIME ,
	        @sDocHandle				INT;
	    
		--xml var
		DECLARE 
			@sFunctionCd			VARCHAR(40),
			@sRoleRid				BIGINT,
			@sActionType			VARCHAR(15),
			@sRoleStatus			CHAR(1);
			
							    
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    SET @sDtCur = GETDATE();
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mRoleFunction
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wRoleRid), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wRoleRid bigint,wCompNo int,wCageCodeIn varchar(14),wRoleCd varchar(15),wFunctionCd varchar(40),wActionType varchar(15),
			wRoleStatus char(1),
	                    wCrtBy bigint,wCrtDt datetime2(7),wUpdBy bigint,wUpdDt datetime2(7)
	    )
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		--select * From #sDataSet where wFunctionCd = 'AGENTROVELST';
		    -- Try to make the transaction scope as small as possible to reduce locking
		    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	         ROLLBACK;
				-- Set RowID by Sequence

				-- MAIN Logic here, example here is inserting dataset to mRoleFunction
				--UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet 
				WHILE @sRuningIndex <= @sRecCount BEGIN
					SELECT @sRoleRid = wRoleRid,@sFunctionCd = wFunctionCd, @sActionType = wActionType, @sRoleStatus = wRoleStatus FROM #sDataSet WHERE wRowNum = @sRuningIndex;
					IF ISNULL(@pRoleRid,-1) >  0
					BEGIN
						SET @sRoleRid = @pRoleRid;
					END
										
					SELECT @sCnt =  COUNT(*) FROM [dbo].[mRoleFunction] WHERE wRoleRid = @sRoleRid AND wFunctionCd = @sFunctionCd AND wActionType = @sActionType;
					
					--Insert
					IF @sCnt = 0
					BEGIN
						IF ISNULL(@pRoleRid,-1) >  0
						BEGIN
							INSERT INTO 
								[dbo].[mRoleFunction](wRoleRid,wCompNo,wCageCodeIn,wRoleCd,wFunctionCd,wActionType,wStatus,
									wCrtBy,wCrtDt,wUpdBy,wUpdDt)
							SELECT
	            				-- Can use dbo.fnGetAllFieldNameInTable('mRoleFunction','','N','N','N','') to get below string
								@pRoleRid, @pCompNo, @pCageCodeIn, @pRoleCd,wFunctionCd,wActionType,wRoleStatus,
									wCrtBy,GETDATE(),wUpdBy,wUpdDt
							FROM
								#sDataSet WHERE wRowNum = @sRuningIndex;
						END
						ELSE
						BEGIN
							INSERT INTO 
								[dbo].[mRoleFunction](wRoleRid,wCompNo,wCageCodeIn,wRoleCd,wFunctionCd,wActionType,wStatus,
									wCrtBy,wCrtDt,wUpdBy,wUpdDt)
							SELECT
								wRoleRid, wCompNo, wCageCodeIn, wRoleCd,wFunctionCd,wActionType,wRoleStatus,
									wCrtBy,GETDATE(),wUpdBy,wUpdDt
							FROM
								#sDataSet WHERE wRowNum = @sRuningIndex;
						END
					END
					ELSE
					BEGIN
					--Update
						IF ISNULL(@pRoleRid,-1) >  0
						BEGIN
							UPDATE 
								u
							SET
	            			  wStatus = tmp.wRoleStatus,wCrtBy = tmp.wCrtBy,
									wCrtDt = tmp.wCrtDt,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt
							FROM
	            				[dbo].[mRoleFunction] u 
							INNER JOIN
	            				#sDataSet tmp ON u.wRoleRid = @pRoleRid AND u.wFunctionCd = tmp.wFunctionCd  AND u.wActionType = tmp.wActionType
							WHERE tmp.wRowNum = @sRuningIndex AND u.wStatus <> @sRoleStatus;
						END
						ELSE
						BEGIN
							UPDATE 
								u
							SET
	            			  wStatus = tmp.wRoleStatus,wCrtBy = tmp.wCrtBy,
									wCrtDt = tmp.wCrtDt,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt
							FROM
	            				[dbo].[mRoleFunction] u 
							INNER JOIN
	            				#sDataSet tmp ON u.wRoleRid = tmp.wRoleRid AND u.wFunctionCd = tmp.wFunctionCd  AND u.wActionType = tmp.wActionType
							WHERE tmp.wRowNum = @sRuningIndex AND u.wStatus <> tmp.wRoleStatus;
						END
					END
					SET @sRuningIndex = @sRuningIndex + 1;
				END  
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				SELECT * FROM #sDataSet;
		
	        --delete
	        	--DELETE [dbo].[mRoleFunction] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	       
	
			-- Return RowID affected
			SELECT
	        	RowID = @pRoleRid
	        FROM
	        	#sDataSet
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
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
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
