SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****49- mRole ****/
	 CREATE PROCEDURE [spa].[SetRole]
	(
	 --2019-12-12,OP#35774,權限加停用,加wStatus字段
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mRole', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
			@sCloneRoleRid			BIGINT = 0,
	        @sDocHandle				INT

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  mRole
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wRoleCd varchar(15),wTitle nvarchar(50),
	                    wLineGrp nvarchar(10),wCrtBy bigint,wCrtDt datetime,wUpdBy bigint,wUpdDt datetime,wCheckActionMode char(1),
						wCloneRoleRid bigint,wStatus CHAR(1)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            -- Check RoleCd Existence ----------------------------
            IF @pActionType = 'I' BEGIN
            	IF EXISTS(SELECT 1 FROM #sDataSet d INNER JOIN mRole r ON d.wRoleCd = r.wRoleCd AND d.wLineGrp = r.wLineGrp) BEGIN
					SET @pErrCode = 1;
					SET @pErrMsg = N'權限編號已存在, 請檢查再重新輸入';
					RAISERROR (@pErrMsg, 16, 1);
            	END
            END
			ELSE BEGIN
			   IF EXISTS(SELECT 1 FROM #sDataSet d INNER JOIN mUsr u ON d.wRoleCd = u.wRoleCd AND u.wStatus = 'ACTIVE' AND (@pActionType = 'D' OR d.wStatus = 'T')) BEGIN
			      SET @pErrCode = 1;
				  SET @pErrMsg = N'權限仍然有用戶使用, 不能刪除或停用';
				  RAISERROR (@pErrMsg, 16, 1);
			   END
			END
            ------------------------------------------------------

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				-- MAIN Logic here, example here is inserting dataset to mRole
				INSERT INTO 
					[dbo].[mRole](RowID,wCompNo,wCageCodeIn,wRoleCd,wTitle,
	                    wLineGrp,wCrtBy,wCrtDt,wUpdBy,wUpdDt,wCheckActionMode,wStatus)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mRole','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wRoleCd,wTitle,
	                    wLineGrp,wCrtBy,wCrtDt,wUpdBy,wUpdDt,wCheckActionMode,wStatus
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mRole','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wRoleCd = tmp.wRoleCd,wTitle = tmp.wTitle,wLineGrp = tmp.wLineGrp,
	                    wCrtBy = tmp.wCrtBy,wCrtDt = tmp.wCrtDt,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wCheckActionMode=tmp.wCheckActionMode,
						wStatus = tmp.wStatus
	            FROM
	            	[dbo].[mRole] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
			    DELETE [dbo].[mRoleProg] WHERE wRoleCd IN (SELECT wRoleCd FROM #sDataSet);
	        	DELETE [dbo].[mRole] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			--Clone
			SET @sRuningIndex = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @sRowID = RowID, @sCloneRoleRid = wCloneRoleRid FROM #sDataSet WHERE wRowNum = @sRuningIndex;
				IF ISNULL(@sCloneRoleRid,0) > 0
				BEGIN
					SELECT @sRecCount = COUNT(*) FROM mRoleFunction WHERE wRoleRid = @sRowID AND wStatus = 'A';
					IF @sRecCount = 0
					BEGIN
						INSERT INTO [dbo].[mRoleFunction](wRoleRid, wCompNo
									   ,wCageCodeIn, wRoleCd
									   ,wFunctionCd,wActionType,wStatus,wCrtBy
									   ,wCrtDt,wUpdBy,wUpdDt)
							SELECT r.RowID, r.wCompNo
								   ,r.wCageCodeIn, r.wRoleCd
								   ,rf.wFunctionCd,rf.wActionType,rf.wStatus,r.wCrtBy
								   ,r.wCrtDt,r.wUpdBy,r.wUpdDt
								FROM [dbo].[mRoleFunction] AS rf LEFT OUTER JOIN
									#sDataSet AS r ON r.wRowNum = @sRuningIndex
								WHERE wRoleRid = @sCloneRoleRid ;
					END
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END

			-- Return RowID affected
			SELECT TOP 1 @pReturnRID = RowID
				FROM #sDataSet;

			SELECT
	        	RowID = RowID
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
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH

	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
