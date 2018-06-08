 
CREATE PROCEDURE [spa].[SetFxRate]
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
	    @sThisTableName			VARCHAR(50) = 'FxRate', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sCurrcode varchar(6),
		@sToCurrCode varchar(6),
		@sIsNewCurr bit = 1 
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML 
 
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetFxRate
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (		
		RowID	int,
		wYear	varchar(4),
		wMonth	varchar(2),
		wCurrCode	varchar(5),
		wCurrRate	DECIMAL(18,6),
		wUpdBy	bigint,
		wUpdDt	datetime,
		wCurrRateDivide	NUMERIC(7,4),
		wToCurrCode	varchar(5),
		wCurrDesc nvarchar(20)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    SELECT @sCurrcode = wCurrCode,
			   @sToCurrCode = wToCurrCode
		FROM  #sDataSet_SetFxRate   
			 
	    IF @pActionType = 'I' BEGIN			

			IF (SELECT COUNT(*) FROM dbo.FxMaster WHERE wCurrCode = @sCurrcode) > 0 BEGIN
				SET @sIsNewCurr = 0;
			END

			-- Set RowID by Sequence 
			-- MAIN Logic here, example here is inserting dataset to mJunket
			IF @sIsNewCurr = 1 BEGIN
				INSERT INTO
					dbo.FxMaster(wCurrCode,wCurrDesc,wUpdBy,wUpdDt)	
				SELECT wCurrCode,wCurrDesc,wUpdBy,wUpdDt
				FROM #sDataSet_SetFxRate
			 
			 /* -- Default Setting - wCurrCode = wToCurrCode
			    這條跟下面的Insert FxRate 重覆
				INSERT INTO 
					[dbo].[FxRate](wYear,wMonth,wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('mJunket','','N','N','N','') to get below string
						wYear, wMonth, wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode
				FROM
					#sDataSet_SetFxRate
			   */
			END

			-- Default Setting - if wCurrCode != wToCurrCode
			IF (@sCurrcode <>  @sToCurrCode) BEGIN
				IF (SELECT COUNT(*) FROM dbo.FxRate WHERE wCurrCode = @sCurrcode AND wToCurrCode = @sToCurrCode AND wYear = '') <= 0 BEGIN
					INSERT INTO 
						[dbo].[FxRate](wYear,wMonth,wCurrCode,wCurrRate,
							wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode)
					SELECT
						-- Can use dbo.fnGetAllFieldNameInTable('mJunket','','N','N','N','') to get below string
						'','',wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode
				FROM
					#sDataSet_SetFxRate
				END
			END
        
		    -- Insert FxRate
			INSERT INTO 
					[dbo].[FxRate](wYear,wMonth,wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('mJunket','','N','N','N','') to get below string
						wYear, wMonth, wCurrCode, wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode
				FROM
					#sDataSet_SetFxRate
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mJunket','','N','N','Y','tmp') to get below string
			 	 wYear = tmp.wYear, wMonth= tmp.wMonth, wCurrCode = tmp.wCurrCode,
				 wCurrRate=tmp.wCurrRate,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
				 wCurrRateDivide = tmp.wCurrRateDivide,wToCurrCode = tmp.wToCurrCode
	        FROM
	            [dbo].[FxRate] t 
	        INNER JOIN
	            #sDataSet_SetFxRate tmp ON t.RowID = tmp.RowID

			IF (@sCurrcode != @sToCurrCode) BEGIN
				IF (SELECT COUNT(*) FROM dbo.FxRate WHERE wCurrCode = @sCurrcode AND wToCurrCode = @sToCurrCode AND wYear = '') <=0 BEGIN
					INSERT INTO 
					[dbo].[FxRate](wYear,wMonth,wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('mJunket','','N','N','N','') to get below string
						'','',wCurrCode,wCurrRate,
						wUpdBy,wUpdDt,wCurrRateDivide,wToCurrCode
				FROM
					#sDataSet_SetFxRate
				END
			END
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mJunket] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf* 
			DELETE [dbo].[FxRate] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetFxRate); 
	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet_SetFxRate
	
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
	  	EXEC spa.WriteErrorLog  @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
	
	GO 
	