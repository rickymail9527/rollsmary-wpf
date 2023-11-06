SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetSwitchCompShift_Offline]
    (
      -- exec [spa].[SetSwitchCompShift] 10, 10, '1000000001', '',''
	  -- exec [spa].[SetSwitchCompShift_Offline] 10, 10, '1000000001', '',1,''

      @pCompMainNo INT ,
      @pCompNo INT ,
      @pCageCodeIn VARCHAR(14) ,
      @pLineGrp NVARCHAR(10), -- LineGrp ('',V,F,Q,I,P)
	  @pUpdBy BIGINT,
	  @pOfflineParamUpdateXML	XML OUTPUT,
	  @pOfflineRIDMappingXML	XML OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;

	----------------------------------------------------------------------------------------------------------------------
        DECLARE @sRID BIGINT ,
            @sPrcSwitchDate DATETIME ,
            @sPrcSwicthShift CHAR(1);
        DECLARE @sPrcRowID BIGINT ,
            @sPrcDate DATETIME ,
            @sPrcShift CHAR(1) ,
            @sPrcStartTime DATETIME ,
            @sPrcEndTime DATETIME ,
            @sPrcPeriod NVARCHAR(9);
        DECLARE @sUpdEndTime DATETIME ,
            @sNewStartTime DATETIME ,
            @sPeriodStartRid BIGINT ,
            @sPeriodEndRid BIGINT;
        DECLARE @sPeriodCodeIn VARCHAR(14);
        DECLARE @sSwitchShiftCheck NVARCHAR(1);
		DECLARE @sIsOffline CHAR(1) = 'Y';
		DECLARE	@sRtnXML XML;

        SET @sSwitchShiftCheck = ( SELECT   wValue
                                   FROM     RollsMary.dbo.mSysTable
                                   WHERE    wItemCode = 'IS_ENABLE_SWITCHSHIFT_CHECK'
                                 );

	-->>>>> For dbml dataset
	--SELECT RowID = @sRID,
	--	wCompNo = @pCompNo,
	--	wCageCodeIn = @pCageCodeIn,
	--	wInputDate = @sPrcDate,
	--	wInputShift = @sPrcShift,
	--	wStartTime = @sPrcStartTime,
	--	wEndTime = @sPrcEndTime,
	--	wPeriodCodeIn = @sPeriodCodeIn,
	--	wLineGrp = ''
	--<<<<<

		CREATE TABLE #sDataSet_OfflineRIDMapping (
			RowID BIGINT ,
			wHeadTranDtlRID BIGINT ,
			wTailTranDtlRID BIGINT ,
			wTableName VARCHAR(50) ,
			wOfflineRID BIGINT ,
			wMappingStr VARCHAR(50) ,
			wOnlineRID BIGINT,
			wIsDeleted CHAR(1)
		);

	----------------------------------------------------------------------------------------------------------------------
	-- Find Previous Date Shift And compare with System Shift	
	--Select top 1 @sPrcRowID = RowID, @sPrcDate= wDate, @sPrcSwitchDate = wDate, @sPrcShift= wShift, @sPrcStartTime= wStartDateTime, @sPrcEndTime= wEndDateTime 
	--	From eCompShift Where wCompNo = @pCompNo And wLineGrp = @pLineGrp 
	--	Order by wDate desc, wShift desc
		IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eCompShift WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn) > 0)
			BEGIN
				SELECT TOP 1
						@sPrcRowID = RowID ,
						@sPrcDate = wDate ,
						@sPrcSwitchDate = wDate ,
						@sPrcShift = wShift ,
						@sPrcSwicthShift = wShift ,
						@sPrcStartTime = wStartDateTime ,
						@sPrcEndTime = wEndDateTime
				FROM    RollsMary_Offline.dbo.eCompShift
				WHERE   wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
				ORDER BY wDate DESC ,
						wShift DESC;		    
			END
		ELSE
			BEGIN
				PRINT '#1'

				SELECT TOP 1
						@sPrcRowID = RowID ,
						@sPrcDate = wDate ,
						@sPrcSwitchDate = wDate ,
						@sPrcShift = wShift ,
						@sPrcSwicthShift = wShift ,
						@sPrcStartTime = wStartDateTime ,
						@sPrcEndTime = wEndDateTime
				FROM    RollsMary.dbo.eCompShift
				WHERE   wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn
				ORDER BY wDate DESC ,
						wShift DESC;
						
				SET @sIsOffline = 'N';
			END;

        SET @sUpdEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), GETDATE(), 112)
            + ' ' + CONVERT(NVARCHAR(8), GETDATE(), 108));
        SET @sNewStartTime = DATEADD(ss, 1, @sUpdEndTime);

	-- CREATE New Record (Last Cut Shift Time must greater than Current DateTime 60 min)
        IF ( @sPrcRowID IS NOT NULL
             AND ( @sSwitchShiftCheck = 'N'
                   OR ( @sSwitchShiftCheck = 'Y' AND DATEDIFF(MINUTE, @sPrcStartTime, GETDATE()) > 60)
                 )
           )
            --AND DATEDIFF(MINUTE, @sPrcStartTime, GETDATE()) > 60
            --AND ( ( SELECT TOP 1
            --                wLocationGrp
            --        FROM    dbo.mCompany
            --        WHERE   wCompNo = @pCompNo
            --      ) <> 'mac01'
            --      OR ( ( GETDATE() BETWEEN CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))
            --                       AND     DATEADD(HOUR, 1,
            --                                       CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 7,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 9,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 15,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 17,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --           OR ( GETDATE() BETWEEN DATEADD(HOUR, 23,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101)))
            --                          AND     DATEADD(HOUR, 24,
            --                                          CONVERT(DATETIME, CONVERT(VARCHAR, GETDATE(), 101))) )
            --         )
            --    )
            BEGIN
		

		--Select 1, @sPrcDate, @sPrcShift, @sPrcStartTime, @sPrcEndTime		
                IF ( @sPrcShift = '1' )
                    BEGIN
                        SET @sPrcDate = @sPrcDate;
                        SET @sPrcShift = '2';
                        SET @sPrcStartTime = @sNewStartTime;
                        SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), @sPrcDate, 112)
                            + '  ' + '23:59:59');
                    END;
                ELSE
                    IF ( @sPrcShift = '2' )
                        BEGIN
                            SET @sPrcDate = @sPrcDate;
                            SET @sPrcShift = '3';
                            SET @sPrcStartTime = @sNewStartTime;
                            SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), @sPrcDate, 112)
                                + '  ' + '07:59:59');
                        END;
                    ELSE
                        IF ( @sPrcShift = '3' )
                            BEGIN
                                SET @sPrcDate = DATEADD(d, 1, @sPrcDate);
                                SET @sPrcShift = '1';
                                SET @sPrcStartTime = @sNewStartTime;
                                SET @sPrcEndTime = CONVERT(DATETIME, CONVERT(NVARCHAR(8), DATEADD(d,
                                                              1, @sPrcDate), 112)
                                    + '  ' + '15:59:59');
                            END;

		------------------------------------------------------------------------------------------
                IF (@sIsOffline = 'N')
				BEGIN
					INSERT INTO RollsMary_Offline.dbo.eCompShift
					        ( RowID ,
					          wCompNo ,
					          wCageCodeIn ,
					          wDate ,
					          wShift ,
					          wStartDateTime ,
					          wEndDateTime ,
					          wComplete ,
					          wUpdBy ,
					          wUpdDt ,
					          wLineGrp
					        )
					SELECT ecs.RowID ,
                           ecs.wCompNo ,
                           ecs.wCageCodeIn ,
                           ecs.wDate ,
                           ecs.wShift ,
                           ecs.wStartDateTime ,
                           ecs.wEndDateTime ,
                           ecs.wComplete ,
                           ecs.wUpdBy ,
                           ecs.wUpdDt ,
                           ecs.wLineGrp 
					FROM RollsMary.dbo.eCompShift ecs 
					WHERE RowID = @sPrcRowID 
					AND wComplete = 0;

					--Offline Tran Dtl Row Mapping
					INSERT INTO #sDataSet_OfflineRIDMapping
					(
					    RowID,
						wHeadTranDtlRID ,
						wTailTranDtlRID ,
					    wTableName,
					    wOfflineRID,
					    wMappingStr,
					    wOnlineRID,
					    wIsDeleted
					)
					SELECT	0,
							0,
							0,
							'eCompShift',
							RowID,
							CAST(RowID AS VARCHAR(50)) + 'U',
							0,
							'Y'
					FROM RollsMary.dbo.eCompShift ecs 
					WHERE RowID = @sPrcRowID 
					AND wComplete = 0;
					--End Offline Tran Dtl Row Mapping
				END;

				UPDATE  RollsMary_Offline.dbo.eCompShift
                SET     wComplete = 1 ,
                        wEndDateTime = @sUpdEndTime
                WHERE   RowID = @sPrcRowID
                        AND wComplete = 0;

		------------------------------------------------------------------------------------------
		-- CREATE NewRecord
                EXEC spaGetRowID @pCompMainNo, 'eCompShift',
                    @rtn = @sRID OUTPUT;

                INSERT  INTO RollsMary_Offline.dbo.eCompShift
                        ( RowID ,
                          wCompNo ,
                          wCageCodeIn ,
                          wDate ,
                          wShift ,
                          wStartDateTime ,
                          wEndDateTime ,
                          wComplete ,
                          wUpdBy ,
                          wUpdDt ,
                          wLineGrp
			            )
                        SELECT  @sRID ,
                                @pCompNo ,
                                @pCageCodeIn ,
                                @sPrcDate ,
                                @sPrcShift ,
                                @sPrcStartTime ,
                                NULL ,
                                0 ,
                                @pUpdBy ,
                                GETDATE() ,
                                '';

				
				--Offline Tran Dtl Row Mapping
				INSERT INTO #sDataSet_OfflineRIDMapping
				(
				    RowID,
			        wHeadTranDtlRID ,
					wTailTranDtlRID ,
				    wTableName,
				    wOfflineRID,
				    wMappingStr,
				    wOnlineRID,
				    wIsDeleted
				)
				VALUES
				(   0,  -- RowID - bigint
			        0 , -- wHeadTranDtlRID - bigint
			        0 , -- wTailTranDtlRID - bigint
				    'eCompShift', -- wTableName - varchar(50)
				    @sRID,  -- wOfflineRID - bigint
				    CAST(@sRID AS VARCHAR(50)), -- wMappingStr - varchar(50)
				    0,  -- wOnlineRID - bigint
				    'Y'  -- wIsDeleted - char(1)
				    );
				--End Offline Tran Dtl Row Mapping

		------------------------------------------------------------------------------------------
		-- CREATE New Period if Need
        EXEC RollsMary_Offline.spq.GetCompPeriod_Offline @pCompMainNo, @pCompNo, @pCageCodeIn, @sPrcDate, 'Y', 'N', @sRtnXML OUTPUT;

		DECLARE @sDocHandle AS INT;
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @sRtnXML

		--Offline Tran Dtl Row Mapping
		INSERT INTO #sDataSet_OfflineRIDMapping
		(
		    RowID,
			wHeadTranDtlRID ,
			wTailTranDtlRID ,
		    wTableName,
		    wOfflineRID,
		    wMappingStr,
		    wOnlineRID,
		    wIsDeleted
		)
		SELECT	RowID,
			    wHeadTranDtlRID ,
				wTailTranDtlRID ,
                wTableName,
                wOfflineRID,
                wMappingStr,
                wOnlineRID,
                wIsDeleted
        FROM	OPENXML(@sDocHandle, 'DataSet/Record',1)
		WITH	( RowID BIGINT ,
			wHeadTranDtlRID BIGINT ,
			wTailTranDtlRID BIGINT ,
			wTableName VARCHAR(50) ,
			wOfflineRID BIGINT ,
			wMappingStr VARCHAR(50) ,
			wOnlineRID BIGINT,
			wIsDeleted CHAR(1)
		);
		--End Offline Tran Dtl Row Mapping
		------------------------------------------------------------------------------------------
				SET @sIsOffline = 'Y';

		------------------------------------------------------------------------------------------
		-- Update Period wStartDateTime, wEndDateTime
                IF @sPrcShift = 1
                    BEGIN
						IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wPeriod = '00' AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wStartDate = @sPrcDate) > 0)
							BEGIN
								SELECT TOP 1
										@sPeriodStartRid = RowID
								FROM    RollsMary_Offline.dbo.mSettlePeriod
								WHERE   wPeriod = '00'
										AND wCompNo = @pCompNo
										AND wCageCodeIn = @pCageCodeIn
										AND wStartDate = @sPrcDate;
							END
						ELSE
							BEGIN
								--PRINT '#2'
								SELECT TOP 1
										@sPeriodStartRid = RowID
								FROM    RollsMary.dbo.mSettlePeriod
								WHERE   wPeriod = '00'
										AND wCompNo = @pCompNo
										AND wCageCodeIn = @pCageCodeIn
										AND wStartDate = @sPrcDate;
										
								SET @sIsOffline = 'N';
							END;

                        IF @sPeriodStartRid IS NOT NULL
                            AND @sPeriodStartRid != 0
                            BEGIN
								IF (@sIsOffline = 'N')
								BEGIN
								    INSERT INTO dbo.mSettlePeriod
								    (
								        RowID,
								        wCompNo,
								        wCageCodeIn,
								        wPeriodCodeIn,
								        wYear,
								        wMonth,
								        wPeriod,
								        wStartDate,
								        wEndDate,
								        wStartDateTime,
								        wEndDateTime,
								        wUpdBy,
								        wUpdDt
								    )
								    SELECT	msp.RowID,
                                            msp.wCompNo,
                                            msp.wCageCodeIn,
                                            msp.wPeriodCodeIn,
                                            msp.wYear,
                                            msp.wMonth,
                                            msp.wPeriod,
                                            msp.wStartDate,
                                            msp.wEndDate,
                                            msp.wStartDateTime,
                                            msp.wEndDateTime,
                                            msp.wUpdBy,
                                            msp.wUpdDt
                                    FROM RollsMary.dbo.mSettlePeriod msp
									WHERE RowID = @sPeriodStartRid;

									--Offline Tran Dtl Row Mapping
									INSERT INTO #sDataSet_OfflineRIDMapping
									(
									    RowID,
										wHeadTranDtlRID,
										wTailTranDtlRID,
									    wTableName,
									    wOfflineRID,
									    wMappingStr,
									    wOnlineRID,
									    wIsDeleted
									)
									VALUES
									(   0,  -- RowID - bigint
										0, -- wHeadTranDtlRID - bigint
										0, -- wTailTranDtlRID - bigint
									    'mSettlePeriod', -- wTableName - varchar(50)
									    @sPeriodStartRid,  -- wOfflineRID - bigint
									    CAST(@sPeriodStartRid AS VARCHAR(50)) + 'U', -- wMappingStr - varchar(50)
									    0,  -- wOnlineRID - bigint
									    'Y'  -- wIsDeleted - char(1)
									    );
									--End Offline Tran Dtl Row Mapping
								END;

                                UPDATE  RollsMary_Offline.dbo.mSettlePeriod
                                SET     wStartDateTime = @sPrcStartTime
                                WHERE   RowID = @sPeriodStartRid;
                            END;
                    END;

		------------------------------------------------------------------------------------------
				SET @sIsOffline = 'Y';

		--
                IF @sPrcSwicthShift = 3
                    BEGIN
						IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wPeriod = '00' AND wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wEndDate = @sPrcSwitchDate) > 0)
							BEGIN
								SELECT TOP 1
										@sPeriodEndRid = RowID
								FROM    RollsMary_Offline.dbo.mSettlePeriod
								WHERE   wPeriod = '00'
										AND wCompNo = @pCompNo
										AND wCageCodeIn = @pCageCodeIn
										AND wEndDate = @sPrcSwitchDate;
							END
						ELSE 
							BEGIN
								PRINT '#3'

								SELECT TOP 1
										@sPeriodEndRid = RowID
								FROM    RollsMary.dbo.mSettlePeriod
								WHERE   wPeriod = '00'
										AND wCompNo = @pCompNo
										AND wCageCodeIn = @pCageCodeIn
										AND wEndDate = @sPrcSwitchDate;
								
								SET @sIsOffline = 'N';
							END;

                        IF @sPeriodEndRid IS NOT NULL
                            AND @sPeriodEndRid != 0
                            BEGIN
								IF (@sIsOffline = 'N')
								BEGIN
									INSERT INTO RollsMary_Offline.dbo.mSettlePeriod
									        ( RowID ,
									          wCompNo ,
									          wCageCodeIn ,
									          wPeriodCodeIn ,
									          wYear ,
									          wMonth ,
									          wPeriod ,
									          wStartDate ,
									          wEndDate ,
									          wStartDateTime ,
									          wEndDateTime ,
									          wUpdBy ,
									          wUpdDt
									        )
									SELECT RowID ,
                                           wCompNo ,
                                           wCageCodeIn ,
                                           wPeriodCodeIn ,
                                           wYear ,
                                           wMonth ,
                                           wPeriod ,
                                           wStartDate ,
                                           wEndDate ,
                                           wStartDateTime ,
                                           wEndDateTime ,
                                           wUpdBy ,
                                           wUpdDt 
									FROM RollsMary.dbo.mSettlePeriod
									WHERE RowID = @sPeriodEndRid;

									--Offline Tran Dtl Row Mapping
									INSERT INTO #sDataSet_OfflineRIDMapping
									(
										RowID,
										wHeadTranDtlRID,
										wTailTranDtlRID,
										wTableName,
										wOfflineRID,
										wMappingStr,
										wOnlineRID,
										wIsDeleted
									)
									SELECT	0,
											0,
											0,
											'mSettlePeriod',
											msp.RowID, 
											CAST(msp.RowID AS VARCHAR(50)) + 'U',
											0,
											'Y'
									FROM RollsMary.dbo.mSettlePeriod msp
									WHERE RowID = @sPeriodEndRid;
									--End Offline Tran Dtl Row Mapping
								END;

                                UPDATE  RollsMary_Offline.dbo.mSettlePeriod
                                SET     wEndDateTime = @sUpdEndTime
                                WHERE   RowID = @sPeriodEndRid;
                            END;
                    END;
				------------------------------------------------------------------------------------------		
            END;
		IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @sPrcDate BETWEEN wStartDate AND wEndDate) > 0)
			BEGIN
				SELECT  @sPeriodCodeIn = wPeriodCodeIn
				FROM    RollsMary_Offline.dbo.mSettlePeriod
				WHERE   wCompNo = @pCompNo
						AND wCageCodeIn = @pCageCodeIn
						AND @sPrcDate BETWEEN wStartDate AND wEndDate;		    
			END
		ELSE
			BEGIN
				SELECT  @sPeriodCodeIn = wPeriodCodeIn
				FROM    RollsMary.dbo.mSettlePeriod
				WHERE   wCompNo = @pCompNo
						AND wCageCodeIn = @pCageCodeIn
						AND @sPrcDate BETWEEN wStartDate AND wEndDate;		    
			END;

        SELECT  RowID = @sRID ,
                wCompNo = @pCompNo ,
                wCageCodeIn = @pCageCodeIn ,
                wInputDate = @sPrcDate ,
                wInputShift = @sPrcShift ,
                wStartTime = @sPrcStartTime ,
                wEndTime = @sPrcEndTime ,
                wPeriodCodeIn = @sPeriodCodeIn ,
                wLineGrp = '';

		-- Start Alfred Offline Output 20180314
		SET @pOfflineParamUpdateXML = (
		SELECT *
		FROM (
			SELECT	'eCompShift' AS wTableName,
					@sRID AS RowID,
					@sPrcDate AS wPrcDate,
					@sPrcSwitchDate AS wPrcSwitchDate,
					@sPrcShift AS wPrcShift,
					@sPrcSwicthShift AS wPrcSwicthShift,
					@sPrcStartTime AS wStartDateTime,
					@sUpdEndTime AS wEndDateTime
		) cteData
		FOR XML RAW('Record'), ROOT('DataSet')
		);
		-- End Alfred Offline Output 20180314

		-- Start Offline Tran Dtl Row Mapping Output 20180424
		SET @pOfflineRIDMappingXML = (
			SELECT sdsorm.RowID ,
					sdsorm.wHeadTranDtlRID ,
					sdsorm.wTailTranDtlRID ,
					sdsorm.wTableName ,
					sdsorm.wOfflineRID ,
					sdsorm.wMappingStr ,
					sdsorm.wOnlineRID,
					sdsorm.wIsDeleted
			FROM #sDataSet_OfflineRIDMapping sdsorm
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		-- End Offline Tran Dtl Row Mapping Output 20180424

		EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
            DROP TABLE #sDataSet_OfflineRIDMapping;
    END;
GO
