SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcs]
/*
版面:  寫入QueProcs的處理
 --2019-05-16 用於E城截更流程按CompNo分mQueProcsGroup, 一個公司一個ProcsType,因爲現時運行速度慢,1.5萬多Record, 要200多Min
 --2019-06-10  Fix CompNo分mQueProcsGroup
 --2019-07-03 R#59839,OP#31457 集團每日客下大於800萬日結訊息
 --2019-07-24 R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
 --2019-07-31 R#60822,重設代理登入密碼（代理戶口）（E城）
 --2019-08-16 R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
 --2020-04-10 OP#29498, 佣金設定改用貨幣作設定不用按每個CHIPSET 設一次

*/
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
			DECLARE @sCustomerRID BIGINT
			DECLARE @sAccountInfoApplicationRid	BIGINT
			DECLARE @sRebateApplicationRid	BIGINT
			DECLARE @sDialCode	VARCHAR(5)
			DECLARE @sTel	VARCHAR(20)
			DECLARE @sAppType	VARCHAR(20)
			DECLARE @sLang	VARCHAR(5)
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
			-- For Generate Settle Item
			ELSE
                IF @pProcsType = 'SETSETTLEITEMSET'
                    BEGIN
                        DECLARE @gCompNo INT;
                        DECLARE @gCageCodeIn VARCHAR(14);
                        DECLARE @gAgentCodeIn VARCHAR(14);
                        DECLARE @gYearMth VARCHAR(6);
                        DECLARE @gCurrCode VARCHAR(3);
                        DECLARE @gFxRate NUMERIC(12,6);
                        DECLARE @gChipCode VARCHAR(10);
                        DECLARE @gPlayType VARCHAR(10);
                        DECLARE @gShowType VARCHAR(3);
                        DECLARE @gUpdBy BIGINT;
                        DECLARE @gUpdDt DATETIME2(7);                        
                        

                        EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                            @pSpParamXML;
                        DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
                        FOR
                            SELECT  *
                            FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
						WITH (
								wCompNo INT '@pCompNo',
								wCageCodeIn VARCHAR(14) '@pCageCodeIn',
								wAgentCodeIn VARCHAR(14) '@pAgentCodeIn',
								wYearMth VARCHAR(6) '@pYearMth',
								wCurrCode VARCHAR(3) '@pCurrCode',
								wFxRate NUMERIC(12,6) '@pFxRate',
								wChipCode VARCHAR(10) '@pChipCode',
								wPlayType VARCHAR(10) '@pPlayType',
								wShowType VARCHAR(10) '@pShowType',
								wUpdBy BIGINT '@pUpdBy',
								wUpdDt DATETIME2(7) '@pUpdDt'
						);

                        OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
							INTO @gCompNo, @gCageCodeIn, @gAgentCodeIn, @gYearMth, @gCurrCode, 
                            @gFxRate, @gChipCode, @gPlayType, @gShowType, @gUpdBy, @gUpdDt;
                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;
			            --2020-04-10 OP#29498, 佣金設定改用貨幣作設定不用按每個CHIPSET 設一次
                        SET @pMainCompNo = @vCompNo;
                        SET @vSpName = 'spa.SetSettleItemSetGenerate';
                        SET @vSpParam = '@pCompNo=' + CONVERT(VARCHAR(4), @gCompNo)
                            + ', @pCageCodeIn=''' + @gCageCodeIn + ''''
                            + ', @pAgentCodeIn=''' + @gAgentCodeIn + ''''
                            + ', @pYearMth=''' + @gYearMth + ''''
                            + ', @pCurrCode=''' + @gCurrCode + ''''
                            + ', @pFxRate=''' + CONVERT(VARCHAR(10), @gFxRate) + ''''
                            + ', @pChipCode=''' + @gChipCode + ''''
                            + ', @pPlayType=''' + @gPlayType + ''''
                            + ', @pShowType=''' + @gShowType + ''''
							+ ', @pUpdBy=''' + CONVERT(VARCHAR(MAX), @gUpdBy) + ''''
							+ ', @pUpdDt=''' + CONVERT(VARCHAR(20), @gUpdDt,20 ) + ''''
							+ ', @pErrCode=@pErrCode OUTPUT' 
							+ ', @pErrMsg=@pErrMsg OUTPUT';;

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
                                    4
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
			ELSE --2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  買點
				IF @pProcsType = 'TELEBET_WALLET_AGENT_ASSIGN_POINT_SMS'
				BEGIN
					DECLARE @sWalletTranRID BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sWalletTranRID;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = 'telb.SetSMSTelebetWalletAgentAssignPoint';
					   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sWalletTranRID) + '''';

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
					   INTO @sWalletTranRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;
				END;
			ELSE --2018-07-09 OP#20113 好E投錢包SMS  -> 電投戶口錢包  ->客人退點	
				IF @pProcsType = 'TELEBET_WALLET_CUST_FUND_OUT_SMS'
					BEGIN
						DECLARE @sWalletTranFoundOutRID BIGINT
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sWalletTranFoundOutRID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = 'telb.SetSMSTelebetWalletCustFundOut';
						   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(MAX),@sWalletTranFoundOutRID) + '''';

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
						   INTO @sWalletTranFoundOutRID;
						END;

						CLOSE vRecCursor;
						DEALLOCATE vRecCursor;
				END	
			ELSE
				IF @pProcsType = 'AGENTSPECIALCREATESMS' --2018-07-23 OP#20576,會計開戶條件，特批開戶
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
						   SET @vSpName = '';--不需要傳了，在Queue的window service裡面已經跳過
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
			ELSE
				IF @pProcsType = 'AGENTSPECIALCREATEREMINDSMS' --2018-07-23 OP#20576,會計開戶條件，特批開戶
                    BEGIN
                        DECLARE @sRemindAgentType VARCHAR(15),
								@sRemindType VARCHAR(15)

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wAgentCodeIn, wRemindAgentType, wRemindType FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wAgentCodeIn VARCHAR(14),wRemindAgentType VARCHAR(15),wRemindType VARCHAR(15));

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn, @sRemindAgentType, @sRemindType;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
											', @pRemindAgentType=''' + @sRemindAgentType + '''' +
											', @pRemindType=''' + @sRemindType + '''';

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
						   INTO @sAgentCodeIn, @sRemindAgentType, @sRemindType;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
		  ELSE
				IF @pProcsType = 'PROSSCUSTWINLOSSTRANLOG' --SetCustWinLossTran中call [spa].[ProcessCustWinLossTranLog]的時間長,所以放到eQueProcs裡面處理
                    BEGIN
                        DECLARE @sXML NVARCHAR(MAX),
								@sOldXML NVARCHAR(MAX),
								@sActionType CHAR(1),
								@sNonceToken VARCHAR(64),
								@sRtnRowID BIGINT

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wXML, wOldXML, wActionType, wMainCompNo, wNonceToken, wRtnRowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wXML NVARCHAR(MAX),wOldXML NVARCHAR(MAX),wActionType CHAR(1),wMainCompNo INT,wNonceToken VARCHAR(64),wRtnRowID BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sXML, @sOldXML, @sActionType, @pMainCompNo, @sNonceToken, @sRtnRowID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pCompMainNo = @pMainCompNo;
						   SET @vSpName = 'spa.ProcessCustWinLossTranLog';
						   SET @vSpParam = '@pXML=N''' + @sXML + '''' +
											', @pOldXML=N''' + @sOldXML + '''' +
											', @pActionType=''' + @sActionType + '''' +
											', @pMainCompNo=' + CONVERT(VARCHAR(4), @pMainCompNo) +
											', @pNonceToken=''' + ISNULL(@sNonceToken,'') + '''' +
											', @pRtnRowID=' + CONVERT(VARCHAR(14), @sRtnRowID) +
										    ', @pErrCode=@pErrCode OUTPUT' +
											', @pErrMsg=@pErrMsg OUTPUT';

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
						   INTO @sXML, @sOldXML, @sActionType, @pMainCompNo, @sNonceToken, @sRtnRowID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SETTLEINSTANTSYNCEXP' -- OP#19326, 即出扣消費數時, call CRM加回其他消費紀錄
                    BEGIN
                        DECLARE @eXML			NVARCHAR(MAX),
								@eCompNo		INT,
								@eDate			DATE,
								@eAgentCodeIn	VARCHAR(14),
								@eExpTranRid	BIGINT,
								@eCurrCode		VARCHAR(3),
								@eAmount		NUMERIC(18,4),
								@eRemark		NVARCHAR(500)

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wCompNo,	wDate, wAgentCodeIn, wExpTranRid, wCurrCode, wAmount, wRemark FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)
						WITH (wCompNo INT, wDate DATE, wAgentCodeIn VARCHAR(14), wExpTranRid BIGINT, wCurrCode VARCHAR(3), wAmount NUMERIC(18,4), wRemark NVARCHAR(500));
						
						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @eCompNo, @eDate, @eAgentCodeIn, @eExpTranRid, @eCurrCode, @eAmount, @eRemark
						WHILE @@FETCH_STATUS = 0
						BEGIN
							SELECT @eXML = (SELECT 
                                    @eCompNo AS wCompNo,
                                    @eDate AS wDate,
                                    @eAgentCodeIn AS wAgentCodeIn,
                                    @eExpTranRid AS wExpTranRid,
                                    @eCurrCode AS wCurCode,
                                    @eAmount AS wAmount,
                                    @eRemark AS wRemark 
								FOR XML RAW('Record'), ROOT('DataSet'))

						   SET @pCompMainNo = @pMainCompNo;
						   SET @vSpName = 'CRM.spa.SetAddExpForSettleItem';
						   SET @vSpParam = '@pXML=N''' + @eXML + '''' +											
										    ', @pErrCode=@pErrCode OUTPUT' +
											', @pErrMsg=@pErrMsg OUTPUT';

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
						   INTO @eCompNo, @eDate, @eAgentCodeIn, @eExpTranRid, @eCurrCode, @eAmount, @eRemark
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'OP_TELEBET_MONITORING_SMS' --2018-09-07 OP#21797,營運電投轉枱追蹤訊息
                    BEGIN
                        DECLARE @sOpStatus			VARCHAR(15),
								@sOpRefNo			VARCHAR(20),
								@sTelbCustomerID	VARCHAR(30),
								@sTableName			NVARCHAR(50),
								@sSeatID		    INT

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT wOpStatus, wOpRefNo, wTelbCustomerID, wTableName, wSeatID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (wOpStatus VARCHAR(15), wOpRefNo VARCHAR(20), wTelbCustomerID VARCHAR(30), wTableName NVARCHAR(50), wSeatID INT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sOpStatus, @sOpRefNo, @sTelbCustomerID, @sTableName, @sSeatID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pOpStatus=''' + @sOpStatus + '''' +
											', @pOpRefNo=''' + @sOpRefNo + '''' +
											', @pTelbCustomerID=''' + @sTelbCustomerID + '''' +
											', @pTableName=''' + @sTableName + '''' +
											', @pSeatID=''' + CONVERT(VARCHAR(14), @sSeatID) + '''';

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
						   INTO @sOpStatus, @sOpRefNo, @sTelbCustomerID, @sTableName, @sSeatID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_OP_TELEBET_MONITORING_SMS' --2019-01-02 OP#23490,營運電投轉枱追蹤訊息
                    BEGIN
                        DECLARE @vOpStatus			VARCHAR(15),
								@vOpRefNo			VARCHAR(20),
								@vTelbCustomerID	VARCHAR(30),
								@vTableName			NVARCHAR(50),
								@vSeatID		    INT

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT OpStatus, OpRefNo, TelbCustomerID, TableName, SeatID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (OpStatus VARCHAR(15), OpRefNo VARCHAR(20), TelbCustomerID VARCHAR(30), TableName NVARCHAR(50), SeatID INT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @vOpStatus, @vOpRefNo, @vTelbCustomerID, @vTableName, @vSeatID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pOpStatus=''' + @vOpStatus + '''' +
											', @pOpRefNo=''' + @vOpRefNo + '''' +
											', @pTelbCustomerID=''' + @vTelbCustomerID + '''' +
											', @pTableName=''' + @vTableName + '''' +
											', @pSeatID=''' + CONVERT(VARCHAR(14), @vSeatID) + '''';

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
						   INTO @vOpStatus, @vOpRefNo, @vTelbCustomerID, @vTableName, @vSeatID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_START_TELEBETTING_SMS' --2019-01-02 R#52776,OP#23490 第一口電投訊息(E城)
                    BEGIN
                        DECLARE @sCapitalAmt		NUMERIC(18,4),
								@sGunner			NVARCHAR(50)

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT CustomerRID, CapitalAmt, Gunner FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (CustomerRID BIGINT, CapitalAmt NUMERIC(18,4), Gunner NVARCHAR(50));

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sCustomerRID, @sCapitalAmt, @sGunner;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pCustomerRID=''' + CONVERT(VARCHAR(14), @sCustomerRID) + '''' +
											', @pCapitalAmt=''' + CONVERT(VARCHAR(30), @sCapitalAmt) + '''' +
											', @pGunner=''' + @sGunner + '''';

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
						   INTO @sCustomerRID, @sCapitalAmt, @sGunner;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_TELB_RESENDPW_SMS' --2019-01-02 R#54757,OP#23490 重發密碼（代理戶口/電投戶口）（E城）
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT CustomerRID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (CustomerRID BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sCustomerRID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pCustomerRID=''' + CONVERT(VARCHAR(14), @sCustomerRID) + '''';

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
						   INTO @sCustomerRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_TELB_RESETPW_SMS' --2019-01-02 R#54659,OP#23490, 重設密碼(代理戶口/電投戶口)（E城）
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT CustomerRID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (CustomerRID BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sCustomerRID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pCustomerRID=''' + CONVERT(VARCHAR(14), @sCustomerRID) + '''';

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
						   INTO @sCustomerRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_TELB_NEWCUSTOMER_SMS' --2019-01-02 R#54658,OP#23490, 新增客人(代理戶口/電投戶口)（E城）
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT CustomerRID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (CustomerRID BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sCustomerRID;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pCustomerRID=''' + CONVERT(VARCHAR(14), @sCustomerRID) + '''';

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
						   INTO @sCustomerRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SCMV3_TELB_AGENT_WEBPW_SMS' --2019-01-06 R#52777,OP#23490, 代理登入密碼（代理戶口）（E城）
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT AgentCodeIn FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (AgentCodeIn BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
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
			ELSE
				IF @pProcsType = 'SCMV3_TELB_AGENT_RESET_WEBPW_SMS' --2019-07-31 R#60822,重設代理登入密碼（代理戶口）（E城）
                BEGIN
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT AgentCodeIn FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (AgentCodeIn BIGINT);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sAgentCodeIn;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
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
			ELSE --R#54742, OP#23490, [API+SP] 電投戶口錢包(好E投買點)
				IF @pProcsType = 'SCMV3_TELB_WALLET_AGENT_ASSIGN_POINT_SMS'
				BEGIN
					DECLARE @sSCMv3WalletTranRID BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sSCMv3WalletTranRID;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = '';
					   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sSCMv3WalletTranRID) + '''';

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
					   INTO @sSCMv3WalletTranRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;
				END;
			ELSE --R#54743, OP#23490, [API+SP] 電投戶口至代理錢包-->電投戶口錢包(好E投客人退點)（E城）
				IF @pProcsType = 'SCMV3_TELB_WALLET_CUST_FUND_OUT_SMS'
				BEGIN
					DECLARE @sSCMv3WalletTranFoundOutRID BIGINT
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3WalletTranFoundOutRID;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sSCMv3WalletTranFoundOutRID) + '''';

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
						INTO @sSCMv3WalletTranFoundOutRID;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;	
			ELSE --R#54744, OP#23490, [API+SP] 好E投錢包至電投賬戶（E城）
				IF @pProcsType = 'SCMV3_TELB_FUND_IN_FROM_EASYBET_SMS'
				BEGIN
					DECLARE @sSCMv3TelbFundInFromEasyBetRID BIGINT
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3TelbFundInFromEasyBetRID;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sSCMv3TelbFundInFromEasyBetRID) + '''';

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
						INTO @sSCMv3TelbFundInFromEasyBetRID;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;	
			ELSE --R#54744, OP#23490, [API+SP] 好E投錢包至電投賬戶（E城）
				IF @pProcsType = 'SCMV3_TELB_AGENT_DAILY_SUM_SMS'
				BEGIN
					DECLARE @sSCMv3TelbAgentDailySum_AgentCodeIn VARCHAR(14),
							@sSCMv3TelbAgentDailySum_Date DATE
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT pAgentCodeIn,pDate FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (pAgentCodeIn VARCHAR(14), pDate DATE);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3TelbAgentDailySum_AgentCodeIn, @sSCMv3TelbAgentDailySum_Date;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '@pAgentCodeIn=''' + @sSCMv3TelbAgentDailySum_AgentCodeIn + '''' +
							', @pDate=''' + CONVERT(VARCHAR(10), @sSCMv3TelbAgentDailySum_Date, 120) + ''''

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
						INTO @sSCMv3TelbAgentDailySum_AgentCodeIn, @sSCMv3TelbAgentDailySum_Date;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --R#54663,OP#23490,[SP] 好E投戶口日結 SMS (代理戶口) （聯盟E城）
				IF @pProcsType = 'SCMV3_EASYBET_AGENT_DAILY_SMS'
				BEGIN
					DECLARE @sSCMv3EasyBetAgentDaily_AgentCodeIn VARCHAR(14),
							@sSCMv3EasyBetAgentDaily_Date DATE
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT pAgentCodeIn,pDate FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (pAgentCodeIn VARCHAR(14), pDate DATE);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3EasyBetAgentDaily_AgentCodeIn, @sSCMv3EasyBetAgentDaily_Date;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '@pAgentCodeIn=''' + @sSCMv3EasyBetAgentDaily_AgentCodeIn + '''' +
							', @pDate=''' + CONVERT(VARCHAR(10), @sSCMv3EasyBetAgentDaily_Date, 120) + ''''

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
						INTO @sSCMv3EasyBetAgentDaily_AgentCodeIn, @sSCMv3EasyBetAgentDaily_Date;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --R#55694,OP#23490,[SP] 好E投戶口日結 SMS (SUNPEOPLE) （聯盟E城）
				IF @pProcsType = 'SCMV3_EASYBET_SUNPEOPLE_DAILY_SMS'
				BEGIN
					DECLARE @sSCMv3EasyBetSunPeopleDaily_Date DATE
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT pDate FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (pDate DATE);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3EasyBetSunPeopleDaily_Date;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam ='@pDate=''' + CONVERT(VARCHAR(10), @sSCMv3EasyBetSunPeopleDaily_Date, 120) + ''''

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
						INTO @sSCMv3EasyBetSunPeopleDaily_Date;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(買點)
				IF @pProcsType = 'SCMV3_SUNPEOPLE_EASYBET_ASSIGN_POINT_SMS'
				BEGIN
					DECLARE @sSCMv3TelbWalletAgentAssignPointRID BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sSCMv3TelbWalletAgentAssignPointRID;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = '';
					   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sSCMv3TelbWalletAgentAssignPointRID) + '''';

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
					   INTO @sSCMv3TelbWalletAgentAssignPointRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;
				END;
			ELSE --R#56404, OP#25066, [SCM V3]SunPeople好E投訊息(退點)
				IF @pProcsType = 'SCMV3_SUNPEOPLE_EASYBET_FUND_OUT_SMS'
				BEGIN
					DECLARE @sSCMv3TelbWalletAgentFundOutRID BIGINT
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT RowID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT);

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sSCMv3TelbWalletAgentFundOutRID;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = '';
					   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sSCMv3TelbWalletAgentFundOutRID) + '''';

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
					   INTO @sSCMv3TelbWalletAgentFundOutRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;
				END;
			ELSE --R#55695, OP#23490, 轉場的入場/離場SMS
				IF @pProcsType = 'SCMV3_TELEBET_CHANGE_ZONE_SMS'
				BEGIN
					DECLARE @sChangeZoneRowID BIGINT,
							@sChangeZoneStatus VARCHAR(1),
							@sChangeZoneTableName VARCHAR(40)
				    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
				    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
				    FOR
				    SELECT RowID, wStatus, wTableName FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT, wStatus VARCHAR(1), wTableName VARCHAR(40));

				    OPEN vRecCursor;
				    FETCH NEXT FROM vRecCursor
				    INTO @sChangeZoneRowID, @sChangeZoneStatus, @sChangeZoneTableName;
				    WHILE @@FETCH_STATUS = 0
				    BEGIN
					   SET @pMainCompNo = 10;
					   SET @pCompMainNo = 10;
					   SET @vSpName = '';
					   SET @vSpParam = '@pRowID=''' + CONVERT(VARCHAR(20),@sChangeZoneRowID) + '''' +
									', @pStatus=''' + @sChangeZoneStatus + '''' +
									', @pTableName=''' + @sChangeZoneTableName + ''''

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
					   INTO @sChangeZoneRowID, @sChangeZoneStatus, @sChangeZoneTableName;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;
				END;
			ELSE
				IF @pProcsType = 'ZONEDAYCUTOFF' --R#56862,OP#26103,PitShift場面截更要call api:api/v3/common/zoneDayCutOff,通知SCM
                BEGIN
                    DECLARE @pZoneCd VARCHAR(10);
					DECLARE @pSettleMonth VARCHAR(6);
                    DECLARE @pSettleDay VARCHAR(8);
					DECLARE @pCageStartTime VARCHAR(50)

					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT ZoneCd, SettleMonth, SettleDay, CageStartTime FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (ZoneCd VARCHAR(10), SettleMonth VARCHAR(6), SettleDay VARCHAR(8),CageStartTime VARCHAR(50));

                    OPEN vRecCursor;
                    FETCH NEXT FROM vRecCursor
						INTO @pZoneCd, @pSettleMonth, @pSettleDay, @pCageStartTime;
					WHILE @@FETCH_STATUS = 0
				    BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '@pZoneCd=''' + @pZoneCd + ''''
							+ ',@pSettleMonth=''' + @pSettleMonth + ''''
							+ ',@pSettleDay=''' + @pSettleDay + ''''
							+ ',@pCageStartTime=''' + @pCageStartTime + ''''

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

						FETCH NEXT FROM vRecCursor
					    INTO @pZoneCd, @pSettleMonth, @pSettleDay, @pCageStartTime;
					END

                    CLOSE vRecCursor;
                    DEALLOCATE vRecCursor;
                END;
			ELSE
				IF @pProcsType = 'SCMV3_ACTIONSHIFTCUT_PROCESS' BEGIN
					PRINT('SCMV3_ACTIONSHIFTCUT_PROCESS')
					DECLARE @pCageCodeIn	VARCHAR(14),
							@pAdmissionID	BIGINT,
							@pPitDate		DATE,
							@pNonceToken	VARCHAR(64) = '';
						
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT AdmissionID,MainCompNo, CageCodeIn, PitDate, YearMth FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (AdmissionID BIGINT, MainCompNo INT, CageCodeIn VARCHAR(14),PitDate DATE,YearMth VARCHAR(6));

                    OPEN vRecCursor;
                    FETCH NEXT FROM vRecCursor
						INTO @pAdmissionID, @pMainCompNo, @pCageCodeIn, @pPitDate, @pYearMth;
					WHILE @@FETCH_STATUS = 0
				    BEGIN
						SET @vSpName = 'telb.SCMv3_ActionShiftCutProcess';
						SET @vSpParam = '@pMainCompNo=''' + CONVERT(VARCHAR(10),@pMainCompNo) + ''''
							+ ',@pCageCodeIn=''' + @pCageCodeIn + ''''
							+ ',@pAdmissionID=''' + CONVERT(VARCHAR(20),@pAdmissionID) + ''''
							+ ',@pPitDate=''' + CONVERT(VARCHAR(10),@pPitDate,120) + ''''
							+ ',@pYearMth=''' + @pYearMth + ''''
							+ ',@pNonceToken=''' + @pNonceToken + ''''
						    + ', @pErrCode=@pErrCode OUTPUT'
                            + ', @pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

                        --2019-05-16 用於E城截更流程按CompNo分mQueProcsGroup, 一個公司一個ProcsType,因爲現時運行速度慢,1.5萬多Record, 要200多Min
						---預計分CompNo後, 1.5萬30 Min可以
						--2019-06-10  Fix CompNo分mQueProcsGroup
						 SET @pProcsType = 'SCMV3_ACTIONSHIFTCUT_PROCESS_' + CONVERT(VARCHAR(10),@pMainCompNo)
						--SET @pProcsType = @pProcsType + '_' + CONVERT(VARCHAR(10),@pMainCompNo)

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
									wUpdDt
								)
						VALUES  ( @sRowID ,
									@pMainCompNo ,
									@pProcsType ,
									@vSpName ,
									@vSpParam ,
									'O' ,
									@vUserId ,
									@sCurrDateTime,
									NULL ,
									@sCurrDateTime
								);

						FETCH NEXT FROM vRecCursor
							INTO @pAdmissionID, @pMainCompNo, @pCageCodeIn, @pPitDate, @pYearMth;
					END

                    CLOSE vRecCursor;
                    DEALLOCATE vRecCursor;

				END
			ELSE --R#57609,OP#27408,聯盟E城客上大於800萬日結SMS   --2019-07-03 R#59839,OP#31457 集團每日客下大於800萬日結訊息
				IF @pProcsType = 'SCMV3_MORE_THAN_EIGHT_MILLION_DAILY_SMS'
				BEGIN
					DECLARE @sSCMv3MoreThanEightMillionDaily_Date DATE,
							@sSCMv3MoreThanEightMillionDaily_TranType VARCHAR(1)
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT pDate,pTranType FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (pDate DATE,pTranType VARCHAR(1));

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3MoreThanEightMillionDaily_Date,@sSCMv3MoreThanEightMillionDaily_TranType;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam ='@pDate=''' + CONVERT(VARCHAR(10), @sSCMv3MoreThanEightMillionDaily_Date, 120) + ''''
										+ ',@pTranType=''' + @sSCMv3MoreThanEightMillionDaily_TranType + ''''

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
						INTO @sSCMv3MoreThanEightMillionDaily_Date,@sSCMv3MoreThanEightMillionDaily_TranType;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --E城在截更後或者離場後改了TelebetGameHis的記錄, 導致PitTran數據不正確，需要Recal
				IF @pProcsType = 'SCM_V3_RECAL_TELEBET_PITTRAN'
				BEGIN
					DECLARE @sSCMv3RecalTelebetPitTran_AdmissionID BIGINT
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT pAdmissionID FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (pAdmissionID BIGINT);

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sSCMv3RecalTelebetPitTran_AdmissionID;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = 'SUNERP.util.RecalSCMv3TelebetPitTran';
						SET @vSpParam ='@pPitDate=NULL' +
									   ',@pAdmissionID=''' + CONVERT(VARCHAR(20),@sSCMv3RecalTelebetPitTran_AdmissionID) + '''' +
									   ',@pFromPitDate=NULL' +
									   ',@pToPitDate=NULL' +
									   ',@pTestMode=0' +
									   ',@pErrCode=@pErrCode OUTPUT' +
									   ',@pErrMsg=@pErrMsg OUTPUT';	--@pErrMsg same with [spa].[ExecuteQueProcs]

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
						INTO @sSCMv3RecalTelebetPitTran_AdmissionID;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --POKERSHIFTCUT
				IF @pProcsType = 'POKER_ACTIONSHIFTCUT_PROCESS'
				BEGIN
					DECLARE @sPokerShiftDate DATE,
							@sMainCompNo INT, 
							@sCageCodeIn VARCHAR(14)		
								
				DECLARE @pRunPokerShiftCount INT=0;

				;WITH cteGameType AS (
					SELECT wSeqNo AS RowID,wTitle AS wCName,wCode AS wName,wActive AS wStatus,wUpdDt AS wCreateTime,wUpdDt,wUpdBy
					FROM RollsMary.dbo.mLookUp WHERE wType = 'GameType' AND wActive = 'Y' AND wTitle='POKER' 
				)
				SELECT @pRunPokerShiftCount=COUNT(1)
				FROM RollsMary.dbo.mTable mt
				INNER JOIN cteGameType ctegt ON ctegt.RowID=mt.wGameRid
			--	INNER JOIN dbo.PokerTran pt ON pt.TableRID=mt.RowID AND pt.GameType='open_area'
				WHERE (mt.wCompNo=@pMainCompNo )
				  AND (mt.wCageCodeIn=@pCageCodeIn)

					IF @pRunPokerShiftCount>0 BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT PokerShiftDate, MainCompNo, CageCodeIn FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (PokerShiftDate date,MainCompNo int,CageCodeIn VARCHAR(14));


						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sPokerShiftDate, @sMainCompNo, @sCageCodeIn;
						WHILE @@FETCH_STATUS = 0
						BEGIN
							--SELECT @sPokerShiftDate, @sMainCompNo, @sCageCodeIn
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo =@sMainCompNo;
						   SET @vSpName = 'SUNERP.spa.SetProcessPokerShift';
						   SET @vSpParam = '@pPokerShiftDate=''' + CONVERT(VARCHAR(10), @sPokerShiftDate, 120)    + '''' +
											', @pMainCompNo=''' + CAST(@sMainCompNo AS VARCHAR(10)) + '''' +
											', @pCageCodeIn=''' + @sCageCodeIn + '''';

						   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						   SET @sCurrDateTime = dbo.fnUTC8Now();

						   INSERT INTO eQueProcs ( RowID,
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
						   INTO @sPokerShiftDate, @sMainCompNo, @sCageCodeIn;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;	
					
					END;				
			    END;
			
			ELSE --R#60557, OP#31878, 通知信息SMS,有新的批額要處理會發SunPeople訊息到信貸部的群組中和股東的MD/VIP跟進人
				IF @pProcsType = 'AGENTPROFILECREDITSET_SMS'
				BEGIN
					DECLARE @sAgentProfileCreditSet_RowID BIGINT,
							@sAgentProfileCreditSet_CreditStatus VARCHAR(1)
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT RowID,CreditStatus FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT,CreditStatus VARCHAR(1));

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sAgentProfileCreditSet_RowID,@sAgentProfileCreditSet_CreditStatus;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam ='@pRowID=''' + CONVERT(VARCHAR(20),@sAgentProfileCreditSet_RowID) + '''' +
										',@pCreditStatus=''' + @sAgentProfileCreditSet_CreditStatus + ''''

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
						INTO @sAgentProfileCreditSet_RowID,@sAgentProfileCreditSet_CreditStatus;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
				IF @pProcsType = 'AGENTPROFILECONDITIONSET_MARKERRETURNDAY_SMS'
				BEGIN
					DECLARE @sAgentProfileConditionSetMarkerReturnDay_RowID BIGINT,
							@sAgentProfileConditionSetMarkerReturnDay_FromMarkerReturnDay INT,
							@sAgentProfileConditionSetMarkerReturnDay_ToMarkerReturnDay INT,
							@sAgentProfileConditionSetMarkerReturnDay_YearMth VARCHAR(6)
					EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
					DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
					FOR
					SELECT RowID,FromMarkerReturnDay,ToMarkerReturnDay,YearMth FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RowID BIGINT,FromMarkerReturnDay INT,ToMarkerReturnDay INT,YearMth VARCHAR(6));

					OPEN vRecCursor;
					FETCH NEXT FROM vRecCursor
					INTO @sAgentProfileConditionSetMarkerReturnDay_RowID,@sAgentProfileConditionSetMarkerReturnDay_FromMarkerReturnDay,@sAgentProfileConditionSetMarkerReturnDay_ToMarkerReturnDay,@sAgentProfileConditionSetMarkerReturnDay_YearMth;
					WHILE @@FETCH_STATUS = 0
					BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam ='@pRowID=''' + CONVERT(VARCHAR(20),@sAgentProfileConditionSetMarkerReturnDay_RowID) + '''' +
									   ',@pFromMarkerReturnDay=''' + CONVERT(VARCHAR(20),@sAgentProfileConditionSetMarkerReturnDay_FromMarkerReturnDay) + '''' +
									   ',@pToMarkerReturnDay=''' + CONVERT(VARCHAR(20),@sAgentProfileConditionSetMarkerReturnDay_ToMarkerReturnDay) + '''' +
									   ',@pYearMth=''' + @sAgentProfileConditionSetMarkerReturnDay_YearMth + ''''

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
						INTO @sAgentProfileConditionSetMarkerReturnDay_RowID,@sAgentProfileConditionSetMarkerReturnDay_FromMarkerReturnDay,@sAgentProfileConditionSetMarkerReturnDay_ToMarkerReturnDay,@sAgentProfileConditionSetMarkerReturnDay_YearMth;
					END;

					CLOSE vRecCursor;
					DEALLOCATE vRecCursor;
			    END;
			ELSE --PREFERENCE_AGENTPREFERENCEDTL_PROCESS
				IF @pProcsType = 'PREFERENCE_AGENTPREFERENCEDTL_PROCESS'
				BEGIN
				DECLARE @sProcessCode VARCHAR(50)
										

						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR

						SELECT AgentCodeIn, ProcessCode FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)
						WITH (AgentCodeIn VARCHAR(14),ProcessCode VARCHAR(50));


						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAgentCodeIn, @sProcessCode;
						WHILE @@FETCH_STATUS = 0
						BEGIN
							--SELECT @sPokerShiftDate, @sMainCompNo, @sCageCodeIn
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo =@pMainCompNo;
						   SET @vSpName = 'SUNERP.spa.SetProcessAgentPreferenceDtl';
						   SET @vSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn    + '''' +
											', @pProcessCode=''' + @sProcessCode + '''' +
											',@pErrCode=@pErrCode OUTPUT' +
										    ',@pErrMsg=@pErrMsg OUTPUT';
											

						   EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;

						   SET @sCurrDateTime = dbo.fnUTC8Now();

						   INSERT INTO eQueProcs ( RowID,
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
						   INTO @sAgentCodeIn, @sProcessCode;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;	
														
			   END;
		   ELSE
				IF @pProcsType = 'CF_AGENT_UPDATE'
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT AccountInfoApplicationRid FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (AccountInfoApplicationRid BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sAccountInfoApplicationRid;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pAccountInfoApplicationRid=''' + CONVERT(VARCHAR(14), @sAccountInfoApplicationRid) + '''';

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
						   INTO @sCustomerRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
		   ELSE
				IF @pProcsType = 'CF_AGENT_CHIPINT'
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT RebateApplicationRid FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)WITH (RebateApplicationRid BIGINT);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sRebateApplicationRid;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pRebateApplicationRid=''' + CONVERT(VARCHAR(14), @sRebateApplicationRid) + '''';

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
						   INTO @sCustomerRID;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'SF_LOGOUT'
                    BEGIN
						EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
						SELECT 
							DialCode,
							Tel,
							AppType 
						FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)
						WITH (
							DialCode VARCHAR(5),
							Tel VARCHAR(20),
							AppType VARCHAR(20)
						
						);

						OPEN vRecCursor;
						FETCH NEXT FROM vRecCursor
						INTO @sDialCode, @sTel, @sAppType;
						WHILE @@FETCH_STATUS = 0
						BEGIN
						   SET @pMainCompNo = 10;
						   SET @pCompMainNo = 10;
						   SET @vSpName = '';
						   SET @vSpParam = '@pDialCode=''' + @sDialCode    + '''' +
											', @pTel=''' + @sTel + '''' +
											', @pAppType=''' + @sAppType + '''' ;
						   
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
						   INTO @sDialCode, @sTel, @sAppType;
				    END;

				    CLOSE vRecCursor;
				    DEALLOCATE vRecCursor;

                    END;
			ELSE
				IF @pProcsType = 'LDAP_AD_CHECK'
                    BEGIN
						SET @pMainCompNo = 10;
						SET @pCompMainNo = 10;
						SET @vSpName = '';
						SET @vSpParam = '';
						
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

                    END;
			ELSE
				IF @pProcsType = 'FCM'
                    BEGIN
						SET @pMainCompNo = 99;
						SET @pCompMainNo = 99;
						SET @vSpName = '';
						SET @sCurrDateTime = dbo.fnUTC8Now();


						EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
							@pSpParamXML;
						DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD
						FOR
							SELECT  *
							FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1)
						WITH (
							Tel				VARCHAR(20) '@Tel',
							Lang			VARCHAR(5) '@Lang'
							
						);

						OPEN vRecCursor;
                        FETCH NEXT FROM vRecCursor
						INTO @sTel, @sLang;
						WHILE @@FETCH_STATUS = 0
						BEGIN

							SET @vSpParam = (SELECT TOP 1 @sLang AS [Lang],
							JSON_QUERY((SELECT concat('[', string_agg(concat('"', FCMToken, '"'), ','), ']')
							FROM SUNERP.dbo.AgentAppFCMToken AS fcmt
							WHERE @sTel = CONCAT('+', DialCode ,'-', Tel)							
							)) AS [Tokens]
							FROM SUNERP.dbo.AgentAppFCMToken AS fcmt
							WHERE @sTel = CONCAT('+', DialCode ,'-', Tel)
							FOR JSON PATH, without_array_wrapper);
						
							EXEC spa.GetRowID @pCompMainNo, 'eQueProcs', @sRowID OUTPUT;
						
							
							IF (ISNULL(@vSpParam, '') <> '')
							BEGIN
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
							INTO @sTel, @sLang;

						END

                        CLOSE vRecCursor;
                        DEALLOCATE vRecCursor;
						
						
                    END;
		  -- Others 
            ELSE 
				IF @pProcsType = 'HOLDSMS' BEGIN
					DECLARE @sHoldSMSRowNum BIGINT = 0;

                    EXEC sp_xml_preparedocument @vDocHandle OUTPUT,
                        @pSpParamXML;

                
                    SELECT  RowId = CAST(0 AS BIGINT) ,
                            RowNum = ROW_NUMBER() OVER ( ORDER BY wCompNo ) ,
                            *
                    INTO    #sInsertHoldSMS
                    FROM    OPENXML (@vDocHandle, 'DataSet/Record', 1) WITH (
						wCompNo INT, wProcsType VARCHAR(50), wSpName VARCHAR(50), wSpParam NVARCHAR(MAX), wUpdBy BIGINT, wCrtDt DATETIME2(7), wUpdDt DATETIME2(7)
					);
            
                    WHILE EXISTS ( SELECT 1
                                    FROM   #sInsertHoldSMS
                                    WHERE  RowId = 0 )
                        BEGIN
                            SELECT TOP 1
                                    @sHoldSMSRowNum = RowNum
                            FROM    #sInsertHoldSMS
                            WHERE   RowId = 0;
                
                            EXEC spa.GetRowID 99,
                                'eQueProcs',
                                @sRowID OUTPUT;
                            UPDATE  #sInsertHoldSMS
                            SET     RowId = @sRowID
                            WHERE   RowNum = @sHoldSMSRowNum;
                        END;
					
					SET @sCurrDateTime = dbo.fnUTC8Now();
					--IF(ISNULL(@pProcsType,'') <> '') --2018-08-03 Fix NULL @pProcsType的問題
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
                                wUpdDt ,
								wPriority
                            )
                            SELECT  RowId ,
                                    wCompNo ,
                                    'HOLDSMS',
                                    wSpName ,
                                    wSpParam ,
                                    'O' ,
                                    wUpdBy ,
                                    wCrtDt ,
                                    wUpdBy ,
                                    wUpdDt,
								   1
                            FROM    #sInsertHoldSMS WHERE (ISNULL(@pProcsType,'') <> '' OR  ISNULL(wProcsType,'') <> '');

                    DROP TABLE #sInsertHoldSMS;     
				END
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
					--IF(ISNULL(@pProcsType,'') <> '') --2018-08-03 Fix NULL @pProcsType的問題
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
                                    ISNULL(wProcsType, @pProcsType) ,
                                    wSpName ,
                                    wSpParam ,
                                    'O' ,
                                    wUpdBy ,
                                   @sCurrDateTime ,
                                    wUpdBy ,
                                   @sCurrDateTime
                            FROM    #sInsert WHERE (ISNULL(@pProcsType,'') <> '' OR  ISNULL(wProcsType,'') <> '');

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

		IF @vDocHandle IS NOT NULL 
        EXEC sp_xml_removedocument @vDocHandle;

    END;














GO
