SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustBlackList_ByRowID] ( @pRowID BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        SELECT  mcbl.RowID,
                mcbl.wCompNo,
                mcbl.wCustCName,
                mcbl.wCustEName,
                mcbl.wSex,
                mcbl.wBirthDate,
                mcbl.wIDType,
                mcbl.wIDNo,
				CASE ISNULL(mcbl.wIsDICJBlackList,'') WHEN 'Y' THEN 'DICJ_BLACK' ELSE mcbl.wIsDICJBlackList END AS wIsDICJBlackList,
				CASE ISNULL(mcbl.wIsCompBlackList,'') WHEN 'Y' THEN 'COMP_BLACK' ELSE mcbl.wIsCompBlackList END AS wIsCompBlackList,
				CASE ISNULL(mcbl.wIsGroupBlackList,'') WHEN 'Y' THEN 'GROUP_BLACK' ELSE mcbl.wIsGroupBlackList END AS wIsGroupBlackList,
				mcbl.wCompBlackList,
                mcbl.wRemark,
                mcbl.wStatus,
                mcbl.wCurDateTime,
                mcbl.wUpdBy,
                mcbl.wUpdDt
        FROM    dbo.mCustBlackList AS mcbl
        WHERE   mcbl.RowID = @pRowID; 
    END;

GO
