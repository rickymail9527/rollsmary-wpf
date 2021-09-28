SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetLargeSizeImages]
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    DECLARE @MaxFileSize FLOAT = 2048.0;

    SELECT
	   ed.RowID,
	   (DATALENGTH(ed.wFileData) / 1024.0) AS wFileSize
    INTO #sAllImage
    FROM RollsMary_Doc.dbo.eDocument AS ed
    WHERE wDocExt IN ('jpeg', 'jpg', 'png')
    AND ed.wStatus = 'A';


    SELECT
	   ed.RowID,
	   ed.wCompNo,
	   ed.wCageCodeIn,
	   ed.wRefTable,
	   ed.wRefRID,
	   ed.wFileDataStreamID,
	   sai.wFileSize,
	   ed.wDocName,
	   ed.wDocExt,
	   ed.wType,
	   ed.wCategory,
	   ed.wDesc,
	   ed.wStatus,
	   ed.wUpdBy,
	   ed.wUpdDt,
	   ed.wSysRemark
    FROM #sAllImage AS sai
    INNER JOIN RollsMary_Doc.dbo.eDocument AS ed ON ed.RowID = sai.RowID
    WHERE sai.wFileSize > @MaxFileSize;

    DROP TABLE #sAllImage;
END;


GO
