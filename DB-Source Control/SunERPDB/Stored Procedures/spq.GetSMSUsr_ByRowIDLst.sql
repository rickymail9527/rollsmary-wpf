SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSUsr_ByRowIDLst]
(@pRowIDLst AS VARCHAR(MAX))
AS
BEGIN
    SET NOCOUNT ON;

    SELECT mu.RowID,
           mu.wCompNo AS CompNo,
           mu.wCageCodeIn AS CageCodeIn,
           mu.wUsrId AS UsrId,
           mu.wCName AS CName,
           mu.wName AS Name,
           mu.wLineGrp AS LineGrp,
           mu.wStatus AS Status,
           mu.wDept AS Dept,
           mu.wADAccount AS ADAccount
    FROM RollsMary.dbo.mUsr AS mu
    WHERE EXISTS
    (
        SELECT 1
        FROM STRING_SPLIT(@pRowIDLst, ',') AS ss
        WHERE ss.value = mu.RowID
    );
END;

GO
