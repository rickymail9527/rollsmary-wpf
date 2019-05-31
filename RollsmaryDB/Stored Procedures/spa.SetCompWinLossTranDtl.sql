SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*賭場上下數詳細*/
CREATE PROCEDURE [spa].[SetCompWinLossTranDtl]
    (
      @pXML XML,
      @pMainCompNo INT,
      @pNonceToken VARCHAR(64),
      @pDate DATE,
      @pCageCodeIn VARCHAR(14),
      @pCurrCode VARCHAR(3),
      @pCompWLTranRowID BIGINT,
      @pUpdBy BIGINT,
      @pErrCode INT = 0 OUTPUT,
      @pErrMsg NVARCHAR(200) OUTPUT,
      @pRtnTable CHAR(1) = 'Y',
      @pSpecialRole CHAR(1) = 'N'
	)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'eCompWinLossTranDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
        SELECT  *
        FROM    @sReturnRowID;

        DECLARE @sCompWLTranRowID BIGINT;
        DECLARE @sCompWinLossTranInsertXml XML,
            @sCompWinLossTranUpdateXml XML;
        DECLARE @sPeriodCodeIn VARCHAR(14);
        DECLARE @sNow DATETIME2(7);
        DECLARE @sUpdBy BIGINT;
        DECLARE @sCompWLTranErrCode INT = 0,
            @sCompWLTranErrMsg NVARCHAR(200);

        SET @sNow = dbo.fnUTC8Now();
        SET @sCompWLTranRowID = @pCompWLTranRowID;	        

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    

		--  SetUsrSMSGroupSet
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                *
        INTO    #sDataSet_SetCompWinLossTranDtl
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wCompWLTranRowID BIGINT, wCompName NVARCHAR(50), wCurDateTime DATETIME2(7), wChipType VARCHAR(10),
			wWinLossAmt NUMERIC(18,4), wBuyChipAmt NUMERIC(18,4), wRollingAmt NUMERIC(18,4),wCasinoWinLossAmt NUMERIC(18,4),
			wCurrCode VARCHAR(3), wUpdBy BIGINT, wUpdDt DATETIME2(7), RecordState VARCHAR(1)
		);
        
        DECLARE @sRecordNotChanged CHAR(1) = 'N',
            @sRecordCreatedDate DATE;
        SET @sLoopStart = 1;
        WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                 FROM   #sDataSet_SetCompWinLossTranDtl
                               ) )
            BEGIN
                IF ( SELECT RecordState
                     FROM   #sDataSet_SetCompWinLossTranDtl
                     WHERE  wRowNum = @sLoopStart
                   ) = 'U'
                    BEGIN
                        IF EXISTS ( SELECT  *
                                    FROM    dbo.eCompWinLossTranDtl AS ecwltd
                                            INNER JOIN #sDataSet_SetCompWinLossTranDtl AS ttdtl ON ( ttdtl.RowID = ecwltd.RowID
                                                                                                     AND ttdtl.wRowNum = @sLoopStart
                                                                                                   )
                                    WHERE   ecwltd.wCompName = ttdtl.wCompName
                                            AND ecwltd.wChipType = ttdtl.wChipType
                                            AND ecwltd.wWinLossAmt = ttdtl.wWinLossAmt
                                            AND ecwltd.wBuyChipAmt = ttdtl.wBuyChipAmt
                                            AND ecwltd.wRollingAmt = ttdtl.wRollingAmt
											AND ecwltd.wCasinoWinLossAmt = ttdtl.wCasinoWinLossAmt
                                            AND ecwltd.wCurrCode = ttdtl.wCurrCode )
                            BEGIN
                                SET @sRecordNotChanged = 'Y';
                            END;                            
                        ELSE
                            BEGIN
                                SET @sRecordNotChanged = 'N';
                                SELECT  @sRecordCreatedDate = CAST(ecwltd.wCurDateTime AS DATE)
                                FROM    dbo.eCompWinLossTranDtl AS ecwltd
                                        INNER JOIN #sDataSet_SetCompWinLossTranDtl AS ttdtl ON ( ttdtl.RowID = ecwltd.RowID
                                                                                                 AND ttdtl.wRowNum = @sLoopStart
                                                                                               )
                                GROUP BY ecwltd.wCurDateTime;
                            END;                            

                        IF @sRecordNotChanged != 'Y'
                            AND CAST(@sNow AS DATE) != @sRecordCreatedDate
                            AND @pSpecialRole != 'Y'
                            BEGIN
                                SET @pErrMsg = 'global_msgUNAUTHORIZED';
								-- + CAST(@sRecordCreatedDate AS VARCHAR(50)) + @sRecordNotChanged + CAST(@sLoopStart AS VARCHAR(10));
                                RETURN;
                            END;                        
                    END;

                SET @sLoopStart = @sLoopStart + 1;
            END;
					    
        BEGIN TRY
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
				        
            SET @sLoopStart = 1;
            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sDataSet_SetCompWinLossTranDtl
                                   ) )
                BEGIN

                    IF ( SELECT RecordState
                         FROM   #sDataSet_SetCompWinLossTranDtl
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN

                            IF ISNULL(@sCompWLTranRowID, 0) = 0
                                BEGIN
                                    SELECT  @sCompWLTranRowID = cwltd.wCompWLTranRowID
                                    FROM    #sDataSet_SetCompWinLossTranDtl cwltd
                                    WHERE   wRowNum = @sLoopStart;

									IF (SELECT count(1) FROM dbo.eCompWinLossTran ecwlt WHERE ecwlt.wCageCodeIn = @pCageCodeIn AND ecwlt.wDate = @pDate) < 1
									BEGIN
                                    SELECT  @sCompWinLossTranInsertXml = ( SELECT   RowID = 0,
                                                                                    wCompNo = mc.wCompNo,
																					wCageCodeIn = @pCageCodeIn,
                                                                                    wCurDateTime = @sNow,
                                                                                    wDate = @pDate,
                                                                                    wUpdBy = @pUpdBy,
                                                                                    wUpdDt = @sNow,
                                                                                    RecordState = 'I'
                                                                           FROM     #sDataSet_SetCompWinLossTranDtl cwlt
																		   INNER JOIN dbo.mCage mc ON @pCageCodeIn = mc.wCageCodeIn
                                                                           WHERE    wRowNum = @sLoopStart
                                                                         FOR
                                                                           XML RAW('Record'),
                                                                               ROOT('DataSet')
                                                                         );

                                    EXEC [spa].[SetCompWinLossTran] @pXML = @sCompWinLossTranInsertXml,
                                        @pMainCompNo = @pMainCompNo, @pNonceToken = '', @pRtnTable = 'N',
                                        @pRtnRowID = @sCompWLTranRowID OUTPUT, @pErrCode = @sCompWLTranErrCode OUTPUT,
                                        @pErrMsg = @sCompWLTranErrMsg OUTPUT;
									END
									ELSE BEGIN
										SELECT @sCompWLTranRowID = ecwlt.RowID FROM dbo.eCompWinLossTran ecwlt WHERE ecwlt.wCageCodeIn = @pCageCodeIn AND ecwlt.wDate = @pDate
									END
                
							--SET @pErrMsg = '(spa.SetCompWinLossTran)'
                                END;
					
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;					
				
                            INSERT  INTO [dbo].[eCompWinLossTranDtl]
                                    ( RowID,
                                      wCompWLTranRowID,
                                      wCompName,
                                      wCurDateTime,
                                      wChipType,
                                      wWinLossAmt,
                                      wBuyChipAmt,
                                      wRollingAmt,
                                      wCasinoWinLossAmt,
                                      wCurrCode,
                                      wUpdBy,
                                      wUpdDt
						            )
                                    SELECT  @sRowID,
                                            @sCompWLTranRowID,
                                            wCompName,
                                            @sNow,
                                            wChipType,
                                            ISNULL(wWinLossAmt, 0),
                                            ISNULL(wBuyChipAmt, 0),
                                            ISNULL(wRollingAmt, 0),
                                            ISNULL(wCasinoWinLossAmt, 0),
                                            ISNULL(wCurrCode, ''),
                                            @pUpdBy,
                                            @sNow
                                    FROM    #sDataSet_SetCompWinLossTranDtl cwlt
                                    WHERE   wRowNum = @sLoopStart;

                        END;
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet_SetCompWinLossTranDtl
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN

       				
                                UPDATE  cwlt
                                SET     wCompWLTranRowID = tmp.wCompWLTranRowID,
                                        wCompName = tmp.wCompName,
                                        wCurDateTime = tmp.wCurDateTime,
                                        wChipType = tmp.wChipType,
                                        wWinLossAmt = ISNULL(tmp.wWinLossAmt, 0),
                                        wBuyChipAmt = ISNULL(tmp.wBuyChipAmt, 0),
                                        wRollingAmt = ISNULL(tmp.wRollingAmt, 0),
                                        wCasinoWinLossAmt = ISNULL(tmp.wCasinoWinLossAmt, 0),
                                        wCurrCode = ISNULL(tmp.wCurrCode, ''),
                                        wUpdBy = @pUpdBy,
                                        wUpdDt = @sNow
                                FROM    [dbo].[eCompWinLossTranDtl] cwlt
                                        INNER JOIN #sDataSet_SetCompWinLossTranDtl tmp ON tmp.wRowNum = @sLoopStart
                                                                                          AND cwlt.RowID = tmp.RowID;


                            END;
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet_SetCompWinLossTranDtl
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN

						--Delete mean update wExpireDate to now

                                    DELETE  ct
                                    FROM    [dbo].[eCompWinLossTranDtl] ct
                                            INNER JOIN #sDataSet_SetCompWinLossTranDtl tmp ON tmp.wRowNum = @sLoopStart
                                                                                              AND ct.RowID = tmp.RowID;

                                END;

                    SET @sLoopStart = @sLoopStart + 1;
	
                END;

			-- Return RowID affected
            IF ( @pRtnTable = 'Y' )
                BEGIN
                    SELECT  RowID = RowID
                    FROM    #sDataSet_SetCompWinLossTranDtl;
                END;
	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER(),
                    @sCatchErrorMessage = ERROR_MESSAGE(),
                    @xstate = XACT_STATE(),
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;
    END;
GO
