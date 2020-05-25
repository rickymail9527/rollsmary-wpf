SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranDtlCapital]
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
	    @sThisTableName			VARCHAR(50) = 'eOperateTranDtlCapital', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sStep                  INT,
		@sCurCapital            NUMERIC(18,4)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eOperateTranDtlCapital
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wOperateTranRID BIGINT,wOperateTranDtlRID BIGINT,wSeqNo INT,wSectionNo INT,wStep INT,wCompNo INT,
	                wCurDateTime DATETIME2(7),wIsFromRollex BIT,wType VARCHAR(15),wOpAmount NUMERIC(18, 4),
					wCurCapital NUMERIC(18, 4),wRemark NVARCHAR(1000),wUpdBy BIGINT,wUpdDt DATETIME2(7)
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
			--SELECT TOP 1 @sStep = ISNULL(otdc.wStep,0) + 1,@sCurCapital = ISNULL(otdc.wCurCapital,0) + ISNULL(ds.wOpAmount,0)
			SELECT TOP 1 @sStep = ISNULL(otdc.wStep,0),@sCurCapital = ISNULL(otdc.wCurCapital,0)
			FROM #sDataSet ds
			LEFT JOIN [dbo].[eOperateTranDtlCapital] otdc ON otdc.wOperateTranRID = ds.wOperateTranRID
			ORDER BY otdc.wStep DESC

			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SET @sStep = @sStep + 1;
				SELECT @sCurCapital = @sCurCapital + ( CASE WHEN ISNULL(wIsFromRollex,0) = 1 AND wType = 'WINLOSS' THEN 0 ELSE ISNULL(ds.wOpAmount,0) END) FROM #sDataSet AS ds WHERE wRowNum = @sRuningIndex --舊版是不算上輸贏數的
				UPDATE #sDataSet SET wStep = @sStep, wCurCapital = @sCurCapital WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END 

			-- MAIN Logic here, example here is inserting dataset to eOperateTranDtlCapital
			INSERT INTO 
				[dbo].[eOperateTranDtlCapital](wOperateTranRID,wOperateTranDtlRID,wSeqNo,wSectionNo,wStep,wCompNo,
	                wCurDateTime,wIsFromRollex,wType,wOpAmount,wCurCapital,wRemark,wUpdBy,wUpdDt)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('eOperateTranDtlCapital','','N','N','N','') to get below string
				wOperateTranRID,wOperateTranDtlRID,wSeqNo,wSectionNo,wStep,wCompNo,
	                wCurDateTime,ISNULL(wIsFromRollex,0),wType,wOpAmount,wCurCapital,wRemark,wUpdBy,ISNULL(wUpdDt,dbo.fnUTC8Now())
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('eOperateTranDtlCapital','','N','N','Y','tmp') to get below string
				wOperateTranRID = tmp.wOperateTranRID,wOperateTranDtlRID = tmp.wOperateTranDtlRID,wSeqNo = tmp.wSeqNo,wSectionNo = tmp.wSectionNo,
				wStep = tmp.wStep,wCompNo = tmp.wCompNo,wCurDateTime = tmp.wCurDateTime,wIsFromRollex = tmp.wIsFromRollex,wType = tmp.wType,
	            wOpAmount = tmp.wOpAmount,wCurCapital = tmp.wCurCapital,wRemark = tmp.wRemark,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt
	        FROM
	            [dbo].[eOperateTranDtlCapital] t 
	        INNER JOIN
	            #sDataSet tmp ON t.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[eOperateTranDtlCapital] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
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
