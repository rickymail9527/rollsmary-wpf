SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcs]
    @pProcsType VARCHAR(50) ,
    @pSpParamXML XML ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
    BEGIN
		--dbml
		--DECLARE @RtnResult AS TABLE(
		--	pProcsType VARCHAR(50),
		--	pSpParamXML XML, 
	 --   	RowId	INT
		-- )
		-- SELECT * FROM @RtnResult
		-- RETURN

        DECLARE @sRowID BIGINT = 0 ,
            @vUserId BIGINT ,
            @vDocHandle INT ,
            @vSpName VARCHAR(50) ,
            @vSpParam NVARCHAR(MAX) ,
			@sCurrDateTime DATETIME2 = dbo.fnUTC8Now(),
            @pMainCompNo INT = 0;

        BEGIN TRY
            SELECT TOP 1
                    @vUserId = RowID
            FROM    mUsr
            WHERE   wUsrId = 'SYSTEM';

            DECLARE @pCompMainNo INT,
				@pYearMth VARCHAR(6) = ''
				
            DECLARE @sAgentCodeIn VARCHAR(14);
            DECLARE @sDate DATETIME;
			DECLARE @sRefNo VARCHAR(15);
			----------------------------------------------------------------------------
			-- Sync to Other Line Group
            IF @pProcsType = 'SYOTHGRP'
                BEGIN
                    DECLARE @pTableName VARCHAR(100) ,
                        @pRowId BIGINT ,  ---  data 
                        @pActionType VARCHAR(10) , -- I/U/D
                        @pAgentLineGrp VARCHAR(10) ,
                        @pSyncType VARCHAR(10) = 'DEFAULT' ,  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
                        @pIsPostNow BIT = 0;

                    EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                        @pSpParamXML;
                    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                    FOR
                        SELECT  *
                        FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
					WITH (
						wCompMainNo	INT				 '@pCompMainNo',
						wTableName		VARCHAR(100) '@pTableName',
						wRowId			BIGINT		 '@pRowId',  
						wActionType	VARCHAR(10)		 '@pActionType', 
						wAgentLineGrp	VARCHAR(10)  '@pAgentLineGrp',
						wSyncType		VARCHAR(10)  '@pSyncType',
						wIsPostNow		BIT			 '@pIsPostNow'
					);

                    OPEN vRecCursor;
                    FETCH NEXT FROM vRecCursor
						INTO @pCompMainNo, @pTableName, @pRowId, @pActionType,
                        @pAgentLineGrp, @pSyncType, @pIsPostNow;
                    CLOSE vRecCursor;
                    DEALLOCATE vRecCursor;

                    SET @pMainCompNo = @pCompMainNo;
                    SET @vSpName = 'spa.SynRecToOthLineGrp';
                    SET @vSpParam = '@pCompMainNo='
                        + CONVERT(VARCHAR(4), @pCompMainNo)
                        + ', @pTableName=''' + @pTableName + ''''
                        + ', @pRowId=' + CONVERT(VARCHAR(20), @pRowId)
                        + ', @pActionType=''' + @pActionType + ''''
                        + ', @pAgentLineGrp=''' + @pAgentLineGrp + ''''
                        + ', @pSyncType=''' + @pSyncType + ''''
                        + ', @pIsPostNow=' + CONVERT(VARCHAR(4), @pIsPostNow)
                        + ', @pErrCode=@pErrCode OUTPUT'
                        + --@pErrCode same with [spa].[ExecuteQueProcs]
                        ', @pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]


                    EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
                        @sRowID OUTPUT;

					SET @sCurrDateTime = dbo.fnUTC8Now();

                    INSERT  INTO eQueProcs
                            ( RowID ,
                              wCompNo ,
                              wProcsType ,
                              wSpName ,
                              wSpParam ,
                              wStatus ,
                              wCrtBy ,
                              wCrtDt ,
                              wUpdBy ,
                              wUpdDt
                            )
                    VALUES  ( @sRowID ,
                              @pCompMainNo ,
                              @pProcsType ,
                              @vSpName ,
                              @vSpParam ,
                              'O' ,
                              @vUserId ,
                              @sCurrDateTime ,
                              NULL ,
                              @sCurrDateTime
                            );

                END;

            ----------------------------------------------------------------------------
			-- Set SetSettleTran_TryRun-wNeedGen to 'Y' When Rolling, Expense, BFDrink, BFExp...Changed
			ELSE 
				IF @pProcsType = 'SETTLEGENUPDATE'
                    BEGIN
                        DECLARE @pAgentCodeIn VARCHAR(14) ,                            
                            @pCompNo INT;

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
						WITH (
							wCompMainNo		INT			 '@pMainCompNo',
							wAgentCodeIn	VARCHAR(14)  '@pAgentCodeIn',
							wYearMth		VARCHAR(6)	 '@pYearMth',  
							wCompNo			INT			 '@pCompNo'
						);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @pCompMainNo, @pAgentCodeIn, @pYearMth, @pCompNo;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = @pCompMainNo;
                        SET @vSpName = 'spa.SetSettleTranGenUpdate';
                        SET @vSpParam = '@pAgentCodeIn=''' + @pAgentCodeIn
                            + '''' + ', @pYearMth=''' + @pYearMth + ''''
                            + ', @pCompNo=' + CONVERT(VARCHAR(4), @pCompNo)
                            + ', @pMainCompNo='
                            + CONVERT(VARCHAR(4), @pMainCompNo)
                            + ', @pErrCode=@pErrCode OUTPUT'
                            + --@pErrCode same with [spa].[ExecuteQueProcs]
                            ', @pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

						IF (SELECT COUNT(*) FROM eQueProcs WITH (NOLOCK) WHERE wStatus='O' AND wSpName= @vSpName AND wSpParam= @vSpParam) = 0 BEGIN	-- Prevent duplicate process

							EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
								@sRowID OUTPUT;

							SET @sCurrDateTime = dbo.fnUTC8Now();
							INSERT  INTO eQueProcs
									( RowID ,
									  wCompNo ,
									  wProcsType ,
									  wSpName ,
									  wSpParam ,
									  wStatus ,
									  wCrtBy ,
									  wCrtDt ,
									  wUpdBy ,
									  wUpdDt ,
									  wPriority
									)
							VALUES  ( @sRowID ,
									  @pCompMainNo ,
									  @pProcsType ,
									  @vSpName ,
									  @vSpParam ,
									  'O' ,
									  @vUserId ,
									  @sCurrDateTime,
									  NULL ,
									  @sCurrDateTime ,
									  4
									);
						END

                    END;	

			----------------------------------------------------------------------------
			-- For MonthEnd Process
			ELSE
                IF @pProcsType = 'SETMTHENDINFO'
                    BEGIN
                        DECLARE @vCompNo INT;
                        DECLARE @vYearMth VARCHAR(6);
                        DECLARE @vAgentCodeIn VARCHAR(18);
                        DECLARE @vLineGrp NVARCHAR(10);
                        DECLARE @vTranType NVARCHAR(1);			-- '', H, D
                        DECLARE @vIsSummary NVARCHAR(1);		-- Y/N (for pTranType='H')
                        DECLARE @vCreateRec NVARCHAR(1);		-- Y/N (Y-Save to Table, N-Preview)
                        DECLARE @vTryRunMode NVARCHAR(2)= '0';	-- 0 - Normal, 1 - Try Run (For 消費SMS)
                        DECLARE @vLocationGrp VARCHAR(15) = '';
                        DECLARE @vGlobalPointFxRate NUMERIC(12, 6);			-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency (eg. HKD to AUD 0.125)
                        DECLARE @vFxRate_ForeignToHKD NUMERIC(12, 6);		-- no use
                        DECLARE @vCurrFxRateLst NVARCHAR(MAX);
                        DECLARE @vUpdBy BIGINT;

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
						WITH (
								wCompNo INT '@pCompNo',
								wYearMth VARCHAR(6) '@pYearMth',
								wAgentCodeIn VARCHAR(18) '@pAgentCodeIn',
								wLineGrp NVARCHAR(10) '@pLineGrp',
								wTranType VARCHAR(1) '@pTranType',
								wIsSummary VARCHAR(1) '@pIsSummary',
								wCreateRec VARCHAR(1) '@pCreateRec',
								wTryRunMode VARCHAR(2) '@pTryRunMode',
								wLocationGrp VARCHAR(15) '@pLocationGrp',
								wGlobalPointFxRate NUMERIC(12,6) '@pGlobalPointFxRate',
								wFxRate_ForeignToHKD NUMERIC(12,6) '@pFxRate_ForeignToHKD',
								wCurrFxRateLst NVARCHAR(MAX) '@pCurrFxRateLst',
								wUpdBy BIGINT '@pUpdBy'					
						);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @vCompNo, @vYearMth, @vAgentCodeIn, @vLineGrp, @vTranType,
                            @vIsSummary, @vCreateRec, @vTryRunMode,
                            @vLocationGrp, @vGlobalPointFxRate,
                            @vFxRate_ForeignToHKD, @vCurrFxRateLst,
                            @vUpdBy;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;
			
                        SET @pMainCompNo = @vCompNo;
                        SET @vSpName = 'spa.SetMthEndInfo';
                        SET @vSpParam = '@pCompNo='
                            + CONVERT(VARCHAR(4), @vCompNo)
                            + ', @pYearMth=''' + @vYearMth + ''''
                            + ', @pAgentCodeIn=''' + @vAgentCodeIn + ''''
                            + ', @pLineGrp=''' + @vLineGrp + ''''
                            + ', @pTranType=''' + @vTranType + ''''
                            + ', @pIsSummary=''' + @vIsSummary + ''''
                            + ', @pCreateRec=''' + @vCreateRec + ''''
                            + ', @pTryRunMode=''' + @vTryRunMode + ''''
                            + ', @pLocationGrp=''' + @vLocationGrp + ''''
                            + ', @pGlobalPointFxRate='''
                            + CONVERT(VARCHAR(10), @vGlobalPointFxRate)
                            + '''' + ', @pFxRate_ForeignToHKD='''
                            + CONVERT(VARCHAR(10), @vFxRate_ForeignToHKD)
                            + ''''
                            + ( CASE WHEN @vCurrFxRateLst IS NULL
                                        THEN ', @pCurrFxRateLst=NULL'
                                        ELSE ', @pCurrFxRateLst='''
                                            + CONVERT(NVARCHAR(MAX), @vCurrFxRateLst)
                                            + ''''
                                END ) + ', @pUpdBy='
                            + CONVERT(VARCHAR(MAX), @vUpdBy)
                            + ', @pRtnCode=@pErrCode OUTPUT'
                            + --@pErrCode same with [spa].[ExecuteQueProcs]
                            ', @pErrMessage=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

                        EXEC spa.GetRowID @pMainCompNo, 'eQueProcs',
                            @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt ,
                                    wPriority
                                )
                        VALUES  ( @sRowID ,
                                    @pMainCompNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime ,
                                    NULL ,
                                    @sCurrDateTime,
                                    1
                                );

                    END;

			----------------------------------------------------------------------------
			-- For Daily Expense SMS (消費SMS)
			ELSE
				IF @pProcsType = 'DAILYEXPSMS'
                    BEGIN
                        DECLARE @pDate DATETIME;
						DECLARE @pSettleYearMth VARCHAR(6);
                        DECLARE @wAgentCodeIn VARCHAR(14);

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wDate DATETIME '@pDate',
								wSettleYearMth VARCHAR(6) '@pSettleYearMth',
								wAgentCodeIn VARCHAR(14) '@pAgentCodeIn'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @pDate, @pSettleYearMth, @wAgentCodeIn;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetDailyExpRollingAgentList';
                        SET @vSpParam = '@pDate='''
                            + CONVERT(VARCHAR(10), @pDate, 120) + ''''
                            + ', @pAgentCodeIn=''' + @wAgentCodeIn + ''''
							+ ', @pSettleYearMth=''' + @pSettleYearMth + '''';

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
                            @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    NULL ,
                                    @sCurrDateTime
                                );

                    END;	
					
			----------------------------------------------------------------------------
			-- For Daily Telebet agent summary (SCM電投專家每日總匯)
			ELSE
				IF @pProcsType = 'TELBAGENTDAILYSUMSMS'
                    BEGIN
                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT *
                            FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wAgentCodeIn VARCHAR(14) '@pAgentCodeIn',
								wDate DATETIME '@pDate'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @sAgentCodeIn, @sDate;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetTelebetAgentDailySum';
                        SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
							', @pDate=''' + CONVERT(VARCHAR(10), @sDate, 120) + ''''

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;	
			----------------------------------------------------------------------------
			-- Generate 貴賓會申請表 (開戶表) [pdf] when agent 開戶
            ELSE
                IF @pProcsType = 'ACCAPPFORM'
                    BEGIN
                        DECLARE @aAgentCodeIn VARCHAR(14);

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								aAgentCodeIn VARCHAR(14) '@pAgentCodeIn'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @aAgentCodeIn;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetRptAccAppForm';
                        SET @vSpParam = '@pAgentCodeIn='''
                            + @aAgentCodeIn + '''';

                        EXEC spa.GetRowID @pCompMainNo,
                            'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    NULL ,
                                    @sCurrDateTime
                                );

                    END;	

			----------------------------------------------------------------------------
			-- Update to HKD FxRate and HKDRolling in eRollTranDtl
            ELSE
                IF @pProcsType = 'RECALROLLTRANDTLFXRATE'
                    BEGIN
						DECLARE @pCurrCode VARCHAR(3),
							@pFxRate NUMERIC(12,6)

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
						
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
							SELECT  *
							FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
						WITH (
							wMainCompNo	INT				'@pMainCompNo',
							wCurrCode VARCHAR(3)		'@pCurrCode',
							wYearMth VARCHAR(6)			'@pYearMth',
							wFxRate	NUMERIC(12,6)		'@pFxRate'
						);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
							INTO @pMainCompNo, @pCurrCode, @pYearMth, @pFxRate;
						CLOSE vRecCursor;
						DEALLOCATE vRecCursor;

						SET @vSpName = 'spa.SetRecalRollTranDtlFxRate';
                        SET @vSpParam = '@pCurrCode=''' + @pCurrCode + '''' 
							+ ', @pYearMth=''' + @pYearMth + ''''
							+ ', @pFxRate=''' + CONVERT(VARCHAR(10), @pFxRate) + ''''
                            + ', @pErrCode=@pErrCode OUTPUT'
                            + ', @pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

						EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
							@sRowID OUTPUT;			
            
						SET @sCurrDateTime = dbo.fnUTC8Now();
                         INSERT  INTO eQueProcs
								( RowID ,
								  wCompNo ,
								  wProcsType ,
								  wSpName ,
								  wSpParam ,
								  wStatus ,
								  wCrtBy ,
								  wCrtDt ,
								  wUpdBy ,
								  wUpdDt
								)
						VALUES  ( @sRowID ,
								  @pMainCompNo ,
								  @pProcsType ,
								  @vSpName ,
								  @vSpParam ,
								  'O' ,
								  @vUserId ,
								  @sCurrDateTime ,
								  NULL ,
								  @sCurrDateTime
								);
								                              
                    END;
			----------------------------------------------------------------------------
			-- For Credit Control Daily Follow Tips (Credit Control當日部門跟進事項)
			ELSE
				IF @pProcsType = 'FOLLOWTIPS'
                    BEGIN
                        DECLARE @pType VARCHAR(10);

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								pType VARCHAR(10) '@pType'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @pType;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetCreditControlDailyFollowTips';
                        SET @vSpParam = '@pType=''' + @pType + '''';

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
                            @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();
                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    NULL ,
                                    @sCurrDateTime
                                );

                    END;	

			----------------------------------------------------------------------------
			-- After month end process to recal SettleIOUPenaltyAgentDtlTran
			ELSE
				IF @pProcsType = 'RECALSETTLEIOUPENALTYAGENTDTLTRAN'
                    BEGIN
                        DECLARE @pSettleTranNo VARCHAR(14);

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								pSettleTranNo VARCHAR(14) '@pSettleTranNo'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @pSettleTranNo;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'util.RecalSettleIOUPenaltyAgentDtlTran';
                        SET @vSpParam = '@pSettleTranNo=''' + @pSettleTranNo + '''';

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs',
                            @sRowID OUTPUT;

					    SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;	
			----------------------------------------------------------------------------
			-- For Daily EasyBet agent summary (Easy Bet)
			ELSE
				IF @pProcsType = 'DAILYEASYBETSMS'
                    BEGIN
                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT *
                            FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wAgentCodeIn VARCHAR(14) '@pAgentCodeIn',
								wDate DATETIME '@pDate'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @sAgentCodeIn, @sDate;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spa.GenEasyBetDailySMS';
                        SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
							', @pDate=''' + CONVERT(VARCHAR(10), @sDate, 120) + ''''

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;	
			----------------------------------------------------------------------------
			-- For Agent update Send TranLog SMS
			ELSE
				IF @pProcsType = 'AGENTTRANLOGSMS'
                    BEGIN
                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT *
                            FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wRowID BIGINT '@pRowID'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @sRowID;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetSMSAgentTranLog';
                        SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(14), @sRowID) + ''''

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;	
			----------------------------------------------------------------------------
			-- For Gen Thumbnail Doc
			ELSE
				IF @pProcsType = 'DOCTHUMBNAIL'
                    BEGIN
                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT *
                            FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wRowID BIGINT '@pRowID'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @sRowID;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spq.GetDocThumbnailGuid';
                        SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(14), @sRowID) + ''''

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;	
			----------------------------------------------------------------------------
			-- Send Agent Inactive SMS To MD Agent Follow Staff
			ELSE
				IF @pProcsType = 'INACTIVEAGENTMDFOLLOW'
				BEGIN
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT * FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14) '@pAgentCodeIn');

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sAgentCodeIn;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'spa.GenInactiveAgentMDFollowSMS';
					   SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''';

					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
										    wCompNo,
										    wProcsType,
										    wSpName,
										    wSpParam,
										    wStatus,
										    wCrtBy,
										    wCrtDt,
										    wUpdBy,
										    wUpdDt
										)
					   VALUES (
							    @sRowID,
							    @pCompMainNo,
							    @pProcsType,
							    @vSpName,
							    @vSpParam,
							    'O',
							    @vUserId,
							    @sCurrDateTime,
							    1000000000,
							    @sCurrDateTime
							);

					   FETCH NEXT FROM vRecCursor
					   INTO @sAgentCodeIn;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

				END;
		  ----------------------------------------------------------------------------
		  ----------------------------------------------------------------------------
			-- For Sun People Daily EasyBet summary (Easy Bet)
			ELSE
				IF @pProcsType = 'SUNPEOPLEDAILYEASYBETSMS'
                    BEGIN
                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT *
                            FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
							WITH (
								wDate DATETIME '@pDate'
							);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @sDate;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;

                        SET @pMainCompNo = 10;
                        SET @pCompMainNo = 10;
                        SET @vSpName = 'spa.GenSunPeopleEasyBetDailySMS';
                        SET @vSpParam = '@pDate=''' + CONVERT(VARCHAR(10), @sDate, 120) + ''''

                        EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						SET @sCurrDateTime = dbo.fnUTC8Now();

                        INSERT  INTO eQueProcs
                                ( RowID ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    wStatus ,
                                    wCrtBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt
                                )
                        VALUES  ( @sRowID ,
                                    @pCompMainNo ,
                                    @pProcsType ,
                                    @vSpName ,
                                    @vSpParam ,
                                    'O' ,
                                    @vUserId ,
                                    @sCurrDateTime,
                                    1000000000 ,
                                    @sCurrDateTime
                                );

                    END;
			ELSE
				IF @pProcsType = 'IOUWARN_ONEDAYTOOVERDUESMS'
				BEGIN
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT wRefNo FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wRefNo VARCHAR(15));

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sRefNo;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'spa.GenIOUWarnOneDayToOverdue';
					   SET @vSpParam = '@pRefNo=''' + @sRefNo + '''';

					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
										    wCompNo,
										    wProcsType,
										    wSpName,
										    wSpParam,
										    wStatus,
										    wCrtBy,
										    wCrtDt,
										    wUpdBy,
										    wUpdDt
										)
					   VALUES (
							    @sRowID,
							    @pCompMainNo,
							    @pProcsType,
							    @vSpName,
							    @vSpParam,
							    'O',
							    @vUserId,
							    @sCurrDateTime,
							    1000000000,
							    @sCurrDateTime
							);

					   FETCH NEXT FROM vRecCursor
					   INTO @sRefNo;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

				END;
			ELSE
				--2018-03-31 R#46530 補全eTripDtl和eTripSMSTrace的資料，因為有些eAgentActivities的資料沒mapping到
				IF @pProcsType = 'RECALTRIPDTLANDTRIPSMSTRACE'
                BEGIN
					DECLARE @sTripRid BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT wTripRid FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wTripRid BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sTripRid;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'util.RecalTripDtlAndTripSMSTrace';
					   SET @vSpParam = '@pTripRid=''' + CONVERT(VARCHAR(14),@sTripRid) + '''';

					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
										    wCompNo,
										    wProcsType,
										    wSpName,
										    wSpParam,
										    wStatus,
										    wCrtBy,
										    wCrtDt,
										    wUpdBy,
										    wUpdDt
										)
					   VALUES (
							    @sRowID,
							    @pCompMainNo,
							    @pProcsType,
							    @vSpName,
							    @vSpParam,
							    'O',
							    @vUserId,
							    @sCurrDateTime,
							    1000000000,
							    @sCurrDateTime
							);

					   FETCH NEXT FROM vRecCursor
					   INTO @sTripRid;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

				END;
			ELSE
				IF @pProcsType = 'ACCOUNTTYPE_UPV2SMS' --2018-03-16 R#45597,OP#16177 新開戶及新會籍SMS,代理升級訊息
				BEGIN
					DECLARE @sAgentAccountTypeTranV2Rid BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT wAgentAccountTypeTranV2Rid FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentAccountTypeTranV2Rid BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sAgentAccountTypeTranV2Rid;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'spa.GenAccountTypeUpV2SMS';
					   SET @vSpParam = '@pAgentAccountTypeTranV2Rid=''' + CONVERT(VARCHAR(14),@sAgentAccountTypeTranV2Rid) + '''';

					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
										    wCompNo,
										    wProcsType,
										    wSpName,
										    wSpParam,
										    wStatus,
										    wCrtBy,
										    wCrtDt,
										    wUpdBy,
										    wUpdDt
										)
					   VALUES (
							    @sRowID,
							    @pCompMainNo,
							    @pProcsType,
							    @vSpName,
							    @vSpParam,
							    'O',
							    @vUserId,
							    @sCurrDateTime,
							    1000000000,
							    @sCurrDateTime
							);

					   FETCH NEXT FROM vRecCursor
					   INTO @sAgentAccountTypeTranV2Rid;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

				END;
		   ELSE
				IF @pProcsType = 'ACCOUNTTYPE_NEARLYDOWNV2SMS' --2018-03-20 R#45597,OP#16177 新開戶及新會籍SMS,代理即將降級訊息
				BEGIN
					DECLARE @sTempAgentAccountTypeTranV2Rid BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT wAgentAccountTypeTranV2Rid FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentAccountTypeTranV2Rid BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sTempAgentAccountTypeTranV2Rid;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'spa.GenAccountTypeNearlyDownV2SMS';
					   SET @vSpParam = '@pAgentAccountTypeTranV2Rid=''' + CONVERT(VARCHAR(14),@sTempAgentAccountTypeTranV2Rid) + '''';

					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
										    wCompNo,
										    wProcsType,
										    wSpName,
										    wSpParam,
										    wStatus,
										    wCrtBy,
										    wCrtDt,
										    wUpdBy,
										    wUpdDt
										)
					   VALUES (
							    @sRowID,
							    @pCompMainNo,
							    @pProcsType,
							    @vSpName,
							    @vSpParam,
							    'O',
							    @vUserId,
							    @sCurrDateTime,
							    1000000000,
							    @sCurrDateTime
							);

					   FETCH NEXT FROM vRecCursor
					   INTO @sTempAgentAccountTypeTranV2Rid;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

				END;
		   --2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
		   ELSE
				IF @pProcsType = 'INTRODUCEFOLLOWSTAFFSMS'
                    BEGIN
                        DECLARE @sTemplateType VARCHAR(50)

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wAgentCodeIn, wTemplateType FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14),wTemplateType VARCHAR(50));

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn, @sTemplateType;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = 'spa.GenIntroduceFollowStaff';
						   SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
											', @pTemplateType=''' + @sTemplateType + '''';

						   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						   SET @sCurrDateTime = dbo.fnUTC8Now();

						   INSERT INTO eQueProcs (   RowID,
												wCompNo,
												wProcsType,
												wSpName,
												wSpParam,
												wStatus,
												wCrtBy,
												wCrtDt,
												wUpdBy,
												wUpdDt
											)
						   VALUES (
									@sRowID,
									@pCompMainNo,
									@pProcsType,
									@vSpName,
									@vSpParam,
									'O',
									@vUserId,
									@sCurrDateTime,
									1000000000,
									@sCurrDateTime
								);

						   FETCH NEXT FROM vRecCursor
						   INTO @sAgentCodeIn, @sTemplateType;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
		   --生日訊息
		   ELSE  
			 IF @pProcsType IN('BIRTHDAY_REMIND_BOSSSMS','BIRTHDAY_REMIND_MANAGESMS','BIRTHDAY_REMIND_CLIENTSMS')
			 BEGIN
			     DECLARE @sBirthDate DATE,@sSendDateTime DATETIME;
				 EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				FOR
				SELECT wAgentCodeIn,wBirthDate,wSendDateTime FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14),wBirthDate DATE, wSendDateTime DATETIME);

				OPEN vRecCursor;
				FETCH NEXT FROM vRecCursor
				INTO @sAgentCodeIn, @sBirthDate,@sSendDateTime;
				WHILE @@FETCH_STATUS = 0
				BEGIN
				    SET @pMainCompNo = 10;
				    SET @pCompMainNo = 10;
				    SET @vSpName = 'spa.GenBirthDayRemind';
				    SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
										  ',@pBirthDate='''  + CONVERT(VARCHAR(10), @sBirthDate, 120) + '''' +
										  ',@pSendDateTime=''' + CONVERT(VARCHAR(20), @sSendDateTime,20 ) +'''';

										  
				    IF (SELECT COUNT(*) FROM eQueProcs WITH (NOLOCK) WHERE wStatus='O' AND wSpName= @vSpName AND wSpParam= @vSpParam) = 0 BEGIN	-- Prevent duplicate process
					   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

					   SET @sCurrDateTime = dbo.fnUTC8Now();

					   INSERT INTO eQueProcs (   RowID,
											 wCompNo,
											 wProcsType,
											 wSpName,
											 wSpParam,
											 wStatus,
											 wCrtBy,
											 wCrtDt,
											 wUpdBy,
											 wUpdDt
										  )
					   VALUES (
								@sRowID,
								@pCompMainNo,
								@pProcsType,
								@vSpName,
								@vSpParam,
								'O',
								@vUserId,
								@sCurrDateTime,
								1000000000,
								@sCurrDateTime
							 );
					END
				    FETCH NEXT FROM vRecCursor
				    INTO @sAgentCodeIn, @sBirthDate,@sSendDateTime;
				END;

				CLOSE vRecCursor;
				DEALLOCATE vRecCursor;

			 END
			--2018-04-26版面：R#47842,Rollex 開戶SMS 轉用寫落Queue 由MARY 去GEN
		   ELSE
				IF @pProcsType = 'ROLLEX_WELCOMESMS'
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wAgentCodeIn FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14));

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = 'dbo.spaGenRollexWelcomeSMS';
						   SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''';

						   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						   SET @sCurrDateTime = dbo.fnUTC8Now();

						   INSERT INTO eQueProcs (   RowID,
												wCompNo,
												wProcsType,
												wSpName,
												wSpParam,
												wStatus,
												wCrtBy,
												wCrtDt,
												wUpdBy,
												wUpdDt
											)
						   VALUES (
									@sRowID,
									@pCompMainNo,
									@pProcsType,
									@vSpName,
									@vSpParam,
									'O',
									@vUserId,
									@sCurrDateTime,
									1000000000,
									@sCurrDateTime
								);

						   FETCH NEXT FROM vRecCursor
						   INTO @sAgentCodeIn;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
		  -- Others 
            ELSE
                BEGIN
					DECLARE @sRowNum BIGINT = 0;

                    EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                        @pSpParamXML;

                
                    SELECT  RowId = CAST(0 AS BIGINT) ,
                            RowNum = ROW_NUMBER() OVER ( ORDER BY wCompNo ) ,
                            *
                    INTO    #sInsert
                    FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1) WITH (
						wCompNo INT, wProcsType VARCHAR(50), wSpName VARCHAR(50), wSpParam NVARCHAR(MAX), wUpdBy BIGINT
					);
            
                    WHILE EXISTS ( SELECT 1
                                    FROM   #sInsert
                                    WHERE  RowId = 0 )
                        BEGIN
                            SELECT TOP 1
                                    @sRowNum = RowNum
                            FROM    #sInsert
                            WHERE   RowId = 0;
                
                            EXEC spa.GetRowID 99,
                                'eQueProcs',
                                @sRowID OUTPUT;
                            UPDATE  #sInsert
                            SET     RowId = @sRowID
                            WHERE   RowNum = @sRowNum;
                        END;
					
					SET @sCurrDateTime = dbo.fnUTC8Now();

                    INSERT  eQueProcs
                            ( RowID ,
                                wCompNo ,
                                wProcsType ,
                                wSpName ,
                                wSpParam ,
                                wStatus ,
                                wCrtBy ,
                                wCrtDt ,
                                wUpdBy ,
                                wUpdDt
                            )
                            SELECT  RowId ,
                                    wCompNo ,
                                    wProcsType ,
                                    wSpName ,
                                    wSpParam ,
                                    'O' ,
                                    wUpdBy ,
                                   @sCurrDateTime ,
                                    wUpdBy ,
                                   @sCurrDateTime
                            FROM    #sInsert;

                    DROP TABLE #sInsert;     
                END;
			----------------------------------------------------------------------------

            SET @pErrCode = 0;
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
                                  @sCatchErrorMessage,
                                  CONVERT(VARCHAR, ERROR_LINE()));

	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END

	    -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;

        EXEC sp_xml_removedocument @vDocHandle;

    END;

GO
