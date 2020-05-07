SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [apiSet].[SUNCRM_SetDeptRoomResponse]
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        ------------------------------dbml-------------------------------
        --DECLARE @vResult TABLE (
        --    wDeptRespRoomRid BIGINT,
        --    wRequestNo       VARCHAR(30),
        --    wCRM_Dept        VARCHAR(50),
        --    wUsrId           VARCHAR(30),
        --    wUsrName         NVARCHAR(50)
        --);

        --SELECT * FROM @vResult;
        ----------------------------END dbml-----------------------------

        DECLARE @pDeptRespRoomRid   BIGINT,
                @pDeptStatus        VARCHAR(10),
                @pRemark            NVARCHAR(MAX),
                @pUpdBy             BIGINT,
                @sOldDeptStatus     VARCHAR(10),
                @sNewDeptStatus     VARCHAR(20),
                @sNewIsApproved     CHAR(1),
                @sNewRepStatus      VARCHAR(10),
                @sNow               DATETIME2(7) = GETDATE();

        IF @pXML IS NOT NULL
        BEGIN
            SET @pDeptRespRoomRid = @pXML.value('(Record/@wDeptRespRoomRid)[1]', 'BIGINT');
            SET @pDeptStatus      = @pXML.value('(Record/@wDeptStatus)[1]',      'VARCHAR(10)');
            SET @pRemark          = @pXML.value('(Record/@wRemark)[1]',          'NVARCHAR(MAX)');
            SET @pUpdBy           = @pXML.value('(Record/@wUpdBy)[1]',           'BIGINT');
        END;

        SET @pDeptRespRoomRid = IIF(@pDeptRespRoomRid <= 0, NULL, @pDeptRespRoomRid);
        SET @pDeptStatus = NULLIF(@pDeptStatus, '');
        SET @pRemark = NULLIF(@pRemark, '');
        SET @pUpdBy = IIF(@pUpdBy <= 0, NULL, @pUpdBy);

        SET @pErrCode = 50001;
        SET @pErrMsg = NULL;

        IF @pErrMsg IS NULL AND @pDeptRespRoomRid IS NULL
            SET @pErrMsg = N'無效參數（responeRid）';

        IF @pErrMsg IS NULL AND (@pDeptStatus IS NULL OR @pDeptStatus NOT IN ('RU', 'RC', 'CL2'))
            SET @pErrMsg = N'無效參數（deptStatus）';
        
        IF @pErrMsg IS NULL AND @pUpdBy IS NULL
            SET @pErrMsg = N'無效參數（updUsrId）';

        IF @pErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM CRM.dbo.eDeptRespRoom WHERE RowID = @pDeptRespRoomRid AND wStatus = 'A')
            SET @pErrMsg = N'需求不存在';

        IF @pErrMsg IS NULL
        BEGIN
            SET @pDeptStatus = CASE @pDeptStatus WHEN 'RU' THEN 'U' WHEN 'RC' THEN 'C' WHEN 'CL2' THEN 'CL' ELSE @pDeptStatus END;

            SET @pErrCode = 70001;

            SET @sOldDeptStatus = (SELECT TOP(1) wDeptStatus FROM CRM.dbo.eDeptRespRoom WHERE RowID = @pDeptRespRoomRid AND wStatus = 'A');

            IF @pErrMsg IS NULL AND @sOldDeptStatus IN ('CL', 'CL2', 'CL3')
                SET @pErrMsg = IIF(@pDeptStatus = 'CL', N'需求已取消，不允許重複取消', N'需求已取消');

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'CS_RJ'
                SET @pErrMsg = N'需求已拒絕';

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'CS_RA'
                SET @pErrMsg = N'需求已直批';

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'CS_UQ'
                SET @pErrMsg = N'需求不達標';

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'CS_MM'
                SET @pErrMsg = N'需求輸入出錯';

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'RC'
                SET @pErrMsg = N'需求已確認'

            IF @pErrMsg IS NULL AND @sOldDeptStatus = 'CB'
                SET @pErrMsg = N'不能更改客人自訂需求'

            IF @pErrMsg IS NULL AND @sOldDeptStatus NOT IN ('CS_RU', 'CS_RC')
                SET @pErrMsg = N'CS未確認';
        END;
        
        IF @pErrMsg IS NULL
        BEGIN
            -- 需求未確認 --> 取消
            IF @sOldDeptStatus = 'RA' AND @pDeptStatus = 'CL'
                SET @sNewDeptStatus = 'CL'

            -- CS確認 --> 取消2
            IF @sOldDeptStatus IN ('CS_RU', 'CS_RC') AND @pDeptStatus = 'CL'
                SET @sNewDeptStatus = 'CL2'

            -- 需求確認 --> 取消3
            IF @sOldDeptStatus IN ('CB', 'CS_RA', 'RC') AND @pDeptStatus = 'CL'
                SET @sNewDeptStatus = 'CL3'

            -- CS確認 --> 需求更正
            IF @sOldDeptStatus IN ('CS_RU', 'CS_RC') AND @pDeptStatus = 'U'
                SET @sNewDeptStatus = 'RU'

            -- CS確認 --> 需求更正
            IF @sOldDeptStatus IN ('CS_RU', 'CS_RC') AND @pDeptStatus = 'C'
                SET @sNewDeptStatus = 'RC'

            IF @pErrMsg IS NULL AND @sNewDeptStatus IS NULL
                SET @pErrMsg = N'未知錯誤(' + @sOldDeptStatus + ',' + @pDeptStatus +')'
                
            IF @pErrMsg IS NULL
            BEGIN
                SET @pErrCode = 0;

                SET @sNewIsApproved = IIF(@sNewDeptStatus = 'RC', 'Y', 'N');
                SET @sNewRepStatus = IIF(@sNewDeptStatus IN ('CL', 'CL2', 'CL3'), 'CL', 'P');

                DECLARE @vXML XML;
                SET @vXML = (SELECT RowID,
                                    wHotelRid,
                                    wRoomRid,
                                    wBigBedQty,
                                    wTwinBedQty,
                                    wSuiteRoom1Qty,
                                    wDayOfStay,
                                    wStartDate,
                                    wEndDate,
                                    wStatus,
                                    wRepStatus = @sNewRepStatus,
                                    wRemark,
                                    wCrtDt,
                                    wCrtBy,
                                    wUpdDt = @sNow,
                                    wUpdBy = @pUpdBy,
                                    wDeptReqRoomRid,
                                    wIsApproved = @sNewIsApproved,
                                    wTotalAmount,
                                    wDeptStatus = @sNewDeptStatus,
                                    wBookingRid,
                                    wCancelReason = ISNULL(@pRemark, wCancelReason), -- 取消原因
                                    wSuiteRoom2Qty,
                                    wSuiteRoom3Qty,
                                    wGUID
                            FROM CRM.dbo.eDeptRespRoom
                            WHERE RowID = @pDeptRespRoomRid
                            FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC CRM.spa.SetDeptResponseRoom @pXML          = @vXML,
                                                 @pActionType   = 'U',
                                                 @pMainCompNo   = NULL,
                                                 @pReturnResult = 'N',
                                                 @pTestMode     = 0,
                                                 @pErrCode      = @pErrCode OUTPUT,
                                                 @pErrMsg       = @pErrMsg OUTPUT;
            END;
        END;

        -- Return Result To Send IM Message
        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            SELECT wDeptRespRoomRid = drr.RowID,
                   wRequestNo = dr.wRequestNo,
                   wCRM_Dept = ISNULL(NULLIF(dept.wDeptCode_CRM, ''), dept.wCode),
                   wUsrId = mu.wUsrId,
                   wUsrName = ISNULL(NULLIF(mu.wCName, ''), mu.wName)
            FROM CRM.dbo.eDeptRespRoom drr
            INNER JOIN CRM.dbo.eDeptReqRoom dr ON dr.RowID = drr.wDeptReqRoomRid
            INNER JOIN dbo.mUsr mu ON mu.RowID = drr.wUpdBy
            INNER JOIN dbo.mDepartment dept ON dept.wCode = mu.wDept
            WHERE drr.RowID = @pDeptRespRoomRid AND drr.wStatus = 'A'
                AND wUserLineGrp = '' AND wIsRealDept = 'Y';
        END;
    END;
GO
