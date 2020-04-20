SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE   PROCEDURE [spq].[GetBlackList_ByRowID] ( @pRowID BIGINT )
/* 
 版面: 戶口-->黑名單管理 根據RowID查詢要修改黑名單信息
 OP#33185: 黑名單管理->修改黑名單信息

  EXEC  [spq].[GetBlackList_ByRowID] 10000000010000
*/
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.  
        SET NOCOUNT ON;

        SELECT      bl.RowID,
					bl.CrtTimestamp,
					bl.BlackListName,
					bl.BlackListTransliterate,
					bl.Nationality,
					bl.BirthDate,
					bl.IDTypeName,
					bl.IDNo,
					bl.BlackListType,
					bl.BlackListCompNo,
					bl.ProhibitEndDate,
					bl.Remark,
					bl.RecStatus,
					bl.UpdBy,
					bl.UpdDT
        FROM    SUNERP.dbo.BlackList AS bl
        WHERE   bl.RowID = @pRowID; 
    END;

GO
