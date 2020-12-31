SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetFloorPlanSeat]
    (
	/*
		版面: Ipad 拖動客人入座
		Remark: 枱內拖動或枱號間拖動
		exec [spa].[SetFloorPlanSeat] N'<DataSet><Record wCustWinLossTranRID="10000000020704" wTableCodeIn="10000000010066" wSeatID="3" RecordState="D"/><Record wCustWinLossTranRID="10000000020704" wTableCodeIn="1000000003" wSeatID="5" RecordState="I"/></DataSet>',10,null,null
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

        DECLARE @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @sLoopStart INT = 1 ,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now() ,
            @sXMLStr NVARCHAR(MAX),
            @sOrgXMLStr NVARCHAR(MAX),
            @sLogXMLStr NVARCHAR(MAX),
			@sCustWinLossTranRID BIGINT,
			@sTableCodeIn VARCHAR(14),
			@sSeatID INT,
			@sSeatType VARCHAR(5) 

        --DECLARE @sReturnRowID TABLE ( RowID BIGINT )

		--Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 20171016
		DECLARE @sOrgCustWinLossTranLog AS TABLE (
			RowID bigint , wCustWinLossTranRID bigint , wStep INT ,wStatus CHAR(1), wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
			wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
			wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
			wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
			wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2,
			wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
			wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
		)

		DECLARE @sNewCustWinLossTranLog AS TABLE (
			RowID bigint , wCustWinLossTranRID bigint , wStep INT ,wStatus CHAR(1), wOperationType varchar(400), wCustomerRid bigint , wAgentStaffName nvarchar(100), 
			wAgentNickName NVARCHAR(80), wTableCodeIn varchar(14), wSeatType varchar(5), wSeatID int , wOccupiedTable char(1), wCapitalRemark nvarchar(1000), 
			wLeaveRemark nvarchar(400), wCustRemark nvarchar(400), wLikeRemark nvarchar(400), wOperateType varchar(5), 
			wPlayType varchar(10), wFollowBy bigint , wPendingFollowBy bigint , wTableFollowBy bigint ,wWinLoss_IPad numeric(18,4),	wStatus_IPad nchar(1),	
			wEndTime_IPad datetime2,wRemark_IPad nvarchar(400),	wCapitalRemark_IPad nvarchar(1000),	wLeaveRemark_IPad nvarchar(200), wUpdBy bigint , wUpdDt DATETIME2,
			wPlayRatio NUMERIC(18,4), wTopAmt NUMERIC(18,4), wRemark NVARCHAR(200), wStartTime DATETIME2, wEndTime DATETIME2, wCurrCode VARCHAR(3), wWinLoss NUMERIC(18,4), 
			wRollingAmt NUMERIC(18,4), wRefNoBPlay VARCHAR(200), wCustName NVARCHAR(50)
		)
		

        SET @sBeginTranCount = @@trancount;

        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  eCustWinLossDtl
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCustWinLossTranRID BIGINT,
			wTableCodeIn VARCHAR(14),
			wSeatID INT,
			wSeatType VARCHAR(5),--Task #38389 場面app修改ver3_修改sp(增加移到企位的功能)
			wUpdBy BIGINT,
			wUpdDt DATETIME2,
			RecordState VARCHAR(1)
			)

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN
                END

			-------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 begin ----------------------
			SELECT @sCustWinLossTranRID = wCustWinLossTranRID,@sTableCodeIn = wTableCodeIn,@sSeatType = ISNULL(wSeatType,'SIT'),@sSeatID = wSeatID
			FROM #sDataSet;

			INSERT INTO @sOrgCustWinLossTranLog
					( 
					  wCustWinLossTranRID ,	        
					  wCapitalRemark ,
					  wLeaveRemark ,
					  wCustRemark ,
					  wLikeRemark ,
					  wTableCodeIn ,
					  wOperateType ,
					  wPlayType ,				  				  				  				
					  wStatus ,
					  wAgentNickName ,
					  wCustomerRid ,
					  wAgentStaffName ,
					  wSeatID ,
					  wSeatType ,				  
					  wOccupiedTable ,
					  wRemark_IPad ,
					  wWinLoss_IPad ,
					  wStatus_IPad ,
					  wEndTime_IPad ,
					  wCapitalRemark_IPad ,
					  wLeaveRemark_IPad ,
					  wTableFollowBy ,
					  wUpdBy,
					  wUpdDt,
					  wPlayRatio,
					  wTopAmt,
					  wRemark,
					  wStartTime,
					  wEndTime,
					  wCurrCode,
					  wWinLoss,
					  wRollingAmt,
					  wRefNoBPlay,
					  wCustName
					)		
			EXEC [spq].[GetCustWinLossForLog] @sCustWinLossTranRID
	
		     INSERT INTO @sNewCustWinLossTranLog (wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn,
		 	  						    wSeatType, wSeatID, wOccupiedTable, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType,
		 	  						    wFollowBy, wPendingFollowBy, wTableFollowBy, wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad,
		 	  						    wCapitalRemark_IPad, wLeaveRemark_IPad, wUpdBy, wUpdDt, wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode,
		 	  						    wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
		 	  						   )
		     SELECT
		 	   wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType, wSeatID, wOccupiedTable,
		 	   wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy, wPendingFollowBy, wTableFollowBy, wWinLoss_IPad, wStatus_IPad,
		 	   wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad, wUpdBy, wUpdDt, wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode,
		 	   wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
		     FROM @sOrgCustWinLossTranLog;
			-------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 end ----------------------


			UPDATE #sDataSet SET wSeatType = ISNULL(wSeatType,'SIT');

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

							-- Check SeatID
							IF (ISNULL(@sTableCodeIn, '') != '') 
							BEGIN
								IF (SELECT COUNT(ecwlt.RowID) FROM dbo.eCustWinLossTran ecwlt
									INNER JOIN dbo.eCustWinLossDtl ecwld
										ON ecwld.wCustWinLossTranRID = ecwlt.RowID
									WHERE 
										ecwlt.RowID != @sCustWinLossTranRID
										AND ecwlt.wSeatType = @sSeatType
										AND ecwlt.wTableCodeIn = @sTableCodeIn
										AND ecwld.wSeatID = @sSeatID
										AND ecwlt.wStatus = 'O') > 0
								BEGIN 
									SET @pErrCode = 1
									SET @pErrMsg = N'這位置已有客人, 請重新選擇'
									RAISERROR (@pErrMsg, 11, 1)
								END 
							END

                            SET @sXMLStr = ( SELECT *
                                             FROM   ( SELECT  RowID = 0 ,
                                                              wCustWinLossTranRID = cwlt.RowID ,
                                                              wTableCodeIn = ds.wTableCodeIn ,
                                                              wSeatID = ds.wSeatID ,
                                                              wCapital = ISNULL(cwlt.wCapitalAmt,
                                                              0) ,
                                                              wWinLoss = ISNULL(cwlt.wWinLoss,
                                                              0) ,
                                                              wRolling = ISNULL(cwlt.wRollingAmt,
                                                              0) ,
                                                              wUpdBy = cwlt.wUpdBy ,
                                                              wUpdDt = cwlt.wUpdDt ,
                                                              RecordState = 'I'
                                                      FROM    dbo.eCustWinLossTran
                                                              AS cwlt
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwlt.RowID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                    ) AS tempXML
                                           FOR
                                             XML RAW('Record') ,
                                                 ROOT('DataSet')
                                           )

                            EXEC [spa].[SetCustWinLossDtl]
							@pXML = @sXMLStr,
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = @pNonceToken,
							@pErrCode = @pErrCode OUTPUT,
							@pErrMsg = @pErrMsg OUTPUT							 

                            UPDATE  cwlt
                            SET     cwlt.wTableCodeIn = ds.wTableCodeIn,
									cwlt.wSeatType = ds.wSeatType --Task #38389 場面app修改ver3_修改sp(增加移到企位的功能)  
                            FROM    dbo.eCustWinLossTran AS cwlt
                                    INNER JOIN #sDataSet AS ds ON cwlt.RowID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                            
    						---Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表
							UPDATE  ds SET ds.wUpdBy = cwlt.wUpdBy ,ds.wUpdDt = @sUpdDt              						
							FROM    dbo.eCustWinLossTran AS cwlt
							INNER JOIN #sDataSet AS ds ON cwlt.RowID = ds.wCustWinLossTranRID  AND ds.wRowNum = @sLoopStart
           												 
					    END
                    ELSE
                        IF ( SELECT RecordState
                             FROM   #sDataSet
                             WHERE  wRowNum = @sLoopStart
                           ) = 'U'
                            BEGIN			
                                SET @sXMLStr = ( SELECT *
                                                 FROM   ( SELECT
                                                              cwld.RowID ,
                                                              cwld.wCustWinLossTranRID ,
                                                              ds.wTableCodeIn ,
                                                              ds.wSeatID ,
                                                            wCapital = ISNULL(cwld.wCapital,
                                                              0) ,
                                                              wWinLoss = ISNULL(cwld.wWinLoss,
                                                              0) ,
                                                              wRolling = ISNULL(cwld.wRolling,
                                                              0) ,
                                                              cwld.wUpdBy ,
                                                              cwld.wUpdDt ,
                                                              RecordState = 'U'
                                                          FROM
                                                              dbo.eCustWinLossDtl
                                                              AS cwld
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                        ) AS tempXML
                                               FOR
                                                 XML RAW('Record') ,
                                                     ROOT('DataSet')
                                               )
                                EXEC [spa].[SetCustWinLossDtl] @sXMLStr,
                                    @pMainCompNo, @pNonceToken,
                                    @pErrCode OUTPUT, @pErrMsg OUTPUT

							UPDATE  cwlt
                            SET     cwlt.wTableCodeIn = ds.wTableCodeIn,
									cwlt.wSeatType = ds.wSeatType --Task #38389 場面app修改ver3_修改sp(增加移到企位的功能) 
                            FROM    dbo.eCustWinLossTran AS cwlt
                                    INNER JOIN #sDataSet AS ds ON cwlt.RowID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart

                            END
                        ELSE
                            IF ( SELECT RecordState
                                 FROM   #sDataSet
                                 WHERE  wRowNum = @sLoopStart
                               ) = 'D'
                                AND ( SELECT    COUNT(*)
                                      FROM      dbo.eCustWinLossDtl AS cwld
                                                INNER JOIN #sDataSet AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                    ) > 0
                                BEGIN
                                    SET @sXMLStr = ( SELECT *
                                                     FROM   ( SELECT
                                                              cwld.RowID ,
                                                              cwld.wCustWinLossTranRID ,
                                                              ds.wTableCodeIn ,
                                                              ds.wSeatID ,
                                                              cwld.wCapital ,
                                                              cwld.wWinLoss ,
                                                              cwld.wRolling ,
                                                              cwld.wUpdBy ,
                                                              cwld.wUpdDt ,
                                                              RecordState = 'D'
                                                              FROM
                                                              dbo.eCustWinLossDtl
                                                              AS cwld
                                                              INNER JOIN #sDataSet
                                                              AS ds ON cwld.wCustWinLossTranRID = ds.wCustWinLossTranRID
                                                              AND ds.wRowNum = @sLoopStart
                                                            ) AS tempXML
                                                   FOR
                                                     XML RAW('Record') ,
                                                         ROOT('DataSet')
                                                   )
                                    EXEC [spa].[SetCustWinLossDtl] @sXMLStr,
                                        @pMainCompNo, @pNonceToken,
                                        @pErrCode OUTPUT, @pErrMsg OUTPUT
                                END
					
                    SET @sLoopStart = @sLoopStart + 1
                END

				------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 begin----------------
				 UPDATE lg SET lg.wTableCodeIn = data.wTableCodeIn,
					lg.wSeatID = data.wSeatID ,
					lg.wSeatType = data.wSeatType,
					lg.wUpdBy = data.wUpdBy,
					lg.wUpdDt = data.wUpdDt
				 FROM @sNewCustWinLossTranLog AS lg
				 INNER JOIN #sDataSet AS data ON lg.wCustWinLossTranRID = data.wCustWinLossTranRID AND data.RecordState = 'I'
	
				SET @sOrgXMLStr = (SELECT
						wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
						wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
						wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,wUpdDt, 
						wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
						FROM @sOrgCustWinLossTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			
				
				SET @sLogXMLStr = (SELECT
						wCustWinLossTranRID, wStep, wStatus, wOperationType, wCustomerRid, wAgentStaffName, wAgentNickName, wTableCodeIn, wSeatType,wSeatID, wOccupiedTable, 
						wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wOperateType, wPlayType, wFollowBy,wPendingFollowBy, wTableFollowBy, 
						wWinLoss_IPad, wStatus_IPad, wEndTime_IPad, wRemark_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad,wUpdBy,wUpdDt,
						wPlayRatio, wTopAmt, wRemark, wStartTime, wEndTime, wCurrCode, wWinLoss, wRollingAmt, wRefNoBPlay, wCustName
						FROM @sNewCustWinLossTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet'));
			

				EXEC [spa].[ProcessCustWinLossTranLog]
					@pXML = @sLogXMLStr, -- xml
					@pOldXML = @sOrgXMLStr,
					@pActionType = 'I', -- char(1)
					@pMainCompNo = @pMainCompNo, -- int
					@pNonceToken = NULL, -- varchar(64)
					@pRtnRowID	= 0,
					@pErrCode = @pErrCode OUTPUT, -- int
					@pErrMsg = @pErrMsg  OUTPUT-- nvarchar(200)

				------------Task #38494 場面app修改ver3_寫log&&枱號跟單員工報表 end----------------


		-- Return RowID affected
            SELECT  RowID = RowID
            FROM    #sDataSet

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
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END CATCH

        EXEC sp_xml_removedocument @sDocHandle
        IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
            DROP TABLE #sDataSet
    END










GO
