SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4LastTranLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE
    (
        wCurDateTime DATETIME2(7),
        wTranType    NVARCHAR(10),
        wCompCName   NVARCHAR(30)
    );
    --SELECT *
    --FROM @sRtn AS sr;
    --RETURN;

    CREATE TABLE #sTmpData
    (
        wCurDateTime DATETIME2(7),
        wTranType    VARCHAR(10),
        wCompNo      INT,
        wType        VARCHAR(10)
    );

    INSERT INTO #sTmpData
    (
        wCurDateTime,
        wTranType,
        wCompNo,
        wType
    )
    SELECT TOP 5
           ect.wCurDateTime,
           ect.wTranType,
           ect.wCompNo,
           'CHIP' AS wType
    FROM dbo.eChipTran AS ect
    WHERE ect.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ect.wCurDateTime DESC;

    INSERT INTO #sTmpData
    (
        wCurDateTime,
        wTranType,
        wCompNo,
        wType
    )
    SELECT TOP 5
           ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) AS wCurDateTime,
           eit.wTranType,
           eit.wCompNo,
           'IOU' AS wType
    FROM dbo.eIOUTran AS eit
    WHERE eit.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) DESC;

    INSERT INTO #sTmpData
    (
        wCurDateTime,
        wTranType,
        wCompNo,
        wType
    )
    SELECT TOP 5
           ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) AS wCurDateTime,
           eit.wTranType,
           eit.wCompNo,
           'SIOU' AS wType
    FROM dbo.eSpecialIOUTran AS eit
    WHERE eit.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) DESC;

    SELECT TOP 5
           std.wCurDateTime,
           CAST(CASE
                    WHEN std.wTranType = 'CR' THEN N'提卡'
                    WHEN std.wTranType = 'CS' THEN N'存卡'
                    WHEN std.wTranType LIKE '%O%' THEN N'出M'
                    WHEN std.wTranType LIKE '%R%' THEN N'回M'
                END AS NVARCHAR(10)) AS wTranType,
           mc.wCName AS wCompCName
    FROM #sTmpData AS std
    INNER JOIN dbo.mCompany AS mc
        ON mc.wCompNo = std.wCompNo
    ORDER BY std.wCurDateTime DESC;

    IF OBJECT_ID('tempdb..#sTmpData') IS NOT NULL
        DROP TABLE #sTmpData;
END;

GO
