SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetEAgentMD]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pRowID			BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eAgentMD', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    	--RowID,
		    --wRefNo,
		    --wAgentCodeIn,
		    --wDeptRid,
		    --wTeamRid,
		    --wFollowBy,
		    --wCurDateTime,
		    --wStatus,
		    --wUpdBy,
		    --wUpdDt,
		    --wAuthBy,
		    --wAuthDt,
		    --wEditCount

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEAgentMD
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
		    wRefNo varchar(30),
		    wAgentCodeIn varchar(14),
		    wDeptRid bigint,
		    wTeamRid bigint,
		    wFollowBy bigint,
		    wCurDateTime datetime2(7),
		    wStatus char(1),
		    wUpdBy bigint,
		    wUpdDt datetime2(7),
		    wAuthBy bigint,
		    wAuthDt datetime2(7),
		    wEditCount int,
			wFollowDt date,
			wIDNo varchar(50)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence   		        
				UPDATE #sDataSet_SetEAgentMD SET RowID = 0;
				SELECT @sRecCount = COUNT(1) FROM #sDataSet_SetEAgentMD;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					IF(NOT EXISTS(SELECT
						1
					FROM
						#sDataSet_SetEAgentMD tmp
					INNER JOIN
						[dbo].[eAgentMD] md
					ON tmp.wAgentCodeIn = md.wAgentCodeIn
					WHERE
						wRowNum = @sRuningIndex
					AND
						md.wStatus = 'C'))
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT			
						UPDATE 
							 tmp
						SET 
							RowID = @sRowID 
						FROM
							#sDataSet_SetEAgentMD tmp
						WHERE
							wRowNum = @sRuningIndex
					END
					SET @sRuningIndex = @sRuningIndex + 1;
				END 
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[eAgentMD](
						RowID,
						wRefNo,
						wAgentCodeIn,
						wDeptRid,
						wTeamRid,
						wFollowBy,
						wCurDateTime,
						wStatus,
						wUpdBy,
						wUpdDt,
						wAuthBy,
						wAuthDt,
						wEditCount,
						wFollowDt,
						wIDNo)
				SELECT
	            		RowID,
						(CASE WHEN ISNULL(wRefNo,'') = '' THEN CAST(RowID AS varchar(20)) + '-1' ELSE wRefNo END),
						wAgentCodeIn,
						wDeptRid,
						wTeamRid,
						wFollowBy,
						wCurDateTime,
						wStatus,
						wUpdBy,
						wUpdDt,
						wAuthBy,
						wAuthDt,
						wEditCount,
						wFollowDt,
						wIDNo
				FROM
					#sDataSet_SetEAgentMD am
				WHERE
					NOT EXISTS
				(
					SELECT
						1
					FROM
						[dbo].[eAgentMD] md WITH (HOLDLOCK)
					WHERE
						wStatus = 'C'
					AND
						md.wAgentCodeIn = am.wAgentCodeIn
				)

				UPDATE 
					am
	            SET
						wAgentCodeIn = tmp.wAgentCodeIn,
						wDeptRid = am.wDeptRid,
						wTeamRid = tmp.wTeamRid,
						wFollowBy = tmp.wFollowBy,
						wCurDateTime = tmp.wCurDateTime,
						wStatus = tmp.wStatus,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = tmp.wUpdDt,
						wAuthBy = tmp.wAuthBy,
						wAuthDt = tmp.wAuthDt,
						wEditCount = am.wEditCount + 1,
						wFollowDt = tmp.wFollowDt,
						wIDNo = tmp.wIDNo
	            FROM
	            	[dbo].[eAgentMD] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMD tmp ON am.wAgentCodeIn = tmp.wAgentCodeIn
				WHERE
					tmp.RowID = 0
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						--wRefNo = tmp.wRefNo,
						wAgentCodeIn = tmp.wAgentCodeIn,
						wDeptRid = am.wDeptRid,
						wTeamRid = tmp.wTeamRid,
						wFollowBy = tmp.wFollowBy,
						wCurDateTime = tmp.wCurDateTime,
						wStatus = tmp.wStatus,
						wUpdBy = tmp.wUpdBy,
						wUpdDt = tmp.wUpdDt,
						wAuthBy = tmp.wAuthBy,
						wAuthDt = tmp.wAuthDt,
						wEditCount = am.wEditCount + 1,
						wFollowDt = tmp.wFollowDt,
						wIDNo = tmp.wIDNo
	            FROM
	            	[dbo].[eAgentMD] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMD tmp ON am.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);

				UPDATE 
					am
				 SET
	            	    wStatus = 'D',
				    wUpdBy = tmp.wUpdBy,
				    wUpdDt = tmp.wUpdDt
				 FROM
	            	    [dbo].[eAgentMD] am
				 INNER JOIN
	            	    #sDataSet_SetEAgentMD tmp ON am.RowID = tmp.RowID;
	        END
	
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment

			SELECT @pRowID = RowID FROM #sDataSet_SetEAgentMD
	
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
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetEAgentMD') IS NOT NULL 
			DROP TABLE #sDataSet_SetEAgentMD
	END


GO
