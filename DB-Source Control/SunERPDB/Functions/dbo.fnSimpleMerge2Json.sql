SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnSimpleMerge2Json]
(
    @sJson1 NVARCHAR(MAX),
    @sJson2 NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    -- Checking, only support object, not array
    BEGIN
        IF EXISTS
        (
            SELECT 1
            FROM OPENJSON(@sJson1) AS oj
            WHERE oj.[Key] = '0'
                  AND oj.Type = 5
        )
           OR EXISTS
        (
            SELECT 1
            FROM OPENJSON(@sJson2) AS oj
            WHERE oj.[Key] = '0'
                  AND oj.Type = 5
        )
        BEGIN
            RETURN NULL;
        END;
    END;

    DECLARE @sRtnJson NVARCHAR(MAX) = @sJson1;

    DECLARE @sJsonData TABLE
    (
        [Key] NVARCHAR(4000),
        Value NVARCHAR(4000),
        Type  INT
    );

    INSERT INTO @sJsonData
    SELECT oj.[Key],
           oj.Value,
           oj.Type
    FROM OPENJSON(@sJson2) AS oj;

    -- 1 = string
    SELECT @sRtnJson = JSON_MODIFY(@sRtnJson, '$.' + jd.[Key], jd.Value)
    FROM @sJsonData AS jd
    WHERE jd.Type = 1;

    -- 2 = numeric
    SELECT @sRtnJson = JSON_MODIFY(@sRtnJson, '$.' + jd.[Key], CAST(jd.Value AS DOUBLE PRECISION))
    FROM @sJsonData AS jd
    WHERE jd.Type = 2;

    -- 3 = bool
    SELECT @sRtnJson = JSON_MODIFY(@sRtnJson, '$.' + jd.[Key], CAST(IIF(jd.Value = 'true', 1, 0) AS BIT))
    FROM @sJsonData AS jd
    WHERE jd.Type = 3;

    -- 4 = array, 5 = object
    SELECT @sRtnJson = JSON_MODIFY(@sRtnJson, '$.' + jd.[Key], JSON_QUERY(jd.Value))
    FROM @sJsonData AS jd
    WHERE jd.Type IN ( 4, 5 );

    RETURN @sRtnJson;
END;

GO
