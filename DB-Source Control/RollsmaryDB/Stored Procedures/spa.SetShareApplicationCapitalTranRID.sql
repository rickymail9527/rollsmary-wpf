SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetShareApplicationCapitalTranRID]
	-- Add the parameters for the stored procedure here
	@pGuid			VARCHAR(30),
	@pShareAppRid	BIGINT,
	@pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pNonceToken    VARCHAR(64),
	@pErrCode		INT		 = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount		INT = 0,
			@sTotalCAUpdatedRecords INT = 0,
			@sLoopStart				INT = 0,
			@sCapitalTranRid		BIGINT = 0,	
			@sShareAppRid			BIGINT,
			@sUpdBy					BIGINT

	DECLARE @sReturnRowID TABLE (
	    RowID	BIGINT
	)

	-- For dbml
	--SELECT * FROM @sReturnRowID

	-- Check if record exists before continue
	IF NOT EXISTS (SELECT * FROM dbo.eCapitalTran WHERE wGuid = @pGuid)
	BEGIN
		SET @pErrCode = 1001;
		SET	@pErrMsg = '找不到相關轉賬記錄';
		RAISERROR(@pErrMsg, 11, 1)
	END


    -- Insert statements for procedure here
	SELECT 
		wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		RowID AS wCapitalTranRid
	INTO #sDataSetProcess
	FROM dbo.eCapitalTran 
	WHERE wGuid = @pGuid
	GROUP BY RowID

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
		  BEGIN TRAN;
	   END;

	   SELECT @sTotalCAUpdatedRecords = COUNT(1) FROM #sDataSetProcess
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= @sTotalCAUpdatedRecords)
			BEGIN
				SELECT
					@sCapitalTranRid = wCapitalTranRid
				FROM
					#sDataSetProcess 
				WHERE 
					@pShareAppRid IS NOT NULL
				AND
					@pShareAppRid > 0
				AND 
					wRowNum = @sLoopStart

			SET @sShareAppRid = @pShareAppRid
			SET @sUpdBy = @pUpdBy
			
			--SELECT @pShareAppRid, @sCapitalTranRid
			IF @sShareAppRid > 0
				BEGIN
					DECLARE @sAgARowID BIGINT
					SELECT @sAgARowID = RowID FROM SUNERP.dbo.AgentApplication WHERE AppRID = @sShareAppRid AND RecType = 'SHARE_APP'

					DECLARE @sTranJson NVARCHAR(MAX)
					SET @sTranJson = (
						SELECT 
							@sShareAppRid AS RowID,
							CapitalTranRID = @sCapitalTranRid,
							RecordState = 'I'
						FROM SUNERP.dbo.ShareApplication sa WHERE sa.RowID = @sShareAppRid
						FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES)

					INSERT INTO @sReturnRowID
					(
					    RowID
					)
					EXEC [SUNERP].[apiSet].[SUN_SetAgentApplication] @pAgARowID = @sAgARowID,               -- bigint
																	 @pAgARecType = 'SHARE_APP',            -- varchar(30)
																	 @pAgASubRecType = NULL,				-- varchar(30)
																	 @pAgAExecutedBy = @sUpdBy,				-- bigint
																	 @pAgAAgentCodeIn = NULL,				-- varchar(14)
																	 @pAgARecStatus = 'M',					-- char(1)
																	 @pAgAAppliedReason = NULL,				-- nvarchar(max)
																	 @pAgAExaminedReason = NULL,			-- nvarchar(max)
																	 @pAgADeptRemark = NULL,				-- nvarchar(max)
																	 @pActionType = 'U',					-- char(1)
																	 @pIsExamined = 0,						-- bit
																	 @pMainCompNo = @pMainCompNo,           -- int
																	 @pIndividualJson = NULL,				-- nvarchar(max)
																	 @pDtlJson = NULL,						-- nvarchar(max)
																	 @pTranJson = @sTranJson,				-- nvarchar(max)
																	 @pNeedReturnResult = 1,				-- bit
																	 @pTestMode = 0,						-- int
																	 @pErrCode = @pErrCode OUTPUT,			-- int
																	 @pErrMsg = @pErrMsg OUTPUT				-- nvarchar(200)
				
			END
				
			SET @pShareAppRid = 0
			SET @sLoopStart = @sLoopStart + 1

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			-- Return RowID affected
			SELECT
				RowID
			FROM
				@sReturnRowID

			IF @sBeginTranCount = 0
			 AND @@trancount > 0
			BEGIN
				COMMIT;
				--ROLLBACK
			END;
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
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

END
GO
