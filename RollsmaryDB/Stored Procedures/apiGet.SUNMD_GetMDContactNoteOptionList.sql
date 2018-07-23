SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNoteOptionList]	
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetMDContactNoteOptionList]
*/
AS
BEGIN
	SET NOCOUNT ON

	Select mlu.RowID, mlu.wType, mlu.wCode, mlu.wTitle
	From  dbo.mLookUp mlu
	Where wType in ('MD_VISFATOR','MD_TRANFOLLOW','MD_SWITCHEDCOMM','MD_SERCOUNTER','MD_IDENTITY')
	AND wActive = 'Y'
END


GO
