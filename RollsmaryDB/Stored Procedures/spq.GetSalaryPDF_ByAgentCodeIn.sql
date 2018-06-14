SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSalaryPDF_ByAgentCodeIn] (
    @pAgentCodeIn VARCHAR(14),
    @pYearMth	   VARCHAR(6),
    @pType	   VARCHAR(20)
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    SELECT
	   ed.RowID,
	   ed.wCompNo,
	   ed.wCageCodeIn,
	   ed.wRefTable,
	   ed.wRefRID,
	   ed.wFileDataStreamID,
	   ed.wFileData,
	   ed.wDocName,
	   ed.wDocExt,
	   ed.wType,
	   ed.wCategory,
	   ed.wDesc,
	   ed.wStatus,
	   ed.wUpdBy,
	   ed.wUpdDt,
	   ed.wSysRemark
    FROM RollsMary_Doc.dbo.eDocument AS ed
    WHERE ed.wRefRID = @pAgentCodeIn
		AND (   ed.wDocName = @pYearMth
			   OR ISNULL(@pYearMth, '') = ''
		    )
		AND (   ed.wType = @pType
			   OR ISNULL(@pType, '') = ''
		    )
		AND ed.wStatus = 'A';
END;

GO
