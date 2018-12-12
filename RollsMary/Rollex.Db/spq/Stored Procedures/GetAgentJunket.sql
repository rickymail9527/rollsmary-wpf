CREATE PROCEDURE [spq].[GetAgentJunket]
	@pAgentCodeIn VARCHAR(14),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
AS
BEGIN
	SELECT 
	   a.RowID
      --,a.wCompNo
      --,a.wAgentCodeIn
      --,a.wJunketID
      ,a.wJoinDate
      ,a.wCredit
      ,a.wCapital
      ,a.wMthInterest
      ,a.wTerminateDate
      --,a.wStatus
      --,a.wUpdBy
      --,a.wUpdDt
	  ,j.wCName AS wJunketCName
  FROM [dbo].[eAgentJunket] AS a LEFT JOIN 
		[dbo].[mJunket] AS j ON a.wJunketID = j.RowID
	WHERE a.wAgentCodeIn = @pAgentCodeIn
	ORDER BY a.wJoinDate DESC,a.RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
