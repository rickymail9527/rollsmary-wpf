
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


IF (SELECT COUNT(1) FROM dbo.mSysTable WHERE wItemCode='POKER_AGENTCODEIN')=0 BEGIN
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
(   'POKER_AGENTCODEIN',  -- wItemCode - varchar(50)
    N'POKER 公司卡', -- wDesc - nvarchar(100)
    N'1000000001', -- wValue - nvarchar(3000)
    'SYS',  -- wType - varchar(10)
    0,   -- wCompNo - int
    0,   -- wIsEditByUser - smallint
    ''   -- wLocationGrp - varchar(15)
    )
END