USE SUNERP
INSERT INTO dbo.LookUpItem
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
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '1',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'排隊中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '2',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'已取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '3',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'待賬房處理',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '4',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'賬房取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '5',            -- RecCode - varchar(30)
    5,             -- SeqNo - smallint
    N'已完成(匯款)',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '6',            -- RecCode - varchar(30)
    6,             -- SeqNo - smallint
    N'待退款',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '7',            -- RecCode - varchar(30)
    7,             -- SeqNo - smallint
    N'待賬房退款',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '8',            -- RecCode - varchar(30)
    8,             -- SeqNo - smallint
    N'賬房取消退款',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '9',            -- RecCode - varchar(30)
    9,             -- SeqNo - smallint
    N'已完成(退款)',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'REMIT_TRAN_STATUS',            -- RecType - varchar(30)
    '10',            -- RecCode - varchar(30)
    10,             -- SeqNo - smallint
    N'已取消(退款)',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(30)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
)