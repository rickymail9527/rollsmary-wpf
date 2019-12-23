SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetGroupMarkerSet]
	(
	/*
		版面 : 戶口 -> 外團佔成設定
	*/
		@pAgentCodeIn varchar(14) = '',
		@pCompNo int,
		@pCurrCode varchar(20),
		@pCageCodeIn varchar(14) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT gm.RowID
      ,gm.wCurDateTime
      ,gm.wAgentCodeIn
	  ,ma.wAgentCode_Old AS wAgentCode
      ,gm.wCompNo
      ,gm.wCageCodeIn
      ,gm.wCurrCode
      ,gm.wProfitRate
      ,gm.wStatus
      ,gm.wUpdby
	  ,mu.wCName AS wUpdByCName
      ,gm.wUpdDt
  FROM mGroupMarkerSet gm
  LEFT JOIN mAgent ma on gm.wAgentCodeIn = ma.wAgentCodeIn
  LEFT JOIN mUsr AS mu ON gm.wUpdby = mu.RowID
  WHERE
	(@pAgentCodeIn IS NULL OR @pAgentCodeIn = '' OR gm.wAgentCodeIn = @pAgentCodeIn)
	AND (gm.wCompNo = @pCompNo OR @pCompNo = 0)
	AND (@pCageCodeIn IS NULL OR @pCageCodeIn = '' OR gm.wCageCodeIn = @pCageCodeIn) 
	AND (gm.wCurrCode = @pCurrCode OR @pCurrCode = '')
	AND gm.wStatus = 'A'
END
GO
