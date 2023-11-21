SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRSuccess] ( @pRowID bigint )
AS
    SET NOCOUNT ON;
    SELECT  ivr.RowID,
			ivr.wAgentCodeIn,
			ivr.wUpdBy,
            ivr.wUpdDt
    FROM    eIVRSuccess ivr
    WHERE   RowID = @pRowID;

    --RETURN 0;

GO
