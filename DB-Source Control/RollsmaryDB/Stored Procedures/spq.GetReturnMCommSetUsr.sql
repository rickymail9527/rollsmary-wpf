SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetReturnMCommSetUsr]
	@pYearMth AS VARCHAR(6) = NULL
AS
BEGIN

/*
	exec [spq].[GetReturnMCommSetUsr] ''
*/
	SET NOCOUNT ON;

	SELECT comm_usr.[RowID]
      ,comm_usr.[wYearMth]
      ,comm_usr.[wUsrRid]
      ,comm_usr.[wCommRate]
      ,comm_usr.[wStatus]
      ,comm_usr.[wUpdBy]
      ,comm_usr.[wUpdDt]
	 ,u.wCName
	 ,u.wUsrId
	  ,updtBy.wCName AS wUpdByCName
  FROM [eReturnMCommSet_Usr] comm_usr 
  LEFT JOIN dbo.mUsr u ON comm_usr.wUsrRid = u.RowID
  LEFT JOIN dbo.mUsr updtBy ON comm_usr.wUpdBy = updtBy.RowID
  WHERE 
    (ISNULL(@pYearMth,'') = '' or comm_usr.wYearMth = @pYearMth ) AND
    comm_usr.wstatus = 'A'

END

GO
