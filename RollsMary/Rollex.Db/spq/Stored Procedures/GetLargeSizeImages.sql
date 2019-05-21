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
        DECLARE @MaxFileSize FLOAT = 2014.0;

        SELECT  ed.RowID,
                ed.wCompNo,
                ed.wCageCodeIn,
                ed.wRefTable,
                ed.wRefRID,
                ed.wFileDataStreamID,
                --ed.wFileData,
                ( DATALENGTH(ed.wFileData) / 1024.0 ) AS wFileSize,
                ed.wDocName,
                ed.wDocExt,
                ed.wType,
                ed.wCategory,
                ed.wDesc,
                ed.wStatus,
                ed.wUpdBy,
                ed.wUpdDt,
                ed.wSysRemark
        FROM    RollsMary_Doc.dbo.eDocument AS ed
        WHERE   wDocExt IN ( 'jpeg', 'jpg', 'png' )
                AND ( DATALENGTH(ed.wFileData) / 1024.0 ) > @MaxFileSize;
    END;