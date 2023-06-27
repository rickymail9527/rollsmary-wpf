SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGenRowIDLst]
(
	/*
		Use with spa.GetRowID_Mut
	*/
    @sLastReturnRID BIGINT,
	@pRecNum INT
)
RETURNS @sList TABLE
(
    RN  INT,
    RID BIGINT
)
AS
BEGIN;

    WITH temp AS
    (
        SELECT 1 AS RN
        UNION ALL
        SELECT t.RN + 1
        FROM temp AS t
        WHERE t.RN < @pRecNum
    )
    INSERT INTO @sList
    (
        RN,
        RID
    )
    SELECT t.RN,
           @sLastReturnRID - @pRecNum + t.RN AS RID
    FROM temp AS t
    OPTION (MAXRECURSION 0);

    RETURN;
END;


GO
