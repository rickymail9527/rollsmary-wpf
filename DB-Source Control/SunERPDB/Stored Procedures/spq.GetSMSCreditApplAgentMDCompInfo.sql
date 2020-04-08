SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditApplAgentMDCompInfo]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteCompInfo AS
    (
        SELECT eamci.RowID,
               eamci.BusinessCategory AS BusinessCategory,
               eamci.BusinessType     AS BusinessType,
               eamci.CompName         AS CompName,
               eamci.RegisteredFund   AS RegisteredFund,
               eamci.CompType         AS CompType,
               eamci.IsListed         AS IsListed,
               eamci.CompAsset        AS CompAsset,
               eamci.WorkInfo         AS WorkInfo,
               eamci.Position         AS Position,
               eamci.Remark           AS Remark
        FROM SUNERP.dbo.AgentMD               AS eam
        INNER JOIN SUNERP.dbo.AgentMDCompInfo AS eamci
            ON eamci.RefRID = eam.RowID
        WHERE eamci.RecStatus = 'A'
              AND eam.AgentCodeIn = @pAgentCodeIn
    )
    SELECT ci.RowID,
           IIF(ci.BusinessCategory = '', '', bc.Title) AS BusinessCategory, -- 行業分類
           IIF(ci.BusinessType = '', '', bt.Title)     AS BusinessType,     -- 類別
           ci.CompName                                 AS CompName,         -- 公司名稱
           ci.RegisteredFund                           AS RegisteredFund,   -- 註冊資金
           IIF(ci.CompType = '', '', ct.Title)         AS CompType,         -- 類型
           il.Title                                    AS IsListed,         -- 上市公司
           IIF(ci.CompAsset = '', '', ca.Title)        AS CompAsset,        -- 財務狀況
           IIF(ci.WorkInfo = '', '', wi.Title)         AS WorkInfo,         -- 就業情況
           ci.Position                                 AS Position,         -- 職位,
           ci.Remark                                   AS Remark            -- 備註
    FROM cteCompInfo         AS ci
    LEFT JOIN dbo.LookUpItem AS bc
        ON bc.RecCode = ci.BusinessCategory
           AND bc.RecType = 'JOB_CATEGORY'
    LEFT JOIN dbo.LookUpItem AS bt
        ON bt.RecCode = ci.BusinessType
           AND bt.RecType = 'JOB_TYPE'
    LEFT JOIN dbo.LookUpItem AS ct
        ON ct.RecCode = ci.CompType
           AND ct.RecType = 'ENTERPRISE_TYPE'
    LEFT JOIN dbo.LookUpItem AS il
        ON il.RecCode = ci.IsListed
           AND il.RecType = 'YES_NO'
    LEFT JOIN dbo.LookUpItem AS ca
        ON ca.RecCode = ci.CompAsset
           AND ca.RecType = 'TURNOVER'
    LEFT JOIN dbo.LookUpItem AS wi
        ON wi.RecCode = ci.WorkInfo
           AND wi.RecType = 'EMPLOY_STATUS';
END;

GO
