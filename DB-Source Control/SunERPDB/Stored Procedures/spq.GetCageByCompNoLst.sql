SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCageByCompNoLst] @pCompNo INT
AS
BEGIN
    SELECT RowID,
           wCompNo AS CompNo,
           wCageCode AS CageCode,
           wCageCodeIn AS CageCodeIn,
           wCName AS CName,
           wEName AS EName,
           wStatus AS RecStatus,
           wTerminateDate AS TerminateDate,
           wUpdBy AS UpdBy,
           wUpdDt AS UpdDT
    FROM RollsMary.dbo.mCage
    WHERE wCompNo = @pCompNo
          AND wStatus = 'A';
END;
GO
