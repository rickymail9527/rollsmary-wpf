INSERT INTO CRM.dbo.mLookUp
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
(   'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'P',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    1,             -- wSeqNo - smallint
    N'Pending',           -- wTitle - nvarchar(50)
    N'Cash Transfer Refund Status',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'P',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    1,             -- wSeqNo - smallint
    N'待處理',           -- wTitle - nvarchar(50)
    N'退存卡申請狀態',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'A',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    2,             -- wSeqNo - smallint
    N'Processing',           -- wTitle - nvarchar(50)
    N'Cash Transfer Refund Status',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'A',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    2,             -- wSeqNo - smallint
    N'處理中',           -- wTitle - nvarchar(50)
    N'退存卡申請狀態',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'C',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    3,             -- wSeqNo - smallint
    N'Completed',           -- wTitle - nvarchar(50)
    N'Cash Transfer Refund Status',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'C',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    3,             -- wSeqNo - smallint
    N'已完成',           -- wTitle - nvarchar(50)
    N'退存卡申請狀態',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'T',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'en-GB',            -- wLangCd - varchar(10)
    4,             -- wSeqNo - smallint
    N'Cancelled',           -- wTitle - nvarchar(50)
    N'Cash Transfer Refund Status',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    ),
	(   
	'CASH_TRANSFER_REFUND_STATUS',            -- wType - varchar(50)
    N'T',           -- wCode - nvarchar(50)
    N'',           -- wParentCode - nvarchar(50)
    'zh-tw',            -- wLangCd - varchar(10)
    4,             -- wSeqNo - smallint
    N'已取消',           -- wTitle - nvarchar(50)
    N'退存卡申請狀態',           -- wDescr - nvarchar(500)
    'A',            -- wStatus - char(1)
    'N',            -- wCanEdit - char(1)
    'Y',            -- wCanSelect - char(1)
    1,             -- wCrtBy - bigint
    SYSDATETIME(), -- wCrtDt - datetime2(7)
    1,             -- wUpdBy - bigint
    SYSDATETIME()  -- wUpdDt - datetime2(7)
    )