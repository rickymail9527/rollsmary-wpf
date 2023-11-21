SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetMDPerformanceTran]
(
		@pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	Declare @pXML XML,
			@pErrCode INT,
			@pErrMsg NVARCHAR(200);

	set @pXML = convert(xml,N'<DataSet><Record RowID="10000000010000" wYear="2018" wMonth="09" wUseRID="1000000261" wIOUAmtHKD="1000" wSettleIOUAmtHKD="2000" wReturnMRate="0.1" wAgentCount="5" wActiveCount="5" wLoseCount="3" wActiveRate="0.5" wCurDateTime="2018-07-23 15:09:39.800" wUpdDt="2018-07-23 15:09:39.800" wUpdBy="1000000261" RecordState="U" /></DataSet>')

	exec [spa].[SetMDPerformanceTran] @pXML,10,'',@pErrCode,@pErrMsg
	*/

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDPerformanceTran', -- For RowID
	    @sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sLoopStart INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sActionType	CHAR(1)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	--SELECT RowID FROM @sReturnRowID;RETURN;
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_eMDPerformanceTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wYear CHAR(4),
		wMonth CHAR(2),
		wUseRID BIGINT,
		wIOUAmtHKD decimal(18, 4),
		wSettleIOUAmtHKD decimal(18, 4),
		wReturnMRate decimal(18, 6),
		wAgentCount INT,
		wActiveCount INT,
		wLoseCount INT,
		wActiveRate decimal(18, 6),
		wCurDateTime DATETIME2(7),
		wUpdDt DATETIME2(7),
		wUpdBy BIGINT,
		RecordState CHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	   	SET @sLoopStart = 1
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDPerformanceTran;

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
			SELECT @sActionType = RecordState FROM #sDataSet_eMDPerformanceTran WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDPerformanceTran SET RowID = @sRowID, wUpdDt = GETDATE();

					INSERT INTO eMDPerformanceTran (
							RowID ,
                           wYear ,
                           wMonth ,
                           wUseRID ,
                           wIOUAmtHKD ,
                           wSettleIOUAmtHKD ,
                           wReturnMRate ,
                           wAgentCount ,
                           wActiveCount ,
                           wLoseCount ,
                           wActiveRate ,
                           wCurDateTime ,
                           wUpdDt ,
                           wUpdBy
						   )
					SELECT 
						RowID,
						wYear,
						wMonth,
						wUseRID,
						wIOUAmtHKD,
						wSettleIOUAmtHKD,
						wReturnMRate,
						wAgentCount,
						wActiveCount,
						wLoseCount,
						wActiveRate,
						wCurDateTime,
						wUpdDt,
						wUpdBy 
						FROM #sDataSet_eMDPerformanceTran WHERE wRowNum = @sLoopStart

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE c SET
						c.wYear = tmp.wYear,
						c.wMonth = tmp.wMonth,
						c.wUseRID = tmp.wUseRID,
						c.wIOUAmtHKD = tmp.wIOUAmtHKD,
						c.wSettleIOUAmtHKD = tmp.wSettleIOUAmtHKD,
						c.wReturnMRate = tmp.wReturnMRate,
						c.wAgentCount = tmp.wAgentCount,
						c.wActiveCount = tmp.wActiveCount,
						c.wLoseCount = tmp.wLoseCount,
						c.wActiveRate = tmp.wActiveRate,
						c.wCurDateTime = tmp.wCurDateTime,
						c.wUpdDt = tmp.wUpdDt,
						c.wUpdBy = tmp.wUpdBy
					FROM 
					eMDPerformanceTran c INNER JOIN #sDataSet_eMDPerformanceTran tmp ON c.RowID = tmp.RowID

				END
				ELSE IF @sActionType = 'D' BEGIN
	        		-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END

			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_eMDPerformanceTran
	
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
