SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompWinLossComp_ByRowID] ( @pRowID BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        SELECT  mlu.RowID,
                mlu.wType,
                mlu.wCode,
                mlu.wSeqNo,
                mlu.wTitle,
                mlu.wDescr,
                mlu.wActive,
                mlu.wUpdBy,
                mlu.wUpdDt,
                mlu.wUserLineGrp,
                mlu.wParentCode,
                mlu.wCanEdit,
                mlu.wCanSelect
        FROM    dbo.mLookUp AS mlu
        WHERE   mlu.RowID = @pRowID; 
    END;

GO
