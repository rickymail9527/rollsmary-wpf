SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNCRM_SetGift]
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        -------------------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(RowID BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------------

        DECLARE @sThisTableName  VARCHAR(50) = 'eGift' ,
                @sBeginTranCount INT = 0,
                @sRecCount       INT = 0 ,
                @sRuningIndex    INT = 1 ,
                @sRowID          BIGINT = 0 ,
                @sMainCompNo     INT,
                @sNow            DATETIME2(7) = GETDATE();
                
        SET @pErrCode = 0;
        SET @pErrMsg = NULL;

        DECLARE @vGift_DataSet TABLE(
            RowNum                  BIGINT,
            RowID                   BIGINT,         -- 
            wRefBookingRid          BIGINT DEFAULT(0),          -- default 0
            wRefTableName           VARCHAR(50) DEFAULT(''),    -- default empty
            wRefTableRid            BIGINT DEFAULT(0),          -- default 0
            wOriActionType          VARCHAR(50) DEFAULT(''),    -- default empty
            wReqCounterRid          BIGINT DEFAULT(0),          -- default 0
            wCompNo                 INT DEFAULT(0),             -- 由wDebitCounterRid Select
            wCageCodeIn             VARCHAR(14) DEFAULT(''),    -- 由wCompNo Select
            wReqDeptCd              VARCHAR(30),    -- 跟進部門
            wReqStaffRid            BIGINT,         -- 跟進員工
            wReqAgentCodeIn         VARCHAR(14),    -- 送禮戶口
            wDate                   DATE,           -- 送禮日期
            wRecipient              NVARCHAR(50),   -- 接收人
            wRecipientAgentCodeIn   VARCHAR(14) DEFAULT(''),    -- default empty
            wCurrCode               VARCHAR(6),     -- 貨幣
            wAmount                 NUMERIC(18, 4), -- 價值
            wType                   VARCHAR(30),    -- 類型
            wSubType                VARCHAR(30),    -- 副類型
            wIsReceived             CHAR(1),        -- 已接收
            wRemark                 NVARCHAR(500),  -- 備註
            wEventCodeRid           BIGINT,         -- 活動代碼
            wReasonCd               VARCHAR(30),    -- 送禮原因
            wDebitCounterRid        BIGINT,         -- 扣數櫃檯
            wCost                   NUMERIC(18, 4), -- 成本
            wStatus                 CHAR(1),        -- 狀態
            wCrtDt                  DATETIME2(7),   -- 創建時間
            wCrtBy                  BIGINT,         -- 創建人
            wUpdDt                  DATETIME2(7),   -- 修改時間
            wUpdBy                  BIGINT,          -- 修改人
            wRecordState            CHAR(1)
        );

        IF @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vGift_DataSet(
                RowNum,
                RowID,
                wReqDeptCd,
                wReqStaffRid,
                wReqAgentCodeIn,
                wDate,
                wRecipient,
                wCurrCode,
                wAmount,
                wType,
                wSubType,
                wIsReceived,
                wRemark,
                wEventCodeRid,
                wReasonCd,
                wDebitCounterRid,
                wCost,
                wStatus,
                wCrtDt,
                wCrtBy,
                wUpdDt,
                wUpdBy
            )
            SELECT
                RowNum           = ROW_NUMBER() OVER (ORDER BY T.tmp.value('(@wUpdDt)[1]','DATETIME2(7)')),
                RowID            = T.tmp.value('(@RowID)[1]'           ,'BIGINT'),
                wReqDeptCd       = T.tmp.value('(@wReqDeptCd)[1]'      ,'VARCHAR(30)'),
                wReqStaffRid     = T.tmp.value('(@wReqStaffRid)[1]'    ,'BIGINT'),
                wReqAgentCodeIn  = T.tmp.value('(@wReqAgentCodeIn)[1]' ,'VARCHAR(14)'),
                wDate            = T.tmp.value('(@wDate)[1]'           ,'DATE'),
                wRecipient       = T.tmp.value('(@wRecipient)[1]'      ,'NVARCHAR(50)'),
                wCurrCode        = T.tmp.value('(@wCurrCode)[1]'       ,'VARCHAR(6)'),
                wAmount          = T.tmp.value('(@wAmount)[1]'         ,'NUMERIC(18, 4)'),
                wType            = T.tmp.value('(@wType)[1]'           ,'VARCHAR(30)'),
                wSubType         = T.tmp.value('(@wSubType)[1]'        ,'VARCHAR(30)'),
                wIsReceived      = T.tmp.value('(@wIsReceived)[1]'     ,'CHAR(1)'),
                wRemark          = T.tmp.value('(@wRemark)[1]'         ,'NVARCHAR(500)'),
                wEventCodeRid    = T.tmp.value('(@wEventCodeRid)[1]'   ,'BIGINT'),
                wReasonCd        = T.tmp.value('(@wReasonCd)[1]'       ,'VARCHAR(30)'),
                wDebitCounterRid = T.tmp.value('(@wDebitCounterRid)[1]','BIGINT'),
                wCost            = T.tmp.value('(@wCost)[1]'           ,'NUMERIC(18, 4)'),
                wStatus          = T.tmp.value('(@wStatus)[1]'         ,'CHAR(1)'),
                wCrtDt           = T.tmp.value('(@wCrtDt)[1]'          ,'DATETIME2(7)'),
                wCrtBy           = T.tmp.value('(@wCrtBy)[1]'          ,'BIGINT'),
                wUpdDt           = T.tmp.value('(@wUpdDt)[1]'          ,'DATETIME2(7)'),
                wUpdBy           = T.tmp.value('(@wUpdBy)[1]'          ,'BIGINT')
            FROM @pXML.nodes('/Record') T(tmp);
        END;
        
        -- 如果"沒有"傳rowid = insert
        -- 如果"有"傳rowid = update
        -- 沒有delete
        UPDATE @vGift_DataSet SET wRecordState = IIF(RowID > 0, 'U', 'I');

        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            IF EXISTS (SELECT 1 FROM @vGift_DataSet)
            BEGIN
                IF @pErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGift_DataSet WHERE ISNULL(wUpdBy, 0) <= 0)
                    SET @pErrMsg = N'經手人不能為空';

                IF @pErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGift_DataSet WHERE ISNULL(wDebitCounterRid, 0) <= 0)
                    SET @pErrMsg = N'服務櫃台不能為空';

                IF @pErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGift_DataSet WHERE NULLIF(wReqAgentCodeIn, '') IS NULL)
                    SET @pErrMsg = N'扣數戶口不能為空';

                IF @pErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGift_DataSet WHERE wDate IS NULL)
                    SET @pErrMsg = N'送禮日期不能為空';

                IF @pErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vGift_DataSet WHERE NULLIF(wType, '') IS NULL)
                    SET @pErrMsg = N'類別不能為空';
            END;

            IF @pErrMsg IS NULL
            BEGIN
                UPDATE gift
                SET wCompNo = mc.wRollexCompNo
                FROM @vGift_DataSet gift
                INNER JOIN CRM.dbo.mServiceCounter mc ON mc.RowID = gift.wDebitCounterRid;

                WITH tCage AS (
                    SELECT mc.wCompNo , 
                           wCageCodeIn = MIN(mc.wCageCodeIn)
                    FROM RollsMary.dbo.mCage mc
                    INNER JOIN @vGift_DataSet gift ON gift.wCompNo = mc.wCompNo
                    WHERE mc.wStatus = 'A'
                    GROUP BY mc.wCompNo
                )

                UPDATE gift
                SET gift.wCageCodeIn = tc.wCageCodeIn
                FROM @vGift_DataSet gift
                INNER JOIN tCage tc ON tc.wCompNo = gift.wCompNo;
                
                IF EXISTS (SELECT 1 FROM @vGift_DataSet WHERE wRecordState = 'I')
                BEGIN
                    SET @sRuningIndex = 1;
                    SET @sRecCount = (SELECT COUNT(*) FROM @vGift_DataSet);

                    WHILE @sRuningIndex <= @sRecCount
                    BEGIN
                        IF EXISTS (SELECT 1 FROM @vGift_DataSet WHERE wRecordState = 'I' AND RowNum = @sRuningIndex)
                        BEGIN
                            EXEC CRM.spq.GetRowID @sMainCompNo, @sThisTableName, @sRowID OUTPUT;
                                
                            UPDATE  @vGift_DataSet
                            SET     RowID = @sRowID
                            WHERE   RowNum = @sRuningIndex;
                        END;

                        SET @sRuningIndex = @sRuningIndex + 1;
                    END;

                    INSERT INTO [CRM].[dbo].[eGift] (
                        RowID,
                        wRefBookingRid,
                        wRefTableName,
                        wRefTableRid,
                        wOriActionType,
                        wReqCounterRid,
                        wCompNo,
                        wCageCodeIn,
                        wReqDeptCd,
                        wReqStaffRid,
                        wReqAgentCodeIn,
                        wDate,
                        wRecipient,
                        wRecipientAgentCodeIn,
                        wCurrCode,
                        wAmount,
                        wType,
                        wSubType,
                        wIsReceived,
                        wRemark,
                        wEventCodeRid,
                        wReasonCd,
                        wDebitCounterRid,
                        wCost,
                        wStatus,
                        wCrtDt,
                        wCrtBy,
                        wUpdDt,
                        wUpdBy
                    )
                    SELECT  
                        RowID,
                        wRefBookingRid,
                        wRefTableName,
                        wRefTableRid,
                        wOriActionType,
                        wReqCounterRid,
                        wCompNo,
                        wCageCodeIn,
                        wReqDeptCd,
                        wReqStaffRid,
                        wReqAgentCodeIn,
                        wDate,
                        wRecipient,
                        wRecipientAgentCodeIn,
                        wCurrCode,
                        wAmount,
                        wType,
                        wSubType,
                        wIsReceived = IIF(wIsReceived = 'Y', 'Y', 'N'),
                        wRemark,
                        wEventCodeRid,
                        wReasonCd = ISNULL(wReasonCd, ''),
                        wDebitCounterRid,
                        wCost,
                        wStatus = 'A',
                        @sNow,
                        wUpdBy,
                        @sNow,
                        wUpdBy
                    FROM @vGift_DataSet
                    WHERE wRecordState = 'I';
                END;

                IF EXISTS (SELECT 1 FROM @vGift_DataSet WHERE wRecordState = 'U')
                BEGIN
                    UPDATE gift
                    SET wRefBookingRid = tmp.wRefBookingRid ,
                        wRefTableName = tmp.wRefTableName ,
                        wRefTableRid = tmp.wRefTableRid ,
                        wOriActionType = tmp.wOriActionType ,
                        wDebitCounterRid = tmp.wDebitCounterRid,
                        wReqCounterRid = tmp.wReqCounterRid ,
                        wCompNo = tmp.wCompNo ,
                        wCageCodeIn = tmp.wCageCodeIn ,
                        wReqDeptCd = tmp.wReqDeptCd ,
                        wReqStaffRid = tmp.wReqStaffRid ,
                        wReqAgentCodeIn = tmp.wReqAgentCodeIn ,
                        wDate = tmp.wDate ,
                        wRecipient = tmp.wRecipient ,
                        wCurrCode = tmp.wCurrCode ,
                        wAmount = tmp.wAmount ,
                        wType = tmp.wType ,
                        wSubType = tmp.wSubType ,
                        wReasonCd = ISNULL(tmp.wReasonCd, '') ,
                        wIsReceived = IIF(tmp.wIsReceived = 'Y', 'Y', 'N'),
                        wRemark = tmp.wRemark ,
                        wEventCodeRid = tmp.wEventCodeRid ,
                        wCost = tmp.wCost,
                        wStatus = IIF(tmp.wStatus = 'A', 'A', 'T') ,
                        wUpdDt = @sNow ,
                        wUpdBy = tmp.wUpdBy
                    FROM [CRM].[dbo].[eGift] gift
                    INNER JOIN @vGift_DataSet tmp ON gift.RowID = tmp.RowID
                    WHERE   tmp.wRecordState = 'U';
                END;

                --IF EXISTS (SELECT 1 FROM @vGift_DataSet WHERE wRecordState = 'D')
                --BEGIN
                --    UPDATE gift
                --    SET wStatus = 'T' ,
                --        wUpdDt = @sNow,
                --        wUpdBy = tmp.wUpdBy
                --    FROM [CRM].[dbo].[eGift] gift
                --    INNER JOIN @vGift_DataSet tmp ON gift.RowID = tmp.RowID
                --    WHERE tmp.wRecordState = 'D';
                --END;
            END;

            -- 【Calendar】-->【Mary】
            IF EXISTS (SELECT 1 FROM @vGift_DataSet WHERE ISNULL(RowID, 0) > 0) 
            BEGIN
                DECLARE c_Gift CURSOR FOR SELECT RowID FROM @vGift_DataSet WHERE ISNULL(RowID, 0) > 0;
                OPEN c_Gift;
                FETCH NEXT FROM c_Gift INTO @sRowID
                WHILE @@fetch_status = 0
                BEGIN
                    EXEC CRM.util.WriteMaryAgentActivitiesApiLog @pBookingRid = @sRowID, @pBookingType = 'eGift';

                    FETCH NEXT FROM c_Gift INTO @sRowID;
                END;
                CLOSE c_Gift;
                DEALLOCATE c_Gift;
            END;

            IF @pErrMsg IS NOT NULL 
                SET @pErrCode = 50001;

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            SELECT RowID FROM @vGift_DataSet;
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
                SET @pErrCode = 70001;
            END;

            IF NULLIF(@pErrMsg, '') IS NULL
                SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK;
            END;
	        
            EXEC CRM.spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

        END CATCH;
    END;
GO
