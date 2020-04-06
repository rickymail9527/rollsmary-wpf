SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spa].[SetDeptRoomSunPeopleIMMessage]
    @pXML XML
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------
        --DECLARE @vResult TABLE (wRequestNo VARCHAR(32), wUserId VARCHAR(16));

        --SELECT * FROM @vResult;
        -----------------------------------------------
        SELECT  wRequestNo      = ISNULL(T.tmp.value('@wRequestNo', 'VARCHAR(32)'), ''),
                wUserId         = ISNULL(T.tmp.value('@wUserId',    'VARCHAR(16)'), '')
        INTO #vIM_DataSet
        FROM @pXML.nodes('/DataSet/Record') T(tmp);

        SET @pXML = (
            SELECT  req.wRequestNo,
                    wDeptReqRoomRID = req.RowID,
                    wDeptRespRoomRID = 0,
                    ma.wAgentCode_Display,
                    wAgentCode_Name = ma.wCName,
                    wApplyStaff = mu.wADAccount,
                    wFollowStaff = '',
                    wDeptStatus = '',
                    wType = 'IM'
            FROM #vIM_DataSet tmp
            INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.wRequestNo = tmp.wRequestNo
            INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = req.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wApplyStaffRid
            WHERE mu.wADAccount <> ''
                AND tmp.wUserId <> mu.wUsrId -- 要求人自己發的Message，不Sync SunPeople
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF @pXML IS NOT NULL
            EXEC spa.SunPeople_WriteApiLogForDeptRoom @pXML;

        IF OBJECT_ID('tempdb..#vIM_DataSet') IS NOT NULL
            DROP TABLE #vIM_DataSet;
    END

GO
