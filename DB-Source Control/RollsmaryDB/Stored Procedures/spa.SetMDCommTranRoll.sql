SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDCommTranRoll]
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

	set @pXML = convert(xml,N'<DataSet><Record RowID="10000000010000" wYear="2018" wMonth="07" wUsrRID="1000000261" wCurrCode="HKD" wLocation="testingLocation"  wType="A"  wWinLossType="W"  wRollCashAmt="30"  wRollIOUAmt="50" RecordState="I" /></DataSet>')

	exec [spa].[SetMDCommTranRoll] @pXML,10,'',@pErrCode,@pErrMsg
	*/

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDCommTranRoll', -- For RowID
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
	    #sDataSet_eMDCommTranRoll
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wUsrRID BIGINT,
		wCurrCode VARCHAR(3),
		wLocation VARCHAR(50),
		wType VARCHAR(1),
		wWinLossType VARCHAR(1),
		wRollCashAmt numeric(22, 4),
		wRollIOUAmt numeric(22, 4),
		wRollCashAmtHKD numeric(22, 4),
		wRollIOUAmtHKD numeric(22, 4),
		wRollCashCommAmt numeric(22, 4),
		wRollIOUCommAmt numeric(22, 4),
		wMiss_RollCashAmtHKD numeric(22,4),
		wMiss_RollIOUAmtHKD numeric(22,4),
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
	        
	   	SET @sLoopStart = 1;
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDCommTranRoll;

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType = RecordState FROM #sDataSet_eMDCommTranRoll WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDCommTranRoll SET RowID = @sRowID;

					INSERT INTO eMDCommTranRoll (
							RowID ,
                           wYear ,
                           wMonth ,
                           wUsrRID ,
                           wCurrCode ,
                           wLocation ,
                           wType ,
                           wWinLossType ,
                           wRollCashAmt ,
                           wRollIOUAmt ,
                           wRollCashAmtHKD ,
                           wRollIOUAmtHKD ,
                           wRollCashCommAmt ,
                           wRollIOUCommAmt,
						   wMiss_RollCashAmtHKD,
					       wMiss_RollIOUAmtHKD 
					)
					SELECT 
						RowID,
						wYear,
						wMonth,
						wUsrRID,
						wCurrCode,
						wLocation,
						wType,
						wWinLossType,
						wRollCashAmt,
						wRollIOUAmt,
						wRollCashAmtHKD,
						wRollIOUAmtHKD,
						wRollCashCommAmt,
						wRollIOUCommAmt,
						wMiss_RollCashAmtHKD,
					    wMiss_RollIOUAmtHKD 
						FROM #sDataSet_eMDCommTranRoll WHERE wRowNum = @sLoopStart;

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE c SET
						c.wYear = tmp.wYear,
						c.wMonth = tmp.wMonth,
						c.wUsrRID = tmp.wUsrRID,
						c.wCurrCode = tmp.wCurrCode,
						c.wLocation = tmp.wLocation,
						c.wType = tmp.wType,
						c.wWinLossType = tmp.wWinLossType,
						c.wRollCashAmt = tmp.wRollCashAmt,
						c.wRollIOUAmt = tmp.wRollIOUAmt,
						c.wRollCashAmtHKD = tmp.wRollCashAmtHKD,
						c.wRollIOUAmtHKD = tmp.wRollIOUAmtHKD,
						c.wRollCashCommAmt = tmp.wRollCashCommAmt,
						c.wRollIOUCommAmt = tmp.wRollIOUCommAmt,
						c.wMiss_RollCashAmtHKD= tmp.wMiss_RollCashAmtHKD,
					    c.wMiss_RollIOUAmtHKD = tmp.wMiss_RollIOUAmtHKD
					FROM 
					eMDCommTranRoll c INNER JOIN #sDataSet_eMDCommTranRoll tmp ON c.RowID = tmp.RowID

				END
				ELSE IF @sActionType = 'D' BEGIN
	        		--DELETE [dbo].[mBank] WHERE RowID IN (SELECT RowID FROM #sDataSet);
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
	        	#sDataSet_eMDCommTranRoll
	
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
