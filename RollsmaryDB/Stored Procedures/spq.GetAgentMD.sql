SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentMD]
	(
	/*
		版面 : 市場部 -> MD公司卡
	*/
		@pAgentCodeIn varchar(14) = '',
		@pStatus char(1) = '' -- N = All, A = Available , T = terminate
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT amd.RowID
      ,amd.wAgentCodeIn
	  ,ma.wAgentCode_Display
	  ,ma.wCName
      ,amd.wCurDateTime
	  ,amd.wStatus
      ,amd.wUpdBy
      ,amd.wUpdDt
	  ,mu.wCName AS wUpdByCName
	  ,amd.wType
  FROM mAgentMD amd
  LEFT JOIN mAgent ma on amd.wAgentCodeIn = ma.wAgentCodeIn
  LEFT JOIN mUsr AS mu ON amd.wUpdby = mu.RowID
  WHERE
	(ISNULL(@pAgentCodeIn,'') = '' OR amd.wAgentCodeIn = @pAgentCodeIn) AND
	(ISNULL(@pStatus,'N') = 'N' OR amd.wStatus = @pStatus)
  ORDER BY amd.wUpdDt desc
END

GO
