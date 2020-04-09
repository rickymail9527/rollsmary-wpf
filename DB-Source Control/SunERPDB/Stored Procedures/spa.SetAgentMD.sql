SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentMD]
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
	    @sThisTableName			VARCHAR(50) = 'AgentMD', -- For RowID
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

	SELECT
	    RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetAgentMD
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,
		RefNo varchar(30),
		AgentCodeIn varchar(14),
		DeptRid bigint,
		TeamRid bigint,
		FollowBy bigint,
		CurDateTime datetime2(7),
		RecStatus char(1),
		UpdBy bigint,
		UpdDt datetime2(7),
		AuthBy bigint,
		AuthDt datetime2(7),
		EditCount int,
		FollowDt date,
		IDNo varchar(50)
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
			UPDATE #sDataSet_SetAgentMD SET RowID = 0;
			SELECT @sRecCount = COUNT(1) FROM #sDataSet_SetAgentMD;
			SET @sRuningIndex = 1 ;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				IF(NOT EXISTS(SELECT
					1
				FROM
					#sDataSet_SetAgentMD tmp
				INNER JOIN
					[dbo].[AgentMD] md
				ON tmp.AgentCodeIn = md.AgentCodeIn
				WHERE
					RowNum = @sRuningIndex
				AND
					md.RecStatus = 'C'))
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT			
					UPDATE 
							tmp
					SET 
						RowID = @sRowID 
					FROM
						#sDataSet_SetAgentMD tmp
					WHERE
						RowNum = @sRuningIndex
				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END 
			-- MAIN Logic here, example here is inserting dataset to mCurrency
			INSERT INTO 
				[dbo].[AgentMD](
					RowID,
					RefNo,
					AgentCodeIn,
					DeptRid,
					TeamRid,
					FollowBy,
					CurDateTime,
					RecStatus,
					UpdBy,
					UpdDt,
					AuthBy,
					AuthDt,
					EditCount,
					FollowDt,
					IDNo)
			SELECT
	            	RowID,
					(CASE WHEN ISNULL(RefNo,'') = '' THEN CAST(RowID AS varchar(20)) + '-1' ELSE RefNo END),
					AgentCodeIn,
					DeptRid,
					TeamRid,
					FollowBy,
					CurDateTime,
					RecStatus,
					UpdBy,
					UpdDt,
					AuthBy,
					AuthDt,
					EditCount,
					FollowDt,
					IDNo
			FROM
				#sDataSet_SetAgentMD am
			WHERE
				NOT EXISTS
			(
				SELECT
					1
				FROM
					[dbo].[AgentMD] md WITH (HOLDLOCK)
				WHERE
					RecStatus = 'C'
				AND
					md.AgentCodeIn = am.AgentCodeIn
			)

			UPDATE 
				am
	        SET
					AgentCodeIn = tmp.AgentCodeIn,
					DeptRid = am.DeptRid,
					TeamRid = tmp.TeamRid,
					FollowBy = tmp.FollowBy,
					CurDateTime = tmp.CurDateTime,
					RecStatus = tmp.RecStatus,
					UpdBy = tmp.UpdBy,
					UpdDt = tmp.UpdDt,
					AuthBy = tmp.AuthBy,
					AuthDt = tmp.AuthDt,
					EditCount = am.EditCount + 1,
					FollowDt = tmp.FollowDt,
					IDNo = tmp.IDNo
	        FROM
	            [dbo].[AgentMD] am
	        INNER JOIN
	            #sDataSet_SetAgentMD tmp ON am.AgentCodeIn = tmp.AgentCodeIn
			WHERE
				tmp.RowID = 0
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
			UPDATE 
				am
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
					--wRefNo = tmp.RefNo,
					AgentCodeIn = tmp.AgentCodeIn,
					DeptRid = am.DeptRid,
					TeamRid = tmp.TeamRid,
					FollowBy = tmp.FollowBy,
					CurDateTime = tmp.CurDateTime,
					RecStatus = tmp.RecStatus,
					UpdBy = tmp.UpdBy,
					UpdDt = tmp.UpdDt,
					AuthBy = tmp.AuthBy,
					AuthDt = tmp.AuthDt,
					EditCount = am.EditCount + 1,
					FollowDt = tmp.FollowDt,
					IDNo = tmp.IDNo
	        FROM
	            [dbo].[AgentMD] am
	        INNER JOIN
	            #sDataSet_SetAgentMD tmp ON am.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	--         SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);

			UPDATE 
				am
				SET
	            RecStatus = 'D',
				UpdBy = tmp.UpdBy,
				UpdDt = tmp.UpdDt
				FROM
	            	[dbo].[AgentMD] am
				INNER JOIN
	            	#sDataSet_SetAgentMD tmp ON am.RowID = tmp.RowID;
	    END
	
		-- Return RowID affected
		--SELECT
	--      	RowID = RowID
	--      FROM
	--      	#sDataSet_setDepartment

		SELECT @pRowID = RowID FROM #sDataSet_SetAgentMD
	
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetAgentMD') IS NOT NULL 
		DROP TABLE #sDataSet_SetAgentMD
END


GO
