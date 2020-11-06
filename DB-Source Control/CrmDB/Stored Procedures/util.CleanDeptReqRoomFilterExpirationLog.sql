SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- 每小時執行一次
CREATE PROC [util].[CleanDeptReqRoomFilterExpirationLog]
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        -- 刪除過期沒有用的Log，儘量保持eDeptReqRoomFilterLog少數據量
        DELETE FROM dbo.eDeptReqRoomFilterLog where wExpirationDate <= @sNow;
    END
GO
