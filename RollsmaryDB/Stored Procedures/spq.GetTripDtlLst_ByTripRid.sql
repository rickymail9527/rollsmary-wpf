SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripDtlLst_ByTripRid]
(/*
	版面：行程管理Dtl

	EXEC  [spq].[GetTripDtlLst_ByTripRid] 10000000010010
*/
	@pTripRid  BIGINT
) 
AS
BEGIN
        SET NOCOUNT ON;	  	
		;WITH cteAllTripDtl AS (
			SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM dbo.eTripDtl AS etd WITH (nolock)
			UNION ALL
			SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM arch.vwTripDtl AS vtd WITH (nolock)
		)
		SELECT 	td.RowID
		  ,td.wTripRid
		  ,td.wTableName
		  ,td.wTableRid
		  ,td.wStatus
		  ,td.wUpdby
		  ,td.wUpdDt
		  ,CAST('' AS VARCHAR(50)) AS wRefNo
		  ,CAST('' AS NVARCHAR(100)) AS wRefTitle
		  ,CAST('' AS NVARCHAR(500)) AS wRefRemark
	  FROM  cteAllTripDtl AS td	
	  WHERE wTripRid = @pTripRid;

  END
GO
