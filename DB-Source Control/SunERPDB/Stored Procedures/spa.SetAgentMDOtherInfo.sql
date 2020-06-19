SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentMDOtherInfo]
(
	@pXML		    XML,
	@pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pRtnTable		CHAR(1) = 'Y'
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'AgentMDOtherInfo', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now()
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	--DBML
		
	--SELECT RowID FROM @sReturnRowID
	--RETURN;

	/*
		RowID,
		RefRID,
		Category,
		Seq,
		StartDateTime,
		EndDateTime,
		OtherComp,
		AgentCode,
		OperateTopAmt,
		OperateAvgAmt,
		CurrCode,
		RollingMonthAmt,
		DetailRemark,
		DetailValue,
		CreditAmt,
		OutstandingAmt,
		CreditDate,
		CreditItem,
		FollowBy
	*/
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	BEGIN TRY

		--  Set_SetUsrSMSTel
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSet_SetAgentMDOtherInfo
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, 
			RefRID bigint,
			Category VARCHAR(30), 
			Seq int,
			StartDateTime datetime2(7),
			EndDateTime datetime2(7),
			OtherComp NVARCHAR(50), 
			OtherCasino NVARCHAR(50), 
			CapitalAmt numeric(18, 4),
			AgentCode nvarchar(50),
			OperateTopAmt numeric(18,4),
			OperateAvgAmt numeric(18,4),
			CurrCode varchar(3),
			RollingMonthAmt numeric(22,4),
			DetailRemark NVARCHAR(1000),
			DetailValue nvarchar(50),
			CreditAmt numeric(18,4),
			OutstandingAmt numeric(18,4),
			CreditDay int,
			CreditDate date,
			CreditItem varchar(15),
			FollowBy bigint,
			UpdBy BIGINT,
            UpdDt datetime2(7),
            Remark NVARCHAR(4000),
			GamblingType VARCHAR(30),
			RecordState VARCHAR(1)
		)
					    

	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAgentMDOtherInfo))
			BEGIN

				IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo WHERE RowNum = @sLoopStart) = 'I' BEGIN
					
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
					INSERT INTO [dbo].[AgentMDOtherInfo](
						RowID,
						RefRID,
						Category,
						Seq,
						StartDateTime,
						EndDateTime,
						OtherComp,
						OtherCasino,
						CapitalAmt,
						AgentCode,
						OperateTopAmt,
						OperateAvgAmt,
						CurrCode,
						RollingMonthAmt,
						DetailRemark,
						DetailValue,
						CreditAmt,
						OutstandingAmt,
						CreditDay,
						CreditDate,
						CreditItem,
						FollowBy,
					    UpdBy,
                        UpdDt,
                        Remark,
						GamblingType
						)
					SELECT
						@sRowID,
						RefRID,
						Category,
						Seq,
						StartDateTime,
						EndDateTime,
						OtherComp,
						OtherCasino,
						CapitalAmt,
						AgentCode,
						OperateTopAmt,
						OperateAvgAmt,
						CurrCode,
						RollingMonthAmt,
						DetailRemark,
						DetailValue,
						CreditAmt,
						OutstandingAmt,
						CreditDay,
						CreditDate,
						CreditItem,
						FollowBy,
						@pUpdBy,
                        @sUpdDt,
                        Remark,
						CASE GamblingType WHEN '-1' THEN '' ELSE dss.GamblingType END
					FROM
						#sDataSet_SetAgentMDOtherInfo dss
					WHERE 
						RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo where RowNum = @sLoopStart) = 'U' BEGIN

       				--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
					UPDATE 
						eami
					SET
						RefRID = tmp.RefRID,
						Category = tmp.Category,
						Seq = tmp.Seq,
						StartDateTime = tmp.StartDateTime,
						EndDateTime = tmp.EndDateTime,
						OtherComp = tmp.OtherComp,
						OtherCasino = tmp.OtherCasino,
						CapitalAmt = tmp.CapitalAmt,
						AgentCode = tmp.AgentCode,
						OperateTopAmt = tmp.OperateTopAmt,
						OperateAvgAmt = tmp.OperateAvgAmt,
						CurrCode = tmp.CurrCode,
						RollingMonthAmt = tmp.RollingMonthAmt,
						DetailRemark = tmp.DetailRemark,
						DetailValue = tmp.DetailValue,
						CreditAmt = tmp.CreditAmt,
						OutstandingAmt = tmp.OutstandingAmt,
						CreditDay = tmp.CreditDay,
						CreditDate = tmp.CreditDate,
						CreditItem = tmp.CreditItem,
						FollowBy = tmp.FollowBy,
						UpdBy =  @pUpdBy,
                        UpdDt = @sUpdDt,
                        Remark = tmp.Remark,
						GamblingType = CASE tmp.GamblingType WHEN '-1' THEN eami.GamblingType ELSE tmp.GamblingType END
					FROM
	            		[dbo].[AgentMDOtherInfo] eami 
					INNER JOIN
	            		#sDataSet_SetAgentMDOtherInfo tmp ON tmp.RowNum = @sLoopStart AND eami.RowID = tmp.RowID


				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo where RowNum = @sLoopStart) = 'D' BEGIN

					--Delete mean update wExpireDate to now

					DELETE eami
					FROM 							
	            		[dbo].[AgentMDOtherInfo] eami 
					INNER JOIN
	            		#sDataSet_SetAgentMDOtherInfo tmp ON tmp.RowNum = @sLoopStart AND eami.RowID = tmp.RowID

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END


		-- Return RowID affected
		IF (@pRtnTable = 'Y')
		BEGIN
			SELECT
	        	RowID = RowID
			FROM
	        	#sDataSet_SetAgentMDOtherInfo
		END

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

		PRINT @sErrorNum
		PRINT @sCatchErrorMessage

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_SetAgentMDOtherInfo') IS NOT NULL 
		DROP TABLE #sDataSet_SetAgentMDOtherInfo
END


GO
