SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- eTrainOperation ****/
CREATE PROCEDURE [apiSet].[LIMO_SetProcessTrainOperation]
(
	/*
		版面：Sync LIMO的車務信息到RollsMary，用於市場部的客戶追蹤
	*/
	@pXML		    XML,
	@pXMLLocation   XML,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eTrainOperation', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sActionType			CHAR(1),
		@sXMLStr				NVARCHAR(MAX)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE @sChangeTrainOperation TABLE(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wFromType VARCHAR(10),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wStatus CHAR(1),
		wCreateDateTime DATETIME2(7),
		wCreateBy BIGINT,
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		RecordState VARCHAR(1)
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eTrainOperation
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wRefRID BIGINT,wAgentCodeIn VARCHAR(14),wBookingDateTime DATETIME2(7),wOnDateTime DATETIME2(7),wOffDateTime DATETIME2(7),wCarNum NVARCHAR(30),
	    wCustNameLst NVARCHAR(200), wCustCount INT,wStatus VARCHAR(10),wCreateDateTime DATETIME2(7),wUpdDt DATETIME2(7),wUpdBy BIGINT,wRecordState VARCHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'I' )
        BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet
			SET RowID = 0
			WHERE wRecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				IF EXISTS ( SELECT 1 FROM #sDataSet WHERE wRecordState = 'I' AND wRowNum = @sRuningIndex)
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				END
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			IF EXISTS( SELECT 1
					   FROM [dbo].[eTrainOperation] eto
					   INNER JOIN #sDataSet ds ON ds.wRefRID = eto.wRefRID
					   WHERE ds.wRecordState = 'I'
					 )
			BEGIN	
				RAISERROR ('Exists same record,Please check again', 16, 1);
			END
			ELSE
			BEGIN
				-- MAIN Logic here, example here is inserting dataset to eTrainOperation
				INSERT INTO 
					[dbo].[eTrainOperation](RowID,wRefRID,wAgentCodeIn,wBookingDateTime,wOnDateTime,wOffDateTime,wCarNum,wCustNameLst,wCustCount,
						wStatus,wCreateDateTime,wUpdDt,wUpdBy)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('eTrainOperation','','N','N','N','') to get below string
					RowID,wRefRID,wAgentCodeIn,wBookingDateTime,wOnDateTime,wOffDateTime,wCarNum,wCustNameLst,wCustCount,
						wStatus,wCreateDateTime,wUpdDt,wUpdBy
				FROM
					#sDataSet
				WHERE wRecordState = 'I'

				--LIMO的地區只有澳門，所以wLocationGrp直接設置為mac01, 
				--因為LIMO 的經手人 和LIMO的不一樣，所以wCreateBy和wUpdBy直接傳NULL
				INSERT INTO @sChangeTrainOperation( wAgentCodeIn, wLocationGrp, wFromType, wTableName, wTableRid,
													wStartDateTime, wEndDateTime, wStatus, wCreateDateTime, wCreateBy ,
													 wUpdBy, wUpdDt, RecordState)
				SELECT wAgentCodeIn, 'mac01', 'LIMO', 'eTrainOperation', RowID, wBookingDateTime, wBookingDateTime,
					   'A', wCreateDateTime, NULL, NULL, wUpdDt, wRecordState
				FROM
					#sDataSet
				WHERE wRecordState = 'I' 
			END
	    END
	    
		IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'U' )
		BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			IF EXISTS( SELECT 1
					   FROM [dbo].[eTrainOperation] eto
					   INNER JOIN #sDataSet ds ON ds.wRefRID = eto.wRefRID
					   WHERE ds.wRecordState = 'U'
					 )
			BEGIN
				--LIMO的地區只有澳門，所以wLocationGrp直接設置為mac01, 
				--因為LIMO 的經手人 和LIMO的不一樣，所以wCreateBy和wUpdBy直接傳NULL
				INSERT INTO @sChangeTrainOperation( wAgentCodeIn, wLocationGrp, wFromType, wTableName, wTableRid,
													wStartDateTime, wEndDateTime, wStatus, wCreateDateTime, wCreateBy ,
													 wUpdBy, wUpdDt, RecordState)
				SELECT tmp.wAgentCodeIn, 'mac01', 'LIMO', 'eTrainOperation', t.RowID, tmp.wBookingDateTime, tmp.wBookingDateTime,
					   IIF(tmp.wStatus IN ('CANCELLEN','FAILED'),'T','A'), tmp.wCreateDateTime, NULL, NULL, tmp.wUpdDt, tmp.wRecordState
				FROM
					[dbo].[eTrainOperation] t 
				INNER JOIN
					#sDataSet tmp ON t.wRefRID = tmp.wRefRID
				WHERE tmp.wRecordState = 'U' AND
					  tmp.wUpdDt >= t.wUpdDt --LIMO那邊是用類似eAPILog不斷去call，有可能會call失敗然後Recal的情況，所以要時間最新的才update 


				UPDATE 
					t
				SET
					-- Can use dbo.fnGetAllFieldNameInTable('eTrainOperation','','N','N','Y','tmp') to get below string
					wRefRID = tmp.wRefRID,wAgentCodeIn = tmp.wAgentCodeIn,wBookingDateTime = tmp.wBookingDateTime,wOnDateTime = tmp.wOnDateTime,wOffDateTime = tmp.wOffDateTime,wCarNum = tmp.
					wCarNum,wCustNameLst = tmp.wCustNameLst,wCustCount = tmp.wCustCount,wStatus = tmp.wStatus,wCreateDateTime = tmp.wCreateDateTime,wUpdDt = tmp.wUpdDt,wUpdBy = tmp.wUpdBy
				FROM
					[dbo].[eTrainOperation] t 
				INNER JOIN
					#sDataSet tmp ON t.wRefRID = tmp.wRefRID
				WHERE tmp.wRecordState = 'U' AND
					  tmp.wUpdDt >= t.wUpdDt --LIMO那邊是用類似eAPILog不斷去call，有可能會call失敗然後Recal的情況，所以要時間最新的才update
					
			END
			ELSE
			BEGIN
				--不存在的單不然update，因為可能Insert的時候不成功，後面的update成功是有問題的
				RAISERROR ('Not exists same record,Please check again', 16, 1);
			END
	    END
	    
		IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'D' )
		BEGIN
	        --DELETE [dbo].[eTrainOperation] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		EXEC [apiSet].[LIMO_SetTrainOperationLocation]  @pXMLLocation,@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT
	
		SELECT @sXMLStr = (SELECT cto.wAgentCodeIn, cto.wLocationGrp, cto.wFromType, cto.wTableName, cto.wTableRid, 
								  cto.wStartDateTime, cto.wEndDateTime, cto.wStatus, cto.wCreateDateTime, cto.wCreateBy,
								  cto.wUpdBy, cto.wUpdDt, 'apiSet.LIMO_SetProcessTrainOperation' AS wCreateSrc
						   FROM @sChangeTrainOperation cto
						   FOR XML RAW('Record'),ROOT('DataSet'))

		EXEC [spa].[SetProcessTripActionFlow] @sXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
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
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)
	        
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
