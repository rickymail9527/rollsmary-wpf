SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNCRM_GetDeptRoomOptionLst]
AS
    BEGIN
        SET NOCOUNT ON;
        ------------------------------dbml-------------------------------
        --DECLARE @vResult TABLE (
        --    wType   VARCHAR(50)     NOT NULL,
        --    wCode   VARCHAR(50)     NOT NULL,
        --    wTitle  NVARCHAR(50)    NOT NULL,
        --    wSeqNo  INT             NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------END dbml-----------------------------

        CREATE TABLE #vResult (
            wType   VARCHAR(50)     NOT NULL,
            wCode   VARCHAR(50)     NOT NULL,
            wTitle  NVARCHAR(50)    NOT NULL,
            wSeqNo  INT             NOT NULL
        );

        -- 部門狀態
        INSERT INTO #vResult(wType, wCode, wTitle, wSeqNo)
        SELECT 'DeptStatus', wCode, wTitle, wSeqNo
        FROM CRM.dbo.mLookUp 
        WHERE wType = 'DEPTROOM_PROCESS_STATUS'AND wLangCd = 'zh-TW';

        -- 需求狀態
        INSERT INTO #vResult(wType, wCode, wTitle, wSeqNo)
        SELECT 'ResponeStatus', wCode, wTitle, wSeqNo
        FROM CRM.dbo.mLookUp 
        WHERE wType = 'DEPTROOM_RESPONSE_STATUS'AND wLangCd = 'zh-TW';

        -- 大單狀態
        INSERT INTO #vResult(wType, wCode, wTitle, wSeqNo)
        SELECT 'RequestStatus', wCode, wTitle, wSeqNo
        FROM CRM.dbo.mLookUp 
        WHERE wType = 'DEPTROOM_RESPONSE_STATUS'AND wLangCd = 'zh-TW';

        -- 戶口7層狀態
        INSERT INTO #vResult(wType, wCode, wTitle, wSeqNo)
	    SELECT 'AgentLevel',
                wCode,
                wTitle,
                wSeqNo
        FROM CRM.dbo.fnGetAgentAccountType('zh-TW');

        SELECT wType, wCode, wTitle, wSeqNo FROM #vResult ORDER BY wType, wSeqNo;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END;
GO
