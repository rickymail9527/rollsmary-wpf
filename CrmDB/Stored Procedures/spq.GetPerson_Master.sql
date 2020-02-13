SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPerson_Master]
    @pLangCd VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  RowID ,
                wCName ,
                wEName
        FROM dbo.mPerson WITH(NOLOCK)
        WHERE wStatus = 'A';
    END
GO
