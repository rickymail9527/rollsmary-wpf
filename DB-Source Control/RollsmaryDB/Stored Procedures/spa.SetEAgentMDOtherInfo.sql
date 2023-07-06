SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetEAgentMDOtherInfo]
	(
	    @pXML		    XML,
	    @pMainCompNo	INT,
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
		    wRefRID,
		    wCategory,
		    wSeq,
		    wStartDateTime,
		    wEndDateTime,
		    wOtherComp,
		    wAgentCode,
		    wOperateTopAmt,
		    wOperateAvgAmt,
		    wCurrCode,
		    wRollingMonthAmt,
		    wDetailRemark,
		    wDetailValue,
		    wCreditAmt,
		    wOutstandingAmt,
		    wCreditDate,
		    wCreditItem,
		    wFollowBy
		*/
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

		BEGIN TRY

			--  Set_SetUsrSMSTel
			SELECT
				wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
				*
			INTO
				#sDataSet_SetAgentMDOtherInfo
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				RowID BIGINT, 
				wRefRID bigint,
				wCategory VARCHAR(30), 
				wSeq int,
				wStartDateTime datetime2(7),
				wEndDateTime datetime2(7),
				wOtherComp NVARCHAR(50), 
				wOtherCasino NVARCHAR(50), 
				wCapitalAmt numeric(18, 4),
				wAgentCode nvarchar(50),
				wOperateTopAmt numeric(18,4),
				wOperateAvgAmt numeric(18,4),
				wCurrCode varchar(3),
				wRollingMonthAmt numeric(22,4),
				wDetailRemark NVARCHAR(1000),
				wDetailValue nvarchar(50),
				wCreditAmt numeric(18,4),
				wOutstandingAmt numeric(18,4),
				wCreditDay int,
				wCreditDate date,
				wCreditItem varchar(15),
				wFollowBy bigint,
				wUpdBy BIGINT,
                wUpdDt datetime2(7),
                wRemark NVARCHAR(4000),
				RecordState VARCHAR(1)
			)
					    

	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetAgentMDOtherInfo))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo WHERE wRowNum = @sLoopStart) = 'I' BEGIN
					
						EXEC SUNERP.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
						
						INSERT INTO [SUNERP].[dbo].[AgentMDOtherInfo](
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
                            Remark
							)
						SELECT
							@sRowID,
							wRefRID,
							wCategory,
							wSeq,
							wStartDateTime,
							wEndDateTime,
							wOtherComp,
							wOtherCasino,
							wCapitalAmt,
							wAgentCode,
							wOperateTopAmt,
							wOperateAvgAmt,
							wCurrCode,
							wRollingMonthAmt,
							wDetailRemark,
							wDetailValue,
							wCreditAmt,
							wOutstandingAmt,
							wCreditDay,
							wCreditDate,
							wCreditItem,
							wFollowBy,
							wUpdBy,
                            wUpdDt,
                            wRemark
						FROM
							#sDataSet_SetAgentMDOtherInfo dss
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo where wRowNum = @sLoopStart) = 'U' BEGIN

       					--2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
						UPDATE 
							eami
						SET
							RefRID = tmp.wRefRID,
							Category = tmp.wCategory,
							Seq = tmp.wSeq,
							StartDateTime = tmp.wStartDateTime,
							EndDateTime = tmp.wEndDateTime,
							OtherComp = tmp.wOtherComp,
							OtherCasino = tmp.wOtherCasino,
							CapitalAmt = tmp.wCapitalAmt,
							AgentCode = tmp.wAgentCode,
							OperateTopAmt = tmp.wOperateTopAmt,
							OperateAvgAmt = tmp.wOperateAvgAmt,
							CurrCode = tmp.wCurrCode,
							RollingMonthAmt = tmp.wRollingMonthAmt,
							DetailRemark = tmp.wDetailRemark,
							DetailValue = tmp.wDetailValue,
							CreditAmt = tmp.wCreditAmt,
							OutstandingAmt = tmp.wOutstandingAmt,
							CreditDay = tmp.wCreditDay,
							CreditDate = tmp.wCreditDate,
							CreditItem = tmp.wCreditItem,
							FollowBy = tmp.wFollowBy,
							UpdBy =  tmp.wUpdBy,
                            UpdDt = tmp.wUpdDt,
                            Remark = tmp.wRemark
						FROM
	            			[SUNERP].[dbo].[AgentMDOtherInfo] eami 
						INNER JOIN
	            			#sDataSet_SetAgentMDOtherInfo tmp ON tmp.wRowNum = @sLoopStart AND eami.RowID = tmp.RowID


					END
					ELSE IF (SELECT RecordState FROM #sDataSet_SetAgentMDOtherInfo where wRowNum = @sLoopStart) = 'D' BEGIN

						--Delete mean update wExpireDate to now

						DELETE eami
						FROM 							
	            			[SUNERP].[dbo].[AgentMDOtherInfo] eami 
						INNER JOIN
	            			#sDataSet_SetAgentMDOtherInfo tmp ON tmp.wRowNum = @sLoopStart AND eami.RowID = tmp.RowID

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
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSet_SetAgentMDOtherInfo') IS NOT NULL 
			DROP TABLE #sDataSet_SetAgentMDOtherInfo
	END


GO
