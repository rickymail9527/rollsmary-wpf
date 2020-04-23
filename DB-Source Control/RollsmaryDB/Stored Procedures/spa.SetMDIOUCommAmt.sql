SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDIOUCommAmt]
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

	set @pXML = convert(xml,N'<DataSet><Record RowID="10000000010000" wFollowUsrRid="1000000262" wRefRID="1000000262" wRefNo="08180723" wMType="TestMType1" wOrgCommAmt="2000" RecordState="U" /></DataSet>')

	exec [spa].[SetMDIOUCommAmt] @pXML,10,'',@pErrCode,@pErrMsg
	*/

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDIOUCommAmt', -- For RowID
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
	    
	SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,
		   *
	INTO #sDataSet_eMDIOUCommAmt
	FROM
		OPENXML(@sDocHandle, 'DataSet/Record', 1)
		WITH
		(
			RowID BIGINT,
			wYear VARCHAR(4),
			wMonth VARCHAR(2),
			wFollowUsrRid BIGINT,
			wRefRID BIGINT,
			wRefNo VARCHAR(15),
			wMType VARCHAR(50),
			wOrgCommAmt NUMERIC(18, 4),
			wAmount NUMERIC(18, 4),
			wAmountHKD NUMERIC(18, 4),
			wTotSetAmt NUMERIC(18, 4),
			wTotSetAmtHKD NUMERIC(18, 4),
			wIsCurMthIOU CHAR(1),
			RecordState CHAR(1)
		);
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	   	SET @sLoopStart = 1;
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDIOUCommAmt;

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType = RecordState FROM #sDataSet_eMDIOUCommAmt WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDIOUCommAmt SET RowID = @sRowID

					INSERT INTO dbo.eMDIOUCommAmt
					(
						RowID,
						wYear,
						wMonth,
						wFollowUsrRid,
						wRefRID,
						wRefNo,
						wMType,
						wOrgCommAmt,
						wAmount,
						wAmountHKD,
						wTotSetAmt,
						wTotSetAmtHKD,
						wIsCurMthIOU
					)					
					SELECT 
                        RowID,
                        wYear,
                        wMonth,
                        wFollowUsrRid,
                        wRefRID,
                        wRefNo,
                        wMType,
                        wOrgCommAmt,
                        wAmount,
                        wAmountHKD,
                        wTotSetAmt,
                        wTotSetAmtHKD,
                        wIsCurMthIOU
						FROM #sDataSet_eMDIOUCommAmt WHERE wRowNum = @sLoopStart
				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
				UPDATE c
				SET c.wYear = tmp.wYear,
					c.wMonth = tmp.wMonth,
					c.wFollowUsrRid = tmp.wFollowUsrRid,
					c.wRefRID = tmp.wRefRID,
					c.wRefNo = tmp.wRefNo,
					c.wMType = tmp.wMType,
					c.wOrgCommAmt = tmp.wOrgCommAmt,
					c.wAmount = tmp.wAmount,
					c.wAmountHKD = tmp.wAmountHKD,
					c.wTotSetAmt = tmp.wTotSetAmt,
					c.wTotSetAmtHKD = tmp.wTotSetAmtHKD,
					c.wIsCurMthIOU = tmp.wIsCurMthIOU
				FROM dbo.eMDIOUCommAmt AS c
				INNER JOIN #sDataSet_eMDIOUCommAmt AS tmp
					ON c.RowID = tmp.RowID;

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
	        	#sDataSet_eMDIOUCommAmt
	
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
