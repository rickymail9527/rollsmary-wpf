SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetImagesWithoutThumb]
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --DECLARE @sRtn TABLE (
	   --RowID			  BIGINT,
	   --wCompNo		  INT,
	   --wCageCodeIn	  VARCHAR(14),
	   --wRefTable		  VARCHAR(50),
	   --wRefRID		  BIGINT,
	   --wFileDataStreamID UNIQUEIDENTIFIER,
	   --wDocName		  NVARCHAR(100),
	   --wDocExt		  VARCHAR(5),
	   --wType			  VARCHAR(20),
	   --wCategory		  VARCHAR(20),
	   --wDesc			  NVARCHAR(100),
	   --wStatus		  CHAR(1) NOT NULL,
	   --wUpdBy		  BIGINT,
	   --wUpdDt		  DATETIME2(7),
	   --wSysRemark		  NVARCHAR(200),
	   --wGuid			  VARCHAR(30),
	   --wSizeType		  CHAR(1) NOT NULL,
	   --wUpdByCName	  NVARCHAR(30)
    --);

    --SELECT * FROM @sRtn AS sr; RETURN;

    DECLARE
	   @sDbName AS VARCHAR(100),
	   @sSql AS	NVARCHAR(MAX);

    SELECT @sDbName = DB_NAME();

/*
    SET @sSql
	   = 'SELECT TOP 1000
	   ed.RowID,
	   ed.wCompNo,
	   ed.wCageCodeIn,
	   ed.wRefTable,
	   ed.wRefRID,
	   ed.wFileDataStreamID,
	   ed.wDocName,
	   ed.wDocExt,
	   ed.wType,
	   ed.wCategory,
	   ed.wDesc,
	   ed.wStatus,
	   ed.wUpdBy,
	   ed.wUpdDt,
	   ed.wSysRemark,
	   ed.wGuid,
	   ed.wSizeType
    FROM ' + @sDbName + '_Doc.dbo.eDocument AS ed
    WHERE wDocExt IN (''jpeg'', ''jpg'', ''png'')
		AND ed.wStatus = ''A''
		AND ed.wSizeType = ''O''
		AND ISNULL(ed.wGuid, '''') = ''''';

    EXEC sp_executesql @sSql;
	*/

	CREATE TABLE #tmpAgentCodeIn(
	wAgentCodeIn varchar(14)
	)
	
	INSERT INTO #tmpAgentCodeIn
	(
	    wAgentCodeIn
	)
	SELECT wAgentCodeIn 
	FROM dbo.mAgentFollow maf
	--WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
	GROUP BY maf.wAgentCodeIn
	
	SELECT TOP 10 ed.RowID,
		   ed.wCompNo,
		   ed.wCageCodeIn,
		   ed.wRefTable,
		   ed.wRefRID,
		   ed.wFileDataStreamID,
		   ed.wDocName,
		   ed.wDocExt,
		   ed.wType,
		   ed.wCategory,
		   ed.wDesc,
		   ed.wStatus,
		   ed.wUpdBy,
		   ed.wUpdDt,
		   ed.wSysRemark,
		   ed.wGuid,
		   ed.wSizeType
		   --count(ed.RowID) 
	FROM #tmpAgentCodeIn taci
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = taci.wAgentCodeIn
	LEFT JOIN RollsMary_Doc.dbo.eDocument ed ON ed.wRefRID = ma.RowID AND ed.wRefTable = 'mAgent'
	 WHERE ed.wDocExt IN ('jpeg', 'jpg', 'png')
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'O'
			AND ISNULL(ed.wGuid, '') = ''
			AND ed.wType = 'PHOTO'
	
	IF OBJECT_ID('tempdb..#tmpAgentCodeIn') IS NOT NULL
		DROP TABLE #tmpAgentCodeIn
	
	IF OBJECT_ID('tempdb..#tmpAgentCodeIn') IS NOT NULL
		DROP TABLE #tmpAgentCodeIn
END;




GO
