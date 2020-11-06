SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessOperateTranSMS]
/*
版面:	營運每日訊息表->生成提示短訊
Remark:  用於SaveData		@SaveData   function
*/
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eIOUWarn', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    --SELECT RowID FROM @sReturnRowID;RETURN;
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eIOUWarn
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetProcess
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wDate date,wSMSType varchar(20),wRecType varchar(5),wAgentCodeIn varchar(14),
	                    wOperateTranRID bigint,wOperateTranDtlRID bigint,wMessage nvarchar(4000),wSendDateTime datetime2(7),wStatus char(1),
	                    wUpdBy bigint,wUpdDt datetime2(7),wNeedNotSend char(1),wSMSRID bigint,wSend varchar(1),wIsSelect int
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    DECLARE @pProcessXML XML
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
	        IF @pActionType = 'I' BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Insert operation is not allowed', 16, 1);
	        END
	        ELSE IF @pActionType = 'U' BEGIN
				SELECT @pProcessXML = 
					(SELECT 
					   ct.RowID
					  ,ct.wDate
					  ,ct.wSMSType
					  ,ct.wRecType
					  ,ct.wAgentCodeIn
					  ,ct.wOperateTranRID
					  ,ct.wOperateTranDtlRID
					  ,wMessage = tmp.wMessage
					  ,wSendDateTime = tmp.wSendDateTime
					  ,wStatus = CASE WHEN tmp.wSend = 'Y' THEN 'C' ELSE 'O' END
					  ,wUpdBy = tmp.wUpdBy
					  ,wUpdDt = tmp.wUpdDt
					  ,wNeedNotSend = tmp.wNeedNotSend
					  ,ct.wSMSRID
					FROM
	            		[dbo].[eOperateTranSMS] ct 
					INNER JOIN
	            		#sDataSetProcess tmp ON ct.RowID = tmp.RowID
					FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @sReturnRowID
				EXEC [spa].[SetOperateTranSMS] @pProcessXML,NULL,NULL,@pActionType,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eIOUWarn] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
			
			-- Return RowID affected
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
