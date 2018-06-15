CREATE  PROCEDURE [spq].[GetMDContactNotesDtlLst] (
/*
	版面:	場面管理->客戶接待確認界面->MD駐場接觸/MD原進場接觸
	Remark:
	exec [spq].[GetMDContactNotesDtlLst]  27000000010002

*/

	@pRefRowID BIGINT 
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pRefRowID = ISNULL(@pRefRowID,0)

	;WITH cteMDDtl AS (
		SELECT mdtl.RowID,mdtl.wMDContactNotesRid,mdtl.wCategory,mdtl.wOption,mdtl.wValue 
		FROM eMDContactNotesDtl AS mdtl
		WHERE (@pRefRowID= 0 OR mdtl.wMDContactNotesRid = @pRefRowID)
	)
	SELECT 	ml.wType,ml.wTitle,ml.wCode,ml.wSeqNo,mdtl.RowID,mdtl.wMDContactNotesRid,mdtl.wCategory,mdtl.wOption,mdtl.wValue
	FROM dbo.mLookUp AS ml
	LEFT JOIN  cteMDDtl AS mdtl  ON ml.wType = mdtl.wCategory AND mdtl.wOption = ml.wCode 
	WHERE ml.wType IN ('MD_VISFATOR','MD_TRANFOLLOW','MD_SERCOUNTER','MD_SWITCHEDCOMM','MD_IDENTITY') AND
		  ml.wActive ='Y'
	ORDER BY ml.wType,ml.wSeqNo

END



GO


