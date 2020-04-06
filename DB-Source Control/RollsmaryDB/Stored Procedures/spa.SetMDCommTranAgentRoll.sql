SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDCommTranAgentRoll]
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
	    @sThisTableName			VARCHAR(50) = 'eMDCommTranAgentRoll', -- For RowID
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
	    #sDataSet_eMDCommTranAgentRoll
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wUsrRiD BIGINT,
		wTeamRID BIGINT,
		wLvlAgentCodeIn  varchar(14),
		wCurrCode VARCHAR(3),
		wLocation VARCHAR(50),
		wYearMth VARCHAR(6),
		wType CHAR(1),
		wWinLossType CHAR(1),
		wSourceType VARCHAR(10),
		wRollAmt NUMERIC(22, 4),
		wRollAmtHKD NUMERIC(22, 4) ,
		wRollComm NUMERIC(22, 4),
		wIsMiss CHAR(1)	,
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
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDCommTranAgentRoll;

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType = RecordState FROM #sDataSet_eMDCommTranAgentRoll WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDCommTranAgentRoll SET RowID = @sRowID;

					INSERT INTO eMDCommTranAgentRoll (
							RowID ,
                         	wUsrRiD ,
							wTeamRID ,
							wLvlAgentCodeIn  ,
							wCurrCode ,
							wLocation ,
							wYearMth ,
							wType ,
							wWinLossType ,
							wSourceType ,
							wRollAmt ,
							wRollAmtHKD ,
							wRollComm ,
							wIsMiss 	
					)
					SELECT 
						RowID,
						wUsrRiD ,
						wTeamRID ,
						wLvlAgentCodeIn  ,
						wCurrCode ,
						wLocation ,
						wYearMth ,
						wType ,
						wWinLossType ,
						wSourceType ,
						wRollAmt ,
						wRollAmtHKD ,
						wRollComm ,
						wIsMiss 
						FROM #sDataSet_eMDCommTranAgentRoll WHERE wRowNum = @sLoopStart;

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update				
					UPDATE c SET					
						c.wUsrRiD = tmp.wUsrRiD,
						c.wTeamRID =tmp.wTeamRID,
						c.wLvlAgentCodeIn  = tmp.wLvlAgentCodeIn,
						c.wCurrCode =tmp.wCurrCode,
						c.wLocation =tmp.wLocation,
						c.wYearMth =tmp.wYearMth,
						c.wType =tmp.wType,
						c.wWinLossType =tmp.wWinLossType,
						c.wSourceType =tmp.wSourceType,
						c.wRollAmt =tmp.wRollAmt,
						c.wRollAmtHKD =tmp.wRollAmtHKD,
						c.wRollComm =tmp.wRollComm,
						c.wIsMiss =tmp.wIsMiss
					FROM 
					eMDCommTranAgentRoll c INNER JOIN #sDataSet_eMDCommTranAgentRoll tmp ON c.RowID = tmp.RowID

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
	        	#sDataSet_eMDCommTranAgentRoll
	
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
