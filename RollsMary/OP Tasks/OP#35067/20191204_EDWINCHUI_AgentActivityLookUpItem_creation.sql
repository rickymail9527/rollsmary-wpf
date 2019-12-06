INSERT INTO SUNERP.dbo.LookUpItem
(
    RecType,
    RecCode,
    SeqNo,
    Title,
    RecDesc,
    RecStatus,
    UpdBy,
    UpdDT,
    UserLineGrp,
    ParentCode,
    CanEdit,
    CanSelect
)
VALUES
(   'AGENT_ACTIVITY_REC_STATUS_CLR',            -- RecType - varchar(30)
    'P',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'#E49394',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS_CLR',            -- RecType - varchar(30)
    'A',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'#E4B75D',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS_CLR',            -- RecType - varchar(30)
    'T',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'#8ABF78',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS_CLR',            -- RecType - varchar(30)
    'C',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'#8ABF78',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )
	
INSERT INTO SUNERP.dbo.LookUpItem
(
    RecType,
    RecCode,
    SeqNo,
    Title,
    RecDesc,
    RecStatus,
    UpdBy,
    UpdDT,
    UserLineGrp,
    ParentCode,
    CanEdit,
    CanSelect
)
VALUES
(   'AGENT_ACTIVITY_REC_STATUS',            -- RecType - varchar(30)
    'P',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'待處理',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS',            -- RecType - varchar(30)
    'A',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'處理中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS',            -- RecType - varchar(30)
    'T',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'已處理',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_REC_STATUS',            -- RecType - varchar(30)
    'C',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'已取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )	

INSERT INTO SUNERP.dbo.LookUpItem
(
    RecType,
    RecCode,
    SeqNo,
    Title,
    RecDesc,
    RecStatus,
    UpdBy,
    UpdDT,
    UserLineGrp,
    ParentCode,
    CanEdit,
    CanSelect
)
VALUES
(   'AGENT_ACTIVITY_GAMING_STATUS',            -- RecType - varchar(30)
    'P',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'入場',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_GAMING_STATUS',            -- RecType - varchar(30)
    'A',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'入場中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_GAMING_STATUS',            -- RecType - varchar(30)
    'T',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'離場',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_GAMING_STATUS',            -- RecType - varchar(30)
    'C',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'已取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )	
	
INSERT INTO SUNERP.dbo.LookUpItem
 (
     RecType,
     RecCode,
     SeqNo,
     Title,
     RecDesc,
     RecStatus,
     UpdBy,
     UpdDT,
     UserLineGrp,
     ParentCode,
     CanEdit,
     CanSelect
 )
 VALUES
 (   'AGENT_ACTIVITY_INTERVAL',            -- RecType - varchar(30)
     '7',            -- RecCode - varchar(30)
     1,             -- SeqNo - smallint
     N'7日',           -- Title - nvarchar(50)
     N'',           -- RecDesc - nvarchar(500)
     'A',            -- RecStatus - char(1)
     1000000000,             -- UpdBy - bigint
     GETDATE(), -- UpdDT - datetime2(7)
     N'',           -- UserLineGrp - nvarchar(10)
     '',            -- ParentCode - varchar(15)
     'N',            -- CanEdit - char(1)
     'Y'             -- CanSelect - char(1)
     ),
 (   'AGENT_ACTIVITY_INTERVAL',            -- RecType - varchar(30)
     '30',            -- RecCode - varchar(30)
     2,             -- SeqNo - smallint
     N'1個月',           -- Title - nvarchar(50)
     N'',           -- RecDesc - nvarchar(500)
     'A',            -- RecStatus - char(1)
     1000000000,             -- UpdBy - bigint
     GETDATE(), -- UpdDT - datetime2(7)
     N'',           -- UserLineGrp - nvarchar(10)
     '',            -- ParentCode - varchar(15)
     'N',            -- CanEdit - char(1)
     'Y'             -- CanSelect - char(1)
     ),
 (   'AGENT_ACTIVITY_INTERVAL',            -- RecType - varchar(30)
     '90',            -- RecCode - varchar(30)
     3,             -- SeqNo - smallint
     N'3個月',           -- Title - nvarchar(50)
     N'',           -- RecDesc - nvarchar(500)
     'A',            -- RecStatus - char(1)
     1000000000,             -- UpdBy - bigint
     GETDATE(), -- UpdDT - datetime2(7)
     N'',           -- UserLineGrp - nvarchar(10)
     '',            -- ParentCode - varchar(15)
     'N',            -- CanEdit - char(1)
     'Y'             -- CanSelect - char(1)
     ),
 (   'AGENT_ACTIVITY_INTERVAL',            -- RecType - varchar(30)
     '0',            -- RecCode - varchar(30)
     4,             -- SeqNo - smallint
     N'全部',           -- Title - nvarchar(50)
     N'',           -- RecDesc - nvarchar(500)
     'A',            -- RecStatus - char(1)
     1000000000,             -- UpdBy - bigint
     GETDATE(), -- UpdDT - datetime2(7)
     N'',           -- UserLineGrp - nvarchar(10)
     '',            -- ParentCode - varchar(15)
     'N',            -- CanEdit - char(1)
     'Y'             -- CanSelect - char(1)
     )
		