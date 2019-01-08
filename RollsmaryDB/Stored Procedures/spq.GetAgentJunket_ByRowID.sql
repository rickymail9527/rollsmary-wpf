SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentJunket_ByRowID] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllAgentJunket AS
    (
	   SELECT
		  eaj.RowID,
		  eaj.wCompNo,
		  eaj.wJoinDate,
		  eaj.wCredit,
		  eaj.wCapital,
		  eaj.wMthInterest,
		  eaj.wTerminateDate,
		  eaj.wJunketID,
		  eaj.wAgentCodeIn,
		  eaj.wStatus,
		  eaj.wUpdBy,
		  eaj.wUpdDt
	   FROM dbo.eAgentJunket AS eaj
	   UNION ALL
	   SELECT
		  vaj.RowID,
		  vaj.wCompNo,
		  vaj.wJoinDate,
		  vaj.wCredit,
		  vaj.wCapital,
		  vaj.wMthInterest,
		  vaj.wTerminateDate,
		  vaj.wJunketID,
		  vaj.wAgentCodeIn,
		  vaj.wStatus,
		  vaj.wUpdBy,
		  vaj.wUpdDt
	   FROM arch.vwAgentJunket AS vaj
    )
    SELECT
	   RowID,
	   wCompNo,
	   wAgentCodeIn,
	   wJunketID,
	   wJoinDate,
	   wCredit,
	   wCapital,
	   wMthInterest,
	   wTerminateDate,
	   wStatus,
	   wUpdBy,
	   wUpdDt
    FROM cteAllAgentJunket
    WHERE RowID = @pRowID;
END;
GO
