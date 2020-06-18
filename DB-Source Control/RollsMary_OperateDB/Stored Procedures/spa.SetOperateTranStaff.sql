SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranStaff]
(
	/*
		版面: 營運管理Dtl->跟單員工Save
	*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnRowID		BIGINT = 0		OUTPUT,
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eOperateTranStaff', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
		@sRecFollowByCount      INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	--SELECT * FROM @sReturnRowID
	--RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eOperateTranStaff
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_OperateTranStaff
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wOperateTranDtlRID bigint, wFollowBy bigint, wStartDt datetime2(7),wEndDt datetime2(7),wStatus char(1), wUpdDt datetime2(7), wAuthBy bigint,
		wRemark nvarchar(500),wType VARCHAR(15)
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
			--check是否重複
			SELECT @sRecFollowByCount = COUNT(*)
				FROM [dbo].[eOperateTranStaff] AS ots INNER JOIN
					 #sDataSet_OperateTranStaff AS ds ON ots.wFollowBy = ds.wFollowBy AND ots.wOperateTranDtlRID = ds.wOperateTranDtlRID
				WHERE ots.wStatus IN('P','O') 

			IF @sRecFollowByCount > 0
			BEGIN
				SET @pErrCode = 1003;
				SET @pErrMsg = N'跟單員工正在跟單';
				RAISERROR (@pErrMsg, 16, 1);
			END

			-- Set RowID by Sequence
			UPDATE #sDataSet_OperateTranStaff SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_OperateTranStaff;
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
				UPDATE #sDataSet_OperateTranStaff SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			INSERT INTO 
				[dbo].[eOperateTranStaff](
				RowID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt,wStatus, wUpdDt,wAuthBy, wRemark,wType)
			SELECT
				RowID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt,wStatus, wUpdDt,wAuthBy, wRemark,wType
			FROM
				#sDataSet_OperateTranStaff
	    END
	    ELSE IF @pActionType = 'U' BEGIN
			UPDATE 
				cs
	        SET  wOperateTranDtlRID = tmp.wOperateTranDtlRID , wFollowBy = tmp.wFollowBy, wStartDt = tmp.wStartDt, 
				wEndDt = tmp.wEndDt, wStatus = tmp.wStatus, wUpdDt = tmp.wUpdDt,
	            wAuthBy = tmp.wAuthBy, wRemark = tmp.wRemark,wType=tmp.wType
	        FROM
	            [dbo].[eOperateTranStaff] cs 
	        INNER JOIN
	            #sDataSet_OperateTranStaff tmp ON cs.RowID = tmp.RowID

			DECLARE @sUpdateStatus char(1), @sEndDate datetime2(7)
			SELECT @sUpdateStatus = tmp.wStatus, @sEndDate = tmp.wStartDt FROM #sDataSet_OperateTranStaff tmp

			--OP#2323 改為可以多人同時跟單 20170322
			--IF @sUpdateStatus = 'O' OR @sUpdateStatus = 'S' BEGIN
			--	UPDATE cs SET
			--		cs.wStatus = 'C', cs.wEndDt = @sEndDate
			--	FROM
			--		[dbo].[eOperateTranStaff] cs 
			--	INNER JOIN
			--	    #sDataSet_OperateTranStaff tmp ON cs.wOperateTranDtlRID = tmp.wOperateTranDtlRID
			--	WHERE cs.wEndDt IS NULL AND cs.wStatus = 'O' AND cs.RowID <> tmp.RowID
			--END
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        DELETE [dbo].[eOperateTranStaff] WHERE RowID IN (SELECT RowID FROM #sDataSet_OperateTranStaff);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	  --      SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		--output RowID
		SELECT TOP 1 @pRtnRowID = RowID FROM #sDataSet_OperateTranStaff;

	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		-- Return RowID affected
		--SELECT
	 --       RowID = RowID
	 --   FROM
	 --      #sDataSet_OperateTranStaff 
			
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
