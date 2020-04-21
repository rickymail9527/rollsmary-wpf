SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****79- mCurrencyPeriod ****/
CREATE PROCEDURE [spa].[SetCurrencyPeriodBatch]
    (
      /* 貨幣匯率管理 */
      @pXML XML ,
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'mCurrencyPeriod' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sNow DATETIME2 = dbo.fnUTC8Now() ,
			@pActionType CHAR(1),
            @sLoopStart INT = 1;

        DECLARE @TmpRowID BIGINT ,
            @TmpType VARCHAR(10) ,
            @TmpDate DATE ,
            @TmpYearMth VARCHAR(6) ,
            @TmpCurrCode VARCHAR(3) ,
            @TmpToCurrCode VARCHAR(3);
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	    select * from @sReturnRowID

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mCurrencyPeriod
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wCompNo INT,wCageCodeIn VARCHAR(14),wCurrCode VARCHAR(3),wPeriodCodeIn VARCHAR(14),
	                    wFxRate NUMERIC(12, 6),wFxRateDivide NUMERIC(12, 6),wToCurrCode VARCHAR(3),wYearMth VARCHAR(6),
						wType VARCHAR(10), wDate DATE, wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1)
	    );

	BEGIN TRY
          IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
				BEGIN
                
					IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'I'
					BEGIN
						SELECT TOP 1 @TmpType = sds.wType, 
							@TmpDate = sds.wDate,
							@TmpYearMth = sds.wYearMth,
							@TmpCurrCode = sds.wCurrCode,
							@TmpToCurrCode = sds.wToCurrCode
						FROM #sDataSet sds
						WHERE wRowNum = @sLoopStart

						-- Check the currency is already exist then change the @pActionType to 'U'
						IF (SELECT COUNT(1)
							FROM dbo.mCurrencyPeriod mcp
							WHERE mcp.wType = @TmpType
								AND mcp.wCurrCode = @TmpCurrCode
								AND mcp.wToCurrCode = @TmpToCurrCode
								AND (
									(
										mcp.wYearMth = @TmpYearMth
										AND @TmpType = 'MONTH'
										)
									OR (
										mcp.wDate = @TmpDate
										AND @TmpType = 'DATE'
										)
									)
							) > 0
						BEGIN
							-- Get already exist Rowid
							SELECT TOP 1 @TmpRowID = mcp.RowID
							FROM dbo.mCurrencyPeriod mcp
							WHERE mcp.wType = @TmpType
								AND mcp.wCurrCode = @TmpCurrCode
								AND mcp.wToCurrCode = @TmpToCurrCode
								AND (
									(
										mcp.wYearMth = @TmpYearMth
										AND @TmpType = 'MONTH'
										)
									OR (
										mcp.wDate = @TmpDate
										AND @TmpType = 'DATE'
										)
									)

							--SET @pActionType = 'U'
							UPDATE #sDataSet SET RecordState = 'U' WHERE wRowNum = @sLoopStart

							--Update Temp Table RowID for update uesd
							UPDATE sds
							SET sds.RowID = @TmpRowID
							FROM #sDataSet sds
							WHERE wRowNum = @sLoopStart

						END
					END


					IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'I' BEGIN
						
								EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
									@sRowID OUTPUT;
					
								UPDATE  #sDataSet
								SET     RowID = @sRowID
								WHERE   wRowNum = @sLoopStart
			        
					-- MAIN Logic here, example here is inserting dataset to mCurrencyPeriod
						INSERT  INTO [dbo].[mCurrencyPeriod]
								( RowID ,
									wCompNo ,
									wCageCodeIn ,
									wCurrCode ,
									wPeriodCodeIn ,
									wFxRate ,
									wFxRateDivide ,
									wToCurrCode ,
									wYearMth ,
									wType,
									wDate,
									wUpdBy ,
									wUpdDt
								)
								SELECT
	            		-- Can use dbo.fnGetAllFieldNameInTable('mCurrencyPeriod','','N','N','N','') to get below string
										RowID ,
										wCompNo ,
										wCageCodeIn ,
										wCurrCode ,
										wPeriodCodeIn ,
										wFxRate ,
										wFxRateDivide ,
										wToCurrCode ,
										wYearMth ,
										wType ,
										wDate ,
										wUpdBy ,									
										@sNow
								FROM    #sDataSet
								WHERE   wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'U' BEGIN
					   IF EXISTS (   SELECT 1
								  FROM [dbo].[mCurrencyPeriod] ct
								  INNER JOIN #sDataSet tmp ON ct.wCurrCode = tmp.wCurrCode
														AND ISNULL(tmp.wDate, '') = ISNULL(ct.wDate, '')
														AND tmp.wToCurrCode = ct.wToCurrCode
														AND tmp.wType = ct.wType
														AND ISNULL(tmp.wYearMth, '') = ISNULL(ct.wYearMth, '')
								  WHERE tmp.wRowNum = @sLoopStart AND ct.RowID <> tmp.RowID
							   )
					   BEGIN
						  RAISERROR(N'同一日期/週期下, 貨幣和兌換貨幣不能重複。', 16, 1);
					   END;

						  UPDATE  ct
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('mCurrencyPeriod','','N','N','Y','tmp') to get below string
                                wCompNo = tmp.wCompNo ,
                                wCageCodeIn = tmp.wCageCodeIn ,
                                wCurrCode = tmp.wCurrCode ,
                                wPeriodCodeIn = tmp.wPeriodCodeIn ,
                                wFxRate = tmp.wFxRate ,
                                wFxRateDivide = tmp.wFxRateDivide ,
                                wToCurrCode = tmp.wToCurrCode ,
                                wYearMth = tmp.wYearMth ,
                                wUpdBy = tmp.wUpdBy ,
                                wUpdDt = @sNow
                        FROM    [dbo].[mCurrencyPeriod] ct
                                INNER JOIN #sDataSet tmp ON ct.RowID = tmp.RowID
						WHERE   tmp.wRowNum = @sLoopStart

					END
                    ELSE IF (SELECT RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart) = 'D' BEGIN
						--delete mCurrencyPeriod
						  DELETE  [dbo].[mCurrencyPeriod]
                            WHERE   RowID IN ( SELECT   RowID
                                               FROM     #sDataSet WHERE wRowNum = @sLoopStart );
						--delete mcurrency
						 DECLARE @sCnt INT;
                            SELECT  @sCnt = COUNT(*)
                            FROM    dbo.mCurrencyPeriod mc
                                    INNER JOIN #sDataSet sds ON mc.wCurrCode = sds.wCurrCode
									WHERE   sds.wRowNum = @sLoopStart 
                            IF ( @sCnt = 0 )
                                BEGIN
                                    DELETE  [dbo].[mCurrency]
                                    WHERE   wCurrCode IN ( SELECT
                                                              wCurrCode
                                                           FROM
                                                              #sDataSet );
                                END;
					END

					DECLARE @vXML XML, @sYearMth VARCHAR(6)
					SET @sYearMth = (SELECT TOP 1 wYearMth FROM #sDataSet WHERE wRowNum = @sLoopStart)

					SELECT @pActionType = RecordState FROM #sDataSet WHERE wRowNum = @sLoopStart
			IF @pActionType IN ('I', 'U') 
				AND (SELECT COUNT(*) FROM #sDataSet WHERE wType = 'MONTH' AND wToCurrCode ='HKD') > 0 -- Monthly Setting and To HKD
				AND (SELECT COUNT(*) FROM dbo.eSettleTran WHERE wSettleLineGrp='' AND wStatus != 'X' AND wYearMth=@sYearMth) = 0 -- 未月結
			BEGIN
					SELECT @vXML=
						(SELECT 
								@pMainCompNo	AS pMainCompNo,
								wCurrCode		AS pCurrCode,
								wToCurrCode		AS pToCurrCode,
								wYearMth		AS pYearMth,
								wFxRate			AS pFxRate		
						FROM #sDataSet
						FOR XML RAW('Record'), ROOT('DataSet'))

					SELECT @vXML
					EXEC [spa].[SetQueProcs] 'RECALROLLTRANDTLFXRATE', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT
					IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);			
			END

			IF @pActionType IN ('I', 'U') BEGIN
			DECLARE @sMaxDate DATE
			DECLARE @sSyncDate DATE, @sSyncRate NUMERIC(12,6),@sSyncRowID bigint, @dDataStr NVARCHAR(max) = N''
			DECLARE @dSyncBNUToken NVARCHAR(100)
			DECLARE @dSyncUrl NVARCHAR(3000)
			DECLARE @dErrCode INT
			DECLARE @dErrMsg  NVARCHAR(200)	

			SET @dErrCode =0
			SET @dErrMsg =''	

				IF (SELECT COUNT(1) FROM #sDataSet sds WHERE sds.wCurrCode = 'PHP' AND sds.wToCurrCode = 'HKD' AND sds.wType = 'DATE' and wRowNum = @sLoopStart) > 0 BEGIN

					SELECT @sSyncDate = sds.wDate, @sSyncRate = sds.wFxRate, @sSyncRowID = sds.RowID FROM #sDataSet sds WHERE sds.wCurrCode = 'PHP' AND sds.wToCurrCode = 'HKD' AND sds.wType = 'DATE' and wRowNum = @sLoopStart

					SELECT @sMaxDate=MAX(mcp.wDate) FROM dbo.mCurrencyPeriod mcp WHERE mcp.wCurrCode = 'PHP' AND mcp.wToCurrCode = 'HKD' AND mcp.wType = 'DATE'

					IF @sSyncDate >= @sMaxDate BEGIN
						
						SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_SOFITEL_FXRATE_URL';
						SELECT TOP 1 @dSyncBNUToken = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_SOFITEL_FXRATEU_TOKEN';

						--SET @dDataStr = 'curreny=HKD&token=' + @dSyncBNUToken + '&sell=' + cast(@sSyncRate AS varchar(50))
						SET @dDataStr = '{"currency":"HKD","token":"' + @dSyncBNUToken + '","sell":"' + cast(@sSyncRate AS varchar(50))+'"}'

						EXEC [spa].[WriteApiLog] 
							@pCompNo = @pMainCompNo,
							@pApiName = 'SOFITEL_FXRATE',
							@pQueryStr = @dSyncUrl,
							@pPostData = @dDataStr,
							@pTranType = 'O',
							@pSrc = 'SOFITEL',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @sSyncRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = 'SYNC',
							@pRtnCode = @dErrCode OUTPUT,
							@pErrMsg = @dErrMsg OUTPUT
						
					END
				END
				--*/
			END
			SET @sLoopStart = @sLoopStart + 1
		END

				
			---------------------------------------------------------------------------------------------------------
			-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sDataSet;
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
    END;
GO
