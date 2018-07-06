SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDContactNotesDtlLst] (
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

	;WITH cteAllMDContactNotesDtl AS (
	   SELECT emcnd.RowID, emcnd.wMDContactNotesRid, emcnd.wCategory, emcnd.wOption, emcnd.wValue FROM dbo.eMDContactNotesDtl AS emcnd
	   UNION ALL
	   SELECT vmcnd.RowID, vmcnd.wMDContactNotesRid, vmcnd.wCategory, vmcnd.wOption, vmcnd.wValue FROM arch.vwMDContactNotesDtl AS vmcnd 
	),
	cteMDDtl AS (
		SELECT mdtl.RowID,mdtl.wMDContactNotesRid,mdtl.wCategory,mdtl.wOption,mdtl.wValue 
		FROM cteAllMDContactNotesDtl AS mdtl
		WHERE (mdtl.wMDContactNotesRid = @pRefRowID)
	)
	SELECT ISNULL(mdtl.wCategory, ml.wType) AS wCategory,
		   ISNULL(mdtl.wOption,ml.wCode) AS wOption,
		   ml.wTitle, 
		   ml.wSeqNo,
		   ISNULL(mdtl.wMDContactNotesRid,@pRefRowID) AS wMDContactNotesRid, 
		   ISNULL(mdtl.wValue,'N') wValue,
		   mdtl.RowID
		FROM dbo.mLookUp AS ml LEFT JOIN
			 cteMDDtl AS mdtl  ON ml.wType = mdtl.wCategory AND mdtl.wOption = ml.wCode 
		WHERE
		 --ml.wType IN ('MD_VISFATOR','MD_TRANFOLLOW','MD_SERCOUNTER','MD_SWITCHEDCOMM','MD_IDENTITY') AND
		  ml.wType IN ('MD_VISFATOR','MD_TRANFOLLOW','MD_SERCOUNTER','MD_SWITCHEDCOMM','MD_IDENTITY') AND
			 ml.wActive ='Y'
		ORDER BY ml.wType,ml.wSeqNo

END




GO
