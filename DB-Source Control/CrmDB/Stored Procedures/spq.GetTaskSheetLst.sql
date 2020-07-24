SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTaskSheetLst]
    @pDeptCd                VARCHAR(30) ,
    @pCounterRidXML         XML ,
    @pRelatedAgentCodeIn    VARCHAR(14) ,
    @pFromDate              DATETIME2(7) ,
    @pToDate                DATETIME2(7),
    @pTaskSheetStatusXML    XML ,
    @pSort                  VARCHAR(200) ,
    @pLangCd                VARCHAR(30) ,
    @pPageSize              INT ,
    @pPageNum               INT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @vCounterCount          INT ,
                @vTaskSheetStatusCount  INT;

        DECLARE @vFilter_ServiceCounter TABLE ( RowID BIGINT PRIMARY KEY );
        DECLARE @vFilter_TaskSheetStatus TABLE ( wStatus VARCHAR(30) PRIMARY KEY );

        INSERT INTO @vFilter_ServiceCounter( RowID )
        SELECT tmp.RowID FROM (
            SELECT RowID = T.tmp.value('@SelectionItem', 'BIGINT')
            FROM @pCounterRidXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        INSERT INTO @vFilter_TaskSheetStatus( wStatus )
        SELECT tmp.wStatus FROM (
            SELECT wStatus = T.tmp.value('@SelectionItem', 'VARCHAR(30)')
            FROM @pTaskSheetStatusXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wStatus IS NOT NULL AND tmp.wStatus <> '' GROUP BY tmp.wStatus;

        SET @vCounterCount = ( SELECT COUNT(1) FROM @vFilter_ServiceCounter ); 
        SET @vTaskSheetStatusCount = ( SELECT COUNT(1) FROM @vFilter_TaskSheetStatus );

        SET @pDeptCd                = NULLIF(@pDeptCd, '');
        SET @pRelatedAgentCodeIn    = NULLIF(@pRelatedAgentCodeIn, '');
        SET @pFromDate              = ISNULL(@pFromDate, '0001-01-01');
        SET @pToDate                = ISNULL(@pToDate, '9999-12-31');
        SET @pSort                  = ISNULL(NULLIF(@pSort, ''), '||');
        SET @pLangCd                = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pPageSize              = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 20);
        SET @pPageNum               = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

        ;WITH tResult AS ( 
            SELECT  ts.RowID ,
                    ts.wCompNo ,
                    ts.wCounterRid ,
                    wDepartment = ts.wDeptCd , -- Please do not remove this alias which is used for custom query
                    ts.wUsrRid ,
                    ts.wDate ,
                    ts.wTaskType ,
                    ts.wSubTaskType ,
                    ts.wIsInhouse ,
                    ts.wContent ,
                    ts.wRemark ,
                    ts.wRelateAgentCodeIn ,
                    ts.wRelatedType ,
                    ts.wRelatedRid ,
                    ts.wHasDoc ,
                    ts.wStatus ,
                    ts.wCrtDt ,
                    ts.wUpdDt ,
                    wTaskTypeTitle = tst.wTitle ,
                    wSubTaskTypeTitle = tstSub.wTitle ,
                    wUpdByCName = IIF(@pLangCd = 'en-GB', usr.wName, usr.wCName ),
                    wCreatedByCName = IIF(@pLangCd = 'en-GB', crusr.wName, crusr.wCName ) ,
                    ts.wTaskSheetStatus ,
                    wServiceCounterName = sc.wName ,
                    wRelatedRidByNo = CONVERT(VARCHAR(50), ''),
                    wReqAgentCode_Display = rAgent.wAgentCode_Display,
                    wStaff = mu.wUsrId,
                    wStaffName = mu.wCName ,
                    wAgentCodeIn = ts.wRelateAgentCodeIn
            FROM dbo.eTaskSheet ts WITH(NOLOCK)
            LEFT JOIN dbo.mServiceCounter sc WITH(NOLOCK) ON sc.RowID = ts.wCounterRid
            LEFT JOIN dbo.mTaskSheetType tst WITH(NOLOCK) ON ts.wTaskType = tst.wCode AND ts.wDeptCd = tst.wDepartmentCode
            LEFT JOIN dbo.mTaskSheetType tstSub WITH(NOLOCK) ON ts.wSubTaskType = tstSub.wCode AND tstSub.wParentCode = ts.wTaskType AND ts.wDeptCd = tst.wDepartmentCode AND ts.wDeptCd = tstSub.wDepartmentCode
            LEFT JOIN RollsMary.dbo.mAgent rAgent WITH(NOLOCK) ON rAgent.wAgentCodeIn = ts.wRelateAgentCodeIn
            LEFT JOIN RollsMary.dbo.mUsr usr WITH(NOLOCK) ON usr.RowID = ts.wUpdBy
            LEFT JOIN RollsMary.dbo.mUsr crusr WITH(NOLOCK) ON crusr.RowID = ts.wCrtBy
            LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID=ts.wUsrRid AND mu.wStatus = 'ACTIVE'
            LEFT JOIN @vFilter_ServiceCounter v ON v.RowID = ts.wCounterRid
            LEFT JOIN @vFilter_TaskSheetStatus vs ON vs.wStatus = ts.wTaskSheetStatus
            WHERE ( @pDeptCd IS NULL OR ts.wDeptCd = @pDeptCd )
                AND ( @vCounterCount = 0 OR v.RowID IS NOT NULL )
                AND ( @pRelatedAgentCodeIn IS NULL OR @pRelatedAgentCodeIn = ts.wRelateAgentCodeIn )
                AND ( @pFromDate <= ts.wDate AND @pToDate >= ts.wDate )
                AND ( @vTaskSheetStatusCount = 0 OR vs.wStatus IS NOT NULL )
        ),
        tCount AS ( 
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT  tResult.* ,
                wRecordCount
        INTO #vResult
        FROM    tResult ,
                tCount
        ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wDate END DESC ,
                CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCounterRid END DESC , 
                CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.RowID END DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS 
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);

        UPDATE #vResult SET wRelatedRidByNo = dbo.fnGetBookingRefNoByRelatedRid(wRelatedType, wRelatedRid);

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END;
GO
