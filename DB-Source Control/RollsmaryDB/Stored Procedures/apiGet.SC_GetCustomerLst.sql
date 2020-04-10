SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SC_GetCustomerLst]
    @pAgentCodeIn   VARCHAR(14),
    @pLangCd        VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        --------------------------------------------------------
        -- dbml
        --DECLARE @vResult TABLE(
        --    RowID       BIGINT NOT NULL,
        --    wType       VARCHAR(30) NOT NULL,
        --    wName       NVARCHAR(50) NOT NULL,
        --    wNickName   NVARCHAR(50) NOT NULL,
        --    wIdentity   NVARCHAR(30) NOT NULL
        --);

        --SELECT * FROM @vResult;
        --------------------------------------------------------

        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pAgentCodeIn = NULLIF(@pAgentCodeIn, '');

        DECLARE @vAuthIdentity TABLE(
            wAuthIdentity   VARCHAR(10),
            wCName          NVARCHAR(10)  
        );
        INSERT INTO @vAuthIdentity(wAuthIdentity, wCName)
        VALUES('OWNER', N'戶主'), ('BOSS', N'幕後老闆'), ('AUTH', N'授權人');

        CREATE TABLE #vResult(
            RowID       BIGINT,
            wType       VARCHAR(30),
            wName       NVARCHAR(50),
            wNickName   NVARCHAR(50),
            wIdentity   NVARCHAR(30)
        );

        -- 該戶口的所有 Active 授權人 (要新場面PitPad 所使用的授權人列表)
        INSERT INTO #vResult(RowID, wType, wName, wNickName, wIdentity)
        SELECT ma.RowID,
               ma.wType,
               ma.wCName,
               ma.wNickName,
               wIdentity = ai.wCName
        FROM dbo.mAgent ma
        INNER JOIN dbo.mAgent lvl ON lvl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
        INNER JOIN @vAuthIdentity ai ON ai.wAuthIdentity  = ma.wAuthIdentity
        WHERE lvl.wType = 'AGENT'
            AND ma.wStatus = 'A'
            AND ma.wType = 'AUTH'
            AND ma.wUpLvlAgentCodeIn = @pAgentCodeIn;

        -- 該戶口的所有客人 (客人是新的場面PitPad 所使用的客人列表)
        INSERT INTO #vResult(RowID, wType, wName, wNickName, wIdentity)
        SELECT c.RowID, 
               wType = 'CUST', 
               wName = c.CustName, 
               wNickName = c.NickName, 
               wIdentity = N'客人'
        FROM SUNERP.dbo.CustomerRelate cr
        INNER JOIN SUNERP.dbo.Customer c ON c.RowID = cr.CustomerRID
        WHERE c.RecStatus = 'A'
            AND cr.RecStatus = 'A'
            AND cr.AgentCodeIn = @pAgentCodeIn;

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END;
GO
