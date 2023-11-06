SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetBaseJson]
(
    -- Add the parameters for the function here
    @pBaseJson NVARCHAR(MAX)
)
RETURNS @sResult TABLE
(
    TestMode       INT,
    NonceToken     VARCHAR(64),
    LastUpdDT      DATETIME2(7),
    IsReturnResult CHAR(1)
	--,
 --   AuthByLst      NVARCHAR(MAX),
	--AuthByGUID	   UNIQUEIDENTIFIER
)
AS
BEGIN
    INSERT INTO @sResult
    (
        TestMode,
        NonceToken,
        LastUpdDT,
        IsReturnResult
    )
    SELECT ISNULL(TestMode, 0),
           ISNULL(NonceToken, ''),
           ISNULL(LastUpdDT, dbo.fnUTC8Now()),
           ISNULL(IsReturnResult, 'N')
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT '$.TestMode',
            NonceToken VARCHAR(64) '$.NonceToken',
            LastUpdDT DATETIME2(7) '$.LastUpdDT',
            IsReturnResult CHAR(1) '$.IsReturnResult'
        );

    IF NOT EXISTS (SELECT 1 FROM @sResult AS sr)
    BEGIN
        INSERT INTO @sResult
        (
            TestMode,
            NonceToken,
            LastUpdDT,
            IsReturnResult
        )
        VALUES
        (0, '', dbo.fnUTC8Now(), 'N');
    END;

    RETURN;
END;
GO
