SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerTelebetLog]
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
	        @sThisTableName			VARCHAR(50) = 'mCustomerTelebetLog', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

		    @dXmlCompNo INT = 0,
		    @dXmlRowId BIGINT,
		    @dLineGrp AS varchar(10),
		    @sFirstRecCount INT = 0,
	        @sFirstRuningIndex	INT = 1
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID return;
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID           BIGINT          ,
			wDate           DATE            ,
			wShift          CHAR (1)        ,
			wCurDateTime    DATETIME2 (7)   ,
			wAgentCodeIn    VARCHAR (14)    ,
			wCustomerID     VARCHAR (25)    ,
			wSessionID      BIGINT          ,
			wRollTranID     BIGINT          ,
			wType           VARCHAR (20)    ,
			wRequestStatus  CHAR (1)        ,
			wRollingStatus  CHAR (1)        ,
			wResponse       NVARCHAR (MAX)  ,
			wUpdDt          DATETIME2 (7)   ,
			wRolling        NUMERIC (18, 4) ,
			wExtNo          VARCHAR (10)    ,
			wCompNo         INT             ,
			wOperateType    VARCHAR (10)    ,
			wCallBackStatus CHAR (1)        ,
			wCreditType     VARCHAR (10)    ,
			wCustomerRid    BIGINT          ,
			wTelSMS         VARCHAR (200)   ,
			wCurrCode       CHAR (3)        ,
			wUpdby          BIGINT          ,
			wInProgress		CHAR (1)		,
			wReservedBy		BIGINT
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
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mExpense
				INSERT INTO 
					[dbo].[mCustomerTelebetLog]([RowID],[wDate],[wShift],[wCurDateTime],[wAgentCodeIn],[wCustomerID],[wSessionID],[wRollTranID]
						   ,[wType],[wRequestStatus],[wRollingStatus],[wResponse],[wUpdDt],[wRolling],[wExtNo],[wCompNo],[wOperateType],[wCallBackStatus]
						   ,[wCreditType],[wCustomerRid],[wTelSMS],[wCurrCode],[wUpdby], [wInProgress], [wReservedBy])
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','N','') to get below string
					[RowID],[wDate],[wShift],[wCurDateTime],[wAgentCodeIn],[wCustomerID],[wSessionID],[wRollTranID]
						   ,[wType],[wRequestStatus],[wRollingStatus],[wResponse],[wUpdDt],[wRolling],[wExtNo],[wCompNo],[wOperateType],[wCallBackStatus]
						   ,[wCreditType],[wCustomerRid],[wTelSMS],[wCurrCode],[wUpdby], [wInProgress], [wReservedBy]
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mExpense','','N','N','Y','tmp') to get below string
						  [wDate] =tmp.wDate
						  ,[wShift] = tmp.wShift
						  ,[wCurDateTime] = tmp.wCurDateTime
						  ,[wAgentCodeIn] = tmp.wAgentCodeIn
						  ,[wCustomerID] = tmp.wCustomerID
						  ,[wSessionID] = tmp.wSessionID
						  ,[wRollTranID] = tmp.wRollTranID
						  ,[wType] = tmp.wType
						  ,[wRequestStatus] = tmp.wRequestStatus
						  ,[wRollingStatus] = tmp.wRollingStatus
						  ,[wResponse] = tmp.wResponse
						  ,[wUpdDt] = tmp.wUpdDt
						  ,[wRolling] = tmp.wRolling
						  ,[wExtNo] = tmp.wExtNo
						  ,[wCompNo] = tmp.wCompNo
						  ,[wOperateType] = tmp.wOperateType
						  ,[wCallBackStatus] = tmp.wCallBackStatus
						  ,[wCreditType] = tmp.wCreditType
						  ,[wCustomerRid] = tmp.wCustomerRid
						  ,[wTelSMS] = tmp.wTelSMS
						  ,[wCurrCode] = tmp.wCurrCode
						  ,[wUpdby] = tmp.wUpdby
						  ,[wInProgress] = tmp.wInProgress
						  ,[wReservedBy] = tmp.wReservedBy
	            FROM
	            	[dbo].[mCustomerTelebetLog] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END
	
			-- Return RowID affected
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
