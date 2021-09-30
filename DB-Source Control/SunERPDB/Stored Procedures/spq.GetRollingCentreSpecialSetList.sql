SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetRollingCentreSpecialSetList] (
/*
  版面： 系統-->[一條龍]一條龍後特別轉碼設定
  Remark: OP#25772 Feature 

  exec [spq].[GetRollingCentreSpecialSetList]  '',''
*/
	
	@pAgentCodeIn varchar(14) = '',
	@pRecStatus char(1) = '' -- N = All, A = Available , T = terminate
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT rcss.RowID
      ,rcss.CrtTimestamp
      ,rcss.AgentCodeIn
      ,rcss.IncludeType
      ,rcss.RecStatus
      ,rcss.UpdBy
      ,rcss.UpdDT,
	  ma.wAgentCode_Display AS AgentCode_Display,
	  ma.wCName AS AgentCName,
	  mu.wCName AS UpdByCName
   FROM [dbo].[RollingCentreSpecialSet] rcss
     LEFT JOIN RollsMary.dbo.mAgent ma on rcss.AgentCodeIn = ma.wAgentCodeIn
	  LEFT JOIN RollsMary.dbo.mUsr AS mu ON rcss.UpdBy = mu.RowID
	  WHERE
		(ISNULL(@pAgentCodeIn,'') = '' OR rcss.AgentCodeIn = @pAgentCodeIn) AND
		(ISNULL(@pRecStatus,'') IN( 'N','') OR rcss.RecStatus = @pRecStatus)
	  ORDER BY rcss.UpdDT desc


END
GO
