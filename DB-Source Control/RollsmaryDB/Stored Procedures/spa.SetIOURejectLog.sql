SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetIOURejectLog]
(
    @pXML XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT,
    @pRowID BIGINT OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'eIOURejectLog',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_SetIOURejectLog
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCurDateTime DATETIME2,
            wCompNo INT,
            wType VARCHAR(20),
            wReason NVARCHAR(200),
            wAppByType VARCHAR(10),
            wApprovedBy NVARCHAR(100),
            wRole NCHAR(10),
            wAgentCodeIn NVARCHAR(14),
            wAgentCodeIn_Auth NVARCHAR(14),
            wCustCName NVARCHAR(30),
            wCustomer BIGINT,
            wTelbCustomerID VARCHAR(30),
            wCurrCode VARCHAR(3),
            wAmount NUMERIC,
            wRemark NVARCHAR(1000),
            wShowCreditInfo CHAR(1),
            wShowUpLvlCreditInfo CHAR(1),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            wDate DATETIME2,
            wShift CHAR(1),
            wOriginalMsg NVARCHAR(MAX),
            wModifiedMsg NVARCHAR(MAX),
            RecordState VARCHAR(1)
        );

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;


        DECLARE @sXMLStr NVARCHAR(MAX),
                @sCustomerRID BIGINT;

        SET @sXMLStr = N'';
        IF
        (
            SELECT COUNT(*) FROM #sDataSet_SetIOURejectLog WHERE wRole = 'CUSTOMER' AND wCustomer = 0
        ) > 0
        BEGIN
            SELECT @sXMLStr =
            (
                SELECT 0 AS RowID,
                       wCompNo,
            (
                SELECT TOP 1 wCageCodeIn FROM mCage mc WHERE mc.wCompNo = ds.wCompNo
            )          AS wCageCodeIn,
                       wAgentCodeIn AS wAgentCodeIn,
                       wCustCName,
                       --,wCustEName
                       --,wNickName
                       --,wFeatureRemark
                       --,wLikeRemark
                       --,wAddress
                       --,wOccupation
                       --,wPost
                       --,wSex
                       --,wBirthDate
                       --,wBirthNationality
                       --,wIDType
                       --,wIDNationality
                       'A' AS wStatus,
                       'IOU' AS wType,
                       wUpdBy,
                       wUpdDt,
                       '' AS wIDNo,
                       --,wEliteCodeIn
                       NULL AS wGroup,
                       --,wImportRid
                       'N' AS wIsTelbet
                --,wTelbCustomerID
                --,wTelbPw
                --,wTelbSMS
                --,wTelbCreditType
                --,wTelbCredit
                --,wTelbExpireDate
                --,wTelbCurrCode
                --,wTelbWrittenLang
                FROM #sDataSet_SetIOURejectLog ds
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF (ISNULL(@sXMLStr, '') != '')
            BEGIN
                EXEC [spa].[SetCustomer] @sXMLStr,
                                         'I',
                                         @pMainCompNo,
                                         @pNonceToken,
                                         'N',
                                         @sCustomerRID OUTPUT,
                                         @pErrCode OUTPUT,
                                         @pErrMsg OUTPUT;

                UPDATE ds
                SET wCustomer = @sCustomerRID
                FROM #sDataSet_SetIOURejectLog ds;
				PRINT 1
            END;

            IF @pErrCode > 0
            BEGIN
                RAISERROR('UPDATE CUSTOMER TRAN ERROR', 16, 1);
            END;

        END;


        IF @pActionType = 'I'
        BEGIN
            INSERT INTO [dbo].[eIOURejectLog]
            (
                wCurDateTime,
                wCompNo,
                wType,
                wReason,
                wAppByType,
                wApprovedBy,
                wRole,
                wAgentCodeIn,
                wAgentCodeIn_Auth,
                wCustomer,
                wTelbCustomerID,
                wCurrCode,
                wAmount,
                wRemark,
                wShowCreditInfo,
                wShowUpLvlCreditInfo,
                wUpdBy,
                wUpdDt,
                wDate,
                wShift,
                wOriginalMsg,
                wModifiedMsg
            )
            SELECT wCurDateTime,
                   wCompNo,
                   wType,
                   wReason,
                   wAppByType,
                   wApprovedBy,
                   wRole,
                   wAgentCodeIn,
                   wAgentCodeIn_Auth,
                   wCustomer,
                   wTelbCustomerID,
                   wCurrCode,
                   wAmount,
                   wRemark,
                   wShowCreditInfo,
                   wShowUpLvlCreditInfo,
                   wUpdBy,
                   wUpdDt,
                   wDate,
                   wShift,
                   wOriginalMsg,
                   wModifiedMsg
            FROM #sDataSet_SetIOURejectLog;

            UPDATE #sDataSet_SetIOURejectLog
            SET RowID =
                (
                    SELECT MAX(RowID) FROM [dbo].[eIOURejectLog]
                );
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            UPDATE iourl_t
            SET wCurDateTime = tmp.wCurDateTime,
                wCompNo = tmp.wCompNo,
                wType = tmp.wType,
                wReason = tmp.wReason,
                wAppByType = tmp.wAppByType,
                wApprovedBy = tmp.wApprovedBy,
                wRole = tmp.wRole,
                wAgentCodeIn = tmp.wAgentCodeIn,
                wAgentCodeIn_Auth = tmp.wAgentCodeIn_Auth,
                wCustomer = tmp.wCustomer,
                wTelbCustomerID = tmp.wTelbCustomerID,
                wCurrCode = tmp.wCurrCode,
                wAmount = tmp.wAmount,
                wRemark = tmp.wRemark,
                wShowCreditInfo = tmp.wShowCreditInfo,
                wShowUpLvlCreditInfo = tmp.wShowUpLvlCreditInfo,
                wUpdBy = tmp.wUpdBy,
                wUpdDt = tmp.wUpdDt,
                wDate = tmp.wDate,
                wShift = tmp.wShift,
                wOriginalMsg = tmp.wOriginalMsg,
                wModifiedMsg = tmp.wModifiedMsg
            FROM [dbo].[eIOURejectLog] iourl_t
                INNER JOIN #sDataSet_SetIOURejectLog tmp
                    ON iourl_t.RowID = tmp.RowID;
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        SELECT @pRowID = RowID
        FROM #sDataSet_SetIOURejectLog;

        SELECT TOP 1
               RowID
        FROM #sDataSet_SetIOURejectLog;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;

        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetIOURejectLog') IS NOT NULL
        DROP TABLE #sDataSet_SetIOURejectLog;
END;
GO
