SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetUsrSMSTel]
(
    @pXML        XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT,
    @pRtnTable   CHAR(1) = 'Y'
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'UsrSMSTel', -- For RowID
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sRuningIndex INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );

    --DBML

    --SELECT RowID FROM @sReturnRowID
    --RETURN;


    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    BEGIN TRY

        --  Set_SetUsrSMSTel
        SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,
               *
        INTO #sDataSet_SetUsrSMSTel
        FROM
            OPENXML(@sDocHandle, 'DataSet/Record', 1)
            WITH
            (
                RowID BIGINT,
                AgentCodeIn VARCHAR(14),
                CustomerRid VARCHAR(14),
                FlowType VARCHAR(10),
                UserLineGrp NVARCHAR(10),
                DialCode VARCHAR(5),
                Tel VARCHAR(20),
                SMSGrp VARCHAR(50),
                Seq INT,
                ManageLvlAgentCodeIn VARCHAR(14),
                CountryCode CHAR(3),
                SunBinding CHAR(1),
				Lang VARCHAR(10),
				RefTable VARCHAR(50),
				RefRID BIGINT,
				RecipientType INT,
                RecordState VARCHAR(1),
				IsHoldable CHAR(1)
            );



        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetUsrSMSTel))
        BEGIN

            IF
            (
                SELECT RecordState FROM #sDataSet_SetUsrSMSTel WHERE wRowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo,
                                  @sThisTableName,
                                  @sRowID OUTPUT

                --2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
                ;
                WITH cteCountryTop AS
                (
                    SELECT mc.wDialCode,
                           MIN(mc.RowID) AS RowID
                    FROM RollsMary.dbo.mCountry AS mc
                    GROUP BY mc.wDialCode
                ),
                     cteCountry AS
                (
                    SELECT mc.wDialCode,
                           mc.wCountryCode
                    FROM cteCountryTop AS ct
                    INNER JOIN RollsMary.dbo.mCountry AS mc
                        ON mc.RowID = ct.RowID
                )
                INSERT INTO dbo.UsrSMSTel
                (
                    RowID,
                    AgentCodeIn,
                    CustomerRID,
                    FlowType,
                    UserLineGrp,
                    DialCode,
                    Tel,
                    SMSGrp,
					Seq,
                    ManageLvlAgentCodeIn,                    
                    CountryCode,
                    SunBinding,
                    Lang,
                    RefTable,
                    RefRID,
                    RecipientType,
					IsHoldable
                )
                SELECT @sRowID,
                       dss.AgentCodeIn,
                       dss.CustomerRid,
                       dss.FlowType,
                       dss.UserLineGrp,
                       dss.DialCode,
                       dss.Tel,
                       (CASE WHEN ISNULL(dss.RefRID,0) <> 0 THEN '' ELSE dss.SMSGrp END),
                       ISNULL(dss.Seq, 0),
                       dss.ManageLvlAgentCodeIn,
                       IIF(ISNULL(dss.CountryCode, '') = '', c.wCountryCode, dss.CountryCode),
                       'N',--dss.wSunBinding
					   dss.Lang,
					   (CASE WHEN ISNULL(dss.RefRID,0) <> 0 THEN IIF(ISNULL(dss.RefTable, '') = '', 'mTeam', dss.RefTable) ELSE NULL END),--dss.RefTable,
					   dss.RefRID,
					   dss.RecipientType,
					   dss.IsHoldable
                FROM #sDataSet_SetUsrSMSTel AS dss
                LEFT JOIN RollsMary.dbo.mAgent AS ma
                    ON ma.wAgentCodeIn = dss.AgentCodeIn
                LEFT JOIN cteCountry AS c
                    ON c.wDialCode = dss.DialCode
                WHERE dss.wRowNum = @sLoopStart
                      AND ISNULL(ma.wAuthIdentity, '') <> 'MDBOSS';

            END;
            ELSE IF
            (
                SELECT RecordState FROM #sDataSet_SetUsrSMSTel WHERE wRowNum = @sLoopStart
            ) = 'U'
            BEGIN

                --2017-12-13 #41019, OP#14874 Bug 戶口電話區號更改, 如果没有wCountryCode的话，用top 1
                ;WITH cteCountryTop AS
                 (
                     SELECT mc.wDialCode,
                            MIN(mc.RowID) AS RowID
                     FROM RollsMary.dbo.mCountry AS mc
                     GROUP BY mc.wDialCode
                 ),
                      cteCountry AS
                 (
                     SELECT mc.wDialCode,
                            mc.wCountryCode
                     FROM cteCountryTop AS ct
                     INNER JOIN RollsMary.dbo.mCountry AS mc
                         ON mc.RowID = ct.RowID
                 )
                UPDATE ct
                SET ct.AgentCodeIn = tmp.AgentCodeIn,
                    ct.CustomerRid = tmp.CustomerRid,
                    ct.FlowType = tmp.FlowType,
                    ct.UserLineGrp = tmp.UserLineGrp,
                    ct.DialCode = tmp.DialCode,
                    ct.Tel = tmp.Tel,
                    ct.SMSGrp = tmp.SMSGrp,
                    ct.Seq = ISNULL(tmp.Seq, ct.Seq),
                    ct.ManageLvlAgentCodeIn = tmp.ManageLvlAgentCodeIn,
                    ct.CountryCode = IIF(ISNULL(tmp.CountryCode, '') = '', c.wCountryCode, tmp.CountryCode),
					ct.Lang = tmp.Lang,
					ct.RefTable = tmp.RefTable,
					ct.RefRID = tmp.RefRID,
					ct.RecipientType = tmp.RecipientType,
					ct.IsHoldable =tmp.IsHoldable
                --wSunBinding =  ISNULL(tmp.wSunBinding, ct.wSunBinding)
                FROM dbo.UsrSMSTel AS ct
                INNER JOIN #sDataSet_SetUsrSMSTel AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID
                LEFT JOIN cteCountry AS c
                    ON c.wDialCode = tmp.DialCode;


            END;
            ELSE IF
            (
                SELECT RecordState FROM #sDataSet_SetUsrSMSTel WHERE wRowNum = @sLoopStart
            ) = 'D'
            BEGIN

                --Delete mean update wExpireDate to now

                DELETE ct
                FROM dbo.UsrSMSTel AS ct
                INNER JOIN #sDataSet_SetUsrSMSTel AS tmp
                    ON tmp.wRowNum = @sLoopStart
                       AND ct.RowID = tmp.RowID;

            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;


        -- Return RowID affected
        IF (@pRtnTable = 'Y')
        BEGIN
            SELECT RowID AS RowID
            FROM #sDataSet_SetUsrSMSTel;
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

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        PRINT @sErrorNum;
        PRINT @sCatchErrorMessage;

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
                               'DB',
                               'ERROR',
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;





GO
