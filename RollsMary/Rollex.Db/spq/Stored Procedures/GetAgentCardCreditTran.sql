CREATE PROCEDURE [spq].[GetAgentCardCreditTran]
/*
	版面：會員卡管理->會員卡臨時信用額
	EXEC [spq].[GetAgentCardCreditTran] '1000003897',20,1
*/
	@pCardCodeIn VARCHAR(14),
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
	SELECT [RowID]
      ,[wCardCodeIn]
      ,[wYear]
      ,[wMonth]
      ,[wCreditAmt]
      ,[wUpdBy]
      ,[wUpdDt]
  FROM  [dbo].[eAgentCardCreditTran] AS ac
  WHERE	ac.wCardCodeIn = @pCardCodeIn)
  ,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
  order by wYear desc, wMonth desc OFFSET @pPageSize * (@pPageNum - 1) ROWS

  FETCH NEXT @pPageSize ROWS ONLY
END
