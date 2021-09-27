SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/****9- eCustWinLossRemark ****/
	CREATE PROCEDURE [spa].[SetCustWinLossRemark]
    (
	/*
	  版面：場面管理Dtl->本金備注, IPad場面->本金備注, IPAD抄錶->買碼
	  Remark:IPAD抄錶->買碼要加多一條Record入錶紙table
	*/
      @pXML XML ,
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eCustWinLossRemark' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sNow DATETIME2 ,
            @sCurrentMaxDate DATETIME2 ,
            @sStartingRowNum INT = 1
        DECLARE @sReturnRowID TABLE ( RowID BIGINT )
        DECLARE @sCurrentTranRID BIGINT

        SET @sBeginTranCount = @@trancount;
        SET @sNow = DATEADD(HOUR, 8, GETUTCDATE()) 
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustWinLossRemark
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCustWinLossTranRID BIGINT,
			wRemarkType VARCHAR(10),
			wInputType VARCHAR(10),
			wAction VARCHAR(10),
			wAmt NUMERIC(18, 4),
			wAmtType VARCHAR(10),
			wSeqNo SMALLINT,
			wUpdDt DATETIME2(7),
			wDate DATE,
			wIsAddCapital CHAR(1),
			RecordState VARCHAR(1),
			IsBuyChip	bit,
			wUpdBy   bigint
			)				
	

        CREATE TABLE #sHistoryUpdateTbl
            (
              wRowNum INT ,
              RowID BIGINT ,
              wCustWinLossTranRID BIGINT ,
              wRemarkType VARCHAR(10) ,
			  wInputType VARCHAR(4),
              wAction VARCHAR(10) ,
              wAmt NUMERIC(18, 4) ,
              wAmtType VARCHAR(10) ,
              wSeqNo SMALLINT ,
              wUpdDt DATETIME2(7) ,
              wDate DATE ,
              wIsAddCapital CHAR(1) ,
              RecordState VARCHAR(1)
            )

        CREATE TABLE #sRemarkTbl
            (
              wRowNum INT ,
              wDate DATE ,
              wCustWinLossTranRID BIGINT ,
              wRemarkType VARCHAR(10) ,
              wRemark NVARCHAR(2000)
            ) 

        BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN
                END

            SET @sLoopStart = 1

            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sDataSet
                                   ) )
                BEGIN
                    IF ( SELECT RecordState
                         FROM   #sDataSet
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
                            EXEC RollsMary.spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT

                            INSERT  INTO RollsMary.[dbo].[eCustWinLossRemark]
                                    ( RowID ,
                                      wCustWinLossTranRID ,
                                      wRemarkType ,
									  wInputType,
                                      wAction ,
                                      wAmt ,
                                      wAmtType ,
                                      wSeqNo ,
                                      wUpdDt ,
                                      wDate ,
                                      wIsAddCapital
					                )
                                    SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('eCustWinLossRemark','','N','N','N','') to get below string
                                            @sRowID ,
                                            wCustWinLossTranRID ,
                                            wRemarkType ,
											ISNULL(wInputType, ''),
                                            wAction ,
                                            wAmt ,
                                            wAmtType ,
                                            wSeqNo ,
                                            @sNow ,
                                            wDate ,
                                            wIsAddCapital
                                    FROM    #sDataSet
                                    WHERE   wRowNum = @sLoopStart;
							 /*
							 R#21630, IPAD買碼
								彈去場面本金備註輸入, save完同時加1條record落錶紙table (必定係泥碼)
								入返wRolling_NN同wIsCapital,只是記錄是否加彩和轉碼有幾多
							    另外wCustWinLossRemarkRID要記錄返當時的RID
							 */
							DECLARE @sIsBuyChip BIT;
							SELECT @sIsBuyChip = IsBuyChip FROM #sDataSet WHERE  wRowNum = @sLoopStart;
							IF ISNULL(@sIsBuyChip,0) = 1
							BEGIN
								PRINT(N'抄錶')	
								DECLARE @sReadingXML XML,
										@sRtnReadingRowId BIGINT;							


								--SELECT 
								SELECT @sReadingXML = 
								(
									SELECT c.wCustWinLossTranRID,
											wSeqNo = 0,
											wCurDateTime = GETDATE() ,
											wTableCodeIn = 0,
											wBanker_NN = 0,
											wBanker_Cash = 0,
											wPlayer_NN = 0,
											wPlayer_Cash = 0,
											wBankerPair_NN = 0,
											wBankerPair_Cash = 0,
											wPlayerPair_NN = 0,
											wPlayerPair_Cash = 0,
											wTie_NN = 0,
											wTie_Cash = 0,
											wIn_NN = 0,
											wIn_Cash = 0,
											wOut_NN = 0,
											wOut_Cash = 0,
											wTableAmt_NN = 0,
											wTableAmt_Cash = 0,
											wWinLoss_NN = 0,
											wWinLoss_Cash = 0,
											wRolling_NN = wAmt,
											wRolling_Cash = 0,
											wIsCapital = c.wIsAddCapital,
											wCustWinLossRemarkRID = @sRowID,
											wUpdBy = c.wUpdBy,
											wUpdDt = GETDATE()
										FROM   #sDataSet AS c
										WHERE   wRowNum = @sLoopStart
										FOR XML RAW('Record'), ROOT('DataSet'));
								--SELECT @sReadingXML
								EXEC RollsMary.[spa].[SetCustWinLossReading] @sReadingXML, 'I',@pMainCompNo,@pNonceToken , 'N',@sRtnReadingRowId OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT; 
							   -- SELECT @sRtnReadingRowId as RtnReadingRowId	
							END


                        END
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN
                                UPDATE  ct
                                SET     -- Can use dbo.fnGetAllFieldNameInTable('eCustWinLossRemark','','N','N','Y','tmp') to get below string
                                        wCustWinLossTranRID = tmp.wCustWinLossTranRID ,
                                        wRemarkType = tmp.wRemarkType ,
										wInputType = tmp.wInputType,
                                        wAction = tmp.wAction ,
                                        wAmt = tmp.wAmt ,
                                        wAmtType = tmp.wAmtType ,
                                        wSeqNo = tmp.wSeqNo ,
                                        wUpdDt = @sNow ,
                                        wDate = tmp.wDate ,
                                        wIsAddCapital = tmp.wIsAddCapital
                                FROM    RollsMary.[dbo].[eCustWinLossRemark] ct
                                        INNER JOIN #sDataSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ct.RowID = tmp.RowID
                            END
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                BEGIN

								   PRINT('VOID');
									---Void
									DECLARE @sCntHasBuyChip INT
									SELECT @sCntHasBuyChip = COUNT(*) 
											FROM    RollsMary.[dbo].[eCustWinLossRemark] ecwlr
                                            INNER JOIN #sDataSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ecwlr.RowID = tmp.RowID 
											INNER JOIN RollsMary.[dbo].[eCustWinLossReading] AS c ON c.wCustWinLossTranRID = ecwlr.wCustWinLossTranRID 
															AND c.wCustWinLossRemarkRID = ecwlr.RowID;

                                    DELETE  ecwlr
                                    FROM    RollsMary.[dbo].[eCustWinLossRemark] ecwlr
                                            INNER JOIN #sDataSet tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ecwlr.RowID = tmp.RowID;
								

									/*
									 R#21630, IPAD買碼 彈去場面本金備註輸入, save完同時加1條record落錶紙table (必定係泥碼)									
									 */
				
									IF @sCntHasBuyChip > 0
									BEGIN
										PRINT(N'Del抄錶')	
										DECLARE @sReadingDelXML XML,
												@sRtnReadingDelRowId BIGINT;							


										--SELECT 
										SELECT @sReadingDelXML = 
										(
											SELECT c.wCustWinLossTranRID,
													wSeqNo = 0,
													wCurDateTime = GETDATE() ,
													wTableCodeIn = 0,
													wBanker_NN = 0,
													wBanker_Cash = 0,
													wPlayer_NN = 0,
													wPlayer_Cash = 0,
													wBankerPair_NN = 0,
													wBankerPair_Cash = 0,
													wPlayerPair_NN = 0,
													wPlayerPair_Cash = 0,
													wTie_NN = 0,
													wTie_Cash = 0,
													wIn_NN = 0,
													wIn_Cash = 0,
													wOut_NN = 0,
													wOut_Cash = 0,
													wTableAmt_NN = 0,
													wTableAmt_Cash = 0,
													wWinLoss_NN = 0,
													wWinLoss_Cash = 0,
													wRolling_NN = -wAmt,
													wRolling_Cash = 0,
													wIsCapital = c.wIsAddCapital,
													wCustWinLossRemarkRID = c.RowID,
													wCustWinLossRemarkVoidRID = c.RowID,
													wUpdBy = c.wUpdBy,
													wUpdDt = GETDATE()
												FROM   #sDataSet AS c
												WHERE   wRowNum = @sLoopStart
												FOR XML RAW('Record'), ROOT('DataSet'));
						
										EXEC RollsMary.[spa].[SetCustWinLossReading] @sReadingDelXML, 'I',@pMainCompNo,@pNonceToken , 'N',@sRtnReadingDelRowId OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT; 

										IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
									END
									--End Void
                                END						
                    SET @sLoopStart = @sLoopStart + 1
                END

		-- Return RowID affected
            --SELECT  RowID = RowID
            --FROM    #sDataSet			

            SET @sCurrentTranRID = ( SELECT TOP 1
                                            wCustWinLossTranRID
                                     FROM   #sDataSet
                                   )
            SET @sCurrentMaxDate = ( SELECT TOP 1
                                            ISNULL(wDate, '1900-01-01')
                                     FROM   RollsMary.dbo.eCustWinLossRemark
                                     WHERE  wCustWinLossTranRID = @sCurrentTranRID
                                     ORDER BY wDate DESC
                                   )
           -- SELECT  @sCurrentTranRID AS CurrentTranRID
           -- SELECT  @sCurrentMaxDate AS CurrentMaxDate
            TRUNCATE TABLE #sDataSet
            INSERT  INTO #sDataSet
                    ( RowID ,
                      wCustWinLossTranRID ,
                      wRemarkType ,
					  wInputType,
                      wAction ,
                      wAmt ,
                      wAmtType ,
                      wSeqNo ,
                      wUpdDt ,
                      wDate ,
                      wIsAddCapital
                    )
                    SELECT  RowID ,
                            wCustWinLossTranRID ,
                            wRemarkType ,
							ISNULL(wInputType, ''),
                            wAction ,
                            wAmt ,
                            wAmtType ,
                            wSeqNo ,
                            wUpdDt ,
                            wDate ,
                            wIsAddCapital
                    FROM    RollsMary.dbo.eCustWinLossRemark
                    WHERE   wCustWinLossTranRID = @sCurrentTranRID
					
			-- SELECT * FROM #sDataSet
            -- SELECT  @sCurrentTranRID
			-- update history remark records
			;
            WITH    cteTranNoList
                      AS ( SELECT   DISTINCT
                                    ecwlt.wRollTranNo ,
                                    ecwlt.wCustomerRid,
									(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID
                           FROM     RollsMary.[dbo].[eCustWinLossTran] ecwlt
                                    INNER JOIN #sDataSet tmp ON ecwlt.RowID = tmp.wCustWinLossTranRID
                         ),
                    cteRemarkList
                      AS ( SELECT   cwlr.RowID ,
                                    cwlr.wCustWinLossTranRID ,
                                    cwlr.wDate ,
                                    cwlr.wRemarkType ,
									cwlr.wInputType,
                                    cwlr.wAction ,
                                    cwlr.wAmt ,
                                    cwlr.wAmtType ,
                                    cwlr.wSeqNo ,
                                    cwlr.wIsAddCapital
                           FROM     RollsMary.[dbo].[eCustWinLossTran] cwlt
                                    INNER JOIN cteTranNoList cteTNL ON cwlt.wRollTranNo = cteTNL.wRollTranNo
                                                              AND cwlt.wCustomerRid = cteTNL.wCustomerRid
															  AND (ISNULL(cwlt.wRelateCustWLTranRID, cwlt.RowID) = cteTNL.wRelateCustWLTranRID OR cwlt.RowID = cteTNL.wRelateCustWLTranRID)
                                    INNER JOIN RollsMary.dbo.eCustWinLossRemark cwlr ON cwlr.wCustWinLossTranRID = cwlt.RowID
                                                              AND cwlr.wDate > @sCurrentMaxDate
                         ),
                    cteRemarkMinMaxDate
                      AS ( SELECT   cteRL.wCustWinLossTranRID ,
                                    MAX(cteRL.wDate) AS wMaxDate ,
                                    MIN(cteRL.wDate) AS wMinDate
                           FROM     cteRemarkList cteRL
                           WHERE    cteRL.wDate IS NOT NULL
                           GROUP BY cteRL.wCustWinLossTranRID
                         ),
                    cteTranList
                      AS ( SELECT DISTINCT
                                    wCustWinLossTranRID
                           FROM     cteRemarkList
                           WHERE    wDate IS NOT NULL
                         )
                INSERT  INTO #sHistoryUpdateTbl
                        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                                tmp.*
                        FROM    ( SELECT    RowID = cteRL.RowID ,
                                            wCustWinLossTranRID = cteRL.wCustWinLossTranRID ,
                                            wRemarkType = cteRL.wRemarkType ,
											wInputType = cteRL.wInputType,
                                            wAction = cteRL.wAction ,
                                            wAmt = cteRL.wAmt ,
                                            wAmtType = cteRL.wAmtType ,
                                            wSeqNo = cteRL.wSeqNo ,
                                            wUpdDt = @sNow ,
                                            wDate = cteRL.wDate ,
                                            wIsAddCapital = cteRL.wIsAddCapital ,
                                            RecordState = 'D'
                                  FROM      cteRemarkList cteRL
                                            INNER JOIN cteRemarkMinMaxDate cteMD ON cteRL.wDate = cteMD.wMinDate
                                  UNION
                                  SELECT    0 AS RowID ,
                                            cteTL.wCustWinLossTranRID AS wCustWinLossTranRID ,
                                            DS.wRemarkType AS wRemarkType ,
											DS.wInputType AS wInputType,
                                            DS.wAction AS wAction ,
                                            DS.wAmt AS wAmt ,
                                            DS.wAmtType AS wAmtType ,
                                            DS.wSeqNo AS wSeqNo ,
                                            @sNow AS wUpdDt ,
                                            ( SELECT TOP 1
                                                        cteRemarkMinMaxDate.wMinDate
                                              FROM      cteRemarkMinMaxDate
                                            ) AS wDate ,
                                            DS.wIsAddCapital AS wIsAddCapital ,
                                            'I' AS RecordState
                                  FROM      cteTranList cteTL
                                            LEFT JOIN #sDataSet DS ON DS.wDate IS NULL
                                ) tmp

			--<<<<<test
            --SELECT  'test' AS test ,
            --        *
            --FROM    #sHistoryUpdateTbl
            --RETURN
			--end test>>>>>

            SET @sLoopStart = 1

            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sHistoryUpdateTbl
                                   ) )
                BEGIN
                    IF ( SELECT RecordState
                         FROM   #sHistoryUpdateTbl
                         WHERE  wRowNum = @sLoopStart
                       ) = 'I'
                        BEGIN
                           
                            EXEC RollsMary.spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT

							--PRINT ( 'Insert' + CAST(@sRowID AS VARCHAR(40)))

                            INSERT  INTO RollsMary.[dbo].[eCustWinLossRemark]
                                    ( RowID ,
                                      wCustWinLossTranRID ,
                                      wRemarkType ,
									  wInputType,
                                      wAction ,
                                      wAmt ,
                                      wAmtType ,
                                      wSeqNo ,
                                      wUpdDt ,
                                      wDate ,
                                      wIsAddCapital
					                )
                                    SELECT  @sRowID ,
                                            wCustWinLossTranRID ,
                                            wRemarkType ,
											ISNULL(wInputType, ''),
                                            wAction ,
                                            wAmt ,
                                            wAmtType ,
                                            wSeqNo ,
                                            wUpdDt ,
                                            wDate ,
                                            wIsAddCapital
                                    FROM    #sHistoryUpdateTbl
                                    WHERE   wRowNum = @sLoopStart
                        END                   
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sHistoryUpdateTbl
                             WHERE  wRowNum = @sLoopStart
                           ) = 'D'
                            BEGIN
                                DELETE  ecwlr
                                FROM    RollsMary.[dbo].[eCustWinLossRemark] ecwlr
                                        INNER JOIN #sHistoryUpdateTbl tmp ON tmp.wRowNum = @sLoopStart
                                                              AND ecwlr.RowID = tmp.RowID
                            END						
                    SET @sLoopStart = @sLoopStart + 1
                END
            --SELECT  'test' ,
            --        *
            --FROM    #sHistoryUpdateTbl
			--update eCustWinLossTran Remark strings
			;
            WITH    cteRemark
                      AS ( SELECT   wRemarkType ,
                                    wCustWinLossTranRID ,
                                    wDate ,
                                    STUFF(( SELECT  '+'
                                                    + CAST(CAST(wAmt AS FLOAT) AS VARCHAR(20))
                                                    + ISNULL(wAction, '')
                                                    + ISNULL(l.wTitle, '')
                                            FROM    RollsMary.dbo.eCustWinLossRemark r
                                                    LEFT JOIN RollsMary.dbo.mLookUp l ON r.wAmtType = l.wCode
                                                              AND l.wType = CASE
                                                              WHEN wRemarkType = 'CAPITAL'
                                                              THEN 'STAGE_CAP_TYPE'
                                                              ELSE 'STAGE_LEV_TYPE'
                                                              END
                                            WHERE   wRemarkType = cwlr.wRemarkType
                                                    AND wCustWinLossTranRID = cwlr.wCustWinLossTranRID
                                                    AND ISNULL(wDate,
                                                              '1900-01-01') = ISNULL(cwlr.wDate,
                                                              '1900-01-01')
                                            ORDER BY r.wSeqNo
                                          FOR
                                            XML PATH('')
                                          ), 1, 1, '') AS wRemark
                           FROM    RollsMary.dbo.eCustWinLossRemark cwlr
                           WHERE    cwlr.wCustWinLossTranRID IN (
                                    SELECT DISTINCT
                                            wCustWinLossTranRID
                                    FROM    #sHistoryUpdateTbl )
                           GROUP BY wRemarkType ,
                                    wCustWinLossTranRID ,
                                    wDate
                         )
                --,cteRemarkString
       --               AS ( SELECT   wRemarkType ,
       --                             wCustWinLossTranRID ,
       --                             STUFF(( SELECT  CASE WHEN wDate IS NOT NULL
       --                                                  THEN N'+<'
       --                                                  ELSE N'+'
       --                                             END + r.wRemark
       --                                             + CASE WHEN wDate IS NOT NULL
       --                                                    THEN N'>'
       --                                                    ELSE ''
       --                                               END
       --                                     FROM    cteRemark r
       --                                     WHERE   r.wRemarkType = cteR.wRemarkType
       --                                             AND r.wCustWinLossTranRID = cteR.wCustWinLossTranRID
       --                                     ORDER BY wDate DESC
       --                                   FOR
       --                                     XML PATH('')
       --                                   ), 1, 1, '') AS wRemark
       --                    FROM     cteRemark cteR
       --                    GROUP BY wRemarkType ,
       --                             wCustWinLossTranRID
       --                  )
                INSERT  INTO #sRemarkTbl
                        ( wRowNum ,
                          wDate ,
                          wCustWinLossTranRID ,
                          wRemarkType ,
                          wRemark
						 )
                        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY cteR.wCustWinLossTranRID, cteR.wRemarkType, CASE
                                                              WHEN cteR.wDate IS NULL
                                                              THEN 1
                                                              ELSE 0
                                                              END, cteR.wDate DESC ) ,
                                wDate = cteR.wDate ,
                                wCustWinLossTranRID = cteR.wCustWinLossTranRID ,
                                wRemarkType = cteR.wRemarkType ,
                                wRemark = cteR.wRemark
                        FROM    cteRemark cteR
                        ORDER BY cteR.wDate
            --SELECT  'for string build' ,
            --        *
            --FROM    #sRemarkTbl --ORDER BY wDate

            SET @sLoopStart = 1

            WHILE ( @sLoopStart <= ( SELECT COUNT(*)
                                     FROM   #sRemarkTbl
                                   ) )
                BEGIN
                    UPDATE  #sRemarkTbl
                    SET     wRemark = ( SELECT TOP 1
                                                CASE WHEN wDate IS NOT NULL
                                                     THEN '+<#'
                                                     ELSE '+'
                                                END + wRemark
                                                + CASE WHEN wDate IS NOT NULL
                                                       THEN ( CASE
                                                              WHEN @sLoopStart
                                                              + 1 <= ( SELECT
                                                              COUNT(*)
                                                              FROM
                                                              #sRemarkTbl
                                                              ) THEN '>'
                                                              ELSE '>'
                                                              END )
                                                       ELSE ''
                                                  END
                                        FROM    #sRemarkTbl
                                        WHERE   wRowNum = @sLoopStart
                                      )
                    WHERE   wRowNum = @sLoopStart

                    IF @sLoopStart + 1 <= ( SELECT  COUNT(*)
                                            FROM    #sRemarkTbl
                                          )
                        BEGIN
                            IF ( ( SELECT TOP 1
                                            wCustWinLossTranRID
                                   FROM     #sRemarkTbl
                                   WHERE    wRowNum = @sLoopStart
                                 ) = ( SELECT TOP 1
                                                wCustWinLossTranRID
                                       FROM     #sRemarkTbl
                                       WHERE    wRowNum = @sLoopStart + 1
                                     )
                                 AND ( SELECT TOP 1
                                                wRemarkType
                                       FROM     #sRemarkTbl
                                       WHERE    wRowNum = @sLoopStart
                                     ) = ( SELECT TOP 1
                                                    wRemarkType
                                           FROM     #sRemarkTbl
                                           WHERE    wRowNum = @sLoopStart + 1
                                         )
                               )
                                BEGIN
                                    SET @sStartingRowNum = ( SELECT
                                                              MIN(wRowNum)
                                                             FROM
                                                              #sRemarkTbl
                                                             WHERE
                                                              wCustWinLossTranRID = ( SELECT
                                                              wCustWinLossTranRID
                                                              FROM
                                                              #sRemarkTbl
                                                              WHERE
                                                              wRowNum = @sLoopStart
                                                              )
                                                           )
                                    IF ( SELECT TOP 1
                                                wDate
                                         FROM   #sRemarkTbl
                                         WHERE  wRowNum = @sLoopStart + 1
                                       ) IS NOT NULL
                                        BEGIN
                                            UPDATE  #sRemarkTbl
                                            SET     wRemark = REPLACE(wRemark,
                                                              '#',
                                                              ( SELECT TOP 1
                                                              CASE
                                                              WHEN wDate IS NOT NULL
                                                              THEN '<#'
                                                              ELSE ''
                                                              END + wRemark
                                                              + CASE
                                                              WHEN wDate IS NOT NULL
                                                              THEN '>+'
                                                              ELSE '+'
                                                              END
                                                              FROM
                                                              #sRemarkTbl
                                                              WHERE
                                                              wRowNum = @sLoopStart
                                                              + 1
                                                              ))
                                            WHERE   wRowNum = @sStartingRowNum
                                        END
                                    ELSE
                                        BEGIN
                                            UPDATE  #sRemarkTbl
                                            SET     wRemark = wRemark + '+'
                                                    + ( SELECT TOP 1
                                                              wRemark
                                                        FROM  #sRemarkTbl
                                                        WHERE wRowNum = @sLoopStart
                                                              + 1
                                                      )
                                            WHERE   wRowNum = @sStartingRowNum
                                        END
                                END
                        END
                       					
                    SET @sLoopStart = @sLoopStart + 1
                END

            --SELECT  'for string build s2' ,
            --        *
            --FROM    #sRemarkTbl
			--RETURN;

            UPDATE  cwlt
            SET     cwlt.wCapitalRemark = STUFF(CASE WHEN rt.wRemarkType = 'CAPITAL'
                                                     THEN REPLACE(REPLACE(REPLACE(rt.wRemark,
                                                              '&lt;', '<'),
                                                              '&gt;', '>'),
                                                              '#', '')
                                                     ELSE cwlt.wCapitalRemark
                                                END, 1, 1, '')
                        --,cwlt.wLeaveRemark = CASE WHEN cteRS.wRemarkType = 'LEAVE'
                        --                         THEN REPLACE(REPLACE(cteRS.wRemark,
                        --                                      '&lt;', '<'),
                        --                                      '&gt;', '>')
                        --                         ELSE cwlt.wLeaveRemark
                        --                    END
            FROM    RollsMary.dbo.eCustWinLossTran cwlt
                    INNER JOIN #sRemarkTbl rt ON cwlt.RowID = rt.wCustWinLossTranRID
            WHERE   rt.wRowNum IN ( SELECT  MIN(wRowNum)
                                    FROM    #sRemarkTbl
                                    GROUP BY wCustWinLossTranRID )

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT
                END
        END TRY

        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000)

            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID)

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END

		-- Write Log
            EXEC RollsMary.spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END CATCH

        EXEC sp_xml_removedocument @sDocHandle
        IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
            DROP TABLE #sDataSet
        IF OBJECT_ID('tempdb..#sHistoryUpdateTbl') IS NOT NULL
            DROP TABLE #sHistoryUpdateTbl
        IF OBJECT_ID('tempdb..#sRemarkTbl') IS NOT NULL
            DROP TABLE #sRemarkTbl
    END
GO
