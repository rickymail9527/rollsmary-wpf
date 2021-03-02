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
(   'APPROVER_TYPE',            -- RecType - varchar(30)
    'REVIEWER',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'檢視人',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    )