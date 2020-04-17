SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUDial]
    @pRowID BIGINT
AS
BEGIN
    --exec [spq].[GetIOUDial] 87

    SET NOCOUNT ON

    SELECT eioud.RowID
        ,eioud.wCurDateTime
        ,eioud.wCurrCode
        ,eioud.wAmount
        ,eioud.wUpdBy
        ,eioud.wUpdDt
        ,eioud.wGuid
        ,eioud.wAgentCodeIn
        ,ma.wType AS wType
    FROM dbo.eIOUDial eioud
    LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = eioud.wAgentCodeIn
    WHERE eioud.RowID = @pRowID
END
GO
