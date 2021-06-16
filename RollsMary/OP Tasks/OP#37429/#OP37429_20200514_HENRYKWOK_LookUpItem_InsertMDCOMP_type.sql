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
(   'CREDIT_DOC_TYPE',            -- RecType - varchar(30)
    'MD_COMP',            -- RecCode - varchar(30)
    10,             -- SeqNo - smallint
    N'業務背景附件',           -- Title - nvarchar(50)
    N'業務背景附件',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    0,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
)