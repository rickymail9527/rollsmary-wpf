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
(   'AGENT_OTHER_CONTACT_RELATION',            -- RecType - varchar(30)
    'SPOUSE',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'配偶',           -- Title - nvarchar(50)
    N'配偶',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   'AGENT_OTHER_CONTACT_RELATION',            -- RecType - varchar(30)
    'PARENT',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'父母',           -- Title - nvarchar(50)
    N'父母',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   
	'AGENT_OTHER_CONTACT_RELATION',            -- RecType - varchar(30)
    'BROTHER',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'兄弟',           -- Title - nvarchar(50)
    N'兄弟',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   
	'AGENT_OTHER_CONTACT_RELATION',            -- RecType - varchar(30)
    'SISTER',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'姊妹',           -- Title - nvarchar(50)
    N'姊妹',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
),
(   
	'AGENT_OTHER_CONTACT_RELATION',            -- RecType - varchar(30)
    'CHILD',            -- RecCode - varchar(30)
    5,             -- SeqNo - smallint
    N'子女',           -- Title - nvarchar(50)
    N'子女',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
);