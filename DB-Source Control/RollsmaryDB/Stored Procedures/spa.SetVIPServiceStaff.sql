SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetVIPServiceStaff] (
		@pXML		    XML,
		@pMainCompNo	INT,
		@pActionType	CHAR(1), -- I/U/D
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
AS
BEGIN

/*
	Declare @pXML AS XML;
	
	set @pXML = convert(xml,N'<DataSet><Record RowID="0" wTableRid="99000000010212" wTableName="eVIPRealTimeWorkDtl" wUsrRID="1000000268" wUsrId="A008" wCName="朱啟華" wTitle="市場及貴賓部主任"/></DataSet>')
	Declare @pErrCode INT		   = 0;
	Declare @pErrMsg  NVARCHAR(200) = '';

	exec [spa].[SetVIPServiceStaff] @pXML,null,'U',@pErrCode output,@pErrMsg output

	select @pErrCode,@pErrMsg


	select * from eVIPServiceStaff
*/

		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eVIPServiceStaff', -- For RowID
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
	    	#sDataSet_StaffLst
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			[RowID] bigint
			,[wTableRid] bigint
			,[wTableName] VARCHAR(50)
			,[wUsrRID] bigint
	    )
		    
	    BEGIN TRY
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			--remove dummy record
			IF (SELECT TOP 1 RowID FROM #sDataSet_StaffLst) = -1
			BEGIN
				DELETE FROM [dbo].[eVIPServiceStaff] WHERE 
                [wTableRid] = (SELECT TOP 1 [wTableRid] FROM #sDataSet_StaffLst) AND
                [wTableName] = (SELECT TOP 1 [wTableName] FROM #sDataSet_StaffLst)

				DELETE FROM #sDataSet_StaffLst --clean up staff lst
			END
            

			IF (@pActionType = 'U')
			BEGIN
				DELETE FROM [dbo].[eVIPServiceStaff] WHERE 
                [wTableRid] = (SELECT TOP 1 [wTableRid] FROM #sDataSet_StaffLst) AND
                [wTableName] = (SELECT TOP 1 [wTableName] FROM #sDataSet_StaffLst)
			END

				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_StaffLst))
				BEGIN
					IF (@pActionType = 'I' OR @pActionType = 'U')
					BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

							UPDATE #sDataSet_StaffLst SET RowID = @sRowID;

							INSERT INTO [dbo].[eVIPServiceStaff](
									RowID ,
                                   wTableRid ,
                                   wTableName ,
                                   wUsrRID
							)
							SELECT [RowID] ,[wTableRid],[wTableName],[wUsrRID]
							FROM #sDataSet_StaffLst 
							WHERE wRowNum = @sLoopStart

                       END
					ELSE IF (@pActionType = 'D') BEGIN
						RAISERROR ('Deleted operation is not allowed', 16, 1);	
					END
					Set @sLoopStart = @sLoopStart + 1
				END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_StaffLst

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

		IF OBJECT_ID('tempdb..#sDataSet_StaffLst') IS NOT NULL
			DROP TABLE #sDataSet_StaffLst

END


GO
