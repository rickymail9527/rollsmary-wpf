SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetVIPInTouchAgentIdentity] (
		@pXML		    XML,
		@pMainCompNo	INT,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN

/*
	Declare @pXML AS  XML;
	--set @pXML = N'<DataSet><Record wRowNum="1" RowID="0" wTableRid="99000000010019" wTableName="eVIPRollTranInTouch" wAuthIdentity="AUTH"/><Record wRowNum="2" RowID="0" wTableRid="99000000010019" wTableName="eVIPRollTranInTouch" wAuthIdentity="BOSS"/></DataSet>';
	set @pXML = N'<DataSet><Record wRowNum="1" RowID="0" wTableRid="99000000010077" wTableName="testing" wAuthIdentity="AUTH"/><Record wRowNum="2" RowID="0" wTableRid="99000000010077" wTableName="eVIPRollTranInTouch" wAuthIdentity="BOSS"/></DataSet>';
	Declare @pErrCode INT		   = 0;
	Declare @pErrMsg  NVARCHAR(200) = '';
	exec [spa].[SetVIPInTouchAgentIdentity] @pXML,'I',@pErrCode,@pErrMsg

	select * from eVIPInTouchAgentIdentity
*/
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPInTouchAgentIdentity', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--RETURN SELECT * from @sReturnRowID
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_AgentLst
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			[RowID] bigint
			,[wTableRid] bigint
			,[wTableName] VARCHAR(50)
			,[wAuthIdentity] VARCHAR(10)
	    )
		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--remove dummy record
			IF (SELECT TOP 1 RowID FROM #sDataSet_AgentLst) = -1
			BEGIN
				DELETE FROM [dbo].[eVIPInTouchAgentIdentity] WHERE 
                [wTableRid] = (SELECT TOP 1 [wTableRid] FROM #sDataSet_AgentLst) AND
                [wTableName] = (SELECT TOP 1 [wTableName] FROM #sDataSet_AgentLst)

				DELETE FROM #sDataSet_AgentLst --clean up staff lst
			END


			 IF @pActionType = 'U' OR  (SELECT TOP 1 RowID FROM #sDataSet_AgentLst) = -1 BEGIN
					DELETE FROM [dbo].[eVIPInTouchAgentIdentity] WHERE 
						[wTableRid] = (SELECT TOP 1 [wTableRid] FROM #sDataSet_AgentLst WHERE wRowNum = @sLoopStart) AND
                        [wTableName] = (SELECT TOP 1 wTableName FROM #sDataSet_AgentLst WHERE wRowNum = @sLoopStart) 
			END

				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_AgentLst))
				BEGIN
					IF (@pActionType = 'I' OR @pActionType = 'U')
					BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_AgentLst SET RowID = @sRowID

							INSERT INTO [dbo].[eVIPInTouchAgentIdentity] 
							SELECT [RowID] ,[wTableRid],[wTableName],[wAuthIdentity]
							FROM #sDataSet_AgentLst 
							WHERE wRowNum = @sLoopStart
                    END
					ELSE IF (@pActionType = 'D') BEGIN
						--UPDATE 
						--	eTarget
						--SET
						--	wStatus = 'LEFT'
						--FROM
						--	eVIPRollTranInTouch eTarget INNER JOIN #sDataSet_AgentLst_SetVIPRollTranInTouch eTmp ON eTarget.RowID = eTmp.RowID
						RAISERROR ('Deleted operation is not allowed', 16, 1);	
					END
					Set @sLoopStart = @sLoopStart + 1
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_AgentLst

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
	  		EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_AgentLst') IS NOT NULL
			DROP TABLE #sDataSet_AgentLst

END










GO
