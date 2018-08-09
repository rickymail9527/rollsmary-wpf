SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****80- mAgentRemarkHis ****/
CREATE PROCEDURE [spa].[SetAgentRemarkHis]
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pReturnRID		BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mAgentRemarkHis', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,

		@sCrtBy					BIGINT,
		@sCrtDept				VARCHAR(30);

	DECLARE @sRemarkHisXmlNew	 XML, --TranLog
			@sRemarkHisXmlOrg	 XML --TranLog
		
	DECLARE @sUserLineGrp_Org nvarchar(10),
			@sUserLineGrp_Upd nvarchar(10)

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE @sInsertedRowId TABLE(
		RowID		BIGINT
	);

	--SELECT * FROM @sReturnRowID RETURN

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  mAgentRemarkHis
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCurDateTime datetime2(7),
	                wForCompNo int,wRemark nvarchar(2000),wLocation nvarchar(200),wImportance smallint,wExpireDatetime datetime2(7),
	                wCrtBy bigint,wUserLineGrp nvarchar(10),wType varchar(10),wUpdBy bigint,wUpdDt datetime2(7),
	                wCrtDept varchar(30), wForFunction varchar(200)
	)

	SELECT TOP 1  @pReturnRID  = RowID 
		FROM #sDataSet; 
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

	    IF @pActionType = 'I' BEGIN
			---- Set RowID by Sequence
			--UPDATE #sDataSet SET RowID = 0;
			--SELECT @sRecCount = COUNT(*) FROM #sDataSet
			--WHILE @sRuningIndex <= @sRecCount BEGIN
			--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

			--	UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	  --          SET @sRuningIndex = @sRuningIndex + 1;
			--END    		        

			-- MAIN Logic here, example here is inserting dataset to mAgentRemarkHis
			--SET IDENTITY_INSERT [dbo].[mAgentRemarkHis] ON;
			SET @sRuningIndex = 1;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @sCrtBy = wCrtBy, @sCrtDept = wCrtDept
					FROM #sDataSet WHERE wRowNum = @sRuningIndex;

				IF ISNULL(@sCrtBy,0) > 0
					SELECT @sCrtDept = wDept FROM [dbo].[mUsr] WHERE RowID = @sCrtBy;

				INSERT INTO 
					[dbo].[mAgentRemarkHis](wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,
						wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime,
						wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,
						wCrtDept, wForFunction)
				OUTPUT inserted.RowID INTO @sInsertedRowId(RowID)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('mAgentRemarkHis','','N','N','N','') to get below string
					wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,
						wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime,
						wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,
						@sCrtDept, wForFunction
				FROM
					#sDataSet WHERE wRowNum = @sRuningIndex;

				SELECT @sRowID = MAX(RowID) FROM @sInsertedRowId;

				UPDATE #sDataSet SET  RowID = @sRowID
					WHERE wRowNum = @sRuningIndex;

				SET @sRuningIndex = @sRuningIndex + 1;
			END
			SET @pReturnRID = @sRowID;
			--SET IDENTITY_INSERT [dbo].[mAgentRemarkHis] OFF;
	    END
	    ELSE IF @pActionType = 'U' BEGIN

			--Get Orig Data for TranLog
			SELECT @sRemarkHisXmlOrg = 
				(SELECT c.*
				FROM [dbo].[mAgentRemarkHis] c   INNER JOIN
	            	#sDataSet tmp ON c.RowID = tmp.RowID
					FOR XML RAW('Record'), ROOT('DataSet'));

			--Check User Line Grp
			SELECT @sUserLineGrp_Org=ct.wUserLineGrp 
			FROM
	            [dbo].[mAgentRemarkHis] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID

			SELECT @sUserLineGrp_Upd=u.wLineGrp
			FROM
				#sDataSet tmp
			INNER JOIN
				mUsr u ON tmp.wUpdBy = u.RowID

			IF (@sUserLineGrp_Org != @sUserLineGrp_Upd) BEGIN
				SET @pErrCode = 1;
				RAISERROR ('用戶線組不同, 不能修改', 16, 1);				
			END

	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				ct
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mAgentRemarkHis','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wAgentCodeIn = tmp.wAgentCodeIn,wCurDateTime = tmp.wCurDateTime,wForCompNo = tmp.wForCompNo,
	                wRemark = tmp.wRemark,wLocation = tmp.wLocation,wImportance = tmp.wImportance,wExpireDatetime = tmp.wExpireDatetime,wCrtBy = tmp.wCrtBy,
	                wUserLineGrp = tmp.wUserLineGrp,wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wCrtDept = tmp.wCrtDept, wForFunction = tmp.wForFunction
	        FROM
	            [dbo].[mAgentRemarkHis] ct 
	        INNER JOIN
	            #sDataSet tmp ON ct.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mAgentRemarkHis] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		--Tran Log
		SELECT @sRemarkHisXmlNew =
			(SELECT c.*
				FROM #sDataSet AS c 						
				FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[ProcessTranLog] 'mAgentRemarkHis', NULL, @pActionType, @sRemarkHisXmlNew, @sRemarkHisXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				


		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet

		select * from #sDataSet

		/*************************************************/
		/******* Sync to CRM API                         */
		/************************************************/		
		declare @dAgentCodeIn varchar(14)
		declare @sAgentType varchar(50)
		Select Top 1 @dAgentCodeIn=wAgentCodeIn FROM #sDataSet
		SET @sAgentType = isnull((Select wType From mAgent Where wAgentCodeIn=@dAgentCodeIn),'')
		IF @sAgentType IN ('AGENT', 'AUTH') BEGIN
			declare @dSyncCRMUrl nvarchar(3000)
			declare @dSyncUrl nvarchar(3000)		
			--declare @dXmlRowId bigint
			declare @dErrCode int
			declare @dErrMsg  nvarchar(200)
			declare @dActionType varchar(1)
			declare @dCurDt					AS datetime = GETDATE(),
					@dCurYearMth			AS varchar(6),
					@dSettleExcludeLineGrp	AS nvarchar(40),									
					@dPushVerNo				AS nvarchar(100),
					@dCRMLicKey				AS varchar(40) = '',
					@dApiName				AS varchar(50) = 'CRM_API_',
					@dDataXml				AS xml,								
					@dDataStr				AS nvarchar(max) = ''
			--set @dXmlRowId=null
			set @dSyncCRMUrl =null
			set @pErrCode =0
			set @pErrMsg =''
			set @pActionType=@pActionType
			set @dSyncCRMUrl =null
			set @dCRMLicKey  =null
			SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
			SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
			IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
			BEGIN				
				--SELECT TOP 1 @dAgentCodeIn=wAgentCodeIn FROM [dbo].[mAgentRemarkHis] WHERE RowID = @pReturnRID

				SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
				SET @dApiName = @dApiName + 'Agent'
				--SET @dDataStr = 'AgentId='+@dAgentCodeIn
				SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'
				EXEC [spa].[WriteApiLog] 
					@pCompNo = @pMainCompNo,
					@pApiName = @dApiName,
					@pQueryStr = @dSyncUrl,
					@pPostData = @dDataStr,
					@pTranType = 'O',
					@pSrc = 'MARY',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @dAgentCodeIn,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = 'SYNC',
					@pRtnCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT
			END
		END
		/**********************************************************/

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
