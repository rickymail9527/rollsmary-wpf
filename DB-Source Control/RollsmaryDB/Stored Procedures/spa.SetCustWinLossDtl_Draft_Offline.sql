SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetCustWinLossDtl_Draft_Offline]
(
    /*
		版面: ipad 場面管理->客人管理
		備註: 20170929 客人list 新修改 

		exec   [spa].[SetCustWinLossDtl_Draft]  N'<DataSet><Record wCustWinLossTranRID="10000000020645" wWinLoss="123574.0000" wStatus="O"  wRemark="wIpadRemark_TEST" wUpdBy="1000000124" wUpdDt="2017-09-29T16:53:13.1850430"/></DataSet>','I',10,NULL,0,NULL,NULL

	*/

    @pXML XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pRtnRowID BIGINT = 0 OUTPUT,
    @pOfflineRIDMappingXML XML OUTPUT,
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'eCustWinLossDtl_Draft', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRecFollowByCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sCount INT,
            @sXMLStr NVARCHAR(MAX),
            @sOperationType VARCHAR(10),
            @sCustWinLossTranRID BIGINT,
            @sOldXMLStr XML;

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );

    DECLARE @sOrgCustWinLossTranLog AS TABLE
    (
        RowID BIGINT,
        wCustWinLossTranRID BIGINT,
        wStep INT,
        wStatus CHAR(1),
        wOperationType VARCHAR(400),
        wCustomerRid BIGINT,
        wAgentStaffName NVARCHAR(100),
        wAgentNickName NVARCHAR(80),
        wTableCodeIn VARCHAR(14),
        wSeatType VARCHAR(5),
        wSeatID INT,
        wOccupiedTable CHAR(1),
        wCapitalRemark NVARCHAR(1000),
        wLeaveRemark NVARCHAR(400),
        wCustRemark NVARCHAR(400),
        wLikeRemark NVARCHAR(400),
        wOperateType VARCHAR(5),
        wPlayType VARCHAR(10),
        wFollowBy BIGINT,
        wPendingFollowBy BIGINT,
        wTableFollowBy BIGINT,
        wWinLoss_IPad NUMERIC(18, 4),
        wStatus_IPad NCHAR(1),
        wEndTime_IPad DATETIME2,
        wRemark_IPad NVARCHAR(400),
        wCapitalRemark_IPad NVARCHAR(1000),
        wLeaveRemark_IPad NVARCHAR(200),
        wUpdBy BIGINT,
        wUpdDt DATETIME2
    );

    DECLARE @sNewCustWinLossTranLog AS TABLE
    (
        RowID BIGINT,
        wCustWinLossTranRID BIGINT,
        wStep INT,
        wStatus CHAR(1),
        wOperationType VARCHAR(400),
        wCustomerRid BIGINT,
        wAgentStaffName NVARCHAR(100),
        wAgentNickName NVARCHAR(80),
        wTableCodeIn VARCHAR(14),
        wSeatType VARCHAR(5),
        wSeatID INT,
        wOccupiedTable CHAR(1),
        wCapitalRemark NVARCHAR(1000),
        wLeaveRemark NVARCHAR(400),
        wCustRemark NVARCHAR(400),
        wLikeRemark NVARCHAR(400),
        wOperateType VARCHAR(5),
        wPlayType VARCHAR(10),
        wFollowBy BIGINT,
        wPendingFollowBy BIGINT,
        wTableFollowBy BIGINT,
        wWinLoss_IPad NUMERIC(18, 4),
        wStatus_IPad NCHAR(1),
        wEndTime_IPad DATETIME2,
        wRemark_IPad NVARCHAR(400),
        wCapitalRemark_IPad NVARCHAR(1000),
        wLeaveRemark_IPad NVARCHAR(200),
        wUpdBy BIGINT,
        wUpdDt DATETIME2
    );

    CREATE TABLE #sDataSet_OfflineRIDMapping
    (
        RowID BIGINT,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
        wTableName VARCHAR(50),
        wOfflineRID BIGINT,
        wMappingStr VARCHAR(50),
        wOnlineRID BIGINT,
        wIsDeleted CHAR(1)
    );

    --SELECT * FROM @sReturnRowID
    --RETURN

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eCustWinLossDtl_Draft
    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
           *
    INTO #sDataSet_CustWinLossDtl_Draft
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wCustWinLossTranRID BIGINT,
            wWinLoss NUMERIC(18, 4),
            wStatus CHAR(1),
            wEndTime DATETIME2,
            wRemark NVARCHAR(800),
            wCapitalRemark_IPad NVARCHAR(2000),
            wLeaveRemark_IPad NVARCHAR(200),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            wTableAmt_IPad NUMERIC(18, 4)
        );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SELECT @sCustWinLossTranRID = wCustWinLossTranRID
        FROM #sDataSet_CustWinLossDtl_Draft;

        IF @pActionType = 'I'
        BEGIN

            IF
            (
                SELECT COUNT(0)
                FROM dbo.eCustWinLossDtl_Draft
                WHERE wCustWinLossTranRID IN
                      (
                          SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossDtl_Draft
                      )
            ) > 0
            BEGIN
                DELETE dbo.eCustWinLossDtl_Draft
                WHERE wCustWinLossTranRID IN
                      (
                          SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossDtl_Draft
                      );
            END;

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_CustWinLossDtl_Draft;
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                EXEC spa.GetRowID_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                UPDATE #sDataSet_CustWinLossDtl_Draft
                SET RowID = @sRowID
                WHERE wRowNum = @sRuningIndex;
                SET @sRuningIndex = @sRuningIndex + 1;
            END;

            INSERT INTO dbo.eCustWinLossDtl_Draft
            (
                RowID,
                wCustWinLossTranRID,
                wWinLoss,
                wStatus,
                wEndTime,
                wRemark,
                wCapitalRemark_IPad,
                wLeaveRemark_IPad,
                wUpdBy,
                wUpdDt,
                wTableAmt_IPad
            )
            SELECT RowID,
                   wCustWinLossTranRID,
                   ISNULL(wWinLoss, 0),
                   ISNULL(wStatus, 'O'),
                   wEndTime,
                   ISNULL(wRemark, ''),
                   ISNULL(wCapitalRemark_IPad, ''),
                   ISNULL(wLeaveRemark_IPad, ''),
                   wUpdBy,
                   wUpdDt,
                   ISNULL(wTableAmt_IPad, 0)
            FROM #sDataSet_CustWinLossDtl_Draft;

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
            SELECT 0,
                   0,
				   0,
                   'eCustWinLossDtl_Draft',
                   RowID,
                   '', --Append eCustWinLossTran GUID outside
                   0,
                   'Y'
            FROM #sDataSet_CustWinLossDtl_Draft;
			--End Offline Tran Dtl Row Mapping
        END;
        ELSE IF @pActionType = 'U'
        BEGIN
            IF
            (
                SELECT COUNT(0)
                FROM eCustWinLossDtl_Draft
                WHERE wCustWinLossTranRID IN
                      (
                          SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossDtl_Draft
                      )
            ) > 0
            BEGIN
                UPDATE cwr
                SET wCustWinLossTranRID = dcwdd.wCustWinLossTranRID,
                    wWinLoss = ISNULL(dcwdd.wWinLoss, ISNULL(cwr.wWinLoss, 0)),
                    wStatus = ISNULL(dcwdd.wStatus, 'O'),
                    wEndTime = dcwdd.wEndTime,
                    wRemark = ISNULL(dcwdd.wRemark, ''),
                    wCapitalRemark_IPad = ISNULL(dcwdd.wCapitalRemark_IPad, ISNULL(cwr.wCapitalRemark_IPad, '')),
                    wLeaveRemark_IPad = ISNULL(dcwdd.wLeaveRemark_IPad, ISNULL(cwr.wLeaveRemark_IPad, '')),
                    wUpdBy = dcwdd.wUpdBy,
                    wUpdDt = dcwdd.wUpdDt,
                    wTableAmt_IPad = ISNULL(dcwdd.wTableAmt_IPad, cwr.wTableAmt_IPad)
                FROM dbo.eCustWinLossDtl_Draft cwr
                    INNER JOIN #sDataSet_CustWinLossDtl_Draft AS dcwdd
                        ON cwr.wCustWinLossTranRID = dcwdd.wCustWinLossTranRID;
            END;
            ELSE
            BEGIN
                SELECT @sRecCount = COUNT(*)
                FROM #sDataSet_CustWinLossDtl_Draft;
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spa.GetRowID_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                    UPDATE #sDataSet_CustWinLossDtl_Draft
                    SET RowID = @sRowID
                    WHERE wRowNum = @sRuningIndex;
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                INSERT INTO dbo.eCustWinLossDtl_Draft
                (
                    RowID,
                    wCustWinLossTranRID,
                    wWinLoss,
                    wStatus,
                    wEndTime,
                    wRemark,
                    wCapitalRemark_IPad,
                    wLeaveRemark_IPad,
                    wUpdBy,
                    wUpdDt,
                    wTableAmt_IPad
                )
                SELECT RowID,
                       wCustWinLossTranRID,
                       ISNULL(wWinLoss, 0),
                       ISNULL(wStatus, 'O'),
                       wEndTime,
                       ISNULL(wRemark, ''),
                       ISNULL(wCapitalRemark_IPad, ''),
                       ISNULL(wLeaveRemark_IPad, ''),
                       wUpdBy,
                       wUpdDt,
                       ISNULL(wTableAmt_IPad, 0)
                FROM #sDataSet_CustWinLossDtl_Draft;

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
                SELECT 0,
                       0,
					   0,
                       'eCustWinLossDtl_Draft',
                       RowID,
                       '', -- Append eCustWinLossTran Guid outside
                       0,
                       'Y'
                FROM #sDataSet_CustWinLossDtl_Draft;
				--End Offline Tran Dtl Row Mapping
            END;
        END;
        ELSE IF @pActionType = 'D'
        BEGIN

            --Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
            --SET @pErrCode = 1;
            --RAISERROR ('Deleted operation is not allowed', 16, 1);

            DELETE dbo.eCustWinLossDtl_Draft
            WHERE wCustWinLossTranRID IN
                  (
                      SELECT wCustWinLossTranRID FROM #sDataSet_CustWinLossDtl_Draft
                  );
        END;

        --output RowID
        SELECT TOP 1
               @pRtnRowID = RowID
        FROM #sDataSet_CustWinLossDtl_Draft;

        IF @pActionType = 'I'
        BEGIN
            SET @pOfflineRIDMappingXML =
            (
                SELECT sdsorm.RowID,
                       sdsorm.wHeadTranDtlRID,
                       sdsorm.wTailTranDtlRID,
                       sdsorm.wTableName,
                       sdsorm.wOfflineRID,
                       sdsorm.wMappingStr,
                       sdsorm.wOnlineRID,
                       sdsorm.wIsDeleted
                FROM #sDataSet_OfflineRIDMapping sdsorm
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    -- Return RowID affected
    --SELECT
    --       RowID = RowID
    --   FROM
    --      #sDataSet_CustWinLossDtl_Draft 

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

    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
        DROP TABLE #sDataSet_OfflineRIDMapping;
END;




GO
