SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****34- mForeignTourDtl ****/
CREATE PROCEDURE [spa].[SetForeignTourDtl]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pCustomerRid	BIGINT	OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mForeignTourDtl', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sXML					XML,
		@sCustomerRid			BIGINT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	       
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mForeignTourDtl
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sForegnDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wForeignTourRID bigint,wCustomerRid bigint,wCapitalAmt numeric(18, 4),wRemark nvarchar(1000),
	                wUpdBy bigint,wUpdDt datetime2(7),wCapitalType varchar(15),wStatus char(1),wTerminatedDateTime datetime2(7),
	                wCustExtID nvarchar(20),wCustExtName nvarchar(50),
					--for update mCustomer
					wCustCName nvarchar(30),wCompNo int,wAgentCodeIn varchar(14),wCageCodeIn varchar(14)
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
			UPDATE #sForegnDataSet SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sForegnDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				--是否新增客人判斷,If wCustomerRid is null or 0 this is add
				IF (SELECT ISNULL(wCustomerRid,0) FROM #sForegnDataSet WHERE wRowNum = @sRuningIndex) <= 0 BEGIN
					SELECT @sXML = (
									SELECT 0 AS RowID,wCompNo AS wCompNo,wCageCodeIn AS wCageCodeIn,wAgentCodeIn AS wAgentCodeIn,
											wCustCName AS wCustCName,wUpdDt AS wUpdDt,wUpdBy AS wUpdBy,'A' AS wStatus,NULL AS wGroup,'N' AS wIsTelbet
									FROM #sForegnDataSet
									WHERE wRowNum = @sRuningIndex
									FOR XML RAW('Record'),ROOT('DataSet')
									)
					EXEC [spa].[SetCustomer] @sXML,'I',@pMainCompNo,@pNonceToken,'Y',@sCustomerRid OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;					
					UPDATE #sForegnDataSet SET wCustomerRid = @sCustomerRid WHERE wRowNum = @sRuningIndex
				END
				
				UPDATE #sForegnDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to mForeignTourDtl
			INSERT INTO 
				[dbo].[mForeignTourDtl](wForeignTourRID,wCustomerRid,wCapitalAmt,wRemark,
	                wUpdBy,wUpdDt,wCapitalType,wStatus,wTerminatedDateTime,
	                wCustExtID,wCustExtName)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mForeignTourDtl','','N','N','N','') to get below string
					wForeignTourRID,wCustomerRid,wCapitalAmt,wRemark,
	                wUpdBy,wUpdDt,wCapitalType,wStatus,wTerminatedDateTime,
	                wCustExtID,wCustExtName
			FROM
				#sForegnDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mForeignTourDtl','','N','N','Y','tmp') to get below string
wForeignTourRID = tmp.wForeignTourRID,wCustomerRid = tmp.wCustomerRid,wCapitalAmt = tmp.wCapitalAmt,wRemark = tmp.wRemark,wUpdBy = tmp.wUpdBy,
	                wUpdDt = tmp.wUpdDt,wCapitalType = tmp.wCapitalType,wStatus = tmp.wStatus,wTerminatedDateTime = tmp.wTerminatedDateTime,wCustExtID = tmp.wCustExtID,
	                wCustExtName = tmp.wCustExtName
	        FROM
	            [dbo].[mForeignTourDtl] ct 
	        INNER JOIN
	            #sForegnDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mForeignTourDtl] WHERE RowID IN (SELECT RowID FROM #sForegnDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			DELETE [dbo].[mForeignTourDtl] WHERE RowID IN (SELECT RowID FROM #sForegnDataSet);
	        --SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	        @pCustomerRid = wCustomerRid
		FROM #sForegnDataSet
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
