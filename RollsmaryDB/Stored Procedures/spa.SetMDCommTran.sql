SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetMDCommTran]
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

	set @pXML = convert(xml,N'<DataSet><Record RowID="10000000010000" wYear="2019" wMonth="07" wUsrRID="1000000261" wTeamRID="10000000010000" wOrgCashCommAmt="10.01" wOrgIOUCommAmt="20.01" wOrgCashRoleCommAmt="10.01" wOrgIOURoleCommAmt="10.01" wMRateIOUCommAmt="10.5" wReturnIOUCommAmt="20.5" wFinalCashCommAmt="10.5" wFinalIOUCommAmt="20.5" wCurDateTime="2018-07-23 15:28:12.153" wUpdDt="2018-07-23 15:28:12.153" wUpdBy="1000000261" RecordState="I" /></DataSet>')

	exec [spa].[SetMDCommTran] @pXML,10,'',@pErrCode output,@pErrMsg output

	select @pErrCode,@pErrMsg

	*/

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eMDCommTran', -- For RowID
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
	    #sDataSet_eMDCommTran
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT ,
		wYear CHAR(4),
		wMonth CHAR(2),
		wUsrRID BIGINT,
		wTeamRID BIGINT,
		wOrgCashCommAmt numeric(18, 4),
		wOrgIOUCommAmt numeric(18, 4),
		wOrgCashRoleCommAmt numeric(18, 4),
		wOrgIOURoleCommAmt numeric(18, 4),
		wMRateIOUCommAmt numeric(18, 4),
		wReturnIOUCommAmt numeric(18, 4),
		wFinalCashCommAmt numeric(18, 4),
		wFinalIOUCommAmt numeric(18, 4),
		wFinalRoleCommAmt numeric(18, 4),
		wOp_OrgIOUCommAmt numeric(18, 4),
		wOp_ReturnIOUCommAmt numeric(18, 4),
		wOp_FinalIOUCommAmt numeric(18, 4),
		wOp_FinalRoleCommAmt numeric(18, 4),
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
	        
	   	SET @sLoopStart = 1;
		SELECT @sRecCount = COUNT(*) FROM #sDataSet_eMDCommTran;

			WHILE (@sLoopStart <= @sRecCount)			 
			BEGIN
				SELECT @sActionType = RecordState FROM #sDataSet_eMDCommTran WHERE wRowNum = @sLoopStart;

				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_eMDCommTran SET RowID = @sRowID, wCurDateTime = GETDATE()

					INSERT INTO dbo.eMDCommTran
					(
					    RowID,
					    wYear,
					    wMonth,
					    wUsrRID,
						wTeamRID,
					    wOrgCashCommAmt,
					    wOrgIOUCommAmt,
						wOrgCashRoleCommAmt,
						wOrgIOURoleCommAmt,
					    wMRateIOUCommAmt,
					    wReturnIOUCommAmt,
					    wFinalCashCommAmt,
					    wFinalIOUCommAmt,
						wFinalRoleCommAmt,
						wOp_OrgIOUCommAmt,
						wOp_ReturnIOUCommAmt,
						wOp_FinalIOUCommAmt,
						wOp_FinalRoleCommAmt,
					    wCurDateTime,
					    wUpdDt,
					    wUpdBy
					)
					SELECT 
						RowID,
						wYear,
						wMonth,
						wUsrRID,
						wTeamRID,
						wOrgCashCommAmt,
						wOrgIOUCommAmt,
						wOrgCashRoleCommAmt,
						wOrgIOURoleCommAmt,
						wMRateIOUCommAmt,
						wReturnIOUCommAmt,
						wFinalCashCommAmt,
						wFinalIOUCommAmt,
						wFinalRoleCommAmt,
						wOp_OrgIOUCommAmt,
						wOp_ReturnIOUCommAmt,
						wOp_FinalIOUCommAmt,
						wOp_FinalRoleCommAmt,
						wCurDateTime,
						wUpdDt,
						wUpdBy
						FROM #sDataSet_eMDCommTran WHERE wRowNum = @sLoopStart

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE c SET
						c.wYear = tmp.wYear,
						c.wMonth = tmp.wMonth,
						c.wUsrRID = tmp.wUsrRID,
						c.wTeamRID = tmp.wTeamRID,
						c.wOrgCashCommAmt = tmp.wOrgCashCommAmt,
						c.wOrgIOUCommAmt = tmp.wOrgIOUCommAmt,
						c.wOrgCashRoleCommAmt = tmp.wOrgCashRoleCommAmt,
						c.wOrgIOURoleCommAmt = tmp.wOrgIOURoleCommAmt,
						c.wMRateIOUCommAmt = tmp.wMRateIOUCommAmt,
						c.wReturnIOUCommAmt = tmp.wReturnIOUCommAmt,
						c.wFinalCashCommAmt = tmp.wFinalCashCommAmt,
						c.wFinalIOUCommAmt = tmp.wFinalIOUCommAmt,
						c.wFinalRoleCommAmt = tmp.wFinalRoleCommAmt,
						c.wOp_OrgIOUCommAmt = tmp.wOp_OrgIOUCommAmt,
						c.wOp_ReturnIOUCommAmt = tmp.wOp_ReturnIOUCommAmt,
						c.wOp_FinalIOUCommAmt = tmp.wOp_FinalIOUCommAmt,
						c.wOp_FinalRoleCommAmt = tmp.wOp_FinalRoleCommAmt,
						c.wCurDateTime = tmp.wCurDateTime,
						c.wUpdDt = tmp.wUpdDt,
						c.wUpdBy = tmp.wUpdBy
					FROM 
						eMDCommTran c INNER JOIN #sDataSet_eMDCommTran tmp ON c.RowID = tmp.RowID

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
	        	#sDataSet_eMDCommTran
	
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
