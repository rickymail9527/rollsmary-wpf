/*------------------------------------------------------------------------
	INSERT : SMSDisplayType
---------------------------------------------------------------------------*/

INSERT INTO SUNERP.dbo.SMSDisplayType
(
    RecSource,
    DisplayType,
    Title,
    TitleEN,
    TitleJP,
    TitleKO,
    TitleTH,
    TitleCN,
    Category,
    Seq,
    RecStatus,
    CrtTimestamp,
    CrtBy,
    UpdDT,
    UpdBy
)
VALUES
(   'SUNERP',            -- RecSource - varchar(50)
    'CF_APPLICATION_SUMMARY',            -- DisplayType - varchar(50)
    N'合資申請',           -- Title - nvarchar(200)
    N'',           -- TitleEN - nvarchar(200)
    N'',           -- TitleJP - nvarchar(200)
    N'',           -- TitleKO - nvarchar(200)
    N'',           -- TitleTH - nvarchar(200)
    N'',           -- TitleCN - nvarchar(200)
    'GENERAL',            -- Category - varchar(50)
    65,             -- Seq - int
    'A',            -- RecStatus - char(1)
    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
    1000000000,             -- CrtBy - bigint
    SYSDATETIME(), -- UpdDT - datetime2(7)
    1000000000              -- UpdBy - bigint
    )

