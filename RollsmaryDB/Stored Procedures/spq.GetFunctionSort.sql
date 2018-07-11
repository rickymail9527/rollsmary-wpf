SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunctionSort]
    (
      @pRowID AS BIGINT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  m.RowID ,
                m.wFunctionCd ,
                m.wDataType ,
                m.wDefaultSort,
				m.wAvailableSort
        FROM    [dbo].[mFunctionSort] m
		WHERE @pRowID = 0 OR m.RowID = @pRowID
        RETURN 0
    END
GO
