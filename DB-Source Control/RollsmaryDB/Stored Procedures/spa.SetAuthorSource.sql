SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAuthorSource]
	@pXML					XML,
	@pMainCompNo			INT,
	@pNonceToken			VARCHAR(64), 
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mAgentExt', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sDocHandle				INT,
		@sRowId					VARCHAR(14)
	        
	DECLARE @sReturnRowID TABLE (
	    RowId		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mAgentExt
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCode), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wType VARCHAR(10), wValue NVARCHAR(3000), wCode VARCHAR(14),wDesc NVARCHAR(100),wLocationGrp VARCHAR(15)
	)
	BEGIN TRY
		  IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END	        
	        SELECT @sRecCount = COUNT(*) FROM #sDataSet
			IF @sRecCount = 0 BEGIN
				DELETE FROM 
				dbo.mSysTable
				WHERE wType = 'KeyF2'
			END
			ELSE BEGIN
				WHILE(@sRuningIndex <= @sRecCount ) BEGIN
				SELECT 	@sRowId = wCode FROM #sDataSet WHERE wRowNum = @sRuningIndex
				IF ISNULL(@sRowId,0) = 0 BEGIN
					INSERT INTO 
						[dbo].[mSysTable](wType,wValue,wDesc,wCompNo,wLocationGrp)
					SELECT wType,wValue,wDesc,@pMainCompNo,wLocationGrp
					FROM 
						#sDataSet
					WHERE wRowNum = @sRuningIndex
				END
				ELSE BEGIN
					UPDATE 
						mt
					SET mt.wValue = temp.wValue,
						mt.wCompNo = @pMainCompNo,
						mt.wDesc = temp.wDesc,
						mt.wLocationGrp = temp.wLocationGrp
					FROM [dbo].[mSysTable] mt
					INNER JOIN
						#sDataSet temp
					ON mt.RowID = temp.wCode

				END

				SET @sRuningIndex = @sRuningIndex + 1;
			END
			END
			SELECT
	        	RowID = RowID
	        FROM
	        	@sReturnRowID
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
