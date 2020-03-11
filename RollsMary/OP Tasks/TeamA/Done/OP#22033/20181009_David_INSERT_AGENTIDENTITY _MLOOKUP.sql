CREATE TABLE #sAgentIdentity
(
    wType        VARCHAR(15),
    wCode        VARCHAR(30),
    wSeqNo       SMALLINT,
    wTitle       NVARCHAR(50),
    wDescr       NVARCHAR(500),
    wActive      CHAR(1),
    wUpdBy       BIGINT,
    wUpdDt       DATETIME2(7),
    wUserLineGrp NVARCHAR(10),
    wParentCode  VARCHAR(15),
    wCanEdit     CHAR(1),
    wCanSelect   CHAR(1)
);
INSERT INTO #sAgentIdentity
(
    wType,
    wCode,
    wSeqNo,
    wTitle,
    wDescr,
    wActive,
    wUpdBy,
    wUpdDt,
    wUserLineGrp,
    wParentCode,
    wCanEdit,
    wCanSelect
)
VALUES
('AGENTIDENTITY', 'SHARE', 1, N'股東', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'SEC_SHARE', 2, N'二線股東', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'GAMBLERS', 3, N'玩家', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'AGENT', 4, N'代理', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'CREDIT_GAMBLERS', 5, N'批額玩家', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'CREDIT_AGENT', 6, N'批額代理', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'SEC_GAMBLERS', 7, N'二線玩家', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'SEC_AGENT', 8, N'二線代理', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'SEC_CREDIT_GAMBLERS	', 9, N'二線批額玩家', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y'),
('AGENTIDENTITY', 'SEC_CREDIT_AGENT	', 10, N'二線批額代理', N'', 'Y', 1000000000, SYSDATETIME(), N'', '', 'N', 'Y');

INSERT INTO dbo.mLookUp
(
    wType,
    wCode,
    wSeqNo,
    wTitle,
    wDescr,
    wActive,
    wUpdBy,
    wUpdDt,
    wUserLineGrp,
    wParentCode,
    wCanEdit,
    wCanSelect
)
SELECT sai.wType,
       sai.wCode,
       sai.wSeqNo,
       sai.wTitle,
       sai.wDescr,
       sai.wActive,
       sai.wUpdBy,
       sai.wUpdDt,
       sai.wUserLineGrp,
       sai.wParentCode,
       sai.wCanEdit,
       sai.wCanSelect
FROM #sAgentIdentity AS sai
LEFT JOIN dbo.mLookUp AS mlu
    ON mlu.wType = sai.wType
       AND mlu.wCode = sai.wCode
WHERE mlu.RowID IS NULL;

IF OBJECT_ID('tempdb..#sAgentIdentity') IS NOT NULL
    DROP TABLE #sAgentIdentity;