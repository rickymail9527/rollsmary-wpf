SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramByGroup]
    @pGroupName    NVARCHAR(200)='',
	@pRefNo	       VARCHAR(14)='',
	@pProgramName  NVARCHAR(20)='',
	@pCurrCode     VARCHAR(3) = '', 
	@pCapitalAmt   NUMERIC(18,4)=0,
	@pGroupRecStatus    CHAR(1) = 'N', -- N - All 
	@pProgramRecStatus  CHAR(1) = 'N', -- N - All
	@pShowType	   VARCHAR(5)='',
	@pCapitalType   VARCHAR(10)='',
	@pStartDate		DATE,
	@pEndDate       DATE,
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sGroupName    NVARCHAR(200)= @pGroupName,
        @sRefNo        VARCHAR(14) = @pRefNo,
		@sProgramName  NVARCHAR(20)= @pProgramName,
		@sCurrCode     VARCHAR(3)= @pCurrCode,
		@sCapitalAmt   NUMERIC(18,4)     = @pCapitalAmt,
	    @sGroupRecStatus    CHAR(1)     = @pGroupRecStatus,
		@sProgramRecStatus    CHAR(1)    = @pProgramRecStatus,
		@sShowType     VARCHAR(5)  = @pShowType,
		@sCapitalType  VARCHAR(10) =	@pCapitalType,
		@sStartDate    DATE =	@pStartDate,
		@sEndDate      DATE =	@pEndDate,
		@sPageSize     INT  = @pPageSize,
		@sPageNum      INT =  @pPageNum;
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,    
		ProgramGroupRID     BIGINT,
		RefNo               VARCHAR(14),
		ProgramName         NVARCHAR(20),
		RecStatus           CHAR(1),
		CurrCode            VARCHAR(3),
		ShowType            VARCHAR(5),
		CapitalType         VARCHAR(10),
		CapitalAmt          NUMERIC(18,4),
	    GroupName           NVARCHAR(200),
		StartDate           DATE,
	    EndDate             DATE
	)
	--*/
	WITH cteResult AS (
    SELECT ISNULL(p.RowID,0) AS RowID,    
		   pg.RowID AS ProgramGroupRID,
		   ISNULL(p.RefNo,'') AS RefNo,
		   ISNULL(p.ProgramName,'') AS ProgramName,
		   ISNULL(p.CurrCode,'') AS CurrCode,
		   ISNULL(p.ShowType,'') AS ShowType,
		   ISNULL(p.CapitalType,'') AS CapitalType,
		   ISNULL(p.CapitalAmt,0) AS CapitalAmt,
		   pg.RecStatus AS GroupRecStatus,
		   ISNULL(p.RecStatus,'') AS ProgramRecStatus,
		   pg.GroupName,
		   pg.StartDate,
		   pg.EndDate
		   --pg.CrtTimestamp
	FROM dbo.ProgramGroup pg
	left JOIN dbo.Program p ON  pg.RowID = p.ProgramGroupRID 
	WHERE 
		(@sGroupName = '' OR (@sGroupName<>'' AND pg.GroupName LIKE '%' + @sGroupName+'%'))
		AND (@sRefNo = '' OR p.RefNo = @sRefNo)
		AND (@sProgramName = '' OR (@sProgramName<>'' AND p.ProgramName LIKE '%' + @sProgramName+'%'))
		AND (@sCurrCode = '' OR p.CurrCode = @sCurrCode)
		AND (@sCapitalAmt = 0 OR p.CapitalAmt <= @sCapitalAmt)
		AND (@sGroupRecStatus = 'N' OR pg.RecStatus =  @sGroupRecStatus)
		AND (@sProgramRecStatus = 'N' OR p.RecStatus = @sProgramRecStatus)
		AND (@sShowType = '' OR p.ShowType = @sShowType)
		AND (@sCapitalType = '' OR p.CapitalType = @sCapitalType)
		AND ((pg.StartDate >= @sStartDate AND pg.EndDate <= @sEndDate) or
	   (pg.StartDate >= @sStartDate AND ISNULL(@sEndDate,'')='') or
	   (ISNULL(@sStartDate,'')='' AND pg.EndDate <= @sEndDate) OR
       (ISNULL(@sStartDate,'') = '' AND ISNULL(@sEndDate,'')='')
	   )
		--ORDER BY p.RowID
   -- OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  --FETCH NEXT @sPageSize ROWS ONLY
    ),
	cteResultCount AS (
	  SELECT Count(DISTINCT(cteResult.ProgramGroupRID)) AS TotalCount
	  FROM cteResult
	),cteProgramGroup AS 
	 (SELECT DISTINCT(cteResult.ProgramGroupRID) AS ProgramGroupRID
		FROM cteResult,cteResultCount
		  ORDER BY cteResult.ProgramGroupRID desc
          OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY
	 )

	--SELECT cteResult.*, TotalCount
	--	FROM cteResult,cteResultCount
	--	  ORDER BY cteResult.ProgramGroupRID
 --         OFFSET @sPageSize * (@sPageNum - 1) ROWS
	--	  FETCH NEXT @sPageSize ROWS ONLY;
	 SELECT rtn.*,(SELECT TotalCount FROM cteResultCount) AS TotalCount  FROM 
	 cteResult rtn
	 INNER JOIN cteProgramGroup rtnGroup 
	 ON rtn.ProgramGroupRID = rtnGroup.ProgramGroupRID
	   
END


GO
