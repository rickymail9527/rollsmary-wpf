INSERT dbo.LookUpItem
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
(   'PROGRAM_GROUP_STATUS',            -- RecType - varchar(30)
    'P',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'設定中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_GROUP_STATUS',            -- RecType - varchar(30)
    'R',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'設定完成',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_GROUP_STATUS',            -- RecType - varchar(30)
    'A',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'進行中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_GROUP_STATUS',            -- RecType - varchar(30)
    'S',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'已結算',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_GROUP_STATUS',            -- RecType - varchar(30)
    'T',            -- RecCode - varchar(30)
    5,             -- SeqNo - smallint
    N'取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_PLAN_STATUS',            -- RecType - varchar(30)
    'P',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'待處理',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_PLAN_STATUS',            -- RecType - varchar(30)
    'R',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'準備完成',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_PLAN_STATUS',            -- RecType - varchar(30)
    'A',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'進行中',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_PLAN_STATUS',            -- RecType - varchar(30)
    'S',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'已結算',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
	(   
	'PROGRAM_PLAN_STATUS',            -- RecType - varchar(30)
    'T',            -- RecCode - varchar(30)
    5,             -- SeqNo - smallint
    N'取消',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )