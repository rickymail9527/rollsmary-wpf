SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[BNU_SetExpTran](
		
/*
			exec  [apiSet].[LIMO_SetExpTran]
		*/

@pRowID             BIGINT, -- ACS RowID
@pLIMORefSysId      VARCHAR(40), -- LIMO Record ID
@pCompNo            INT,
@pAgentCodeIn       VARCHAR(14),
@pCustName          NVARCHAR(30),
@pExpenseDateTime   DATETIME2(7),
@pInvoiceDatetime   DATETIME2(7),
--@pExpType           VARCHAR(2),
--@pRoomNo            VARCHAR(200),
--@pUnit              INT,
--@pPrice             NUMERIC(18, 4),
@pCurrency		VARCHAR(10),
@pExpDesc           NVARCHAR(200),
@pAmount            NUMERIC(18, 4),
@pAmountActual_LIMO NUMERIC(18, 4), -- LIMO Actual expense Amount
@pVoucherNo         NVARCHAR(400),
@pCardNo            VARCHAR(100),
@pExtUpdBy          NVARCHAR(50),
@pRemark            NVARCHAR(500),
--@pAuthorizerName    NVARCHAR(200)  = '',
@pAcsId_In          BIGINT OUTPUT, -- return ACS Rowid
@pErrCode_In        INT            = 0 OUTPUT,
@pErrMsg_In         NVARCHAR(200) OUTPUT)
AS
     BEGIN
         SET NOCOUNT ON;
         DECLARE @sThisTableName  VARCHAR(50) = 'eExpTran', -- For RowID
                 @sBeginTranCount INT         = 0,
                 @sRecCount       INT         = 0,
                 @sRuningIndex    INT         = 1,
                 @sRowID          BIGINT      = 0,
                 @sDocHandle      INT;
         DECLARE @dXmlRowId     BIGINT,
                 @dAgentLineGrp AS NVARCHAR(10),
                 @dAgentCodeIn AS  VARCHAR(14),
                 @vXML          XML;
         DECLARE @sErrorNum      INT,
                 @xstate         INT,
                 @sProcedureName VARCHAR(100),
                 @sRtnCodeLog    INT,
                 @sErrMessageLog NVARCHAR(4000),
                 @sLogXML        XML,
                 @sErrMsg        NVARCHAR(MAX);
         DECLARE @sReturn TABLE
         (RowID    BIGINT,
          wErrCode INT,
          wErrMsg  NVARCHAR(200)
         );
         -- dbml
         --SELECT * FROM @sReturn; RETURN

         SET @sProcedureName = OBJECT_NAME(@@PROCID);
         SELECT @sLogXML =
         (
             SELECT pRowID = CAST(@pRowID AS BIGINT),
                    pLIMORefSysId = @pLIMORefSysId,
                    pCompNo = @pCompNo,
                    pAgentCodeIn = @pAgentCodeIn,
                    pCustName = @pCustName,
                    pExpenseDateTime = @pExpenseDateTime,
                    pInvoiceDatetime = @pInvoiceDatetime,
                    pExpType = '',
                    pRoomNo = '',
                    pUnit = 1,
                    pPrice = @pAmount,
                    pExpDesc = @pExpDesc,
                    pAmount = @pAmount,
                    pAmountActual_LIMO = @pAmountActual_LIMO,
                    pVoucherNo = @pVoucherNo,
                    pCardNo = @pCardNo,
                    pExtUpdBy = @pExtUpdBy,
                    pRemark = @pRemark,
                    pAuthorizerName = ''
             FOR XML RAW('Record'), ROOT('DataSet')
         );
         SET @pErrMsg_In = '';
         ---------------------------------------------------------------------------		
         -- Checking
         IF
         (
             SELECT COUNT(*)
             FROM mCompany
             WHERE wCompNo = @pCompNo
                   AND wStatus = 'A'
         ) = 0
             BEGIN
                 SET @pErrCode_In = 1;
                 SET @pErrMsg_In = 'Company number not exists';
                 GOTO ERRHANDLE;
             END;
         IF
         (
             SELECT COUNT(*)
             FROM mAgent
             WHERE wAgentCodeIn = @pAgentCodeIn
                   AND wType IN('AGENT', 'STORE', 'STOREC')
             AND wStatus = 'A'
         ) = 0
             BEGIN
                 SET @pErrCode_In = 2;
                 SET @pErrMsg_In = 'Agent number not exists';
                 GOTO ERRHANDLE;
             END;
         IF(@pLIMORefSysId = '')
             BEGIN
                 SET @pErrCode_In = 6;
                 SET @pErrMsg_In = 'RefSysId does not exists';
                 GOTO ERRHANDLE;
             END;
				
         ---------------------------------------------------------------------------	
         DECLARE @sXML        XML,
                 @sActionType CHAR(1),
                 @sMainCompNo INT         = 10,
                 @sNonceToken VARCHAR(64) = '',
                 @sTranNo     VARCHAR(14) = '',
                 @sCurrCode   VARCHAR(3)  = '';
         --@sErrCode_In INT = 0,
         --@sErrMsg_In NVARCHAR(200) = ''

         IF(@pLIMORefSysId != '')
             BEGIN	--- LIMO Record Id existed
                 IF EXISTS
                 (
                     SELECT RowID
                     FROM eExpTran
                     WHERE wReferId = @pLIMORefSysId
                           AND wExpGroup = 'LIMO'
                 )
                     BEGIN
                         --SET @pRowID = (Select RowID	FROM eExpTran WHERE wReferId = @pLIMORefSysId); 
                         SELECT @pRowID = RowID,
                                @sTranNo = wTranNo
                         FROM eExpTran
                         WHERE wReferId = @pLIMORefSysId
                               AND wExpGroup = 'LIMO';
                         SET @sActionType = 'U';
                     END;
                 ELSE
                     BEGIN
                         SET @sActionType = 'I';
                     END;
             END;
         ELSE
             BEGIN		-- 理論上是不會有非LIMO transaction 出現
                 IF EXISTS
                 (
                     SELECT RowID
                     FROM eExpTran
                     WHERE RowID = @pRowID
                 )
                     BEGIN
                         SET @sActionType = 'U';
                     END;
                 ELSE
                     BEGIN
                         SET @sActionType = 'I';
                     END;
             END;
         DECLARE @sDefaultMainCompNo INT,
                 @sDate              DATE,
                 @sCageCodeIn        VARCHAR(14),
                 @sYearMth           VARCHAR(6),
                 @sCompShift         CHAR(1),
                 @sPeriodCodeIn      VARCHAR(14),
                 @sExpTypeCode       VARCHAR(30)    = '',
                 @sExpTargetCode     VARCHAR(30)    = '',
                 @sExpCode           VARCHAR(30)    = '',
                 @sFxRateHKD         NUMERIC(12, 6),
                 @sFxRateRMB         NUMERIC(12, 6);
         SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(@pCompNo, '');
         SET @sCageCodeIn =
         (
             SELECT wCageCodeIn
             FROM mCage
             WHERE wCompNo = @pCompNo
                   AND wStatus = 'A'
         );
         ---------------------------------------------------------------------------
         --- if before 8點, wDate is 上一日, otherwise, current date
         SET @sDate = CONVERT(DATE, @pExpenseDateTime);
         SET @sDate = (CASE
                           WHEN CONVERT(INT, CONVERT(VARCHAR(2), @pExpenseDateTime, 108)) < 8
                           THEN DATEADD(day, -1, @sDate)
                           ELSE @sDate
                       END);

         ---------------------------------------------------------------------------
         --- Comp Shift (if not exist, create the period)
         IF
         (
             SELECT COUNT(*)
             FROM eCompShift
             WHERE wCompNo = @pcompNo
                   AND wLineGrp = ''
                   AND wDate = @sDate
         ) = 0
             BEGIN
                 EXEC spqGetCompPeriod
                      @sDefaultMainCompNo,
                      @pCompNo,
                      @sDate,
                      'Y',
                      'N';
                 SELECT @sCompShift = '1';
             END;
         ELSE
             BEGIN
                 SET @sCompShift =
                 (
                     SELECT TOP 1 wShift
                     FROM eCompShift
                     WHERE wCompNo = @pcompNo
                           AND wLineGrp = ''
                           AND wDate = @sDate
                     ORDER BY wShift DESC
                 );
             END;
         SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn,
                      @sYearMth = wYear + wMonth
         FROM mSettlePeriod
         WHERE wCompNo = @pCompNo
               AND @sDate BETWEEN wStartDate AND wEndDate;
         ---
         IF(isnull(@sPeriodCodeIn, '') = '')
             BEGIN
                 SET @pErrCode_In = 3;
                 SET @pErrMsg_In = 'Settle Period CodeIn not exists';
                 GOTO ERRHANDLE;
             END;

         ---------------------------------------------------------------------------
         -- check the month end process or not
         DECLARE @sIsEnable_ImportLIMOExp_AfterMthEnd CHAR(1) = 'N';
         SET @sIsEnable_ImportLIMOExp_AfterMthEnd = isnull(
                                                          (
                                                              SELECT wValue
                                                              FROM mSysTable
                                                              WHERE wItemCode = 'IS_ENABLE_IMPORTLIMOEXP_AFTERMTHEND'
                                                          ), 'N');
         IF
         (
             SELECT COUNT(*)
             FROM eSettleTran
             WHERE wSettleLineGrp = ''
                   AND wYearMth = isnull(@sYearMth, '')
         ) > 0
             BEGIN
                 IF(@sIsEnable_ImportLIMOExp_AfterMthEnd = 'N')
                     BEGIN
                         IF(@sActionType = 'U')
                             BEGIN
                                 IF
                                 (
                                     SELECT COUNT(*)
                                     FROM eExpTran
                                     WHERE RowID = @pRowID
                                           AND (wCompNo != @pCompNo
                                                OR wAgentCodeIn != @pAgentCodeIn
                                                OR wPeriodCodeIn != @sPeriodCodeIn
                                                OR wAmount != @pAmount)
                                 ) > 0
                                     BEGIN
                                         SET @pErrCode_In = 5;
                                         SET @pErrMsg_In = 'Month End already existed (cannot change any related grpFooter)';
                                         GOTO ERRHANDLE;
                                     END;
                             END;
                         ELSE
                             BEGIN
                                 SET @pErrCode_In = 4;
                                 SET @pErrMsg_In = 'Month End already existed (cannot add expense)';
                                 GOTO ERRHANDLE;
                             END;
                     END;
             END;
		
         ---------------------------------------------------------------------------
         --- Get Expense Type
         --- 7 機票, 8 私人飛機, 9 機場VIP通道, 10 遊艇, 12 演唱會, 13 水舞間, 14 高爾夫球場, 15 銀河電影院戲票, 18 短期活動門票, 22 流動登機服務, 23 房間消費
         SET @sExpTypeCode = 'CAR';
	    --(CASE
     --                             WHEN @pExpType = '1'
     --                             THEN 'HOTEL'
     --                             WHEN @pExpType = '3'
     --                             THEN 'CAR'
     --                             WHEN @pExpType = '4'
     --                             THEN 'DRINK'
     --                             WHEN @pExpType = '5'
     --                             THEN 'SHIP'
     --                             WHEN @pExpType = '6'
     --                             THEN 'HP'
     --                             WHEN @pExpType = '7'
     --                             THEN 'TICKET 2'
     --                             WHEN @pExpType = '8'
     --                             THEN 'TICKET 2'
     --                             WHEN @pExpType = '9'
     --                             THEN 'OTHER'
     --                             WHEN @pExpType = '10'
     --                             THEN 'OTHER'
     --                             WHEN @pExpType = '12'
     --                             THEN 'TICKET 2'
     --                             WHEN @pExpType = '13'
     --                             THEN 'TICKET 1'
     --                             WHEN @pExpType = '14'
     --                             THEN 'OTHER'
     --                             WHEN @pExpType = '15'
     --                             THEN 'TICKET 1'
     --                             WHEN @pExpType = '18'
     --                             THEN 'TICKET 2'
     --                             WHEN @pExpType = '22'
     --                             THEN 'OTHER'
     --                             WHEN @pExpType = '23'
     --                             THEN 'OTHER'
     --                             ELSE 'OTHER'
     --                         END);
         SET @sExpTargetCode = '';
	    --(CASE
     --                               WHEN @pExpType = '7'
     --                               THEN '1000000020'
     --                               WHEN @pExpType = '8'
     --                               THEN '1000000020'
     --                               WHEN @pExpType = '9'
     --                               THEN '1000000017'
     --                               WHEN @pExpType = '10'
     --                               THEN '1000000017'
     --                               WHEN @pExpType = '12'
     --                               THEN '1000000037'
     --                               WHEN @pExpType = '13'
     --                               THEN '1000000019'
     --                               WHEN @pExpType = '14'
     --                               THEN '1000000017'
     --                               WHEN @pExpType = '15'
     --                               THEN '1000000019'
     --                               WHEN @pExpType = '18'
     --                               THEN '1000000020'
     --                               WHEN @pExpType = '23'
     --                               THEN '1000000017'
     --                               ELSE ''
     --                           END);
         SET @sExpCode = '';
	    --(CASE
     --                         WHEN @pExpType = '7'
     --                         THEN '1000007993'
     --                         WHEN @pExpType = '8'
     --                         THEN '1000088653'
     --                         WHEN @pExpType = '9'
     --                         THEN '1000008228'
     --                         WHEN @pExpType = '10'
     --                         THEN '1000088673'
     --                         WHEN @pExpType = '12'
     --                         THEN '1000055923'
     --                         WHEN @pExpType = '13'
     --                         THEN '1000016996'
     --                         WHEN @pExpType = '14'
     --                         THEN '1000049095'
     --                         WHEN @pExpType = '15'
     --                         THEN '1000088655'
     --                         WHEN @pExpType = '18'
     --                         THEN '1000088870'
     --                         WHEN @pExpType = '23'
     --                         THEN '9000006562'
     --                         ELSE ''
     --                     END);		
         ---------------------------------------------------------------------------
         --- Get Currency
         SET @sCurrCode = @pCurrency;
         --(
         --    SELECT wCurrCode
         --    FROM mCompany
         --    WHERE wCompNo = @pCompNo
         --);
         SET @sFxRateHKD = NULL;
         SET @sFxRateRMB = NULL;

         ---------------------------------------------------------------------------
         SELECT @sXML =
         (
             SELECT RowID = CAST(@pRowID AS BIGINT),
                    wCompNo = @pCompNo,
                    wCageCodeIn = @sCageCodeIn,
                    wTranNo = @sTranNo,
                    wDate = @sDate,
                    wCurDateTime = dbo.fnUTC8Now(), --@pExpenseDateTime,
                    wShift = @sCompShift,
                    wAgentCodeIn = @pAgentCodeIn,
                    wCardCodeIn = '',
                    wCustName = @pCustName,
                    wShopName = '',
                    wExpTypeCode = @sExpTypeCode,
                    wExpTargetCode = @sExpTargetCode,
                    wExpCode = @sExpCode,
                    wExpSubCode1 = '',
                    wCurCode = @sCurrCode,
                    wRoomNo = '',
                    wRoomCfmCode = '',
                    wRoomBookDt = NULL,
                    wRoomCheckInDt = NULL,
                    wRoomDeptDt = NULL,
                    wNight = NULL,
                    wUnit = '1',
                    wPrice = @pAmount,
                    wRoomExpAmt = NULL,
                    wAmount = @pAmount,
                    wExpLocation = '',
                    wVoucherNo = @pVoucherNo,
                    wVoucherDt = @pExpenseDateTime,
                    wRemark = @pRemark,
                    wPeriodCodeIn = @sPeriodCodeIn,
                    wExpType = 'I',
                    wExpGroup = 'LIMO',
                    wDedcutType = '',
                    wPrtPage = 0,
                    wPrtRow = 0,
                    wTotSetAmt = 0,
                    wUpdBy = 1000001713,
                    wUpdDt = dbo.fnUTC8Now(),
                    wRefRid = 0,
                    wReferId = @pLIMORefSysId,
                    wExpSite = '',
                    wReferUpdBy = '',
                    wEliteCodeIn = '',
                    wSettleInstantTranNo = '',
                    wIsAdj = 'N',
                    wDeductType = '',
                    wForeignTranRefNo = '',
                    wFxRateHKD = @sFxRateHKD,
                    wFxRateRMB = @sFxRateRMB,
                    wExpDesc = @pExpDesc,
                    wExtUpdBy = @pExtUpdBy,
                    wAmountActual_CRM = @pAmountActual_LIMO,
                    wInvoiceDateTime_CRM = @pInvoiceDatetime,
                    wCardNo_CRM = @pCardNo,
                    wAuthorizer_CRM = '',
					wProductCategory = '',
					wProductDetail = '',
					wBookingRid = -1,
					wBookingActionRid = -1,
					wIsDepositExposed = 'N',
                    wBookingStatus = ''
             FOR XML RAW('Record'), ROOT('DataSet')
         );
         INSERT INTO @sReturn(RowID)
         EXEC [spa].[SetExpTran]
              @sXML,
              @sActionType,
              @pCompNo,
              @sNonceToken,
              @pErrCode_In OUTPUT,
              @pErrMsg_In OUTPUT;
         IF ISNULL(
                  (
                      SELECT COUNT(*)
                      FROM @sReturn
                  ), 0) > 0
             BEGIN
                 SELECT TOP 1 @pAcsId_In = RowID
                 FROM @sReturn;
                 UPDATE e
                   SET
                       e.wErrCode = @pErrCode_In,
                       e.wErrMsg = @pErrMsg_In
                 FROM @sReturn e;
             END;
         ELSE
             BEGIN
                 SET @pAcsId_In = 0;
                 SET @sErrMsg = CONVERT(NVARCHAR(MAX), @sLogXML);
                 SET @sErrMsg = CONVERT(NVARCHAR(MAX), ('pErrCode_In='+CAST(@pErrCode_In AS VARCHAR)+', pErrMsg_In='+@pErrMsg_In+', '+@sErrMsg));
                 -- Write Log
                 EXEC spa.WriteErrorLog
                      -1,
                      -1,
                      @sProcedureName,
                      @sErrMsg,
                      @sRtnCodeLog OUTPUT,
                      @sErrMessageLog OUTPUT;
             END;
         -- Return
         SELECT *
         FROM @sReturn;
         RETURN;
         ERRHANDLE:
         SET @pAcsId_In = 0;
         SET @sErrMsg = CONVERT(NVARCHAR(MAX), @sLogXML);
         SET @sErrMsg = CONVERT(NVARCHAR(MAX), ('pErrCode_In='+CAST(@pErrCode_In AS VARCHAR)+', pErrMsg_In='+@pErrMsg_In+', '+@sErrMsg));
         -- Write Log
         EXEC spa.WriteErrorLog
              -1,
              -1,
              @sProcedureName,
              @sErrMsg,
              @sRtnCodeLog OUTPUT,
              @sErrMessageLog OUTPUT;
         SELECT *
         FROM @sReturn;
     END;
GO
