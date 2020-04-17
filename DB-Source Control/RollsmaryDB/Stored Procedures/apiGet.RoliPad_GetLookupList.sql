SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

create PROCEDURE [apiGet].[RoliPad_GetLookupList]
(
	@pType VARCHAR(15),
	@pUsrLineGrp NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;			
	
	SELECT 
		mlu.RowID, 
		mlu.wType, 
		mlu.wCode, 
		mlu.wSeqNo, 
		mlu.wTitle, 
		mlu.wDescr, 
		mlu.wActive, 
		mlu.wUpdBy, 
		mlu.wUpdDt,
		mlu.wUserLineGrp, 
		mlu.wParentCode, 
		mlu.wCanEdit, 
		mlu.wCanSelect 
	FROM dbo.mLookUp mlu
	WHERE 
		wActive = 'Y'
		AND (@pUsrLineGrp = 'ALL' OR @pUsrLineGrp = mlu.wUserLineGrp)
		AND mlu.wType LIKE @pType + '%'
	ORDER BY mlu.wSeqNo
	
END





GO
