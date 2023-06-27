SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRollTranInForPlaceByCageV2_Offline]
    (
      /*
		版面:場面-->場面管理右邊戶口列表,ipad場面左邊列表未入場客人新增時候的查詢

		EXEC [spq].[GetRollTranInForPlaceByCageV2] 10,'1000000001',N'',N'',N'','2017-04-20 00:00:00',0,'','','A'
		EXEC [spq].[GetRollTranInForPlaceByCageV2] 30,'3000000001',N'',N'','N','2012-06-20 00:00:00',NULL
	*/
      @pCompNo INT ,
      @pCageCodeIn VARCHAR(14) ,
      @pLineGrp NVARCHAR(10) ,
      @pPlaceExcludeLineGrp NVARCHAR(10) ,
      @pShowOffline VARCHAR(1) ,
      @pDate DATETIME ,
      @pRowID BIGINT = 0 ,--ipad中場面左邊列表的未入場客人新增的時候需要
      @pCustomerName NVARCHAR(40) ,
      @pStatus VARCHAR(1) ,
      @pSMSStatus VARCHAR(1)
    )
AS --DECLARE
--    @pCompNo			 INT		    = 10,
--    @pCageCodeIn		 VARCHAR(14)  = '1000000001',
--    @pLineGrp			 NVARCHAR(10) = N'',
--    @pPlaceExcludeLineGrp NVARCHAR(10) = N'',
--    @pShowOffline		 VARCHAR(1)   = N'',
--    @pDate			 DATETIME	    = '2014-10-07 00:00:00',
--    @pRowID			 BIGINT	    = 0, --ipad中場面左邊列表的未入場客人新增的時候需要
--    @pCustomerName		 NVARCHAR(40) = '',
--    @pStatus			 VARCHAR(1)   = '',
--    @pSMSStatus		 VARCHAR(1)   = 'A';
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sYearMth VARCHAR(6);

    --DECLARE @sRtnTable AS TABLE (
    --wCnt INT ,
    --RowID BIGINT ,
    --wCompNo INT ,
    --wCageCodeIn VARCHAR(14) ,
    --wTranNo VARCHAR(14) ,
    --wDate DATE ,
    --wShift CHAR(1) ,
    --wInDateTime DATETIME2(7) ,
    --wOutDateTime DATETIME2(7) ,
    --wCounter VARCHAR(2) ,
    --wRollCount VARCHAR(2) ,
    --wChipCode VARCHAR(10) ,
    --wAgentCodeIn VARCHAR(14) ,
    --wCurrCode VARCHAR(3) ,
    --wFxRate DECIMAL(12, 6) ,
    --wCardCode NVARCHAR(5) ,
    --wRolling DECIMAL(22, 4) ,
    --wRollingKey DECIMAL(22, 4) ,
    --wCustWinLoss DECIMAL(22, 4) ,
    --wStatus CHAR(1) ,
    --wStatus_Place CHAR(1) ,
    --wStatus_SMS CHAR(1) ,
    --wPeriodCodeIn VARCHAR(14) ,
    --wUpdBy BIGINT ,
    --wUpdDt DATETIME2(7) ,
    --wAgentStaffName NVARCHAR(50) ,
    --wIsOperateTran CHAR(1) ,
    --wPlayType VARCHAR(10) ,
    --wAgentCode NVARCHAR(20) ,
    --wCName NVARCHAR(30) ,
    --wNickName NVARCHAR(40) ,
    --wLineGrp NVARCHAR(10) ,
    --wAgentType VARCHAR(50) ,
    --wCreateDate DATETIME2(7) ,
    --wSort1 NVARCHAR(20) ,
    --wSort2 NVARCHAR(20) ,
    --wSort3 NVARCHAR(20) ,
    --wCapital DECIMAL(22, 4) ,
    --wIsCageFirst CHAR(1) ,
    --wIsGrpFirst CHAR(1) ,
    --wRefNoOperate VARCHAR(200) ,
    --wRefNoForeign VARCHAR(200) ,
    --wRefNoBPlay VARCHAR(200) ,
    --wPlaceCount INT ,
    --wPlaceWinLoss DECIMAL(38, 4) ,
    --wAgentCode_Display NVARCHAR(30) ,
    --wOperateTranDtlRID BIGINT ,
    --wOpStatusOperate VARCHAR(5) ,
    --wOpStatusPlace VARCHAR(5) ,
    --wOpAmount DECIMAL(18, 4) ,
    --wOpRolling DECIMAL(18, 4) ,
    --wOpWinLoss DECIMAL(18, 4) ,
    --wOpCapitalTemp DECIMAL(18, 4) ,
    --wOpCnt INT ,
    --wCageName NVARCHAR(30) ,
    --wSetType VARCHAR(3) ,
    --wTelbSessionID BIGINT ,
    --wCustExternalRollRid BIGINT ,
    --wCustExternalRollCapitalAmt DECIMAL(18, 4) ,
    --wCustExternalRollCustRid BIGINT ,
    --wCustExternalCustID VARCHAR(50) ,
    --wMthRollCount INT ,
    --wAccountType VARCHAR(10) ,
    --wMthInterestAmt DECIMAL(38, 6) ,
    --wStoreCashChip DECIMAL(38, 6) ,
    --wShareAmt DECIMAL(38, 4) ,
    --wMarketLevelType VARCHAR(20) ,
    --wProductType VARCHAR(1) ,
    --wProductRefNo VARCHAR(200) ,
    --wBPlayRatio DECIMAL(18, 4) ,
    --wDaysAfterLastCheckIn INT ,
    --wOnSiteContactBy BIGINT ,
    --wOnSiteContactByCName NVARCHAR(30) ,
    --wFollowBy BIGINT ,
    --wFollowByCName NVARCHAR(30) ,
    --wContactUpdBy BIGINT ,
    --wContactUpdByCName NVARCHAR(30) ,
    --wAgentIdentity VARCHAR(20) ,
    --wIsMDAgent VARCHAR(1) ,
    --wMDBossCName NVARCHAR(30) ,
    --wMDBossNickName NVARCHAR(40)
    --);
    --SELECT * FROM @sRtnTable;
    --RETURN;

        CREATE TABLE #sAllRollTran
            (
              RowID BIGINT ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wTranNo VARCHAR(14) ,
              wDate DATE ,
              wShift CHAR(1) ,
              wInDateTime DATETIME2(7) ,
              wOutDateTime DATETIME2(7) ,
              wCounter VARCHAR(2) ,
              wRollCount VARCHAR(2) ,
              wChipCode VARCHAR(10) ,
              wAgentCodeIn VARCHAR(14) ,
              wCurrCode VARCHAR(3) ,
              wFxRate DECIMAL(12, 6) ,
              wCardCode NVARCHAR(5) ,
              wRolling DECIMAL(22, 4) ,
              wRollingKey DECIMAL(22, 4) ,
              wCustWinLoss DECIMAL(22, 4) ,
              wStatus CHAR(1) ,
              wStatus_Place CHAR(1) ,
              wStatus_SMS CHAR(1) ,
              wPeriodCodeIn VARCHAR(14) ,
              wUpdBy BIGINT ,
              wUpdDt DATETIME2(7) ,
              wAgentStaffName NVARCHAR(50) ,
              wIsOperateTran CHAR(1) ,
              wIsCageFirst CHAR(1) ,
              wIsGrpFirst CHAR(1) ,
              wRefNoOperate VARCHAR(200) ,
              wRefNoForeign VARCHAR(200) ,
              wRefNoBPlay VARCHAR(200) ,
              wTelbSessionID BIGINT ,
              wPlayType VARCHAR(10) ,
              wMthRollCount INT
            );

        CREATE TABLE #sAllCustWinLossTran
            (
              RowID BIGINT ,
              wCompNo INT ,
              wCageCodeIn VARCHAR(14) ,
              wDate DATE ,
              wRollTranNo VARCHAR(14) ,
              wWinLoss NUMERIC(18, 4) ,
              wCustomerRid BIGINT ,
              wCurrCode VARCHAR(3),	   
            );

        CREATE TABLE #sAllCustExternalRoll
            (
              RowID BIGINT ,
              wTotRollingAmt NUMERIC(18, 4) ,
              wCustomerRid BIGINT ,
              wCustomerID VARCHAR(50) ,
              wRollTranRid BIGINT
            );

        CREATE TABLE #sAllCreditTran
            (
              wAgentCodeIn VARCHAR(14) ,
              wCapitalAmt NUMERIC(18, 4)
            );

        CREATE TABLE #sAllOperateTranDtl
            (
              RowID BIGINT ,
              wStatusOperate VARCHAR(5) ,
              wStatusPlace VARCHAR(5) ,
              wAmount NUMERIC(18, 4) ,
              wRolling NUMERIC(18, 4) ,
              wWinLoss NUMERIC(18, 4) ,
              wCapitalTemp NUMERIC(18, 4) ,
              wRollTranNo VARCHAR(14)
            );

        CREATE	TABLE #sAllTelebetTran
            (
              RowID BIGINT ,
              wSessionID BIGINT
            );

        CREATE TABLE #sAllBPlayTranAgent
            (
              wRefNo VARCHAR(20) ,
              wRatio NUMERIC(18, 9)
            );

        CREATE	TABLE #sRollTran
            (
              wTranNo VARCHAR(14) ,
              wSetType VARCHAR(5)
            );

        CREATE TABLE #sMDAgentLst
            (
              wAgentCodeIn VARCHAR(14) ,
              wUpdDt DATETIME2(7)
            );
		
		IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WITH ( NOLOCK ) WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND ( CONVERT(DATE, @pDate) BETWEEN wStartDateTime AND wEndDateTime)) > 0)
			BEGIN
				SELECT  @sYearMth = wYear + wMonth
				FROM    RollsMary_Offline.dbo.mSettlePeriod WITH ( NOLOCK )
				WHERE   wCompNo = @pCompNo
						AND wCageCodeIn = @pCageCodeIn
						AND ( CONVERT(DATE, @pDate) BETWEEN wStartDateTime
													AND     wEndDateTime );
			END
		ELSE
			BEGIN
				SELECT  @sYearMth = wYear + wMonth
				FROM    RollsMary.dbo.mSettlePeriod WITH ( NOLOCK )
				WHERE   wCompNo = @pCompNo
						AND wCageCodeIn = @pCageCodeIn
						AND ( CONVERT(DATE, @pDate) BETWEEN wStartDateTime
													AND     wEndDateTime );
			END

        --DECLARE @sUseArch VARCHAR(1);
        --SELECT  @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@sYearMth, '01'));

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		
		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

        WITH    cteAllWriteCustWinLossTran
                  AS ( SELECT   ecwlt.RowID ,
                                ecwlt.wCompNo ,
                                ecwlt.wCageCodeIn ,
                                ecwlt.wDate ,
                                ecwlt.wRollTranNo ,
                                ecwlt.wWinLoss ,
                                ecwlt.wCustomerRid ,
                                ecwlt.wCurrCode
                       FROM     RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt WITH ( NOLOCK )
                       WHERE    ( @pCompNo = 0
                                  OR wCompNo = @pCompNo
                                )
                                AND ( @pCageCodeIn = ''
                                      OR wCageCodeIn = @pCageCodeIn
                                    )
                       UNION ALL
                       SELECT   vcwlt.RowID ,
                                vcwlt.wCompNo ,
                                vcwlt.wCageCodeIn ,
                                vcwlt.wDate ,
                                vcwlt.wRollTranNo ,
                                vcwlt.wWinLoss ,
                                vcwlt.wCustomerRid ,
                                vcwlt.wCurrCode
                       FROM     RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt WITH ( NOLOCK )
                       WHERE    ( @pCompNo = 0
                                  OR wCompNo = @pCompNo
                                )
                                AND ( @pCageCodeIn = ''
                                      OR wCageCodeIn = @pCageCodeIn
                                    )
                     ), cteAllReadCustWinLossTran
                  AS ( SELECT   ecwlt.RowID ,
                                ecwlt.wCompNo ,
                                ecwlt.wCageCodeIn ,
                                ecwlt.wDate ,
                                ecwlt.wRollTranNo ,
                                ecwlt.wWinLoss ,
                                ecwlt.wCustomerRid ,
                                ecwlt.wCurrCode
                       FROM     RollsMary.dbo.eCustWinLossTran AS ecwlt WITH ( NOLOCK )
					   LEFT JOIN cteAllWriteCustWinLossTran AS wcwlt ON wcwlt.RowID = ecwlt.RowID
                       WHERE    wcwlt.RowID IS NULL
								AND	( @pCompNo = 0
                                  OR ecwlt.wCompNo = @pCompNo
                                )
                                AND ( @pCageCodeIn = ''
                                      OR ecwlt.wCageCodeIn = @pCageCodeIn
                                    )
                       UNION ALL
                       SELECT   vcwlt.RowID ,
                                vcwlt.wCompNo ,
                                vcwlt.wCageCodeIn ,
                                vcwlt.wDate ,
                                vcwlt.wRollTranNo ,
                                vcwlt.wWinLoss ,
                                vcwlt.wCustomerRid ,
                                vcwlt.wCurrCode
                       FROM     RollsMary.arch.vwCustWinLossTran AS vcwlt WITH ( NOLOCK )
					   LEFT JOIN cteAllWriteCustWinLossTran AS wcwlt ON wcwlt.RowID = vcwlt.RowID
                       WHERE    wcwlt.RowID IS NULL
								AND	( @pCompNo = 0
                                  OR vcwlt.wCompNo = @pCompNo
                                )
                                AND ( @pCageCodeIn = ''
                                      OR vcwlt.wCageCodeIn = @pCageCodeIn
                                    )
                     ), cteAllCustWinLossTran
                  AS ( SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wDate ,
                                wRollTranNo ,
                                wWinLoss ,
                                wCustomerRid ,
                                wCurrCode
                       FROM     cteAllWriteCustWinLossTran 
                       UNION ALL
                       SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wDate ,
                                wRollTranNo ,
                                wWinLoss ,
                                wCustomerRid ,
                                wCurrCode
                       FROM     cteAllReadCustWinLossTran
                     )
            INSERT  INTO #sAllCustWinLossTran
                    SELECT  RowID ,
                            wCompNo ,
                            wCageCodeIn ,
                            wDate ,
                            wRollTranNo ,
                            wWinLoss ,
                            wCustomerRid ,
                            wCurrCode
                    FROM    cteAllCustWinLossTran;
	   
        WITH    ctePlaceCustWinLoss
                  AS ( SELECT   acwlt.wRollTranNo
                       FROM     #sAllCustWinLossTran acwlt
                                INNER JOIN RollsMary.dbo.mCustomer mc ON acwlt.wCustomerRid = mc.RowID
                       WHERE    acwlt.wDate = @pDate
                                AND ( ( mc.wCustCName LIKE N'%'
                                        + @pCustomerName + N'%' )
                                      OR ISNULL(@pCustomerName, '') = ''
                                    )
                       GROUP BY acwlt.wRollTranNo
                     ),
                cteAllWriteRollTran
                  AS ( SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wTranNo ,
                                wDate ,
                                wShift ,
                                wInDateTime ,
                                wOutDateTime ,
                                wCounter ,
                                wRollCount ,
                                wChipCode ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wFxRate ,
                                wCardCode ,
                                wRolling ,
                                wRollingKey ,
                                wCustWinLoss ,
                                wStatus ,
                                wStatus_Place ,
                                wStatus_SMS ,
                                wPeriodCodeIn ,
                                wUpdBy ,
                                wUpdDt ,
                                wAgentStaffName ,
                                wIsOperateTran ,
                                wIsCageFirst ,
                                wIsGrpFirst ,
                                wRefNoOperate ,
                                wRefNoForeign ,
                                wRefNoBPlay ,
                                wTelbSessionID ,
                                wPlayType
                       FROM     RollsMary_Offline.arch.vwRollTran WITH ( NOLOCK )
                       WHERE    @sUseArchRollTran = 'Y'
                                AND wCompNo = @pCompNo
                                AND wCageCodeIn = @pCageCodeIn
                                AND ( ISNULL(@pRowID, 0) = 0
                                      OR RowID = @pRowID
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = wStatus
                                    )
                       UNION ALL
                       SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wTranNo ,
                                wDate ,
                                wShift ,
                                wInDateTime ,
                                wOutDateTime ,
                                wCounter ,
                                wRollCount ,
                                wChipCode ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wFxRate ,
                                wCardCode ,
                                wRolling ,
                                wRollingKey ,
                                wCustWinLoss ,
                                wStatus ,
                                wStatus_Place ,
                                wStatus_SMS ,
                                wPeriodCodeIn ,
                                wUpdBy ,
                                wUpdDt ,
                                wAgentStaffName ,
                                wIsOperateTran ,
                                wIsCageFirst ,
                                wIsGrpFirst ,
                                wRefNoOperate ,
                                wRefNoForeign ,
                                wRefNoBPlay ,
                                wTelbSessionID ,
                                wPlayType
                       FROM     RollsMary_Offline.dbo.eRollTran WITH ( NOLOCK )
                       WHERE    wCompNo = @pCompNo
                                AND wCageCodeIn = @pCageCodeIn
                                AND ( ISNULL(@pRowID, 0) = 0
                                      OR RowID = @pRowID
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = wStatus
                                    )
                     ),
                cteAllReadRollTran
                  AS ( SELECT   vrt.RowID ,
                                vrt.wCompNo ,
                                vrt.wCageCodeIn ,
                                vrt.wTranNo ,
                                vrt.wDate ,
                                vrt.wShift ,
                                vrt.wInDateTime ,
                                vrt.wOutDateTime ,
                                vrt.wCounter ,
                                vrt.wRollCount ,
                                vrt.wChipCode ,
                                vrt.wAgentCodeIn ,
                                vrt.wCurrCode ,
                                vrt.wFxRate ,
                                vrt.wCardCode ,
                                vrt.wRolling ,
                                vrt.wRollingKey ,
                                vrt.wCustWinLoss ,
                                vrt.wStatus ,
                                vrt.wStatus_Place ,
                                vrt.wStatus_SMS ,
                                vrt.wPeriodCodeIn ,
                                vrt.wUpdBy ,
                                vrt.wUpdDt ,
                                vrt.wAgentStaffName ,
                                vrt.wIsOperateTran ,
                                vrt.wIsCageFirst ,
                                vrt.wIsGrpFirst ,
                                vrt.wRefNoOperate ,
                                vrt.wRefNoForeign ,
                                vrt.wRefNoBPlay ,
                                vrt.wTelbSessionID ,
                                vrt.wPlayType
                       FROM     RollsMary.arch.vwRollTran vrt WITH ( NOLOCK )
					   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
                       WHERE    wrt.wTranNo IS NULL
								AND @sUseArchRollTran = 'Y'
                                AND vrt.wCompNo = @pCompNo
                                AND vrt.wCageCodeIn = @pCageCodeIn
                                AND ( ISNULL(@pRowID, 0) = 0
                                      OR vrt.RowID = @pRowID
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = vrt.wStatus
                                    )
                       UNION ALL
                       SELECT   ert.RowID ,
                                ert.wCompNo ,
                                ert.wCageCodeIn ,
                                ert.wTranNo ,
                                ert.wDate ,
                                ert.wShift ,
                                ert.wInDateTime ,
                                ert.wOutDateTime ,
                                ert.wCounter ,
                                ert.wRollCount ,
                                ert.wChipCode ,
                                ert.wAgentCodeIn ,
                                ert.wCurrCode ,
                                ert.wFxRate ,
                                ert.wCardCode ,
                                ert.wRolling ,
                                ert.wRollingKey ,
                                ert.wCustWinLoss ,
                                ert.wStatus ,
                                ert.wStatus_Place ,
                                ert.wStatus_SMS ,
                                ert.wPeriodCodeIn ,
                                ert.wUpdBy ,
                                ert.wUpdDt ,
                                ert.wAgentStaffName ,
                                ert.wIsOperateTran ,
                                ert.wIsCageFirst ,
                                ert.wIsGrpFirst ,
                                ert.wRefNoOperate ,
                                ert.wRefNoForeign ,
                                ert.wRefNoBPlay ,
                                ert.wTelbSessionID ,
                                ert.wPlayType
                       FROM     RollsMary.dbo.eRollTran ert WITH ( NOLOCK )
					   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
                       WHERE    wrt.wTranNo IS NULL
								AND ert.wCompNo = @pCompNo
                                AND ert.wCageCodeIn = @pCageCodeIn
                                AND ( ISNULL(@pRowID, 0) = 0
                                      OR ert.RowID = @pRowID
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = ert.wStatus
                                    )
                     ),
                cteAllRollTran
                  AS ( SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wTranNo ,
                                wDate ,
                                wShift ,
                                wInDateTime ,
                                wOutDateTime ,
                                wCounter ,
                                wRollCount ,
                                wChipCode ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wFxRate ,
                                wCardCode ,
                                wRolling ,
                                wRollingKey ,
                                wCustWinLoss ,
                                wStatus ,
                                wStatus_Place ,
                                wStatus_SMS ,
                                wPeriodCodeIn ,
                                wUpdBy ,
                                wUpdDt ,
                                wAgentStaffName ,
                                wIsOperateTran ,
                                wIsCageFirst ,
                                wIsGrpFirst ,
                                wRefNoOperate ,
                                wRefNoForeign ,
                                wRefNoBPlay ,
                                wTelbSessionID ,
                                wPlayType
                       FROM     cteAllWriteRollTran
                       UNION ALL
                       SELECT   RowID ,
                                wCompNo ,
                                wCageCodeIn ,
                                wTranNo ,
                                wDate ,
                                wShift ,
                                wInDateTime ,
                                wOutDateTime ,
                                wCounter ,
                                wRollCount ,
                                wChipCode ,
                                wAgentCodeIn ,
                                wCurrCode ,
                                wFxRate ,
                                wCardCode ,
                                wRolling ,
                                wRollingKey ,
                                wCustWinLoss ,
                                wStatus ,
                                wStatus_Place ,
                                wStatus_SMS ,
                                wPeriodCodeIn ,
                                wUpdBy ,
                                wUpdDt ,
                                wAgentStaffName ,
                                wIsOperateTran ,
                                wIsCageFirst ,
                                wIsGrpFirst ,
                                wRefNoOperate ,
                                wRefNoForeign ,
                                wRefNoBPlay ,
                                wTelbSessionID ,
                                wPlayType
                       FROM     cteAllReadRollTran
                     ),
                cteAllRollTranDtl
                  AS ( SELECT   cart.RowID ,
                                cart.wCompNo ,
                                cart.wCageCodeIn ,
                                cart.wTranNo ,
                                cart.wDate ,
                                cart.wShift ,
                                cart.wInDateTime ,
                                cart.wOutDateTime ,
                                cart.wCounter ,
                                cart.wRollCount ,
                                cart.wChipCode ,
                                cart.wAgentCodeIn ,
                                cart.wCurrCode ,
                                cart.wFxRate ,
                                cart.wCardCode ,
                                cart.wRolling ,
                                cart.wRollingKey ,
                                cart.wCustWinLoss ,
                                cart.wStatus ,
                                cart.wStatus_Place ,
                                cart.wStatus_SMS ,
                                cart.wPeriodCodeIn ,
                                cart.wUpdBy ,
                                cart.wUpdDt ,
                                cart.wAgentStaffName ,
                                cart.wIsOperateTran ,
                                cart.wIsCageFirst ,
                                cart.wIsGrpFirst ,
                                cart.wRefNoOperate ,
                                cart.wRefNoForeign ,
                                cart.wRefNoBPlay ,
                                cart.wTelbSessionID ,
                                cart.wPlayType
                       FROM     cteAllRollTran cart
                                LEFT JOIN ctePlaceCustWinLoss cpcwl ON wTranNo = cpcwl.wRollTranNo
                       WHERE    ( ( ISNULL(@pSMSStatus, '') = 'C'
                                    AND ISNULL(wStatus_SMS, '') = 'C'
                                    AND cpcwl.wRollTranNo IS NOT NULL
                                  )
                                  OR ( ISNULL(@pSMSStatus, '') = 'O'
                                       AND ISNULL(cart.wStatus_SMS, '') = ''
                                     )
                                  OR ( ISNULL(@pSMSStatus, '') = 'A'
                                       AND ( ( wRollTranNo IS NOT NULL
                                               AND ISNULL(cart.wStatus_SMS, '') = 'C'
                                             )
                                             OR ISNULL(cart.wStatus_SMS, '') = ''
                                           )
                                     )
                                )
                     ),
                cteRollCount
                  AS ( SELECT   cartd.RowID ,
                                COUNT(1) AS wMthRollCount
                       FROM     cteAllRollTranDtl cartd
                                LEFT JOIN cteAllRollTran cart ON cartd.wAgentCodeIn = cart.wAgentCodeIn
                       WHERE    cart.wPeriodCodeIn LIKE '%' + @sYearMth + '%'
                                AND cart.wInDateTime < cartd.wInDateTime
                       GROUP BY cartd.RowID
                     )
            INSERT  INTO #sAllRollTran
                    SELECT  cartd.RowID ,
                            cartd.wCompNo ,
                            cartd.wCageCodeIn ,
                            cartd.wTranNo ,
                            cartd.wDate ,
                            cartd.wShift ,
                            cartd.wInDateTime ,
                            cartd.wOutDateTime ,
                            cartd.wCounter ,
                            cartd.wRollCount ,
                            cartd.wChipCode ,
                            cartd.wAgentCodeIn ,
                            cartd.wCurrCode ,
                            cartd.wFxRate ,
                            cartd.wCardCode ,
                            cartd.wRolling ,
                            cartd.wRollingKey ,
                            cartd.wCustWinLoss ,
                            cartd.wStatus ,
                            cartd.wStatus_Place ,
                            cartd.wStatus_SMS ,
                            cartd.wPeriodCodeIn ,
                            cartd.wUpdBy ,
                            cartd.wUpdDt ,
                            cartd.wAgentStaffName ,
                            cartd.wIsOperateTran ,
                            cartd.wIsCageFirst ,
                            cartd.wIsGrpFirst ,
                            cartd.wRefNoOperate ,
                            cartd.wRefNoForeign ,
                            cartd.wRefNoBPlay ,
                            cartd.wTelbSessionID ,
                            cartd.wPlayType ,
                            crc.wMthRollCount
                    FROM    cteAllRollTranDtl cartd
                            LEFT JOIN cteRollCount crc ON cartd.RowID = crc.RowID;

        WITH    cteAllCustExternalRoll
                  AS ( SELECT   ecer.RowID ,
                                ecer.wTotRollingAmt ,
                                ecer.wCustomerRid ,
                                ecer.wRollTranRid
                       FROM     RollsMary.dbo.eCustExternalRoll AS ecer
                                INNER JOIN #sAllRollTran AS sart ON sart.RowID = ecer.wRollTranRid
                       UNION
                       SELECT   vcer.RowID ,
                                vcer.wTotRollingAmt ,
                                vcer.wCustomerRid ,
                                vcer.wRollTranRid
                       FROM     RollsMary.arch.vwCustExternalRoll AS vcer
                                INNER JOIN #sAllRollTran AS sart ON sart.RowID = vcer.wRollTranRid
                     )
            INSERT  INTO #sAllCustExternalRoll
                    SELECT  cacer.RowID ,
                            cacer.wTotRollingAmt ,
                            cacer.wCustomerRid ,
                            mce.wCustomerID ,
                            cacer.wRollTranRid
                    FROM    cteAllCustExternalRoll cacer
                            LEFT JOIN dbo.mCustExternal mce ON mce.wCustomerRid = cacer.wCustomerRid;

        WITH    cteAllCreditTran
                  AS ( SELECT   ect.wAgentCodeIn ,
                                CASE WHEN ect.wCurrCode = 'HKD'
                                     THEN ect.wCapitalAmt
                                     ELSE 0
                                END
                                + CASE WHEN ect.wCurrCode <> 'HKD'
                                       THEN ect.wForeignCapitalAmt
                                            * ect.wFxRate
                                       ELSE 0
                                  END AS wCapitalAmt
                       FROM     RollsMary.dbo.eCreditTran AS ect WITH ( NOLOCK )
                       WHERE    ect.wStatus = 'O'
                      --  UNION ALL
                      --  SELECT   vct.wAgentCodeIn ,
                      --           CASE WHEN vct.wCurrCode = 'HKD'
                      --                THEN vct.wCapitalAmt
                      --                ELSE 0
                      --           END
                      --           + CASE WHEN vct.wCurrCode <> 'HKD'
                      --                  THEN vct.wForeignCapitalAmt
                      --                       * vct.wFxRate
                      --                  ELSE 0
                      --             END AS wCapitalAmt
                      --  FROM     arch.vwCreditTran AS vct WITH ( NOLOCK )
                      --  WHERE    vct.wStatus = 'O'
                     )
            INSERT  INTO #sAllCreditTran
                    SELECT  cact.wAgentCodeIn ,
                            SUM(cact.wCapitalAmt)
                    FROM    cteAllCreditTran cact
                    GROUP BY cact.wAgentCodeIn;

        WITH    cteAllOperateTranDtl
                  AS ( SELECT   eotd.RowID ,
                                eotd.wStatusOperate ,
                                eotd.wStatusPlace ,
                                eotd.wAmount ,
                                eotd.wRolling ,
                                eotd.wWinLoss ,
                                eotd.wCapitalTemp ,
                                eotd.wRollTranNo
                       FROM     RollsMary.dbo.eOperateTranDtl AS eotd
                                INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = eotd.wRollTranNo
                      --  UNION ALL
                      --  SELECT   votd.RowID ,
                      --           votd.wStatusOperate ,
                      --           votd.wStatusPlace ,
                      --           votd.wAmount ,
                      --           votd.wRolling ,
                      --           votd.wWinLoss ,
                      --           votd.wCapitalTemp ,
                      --           votd.wRollTranNo
                      --  FROM     arch.vwOperateTranDtl AS votd
                      --           INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = votd.wRollTranNo
                     )
            INSERT  INTO #sAllOperateTranDtl
                    SELECT  RowID ,
                            wStatusOperate ,
                            wStatusPlace ,
                            wAmount ,
                            wRolling ,
                            wWinLoss ,
                            wCapitalTemp ,
                            wRollTranNo
                    FROM    cteAllOperateTranDtl;

        WITH    cteAllTelebetTran
                  AS ( SELECT   ett.RowID ,
                                ett.wSessionID
                       FROM     dbo.eTelebetTran AS ett WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran sart ON ett.wSessionID = sart.wTelbSessionID
                       WHERE    ett.wSessionID <> 0
                       UNION ALL
                       SELECT   vtt.RowID ,
                                vtt.wSessionID
                       FROM     arch.vwTelebetTran AS vtt WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran sart ON vtt.wSessionID = sart.wTelbSessionID
                       WHERE    vtt.wSessionID <> 0
                     )
            INSERT  INTO #sAllTelebetTran
                    SELECT  RowID ,
                            wSessionID
                    FROM    cteAllTelebetTran;

        WITH    cteAllBplayTran
                  AS ( SELECT   ebpt.wRefNo ,
                                ebpt.RowID ,
                                ebpt.wAgentCodeIn
                       FROM     RollsMary.dbo.eBPlayTran AS ebpt
                                INNER JOIN #sAllRollTran AS sart ON sart.wRefNoBPlay = ebpt.wRefNo
                       UNION ALL
                       SELECT   vbpt.wRefNo ,
                                vbpt.RowID ,
                                vbpt.wAgentCodeIn
                       FROM     RollsMary.arch.vwBPlayTran AS vbpt
                                INNER JOIN #sAllRollTran AS sart ON sart.wRefNoBPlay = vbpt.wRefNo
                     ),
                cteAllBPlayTranAgent
                  AS ( SELECT   ebpta.wBPlayTranRID ,
                                ebpta.wAgentCodeIn ,
                                ebpta.wRatio
                       FROM     RollsMary.dbo.eBPlayTranAgent AS ebpta
                       UNION ALL
                       SELECT   vbpta.wBPlayTranRID ,
                                vbpta.wAgentCodeIn ,
                                vbpta.wRatio
                       FROM     RollsMary.arch.vwBPlayTranAgent AS vbpta
                     )
            INSERT  INTO #sAllBPlayTranAgent
                    SELECT  cabt.wRefNo ,
                            cabta.wRatio
                    FROM    cteAllBplayTran cabt
                            INNER JOIN cteAllBPlayTranAgent cabta ON ( cabta.wBPlayTranRID = cabt.RowID
                                                              AND cabta.wAgentCodeIn = cabt.wAgentCodeIn
                                                              );

        WITH    cteAllRollTranDtl
                  AS ( SELECT   vrtd.RowID ,
                                vrtd.wTranNo ,
                                vrtd.wSeqNo ,
                                vrtd.wSetType
                       FROM     RollsMary.arch.vwRollTranDtl AS vrtd WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = vrtd.wTranNo
                       WHERE    @sUseArchRollTran = 'Y'
                                AND vrtd.wSetType = 'KEY'
                       UNION ALL
                       SELECT   ertd.RowID ,
                                ertd.wTranNo ,
                                ertd.wSeqNo ,
                                ertd.wSetType
                       FROM     RollsMary.dbo.eRollTranDtl AS ertd WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = ertd.wTranNo
                       WHERE    ertd.wSetType = 'KEY'
                       UNION ALL
                       SELECT   vrtd.RowID ,
                                vrtd.wTranNo ,
                                vrtd.wSeqNo ,
                                vrtd.wSetType
                       FROM     RollsMary_Offline.arch.vwRollTranDtl AS vrtd WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = vrtd.wTranNo
                       WHERE    @sUseArchRollTran = 'Y'
                                AND vrtd.wSetType = 'KEY'
                       UNION ALL
                       SELECT   ertd.RowID ,
                                ertd.wTranNo ,
                                ertd.wSeqNo ,
                                ertd.wSetType
                       FROM     RollsMary_Offline.dbo.eRollTranDtl AS ertd WITH ( NOLOCK )
                                INNER JOIN #sAllRollTran AS sart ON sart.wTranNo = ertd.wTranNo
                       WHERE    ertd.wSetType = 'KEY'
                     ),
                cteRollTranDtl
                  AS ( SELECT   MAX(cartd.wSeqNo) AS wSeqNo ,
                                cartd.wTranNo
                       FROM     cteAllRollTranDtl cartd
                       GROUP BY cartd.wTranNo
                       HAVING   COUNT(*) > 1
                     )
            INSERT  INTO #sRollTran
                    SELECT DISTINCT
                            crtd.wTranNo ,
                            'KEY' AS wSetType
                    FROM    cteAllRollTranDtl cartd
                            INNER JOIN cteRollTranDtl crtd ON crtd.wTranNo = cartd.wTranNo
                                                              AND crtd.wSeqNo = cartd.wSeqNo;

        INSERT  INTO #sMDAgentLst
                ( wAgentCodeIn ,
                  wUpdDt
                )
                SELECT  *
                FROM    RollsMary.dbo.fnGetMDAgentLst();
												  
        WITH    cteCustWinLossTran
                  AS ( SELECT   acwlt.wRollTranNo ,
                                COUNT(1) AS wPlaceCount ,
                                SUM(acwlt.wWinLoss) AS wPlaceWinLoss
                       FROM     #sAllCustWinLossTran acwlt
                       GROUP BY acwlt.wRollTranNo
                     ),
                cteHasOperate
                  AS ( SELECT   wTranNo ,
                                COUNT(*) AS wOpCnt
                       FROM     RollsMary.dbo.eRollTranDtlOperate
                       GROUP BY wTranNo
                     ),
                cteAgentBal
                  AS ( SELECT   mab.wAgentCodeIn ,
                                mab.wCurrCode ,
                                SUM(mab.wStoreCashChip) AS wStoreCashChip ,
                                SUM(mab.wMthInterestAmt) AS wMthInterestAmt
                       FROM     RollsMary.dbo.mAgentBal AS mab
                                INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
                       GROUP BY mab.wAgentCodeIn ,
                                mab.wCurrCode
                     ),
                cteReturnRoll
                  AS ( SELECT   COUNT(rt.RowID) OVER ( ) AS wCnt ,
                                rt.RowID ,
                                rt.wCompNo ,
                                rt.wCageCodeIn ,
                                rt.wTranNo ,
                                rt.wDate ,
                                rt.wShift ,
                                rt.wInDateTime ,
                                rt.wOutDateTime ,
                                rt.wCounter ,
                                rt.wRollCount ,
                                rt.wChipCode ,
                                rt.wAgentCodeIn ,
                                rt.wCurrCode ,
                                rt.wFxRate ,
                                rt.wCardCode ,
                                rt.wRolling ,
                                rt.wRollingKey ,
                                rt.wCustWinLoss ,
                                rt.wStatus ,
                                ISNULL(rt.wStatus_Place, N'O') AS wStatus_Place ,
                                rt.wStatus_SMS ,
                                rt.wPeriodCodeIn ,
                                rt.wUpdBy ,
                                rt.wUpdDt ,
                                rt.wAgentStaffName ,
                                rt.wIsOperateTran ,
                                rt.wPlayType ,
                                a.wAgentCode ,
                                a.wCName ,
                                a.wNickName ,
                                a.wLineGrp ,
                                a.wType AS wAgentType ,
                                a.wCreateDate ,
                                a.wSort1 ,
                                a.wSort2 ,
                                a.wSort3 ,
                                rt.wRollingKey AS wCapital ,
                                rt.wIsCageFirst ,
                                rt.wIsGrpFirst ,
                                rt.wRefNoOperate ,
                                rt.wRefNoForeign ,
                                rt.wRefNoBPlay ,
                                cwt.wPlaceCount ,
                                cwt.wPlaceWinLoss ,
                                a.wAgentCode_Display ,
                                otd.RowID AS wOperateTranDtlRID ,
                                otd.wStatusOperate AS wOpStatusOperate ,
                                otd.wStatusPlace AS wOpStatusPlace ,
                                otd.wAmount AS wOpAmount ,
                                otd.wRolling AS wOpRolling ,
                                otd.wWinLoss AS wOpWinLoss ,
                                otd.wCapitalTemp AS wOpCapitalTemp ,
                                hasOp.wOpCnt ,
                                mc.wCName AS wCageName ,
                                cteRt.wSetType AS wSetType ,
                                ( CASE WHEN ( ( rt.wTelbSessionID = 0
                                                OR rt.wTelbSessionID = 9999999999
                                              )
                                              OR ett.wSessionID IS NOT NULL
                                            ) THEN -1
                                       ELSE rt.wTelbSessionID
                                  END ) AS wTelbSessionID ,
                                ecer.RowID AS wCustExternalRollRid ,
                                ecer.wTotRollingAmt AS wCustExternalRollCapitalAmt ,
                                ecer.wCustomerRid AS wCustExternalRollCustRid ,
                                ecer.wCustomerID AS wCustExternalCustID ,
                                a.wAccountType ,
                                ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt ,
                                ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip ,
                                ISNULL(ct.wCapitalAmt, 0) AS wShareAmt ,
                                CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AS wMarketLevelType ,
                                ( CASE WHEN ( ISNULL(rt.wRefNoBPlay, '') <> '' )
                                       THEN 'B'
                                       WHEN ( ISNULL(rt.wRefNoOperate, '') <> '' )
                                       THEN 'Y'
                                       WHEN ( ISNULL(rt.wTelbSessionID, 0) <> 0 )
                                            AND rt.wTelbSessionID <> -1
                                       THEN 'T'
                                       ELSE 'A'
                                  END ) AS wProductType ,
                                ( CASE WHEN ( ISNULL(rt.wRefNoBPlay, '') <> '' )
                                       THEN rt.wRefNoBPlay
                                       WHEN ( ISNULL(rt.wRefNoOperate, '') <> '' )
                                       THEN rt.wRefNoOperate
                                       WHEN ( ISNULL(rt.wTelbSessionID, 0) <> 0 )
                                            AND rt.wTelbSessionID <> -1
                                       THEN CAST(rt.wTelbSessionID AS VARCHAR(200))
                                       ELSE ''
                                  END ) AS wProductRefNo ,
                                ISNULL(bpa.wRatio, 0) AS wBPlayRatio ,
                                emn.wOnSiteContactBy ,
                                mu.wCName AS wOnSiteContactByCName ,
                                ( CASE WHEN ISNULL(emn.wFollowBy, 0) <> 0
                                       THEN emn.wFollowBy
                                       ELSE NULL
                                  END ) AS wFollowBy ,
                                ( CASE WHEN ISNULL(emn.wFollowBy, 0) <> 0
                                       THEN mu2.wCName
                                       ELSE NULL
                                  END ) AS wFollowByCName ,
                                emn.wUpdBy AS wContactUpdBy ,
                                mu3.wCName AS wContactUpdByCName ,
                                rt.wMthRollCount ,
                                ( CASE WHEN ISNULL(ismd.wAgentCodeIn, '') = ''
                                       THEN 'N'
                                       ELSE 'Y'
                                  END ) AS wIsMDAgent ,
                                maLvl.wCName AS wMDBossCName ,
                                maLvl.wNickName AS wMDBossNickName
                       FROM     #sAllRollTran rt
                                LEFT JOIN #sRollTran cteRt ON rt.wTranNo = cteRt.wTranNo
                                LEFT OUTER JOIN RollsMary.dbo.mAgent AS a WITH ( NOLOCK ) ON rt.wAgentCodeIn = a.wAgentCodeIn
                                                              AND a.wStatus = 'A'
                                LEFT OUTER JOIN cteCustWinLossTran AS cwt ON cwt.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN #sAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo
                                LEFT OUTER JOIN cteHasOperate AS hasOp ON hasOp.wTranNo = rt.wTranNo
                                LEFT OUTER JOIN RollsMary.dbo.mCage AS mc ON mc.wCageCodeIn = rt.wCageCodeIn
                                                              AND mc.wStatus = 'A'
                                LEFT JOIN #sAllTelebetTran ett ON ett.wSessionID = rt.wTelbSessionID
                                LEFT JOIN #sAllCustExternalRoll ecer ON ecer.wRollTranRid = rt.RowID
                                LEFT JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
                                                              AND rt.wCurrCode = ab.wCurrCode
                                LEFT OUTER JOIN RollsMary.dbo.mAgentExt AS mae ON a.wAgentCodeIn = mae.wAgentCodeIn
								LEFT OUTER JOIN RollsMary.dbo.mAgentIdentity AS mi ON a.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
                                LEFT OUTER JOIN #sAllCreditTran AS ct ON rt.wAgentCodeIn = ct.wAgentCodeIn
                                LEFT OUTER JOIN #sAllBPlayTranAgent AS bpa ON bpa.wRefNo = rt.wRefNoBPlay
                                LEFT OUTER JOIN RollsMary.dbo.eMDContactNotes emn ON rt.wTranNo = emn.wRollTranNo
                                LEFT OUTER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = emn.wOnSiteContactBy
                                LEFT OUTER JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = emn.wFollowBy
                                LEFT OUTER JOIN RollsMary.dbo.mUsr mu3 ON mu3.RowID = emn.wUpdBy
                                LEFT OUTER JOIN #sMDAgentLst ismd ON ismd.wAgentCodeIn = rt.wAgentCodeIn
                                LEFT OUTER JOIN RollsMary.dbo.mAgent maLvl ON rt.wAgentCodeIn = maLvl.wUpLvlAgentCodeIn
                                                              AND maLvl.wAuthIdentity = 'MDBOSS'
                                                              AND maLvl.wType = 'AUTH'
                                                              AND maLvl.wStatus = 'A'
                       WHERE    ( a.wLineGrp = @pLineGrp
                                  OR a.wViewGrp = @pLineGrp --R#30577 LineGrp處理 加上wViewGrp
                                  OR @pLineGrp = ''
                                )
                                AND ( CHARINDEX(a.wLineGrp,
                                                @pPlaceExcludeLineGrp) <= 0 )
                     )
            SELECT  crr.wCnt ,
                    crr.RowID ,
                    crr.wCompNo ,
                    crr.wCageCodeIn ,
                    crr.wTranNo ,
                    crr.wDate ,
                    crr.wShift ,
                    crr.wInDateTime ,
                    crr.wOutDateTime ,
                    crr.wCounter ,
                    crr.wRollCount ,
                    crr.wChipCode ,
                    crr.wAgentCodeIn ,
                    crr.wCurrCode ,
                    crr.wFxRate ,
                    crr.wCardCode ,
                    crr.wRolling ,
                    crr.wRollingKey ,
                    crr.wCustWinLoss ,
                    crr.wStatus ,
                    crr.wStatus_Place ,
                    crr.wStatus_SMS ,
                    crr.wPeriodCodeIn ,
                    crr.wUpdBy ,
                    crr.wUpdDt ,
                    crr.wAgentStaffName ,
                    crr.wIsOperateTran ,
                    ( CASE WHEN ISNULL(crr.wPlayType, '') = '' THEN 'LIVE'
                           ELSE crr.wPlayType
                      END ) AS wPlayType ,
                    crr.wAgentCode ,
                    crr.wCName ,
                    crr.wNickName ,
                    crr.wLineGrp ,
                    crr.wAgentType ,
                    crr.wCreateDate ,
                    crr.wSort1 ,
                    crr.wSort2 ,
                    crr.wSort3 ,
                    crr.wCapital ,
                    crr.wIsCageFirst ,
                    crr.wIsGrpFirst ,
                    crr.wRefNoOperate ,
                    crr.wRefNoForeign ,
                    crr.wRefNoBPlay ,
                    crr.wPlaceCount ,
                    crr.wPlaceWinLoss ,
                    crr.wAgentCode_Display ,
                    crr.wOperateTranDtlRID ,
                    crr.wOpStatusOperate ,
                    crr.wOpStatusPlace ,
                    crr.wOpAmount ,
                    crr.wOpRolling ,
                    crr.wOpWinLoss ,
                    crr.wOpCapitalTemp ,
                    crr.wOpCnt ,
                    crr.wCageName ,
                    crr.wSetType ,
                    crr.wTelbSessionID ,
                    crr.wCustExternalRollRid ,
                    crr.wCustExternalRollCapitalAmt ,
                    crr.wCustExternalRollCustRid ,
                    crr.wCustExternalCustID ,
                    crr.wMthRollCount ,
                    crr.wAccountType ,
                    crr.wMthInterestAmt ,
                    crr.wStoreCashChip ,
                    crr.wShareAmt ,
                    crr.wMarketLevelType ,
                    crr.wProductType ,
                    crr.wProductRefNo ,
                    crr.wBPlayRatio ,
                    CAST(0 AS INT) AS wDaysAfterLastCheckIn ,
                    crr.wOnSiteContactBy ,
                    crr.wOnSiteContactByCName ,
                    crr.wFollowBy ,
                    crr.wFollowByCName ,
                    crr.wContactUpdBy ,
                    crr.wContactUpdByCName ,
                    ( SELECT    ai.wAgentIdentity
                      FROM      dbo.fnGetAgentIdentity(crr.wAgentCodeIn) ai
                    ) AS wAgentIdentity ,
                    crr.wIsMDAgent ,
                    crr.wMDBossCName ,
                    crr.wMDBossNickName
            FROM    cteReturnRoll crr
            ORDER BY crr.wStatus_Place ,
                    crr.wAgentCode ,
                    crr.wCardCode ,
                    crr.wInDateTime;

        IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
            DROP TABLE #sRtnTable;

        IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
            DROP TABLE #sAllRollTran;

        IF OBJECT_ID('tempdb..#sAllCustWinLossTran') IS NOT NULL
            DROP TABLE #sAllCustWinLossTran;

        IF OBJECT_ID('tempdb..#sAllCustExternalRoll') IS NOT NULL
            DROP TABLE #sAllCustExternalRoll;

        IF OBJECT_ID('tempdb..#sAllCreditTran') IS NOT NULL
            DROP TABLE #sAllCreditTran;

        IF OBJECT_ID('tempdb..#sAllOperateTranDtl') IS NOT NULL
            DROP TABLE #sAllOperateTranDtl;

        IF OBJECT_ID('tempdb..#sAllTelebetTran') IS NOT NULL
            DROP TABLE #sAllTelebetTran;

        IF OBJECT_ID('tempdb..#sAllBPlayTranAgent') IS NOT NULL
            DROP TABLE #sAllBPlayTranAgent;

        IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
            DROP TABLE #sRollTran;

        IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
            DROP TABLE #sMDAgentLst;
    END;






GO
