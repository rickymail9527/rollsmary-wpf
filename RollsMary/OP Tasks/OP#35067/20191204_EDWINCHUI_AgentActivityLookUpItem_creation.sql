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
(   'AGENT_ACTIVITY_GAMING_CLR',            -- RecType - varchar(30)
    'CHECKIN',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'#e27c7c',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_GAMING_CLR',            -- RecType - varchar(30)
    'INPROGRESS',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'#ec9506',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_GAMING_CLR',            -- RecType - varchar(30)
    'CHECKOUT',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'#a4d472',           -- Title - nvarchar(50)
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
(   'AGENT_ACTIVITY_CONTACT_CLR',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'#a4d472',           -- Title - nvarchar(50)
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
(   'AGENT_ACTIVITY_BOOKING_CLR',            -- RecType - varchar(30)
    'PLANNING',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'#e27c7c',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_BOOKING_CLR',            -- RecType - varchar(30)
    'INPROGRESS',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'#ec9506',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_BOOKING_CLR',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'#a4d472',           -- Title - nvarchar(50)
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
(   'AGENT_ACTIVITY_COMPLAIN_CLR',            -- RecType - varchar(30)
    'PLANNING',            -- RecCode - varchar(30)
    1,             -- SeqNo - smallint
    N'#e27c7c',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_COMPLAIN_CLR',            -- RecType - varchar(30)
    'INPROGRESS',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'#ec9506',           -- Title - nvarchar(50)
    N'',           -- RecDesc - nvarchar(500)
    'A',            -- RecStatus - char(1)
    1000000000,             -- UpdBy - bigint
    GETDATE(), -- UpdDT - datetime2(7)
    N'',           -- UserLineGrp - nvarchar(10)
    '',            -- ParentCode - varchar(15)
    'N',            -- CanEdit - char(1)
    'Y'             -- CanSelect - char(1)
    ),
(   'AGENT_ACTIVITY_COMPLAIN_CLR',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'#a4d472',           -- Title - nvarchar(50)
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
    'CHECKIN',            -- RecCode - varchar(30)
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
    'INPROGRESS',            -- RecCode - varchar(30)
    2,             -- SeqNo - smallint
    N'在場',           -- Title - nvarchar(50)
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
    'CHECKOUT',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_CONTACT_STATUS',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
    3,             -- SeqNo - smallint
    N'己完成',           -- Title - nvarchar(50)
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
(   'AGENT_ACTIVITY_BOOKING_STATUS',            -- RecType - varchar(30)
    'PLANNING',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_BOOKING_STATUS',            -- RecType - varchar(30)
    'INPROGRESS',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_BOOKING_STATUS',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_COMPLAIN_STATUS',            -- RecType - varchar(30)
    'PLANNING',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_COMPLAIN_STATUS',            -- RecType - varchar(30)
    'INPROGRESS',            -- RecCode - varchar(30)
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
(   'AGENT_ACTIVITY_COMPLAIN_STATUS',            -- RecType - varchar(30)
    'CLOSED',            -- RecCode - varchar(30)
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
	 
