INSERT INTO
dbo.LookUpItem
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
(   'DOC_TYPE_AGENTMDCOMP',            -- RecType - varchar(30)
    'MD_COMP',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'資產',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'MD_TEL_RECTYPE',            -- RecType - varchar(30)
    'URGENT',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'緊急',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'MD_TEL_RECTYPE',            -- RecType - varchar(30)
    'AGENT',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'經紀',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'MD_TEL_RECTYPE',            -- RecType - varchar(30)
    'COMP',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'業務背景',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )	