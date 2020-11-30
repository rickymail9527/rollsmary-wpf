USE CRM
INSERT dbo.mLookUp
(
    wType,
    wCode,
    wParentCode,
    wLangCd,
    wSeqNo,
    wTitle,
    wDescr,
    wStatus,
    wCanEdit,
    wCanSelect,
    wCrtBy,
    wCrtDt,
    wUpdBy,
    wUpdDt
)
VALUES
(   'DEPTREQROOM_DEPARMENT',            -- wType - varchar(50)
    N'SUNTRAVEL',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    5,             -- wSeqNo - smallint
    N'Sun Travel',           -- wTitle - nvarchar(50)
    N'DEPT HOTEL ROOM BOOKING - DEPARTMENT',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    0,            -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    0,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
),
(   
	'DEPTREQROOM_DEPARMENT',            -- wType - varchar(50)
    N'SUNTRAVEL',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    5,             -- wSeqNo - smallint
    N'太陽旅遊',           -- wTitle - nvarchar(50)
    N'部門酒店房間預訂 - 跟進部門',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    0,            -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    0,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
),
(   
	'ROOMALLOTMENT_DEPARMENT',            -- wType - varchar(50)
    N'SUNTRAVEL',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    4,             -- wSeqNo - smallint
    N'Sun Travel',           -- wTitle - nvarchar(50)
    N'ROOM ALLOTMENT - DEPARTMENT',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    0,            -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    0,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   'ROOMALLOTMENT_DEPARMENT',            -- wType - varchar(50)
    N'SUNTRAVEL',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    4,             -- wSeqNo - smallint
    N'太陽旅遊',           -- wTitle - nvarchar(50)
    N'房間配額類型 - 跟進部門',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    0,            -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    0,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
)