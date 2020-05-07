SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDCommRateTran]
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

	set @pXML = convert(xml,N'<DataSet><Record RowID="10000000010000" wYear="2018" wMonth="07" wUsrRID="1000000261" wIOUAmtHKD="10.01" wSettleIOUAmtHKD="10.01"  wReturnMRate="5.01"  wAgentCount="2"  wActiveCount="3"  wLoseCount="4"  wActiveRate="5.05"  wCurDateTime="2018-07-24 10:06:20.770" wUpdDt="2018-07-24 10:06:52.853"  wUpdBy="1000000261" RecordState="I" /></DataSet>')

	exec [spa].[SetMDCommRateTran] @pXML,10,'',@pErrCode,@pErrMsg
	*/

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDCommRateTran', -- For RowID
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
	    #sDataSet_eMDCommRateTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wYear VARCHAR(4),
		wMonth VARCHAR(2),
		wUsrRID BIGINT,
		wIOUAmtHKD numeric(22, 4),
		wOp_IOUAmtHKD numeric(22, 4),
		wSettleIOUAmtHKD numeric(22, 4),
		wReturnMRate numeric(22, 6),
		wAgentCount INT,
		wActiveCount INT,
		wCreditRatioTargetCount INT,
		wLoseCount INT,
		wActiveRate numeric(12, 6),
		wCurDateTime DATETIME2(7),
		wUpdDt DATETIME2(7),
		wUpdBy BIGINT,
		wMissAgentCount INT,
		wMissAgentRate NUMERIC(12,6),
		wMissAgentRollHKD NUMERIC(22,4),
		wNonMissAgentCount INT,
		wNonMissAgentRate NUMERIC(12,6),
		wNonMissAgentRollHKD NUMERIC(22,4),
		wPreLost1Count INT,
		wPreLost2Count INT,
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
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDCommRateTran;

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType = RecordState FROM #sDataSet_eMDCommRateTran WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDCommRateTran SET RowID = @sRowID, wCurDateTime = GETDATE();


					INSERT INTO eMDCommRateTran	(
						   RowID ,
                           wYear ,
                           wMonth ,
                           wUsrRID ,
                           wIOUAmtHKD ,
						   wOp_IOUAmtHKD,
                           wSettleIOUAmtHKD ,
                           wReturnMRate ,
                           wAgentCount ,
                           wActiveCount ,
						   wCreditRatioTargetCount,
                           wLoseCount ,
                           wActiveRate ,
                           wCurDateTime ,
                           wUpdDt ,
                           wUpdBy,
						   wMissAgentCount,
						   wMissAgentRate ,
						   wMissAgentRollHKD ,
						   wNonMissAgentCount ,
						   wNonMissAgentRate ,
						   wNonMissAgentRollHKD,
						   wPreLost1Count,
						   wPreLost2Count 
						   )
					SELECT 
						RowID,
						wYear,
						wMonth,
						wUsrRID,
						wIOUAmtHKD,
						wOp_IOUAmtHKD,
						wSettleIOUAmtHKD,
						wReturnMRate,
						wAgentCount,
						wActiveCount,
						wCreditRatioTargetCount,
						wLoseCount,
						wActiveRate,
						wCurDateTime,
						wUpdDt,
						wUpdBy,
						wMissAgentCount,
						wMissAgentRate ,
						wMissAgentRollHKD ,
						wNonMissAgentCount ,
						wNonMissAgentRate ,
						wNonMissAgentRollHKD,
						wPreLost1Count,
						wPreLost2Count 
						FROM #sDataSet_eMDCommRateTran WHERE wRowNum = @sLoopStart
				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE c SET
						c.wYear = tmp.wYear,
						c.wMonth = tmp.wMonth,
						c.wUsrRID = tmp.wUsrRID,
						c.wIOUAmtHKD = tmp.wIOUAmtHKD,
						c.wOp_IOUAmtHKD = tmp.wOp_IOUAmtHKD,
						c.wSettleIOUAmtHKD = tmp.wSettleIOUAmtHKD,
						c.wReturnMRate = tmp.wReturnMRate,
						c.wAgentCount = tmp.wAgentCount,
						c.wActiveCount = tmp.wActiveCount,
						c.wCreditRatioTargetCount = tmp.wCreditRatioTargetCount,
						c.wLoseCount = tmp.wLoseCount,
						c.wActiveRate = tmp.wActiveRate,
						c.wCurDateTime = tmp.wCurDateTime,
						c.wUpdDt = tmp.wUpdDt,
						c.wUpdBy = tmp.wUpdBy,
						c.wMissAgentCount= tmp.wMissAgentCount,
						c.wMissAgentRate =tmp.wMissAgentRate,
						c.wMissAgentRollHKD  =tmp.wMissAgentRollHKD,
						c.wNonMissAgentCount=  tmp.wNonMissAgentCount,
						c.wNonMissAgentRate=  tmp.wNonMissAgentRate,
						c.wNonMissAgentRollHKD = tmp.wNonMissAgentRollHKD,
						c.wPreLost1Count = tmp.wPreLost1Count,
						c.wPreLost2Count = tmp.wPreLost2Count
					FROM 
					eMDCommRateTran c INNER JOIN #sDataSet_eMDCommRateTran tmp ON c.RowID = tmp.RowID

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
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_eMDCommRateTran
	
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
