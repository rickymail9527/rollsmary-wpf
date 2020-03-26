
IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='POKER_SHARE_GRP')=0 BEGIN
INSERT INTO dbo.mSysTable
(
    wItemCode,
    wDesc,
    wValue,
    wType,
    wCompNo,
    wIsEditByUser,
    wLocationGrp
)
VALUES
(   'POKER_SHARE_GRP',  -- wItemCode - varchar(50)
    N'POKER SHARE GRP', -- wDesc - nvarchar(100)
    N'PO', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )

END


----------------------------------------------


IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='POKER_COMM_AGENTCODEIN')=0 BEGIN
INSERT INTO dbo.mSysTable
(
    wItemCode,
    wDesc,
    wValue,
    wType,
    wCompNo,
    wIsEditByUser,
    wLocationGrp
)
VALUES
(   'POKER_COMM_AGENTCODEIN',  -- wItemCode - varchar(50)
    N'POKER 佣卡', -- wDesc - nvarchar(100)
    N'1000000001', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )
END

IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='POKER_AGENT_COMM_AGENTCODEIN')=0 BEGIN
INSERT INTO dbo.mSysTable
(
    wItemCode,
    wDesc,
    wValue,
    wType,
    wCompNo,
    wIsEditByUser,
    wLocationGrp
)
VALUES
(   'POKER_AGENT_COMM_AGENTCODEIN',  -- wItemCode - varchar(50)
    N'POKER 股東佣卡', -- wDesc - nvarchar(100)
    N'1000000001', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )
END

IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='POKER_INS_AGENTCODEIN')=0 BEGIN
INSERT INTO dbo.mSysTable
(
    wItemCode,
    wDesc,
    wValue,
    wType,
    wCompNo,
    wIsEditByUser,
    wLocationGrp
)
VALUES
(   'POKER_INS_AGENTCODEIN',  -- wItemCode - varchar(50)
    N'POKER 保險卡', -- wDesc - nvarchar(100)
    N'1000000001', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )
END

SELECT * FROM RollsMary.dbo.mSysTable AS mst WHERE mst.wItemCode LIKE '%POKER%'