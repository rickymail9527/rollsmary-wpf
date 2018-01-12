 
CREATE PROCEDURE [spa].[SetCompExpShare]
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
	    @sDocHandle				INT 
	        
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
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (		
		RowID	bigint,
		wCompNo	int,
		wShareRate	decimal(9,3),
		wEffectYearMth	varchar(6),
		wExpireYearMth	varchar(6),
		wUpdDt	datetime,
		wUpdBy	bigint,
		wCompName	nvarchar(30),
		wOrdering	int,
		wLocationGrp	varchar(15),
		wCompGrp	bigint,
		wGrpName	nvarchar(30)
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
			IF (SELECT COUNT(*) FROM #sDataSet WHERE wCompGrp = 0) > 0 BEGIN
				INSERT INTO
					[dbo].[CompExpGrp](wGrpName ,wUpdBy ,wUpdDt)
				SELECT wGrpName,wUpdBy,wUpdDt
				FROM #sDataSet
				SET @sRowID = @@IDENTITY;
				UPDATE #sDataSet SET wCompGrp = @sRowID;
			END
			INSERT INTO
				[dbo].[CompExpShare](wCompNo ,wShareRate ,wEffectYearMth ,wExpireYearMth ,wUpdDt ,wUpdBy,wCompGrp )
			SELECT wCompNo ,wShareRate ,wEffectYearMth ,wExpireYearMth ,wUpdDt ,wUpdBy ,wCompGrp
			FROM #sDataSet;
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			 IF (SELECT COUNT(*) FROM #sDataSet WHERE wCompGrp = 0) > 0 BEGIN
				INSERT INTO
					[dbo].[CompExpGrp](wGrpName ,wUpdBy ,wUpdDt)
				SELECT wGrpName,wUpdBy,wUpdDt
				FROM #sDataSet
			END
			UPDATE t
				SET wCompNo = temp.wCompNo,wEffectYearMth = temp.wEffectYearMth,wExpireYearMth = temp.wExpireYearMth,
					wShareRate = temp.wShareRate,wUpdBy = temp.wUpdBy,wUpdDt = temp.wUpdDt,wCompGrp = temp.wCompGrp
			FROM dbo.CompExpShare as t
			INNER JOIN #sDataSet as temp
			ON t.RowID = temp.RowID

	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mJunket] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf* 
			DELETE [dbo].[CompExpShare] WHERE RowID IN (SELECT RowID FROM #sDataSet); 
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
	