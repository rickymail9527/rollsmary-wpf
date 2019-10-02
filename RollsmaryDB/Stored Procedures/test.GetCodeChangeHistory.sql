SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetCodeChangeHistory]
(
    @sLoginName AS NVARCHAR(255),
    @NumOfReord AS INT
)
AS
BEGIN
    SET NOCOUNT ON;
    WITH cteData AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY cc.SchemaName + '.' + cc.ObjectName
                                  ORDER BY cc.EventDate DESC
                                 ) AS RN,
               cc.*
        FROM UT.dbo.CodeChanges AS cc
        WHERE cc.LoginName LIKE '%' + @sLoginName + '%'
    )
    SELECT d.LoginName,
           d.IPAddress,
           d.HostName,
           d.SchemaName,
           d.ObjectName,
           d.SchemaName + '.' + d.ObjectName AS wFullName,
           d.DatabaseName,
           d.EventType,
           d.EventDate
    FROM cteData AS d
    WHERE d.RN = 1
    ORDER BY d.EventDate DESC OFFSET 0 ROWS FETCH NEXT @NumOfReord ROWS ONLY;
END;

GO
