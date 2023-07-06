SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNotesDtlByRowID] (
/*

	exec [apiGet].[SUNMD_GetMDContactNotesDtlByRowID] 10000000010000

*/	@pRollTranNo	VARCHAR(14),
	@pRowID			BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;
	IF (ISNULL(@pRowID, 0) <> 0)
	BEGIN 
		;WITH cteAllMDContactNotesDtl AS (
		   SELECT emcnd.RowID, emcnd.wMDContactNotesRid, emcnd.wCategory, emcnd.wOption, emcnd.wValue FROM dbo.eMDContactNotesDtl AS emcnd
		   UNION ALL
		   SELECT vmcnd.RowID, vmcnd.wMDContactNotesRid, vmcnd.wCategory, vmcnd.wOption, vmcnd.wValue FROM arch.vwMDContactNotesDtl AS vmcnd 
		), cteOptionList AS (
			Select mlu.RowID, mlu.wType, mlu.wCode, mlu.wTitle
			From  dbo.mLookUp mlu
			Where wType in ('MD_VISFATOR','MD_TRANFOLLOW','MD_SWITCHEDCOMM','MD_SERCOUNTER','MD_IDENTITY')
			AND wActive = 'Y'
		)
		SELECT mdtl.RowID,mdtl.wMDContactNotesRid, mdtl.wCategory,mdtl.wOption, ml.wTitle,mdtl.wValue
		FROM cteAllMDContactNotesDtl AS mdtl
		LEFT JOIN cteOptionList AS ml ON ml.wCode = mdtl.wOption AND ml.wType = mdtl.wCategory
		WHERE (mdtl.wMDContactNotesRid = @pRowID)
	END
	ELSE
    BEGIN
		;WITH cteAllMDContactNotesDtl AS (
		   SELECT emcnd.RowID, emcnd.wMDContactNotesRid, emcnd.wCategory, emcnd.wOption, emcnd.wValue FROM dbo.eMDContactNotesDtl AS emcnd
		   UNION ALL
		   SELECT vmcnd.RowID, vmcnd.wMDContactNotesRid, vmcnd.wCategory, vmcnd.wOption, vmcnd.wValue FROM arch.vwMDContactNotesDtl AS vmcnd 
		), cteOptionList AS (
			Select mlu.RowID, mlu.wType, mlu.wCode, mlu.wTitle
			From  dbo.mLookUp mlu
			Where wType in ('MD_VISFATOR','MD_TRANFOLLOW','MD_SWITCHEDCOMM','MD_SERCOUNTER','MD_IDENTITY')
			AND wActive = 'Y'
		)
		SELECT mdtl.RowID,mdtl.wMDContactNotesRid, mdtl.wCategory,mdtl.wOption, ml.wTitle,mdtl.wValue
		FROM dbo.eMDContactNotes emcn
		inner JOIN cteAllMDContactNotesDtl AS mdtl
			ON mdtl.wMDContactNotesRid = emcn.RowID
		LEFT JOIN cteOptionList AS ml ON ml.wCode = mdtl.wOption AND ml.wType = mdtl.wCategory
		WHERE emcn.wRollTranNo = @pRollTranNo
	END	
END











GO
