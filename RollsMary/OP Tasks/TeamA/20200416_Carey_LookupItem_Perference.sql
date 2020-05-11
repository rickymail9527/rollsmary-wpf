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
(   'Preference_SysPage',            -- RecType - varchar(30)
    'PitPad_CheckIn',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'PitPad入場',           -- Title - nvarchar(50)
    N'PitPad入場',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 ),
 (  'Preference_SysPage',            -- RecType - varchar(30)
    'PitPad_Gaming',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'PitPad在場',           -- Title - nvarchar(50)
    N'PitPad在場',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 ),
 (  'Preference_SysPage',            -- RecType - varchar(30)
    'PitPad_CheckOut',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'PitPad離場',           -- Title - nvarchar(50)
    N'PitPad離場',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 ),
 (  'Preference_SysPage',            -- RecType - varchar(30)
    'CRMBar',            -- RecCode - varchar(30)
    4,             -- SeqNo - smallint
    N'CRMBar',           -- Title - nvarchar(50)
    N'CRMBar',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 ),
 (  'Preference_SysPage',            -- RecType - varchar(30)
    'SunpeopleCRM',            -- RecCode - varchar(30)
    5,             -- SeqNo - smallint
    N'Sunpeople_CRM',           -- Title - nvarchar(50)
    N'Sunpeople_CRM',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 ),
 (  'Preference_SysPage',            -- RecType - varchar(30)
    'Full_List',            -- RecCode - varchar(30)
    6,             -- SeqNo - smallint
    N'匯總',           -- Title - nvarchar(50)
    N'匯總',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
 )

 SELECT * FROM dbo.LookUpItem AS lui WHERE lui.RecType = 'Preference_SysPage'
