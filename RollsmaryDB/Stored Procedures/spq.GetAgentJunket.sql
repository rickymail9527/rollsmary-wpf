SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentJunket]
    @pAgentCodeIn VARCHAR(14),
    @pPageNum AS  INT = 1,
    @pPageSize AS INT = 20
AS
BEGIN
    WITH cteAllAgentJunket AS
    (
	   SELECT  
		  eaj.RowID,
		  eaj.wJoinDate,
		  eaj.wCredit,
		  eaj.wCapital,
		  eaj.wMthInterest,
		  eaj.wTerminateDate,
		  eaj.wJunketID,
		  eaj.wAgentCodeIn
	   FROM dbo.eAgentJunket AS eaj
	   UNION ALL
	   SELECT  
		  vaj.RowID,
		  vaj.wJoinDate,
		  vaj.wCredit,
		  vaj.wCapital,
		  vaj.wMthInterest,
		  vaj.wTerminateDate,
		  vaj.wJunketID,
		  vaj.wAgentCodeIn
	   FROM arch.vwAgentJunket AS vaj
    )
    SELECT
	   a.RowID,
	   --,a.wCompNo
	   --,a.wAgentCodeIn
	   --,a.wJunketID
	   a.wJoinDate,
	   a.wCredit,
	   a.wCapital,
	   a.wMthInterest,
	   a.wTerminateDate,
	   --,a.wStatus
	   --,a.wUpdBy
	   --,a.wUpdDt
	   j.wCName AS wJunketCName
    FROM cteAllAgentJunket AS a
    LEFT JOIN dbo.mJunket AS j ON a.wJunketID = j.RowID
    WHERE a.wAgentCodeIn = @pAgentCodeIn
    ORDER BY a.wJoinDate DESC,
		   a.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;
GO
