SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRoveList] (
    /*
		版面：戶口 --> 巨額報表管理
		exec [spq].[GetRoveList] '',0,'N',NULL,NULL,N'','','',0,N'',20,1
	*/
    @pAgentCodeIn  VARCHAR(14),
    @pCompNo	    INT,
    @pIsBlacklist  CHAR(1)	 = ' ',
    @pFDate	    DATE,
    @pTDate	    DATE,
    @pCustCName    NVARCHAR(30),
    @pCountry	    VARCHAR(20),
    @pSourceOfFund VARCHAR(10),
    @pRowID	    BIGINT	 = 0,
    @pLineGrp	    NVARCHAR(10), --2017-05-12 R#30577 加上wLineGrp處理
    @pPageSize	    INT		 = 20,
    @pPageNum	    INT		 = 1
)
AS
BEGIN



    --SET NOCOUNT ON added to prevent extra result sets from
    --interfering with SELECT statements.
    SET NOCOUNT ON;

    ----dbml
    --DECLARE @RtnResult TABLE (
    --RowID				BIGINT,
    --wCompNo			INT,
    --wAgentCodeIn		VARCHAR(14),
    --wAgentCode_Display	NVARCHAR(30),
    --wTranNo			VARCHAR(14),
    --wCurDateTime		DATETIME2(7),
    --wUpdBy				BIGINT,
    --wUpdByName			NVARCHAR(30),
    --wUsrId		    varchar(15),
    --wUpdDt				DATETIME2(7),
    --wAuthBy			BIGINT,
    --wStatus			CHAR(1),
    --wStatusStr			NVARCHAR(3),
    --wIsVoid			CHAR(1),
    --wIsBlacklist		CHAR(1),
    --wDate				DATE,
	--wTranTime			DATETIME2(7),
	--wCustCName		NVARCHAR(50),	
    --wSourceOfFund		VARCHAR(50),
    --wOtherSourceOfFund	NVARCHAR(50),
    --wRemark			NVARCHAR(200),
    --wStaffNo			VARCHAR(30),
    --wReviewedBy			NVARCHAR(40),
    --wReviewedByStaffNo	VARCHAR(30),
    --wReviewedByStaffTitle NVARCHAR(40),
    --wReviewDate			DATE,
    --wReportNo			VARCHAR(30),
    --wRecordCount		INT
    --);
    --SELECT *
    --FROM @RtnResult;
    --RETURN;


    --INSERT statements
    --FOR PROCEDURE here
    WITH cteAllRoveIdentity AS (
	   SELECT eri.wIsBlacklist, eri.wCName, eri.RowID FROM dbo.eRoveIdentity AS eri
	--    UNION ALL
	--    SELECT vri.wIsBlacklist, vri.wCName, vri.RowID FROM arch.vwRoveIdentity AS vri
    ),
    cteAllRoveTran AS (
	   SELECT  ert.RowID,
			 ert.wCompNo,
			 ert.wAgentCodeIn,
			 ert.wTranNo,
			 ert.wCurDateTime,
			 ert.wUpdBy,
			 ert.wUpdDt,
			 ert.wAuthBy,
			 ert.wStatus,
			 ert.wIsVoid,
			 ert.wDate,
			 ert.wRovePlayerRowId,
			 ert.wRoveAgentRowId,
			 ert.wSourceOfFund,
			 ert.wOtherSourceOfFund,
			 ert.wRemark,
			 ert.wStaffNo,
			 ert.wReviewedBy,
			 ert.wReviewedByStaffNo,
			 ert.wReviewedByStaffTitle,
			 ert.wReviewDate,
			 ert.wReportNo,
			 ert.wHasThirdParty,
			 ert.wTranTime FROM dbo.eRoveTran AS ert
	--    UNION ALL
	--    SELECT vrt.RowID,
	-- 		vrt.wCompNo,
	-- 		vrt.wAgentCodeIn,
	-- 		vrt.wTranNo,
	-- 		vrt.wCurDateTime,
	-- 		vrt.wUpdBy,
	-- 		vrt.wUpdDt,
	-- 		vrt.wAuthBy,
	-- 		vrt.wStatus,
	-- 		vrt.wIsVoid,
	-- 		vrt.wDate,
	-- 		vrt.wRovePlayerRowId,
	-- 		vrt.wRoveAgentRowId,
	-- 		vrt.wSourceOfFund,
	-- 		vrt.wOtherSourceOfFund,
	-- 		vrt.wRemark,
	-- 		vrt.wStaffNo,
	-- 		vrt.wReviewedBy,
	-- 		vrt.wReviewedByStaffNo,
	-- 		vrt.wReviewedByStaffTitle,
	-- 		vrt.wReviewDate,
	-- 		vrt.wReportNo,
	-- 		vrt.wHasThirdParty,
	-- 		vrt.wTranTime FROM arch.vwRoveTran AS vrt
    ),
    tResult AS
    (
	   SELECT
		  ert.RowID,
		  ert.wCompNo,
		  ert.wAgentCodeIn,
		  ma.wAgentCode_Display,
		  ert.wTranNo,
		  ert.wCurDateTime,
		  ert.wUpdBy,
		  mu.wCName AS wUpdByName,
		  mu.wUsrId,
		  ert.wUpdDt,
		  ert.wAuthBy,
		  ert.wStatus,
		  CASE WHEN ert.wStatus = 'C' THEN N'已列印' ELSE N'未列印' END AS wStatusStr,
		  ert.wIsVoid,
		  player.wIsBlacklist,
		  ert.wDate,
		  ert.wTranTime,
		  player.wCName AS wCustCName,
		  ert.wSourceOfFund,
		  ert.wOtherSourceOfFund,
		  ert.wRemark,
		  ert.wStaffNo,
		  ert.wReviewedBy,
		  ert.wReviewedByStaffNo,
		  ert.wReviewedByStaffTitle,
		  ert.wReviewDate,
		  ert.wReportNo,
		  ert.wRovePlayerRowId,
		  ert.wRoveAgentRowId,
		  ert.wHasThirdParty
	   FROM cteAllRoveTran ert
	   LEFT JOIN cteAllRoveIdentity AS player ON ert.wRovePlayerRowId = player.RowID
	   LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
	   LEFT JOIN dbo.mUsr mu ON mu.RowID = ert.wUpdBy
	   WHERE (   @pAgentCodeIn = ''
			   OR @pAgentCodeIn = ert.wAgentCodeIn
		    )
		    AND (	  @pCompNo = ''
				  OR @pCompNo = '0'
				  OR @pCompNo = ert.wCompNo
			   )
		    AND (	  ISNULL(@pIsBlacklist, ' ') = ' '
				  OR @pIsBlacklist = ISNULL(player.wIsBlacklist, 'N')
			   )
		    AND (	  @pFDate IS NULL
				  OR @pFDate <= ert.wDate
			   )
		    AND (	  @pTDate IS NULL
				  OR @pTDate >= ert.wDate
			   )
		    AND (	  ISNULL(@pCustCName, '') = ''
				  OR player.wCName LIKE N'%' + @pCustCName + N'%'
			   )
		    --AND (
		    --	ISNULL(@pCountry,'') = ''
		    --	OR ert.wCountry LIKE '%' + @pCountry + '%'
		    --	)
		    AND (	  ISNULL(@pSourceOfFund, '') = ''
				  OR ert.wSourceOfFund = @pSourceOfFund
			   )
		    AND ert.wIsVoid = 'N'
		    AND (	  ISNULL(@pRowID, 0) = 0
				  OR ert.RowID = @pRowID
			   )
		    AND (	  @pLineGrp = ''
				  OR @pLineGrp IN (ma.wLineGrp, ma.wViewGrp)
			   ) --2017-05-12 R#30577 加上wLineGrp處理
    ),
	    tCount AS
    (
	   SELECT wRecordCount = COUNT(*)FROM tResult
    )
    SELECT
	   tResult.*,
	   tCount.wRecordCount
    FROM tResult,
	    tCount
    ORDER BY tResult.wUpdDt DESC,
		   tResult.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;
GO
