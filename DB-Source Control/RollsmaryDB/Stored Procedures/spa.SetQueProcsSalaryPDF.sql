SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsSalaryPDF]
    @pYearMth	   VARCHAR(6),
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN

    SET NOCOUNT ON;

    RETURN;

    DECLARE
	   @sRowID	  BIGINT		= 0,
	   @sLoopStart	  INT		= 1,
	   @sSpParam	  NVARCHAR(MAX),
	   @sAgentCodeIn VARCHAR(14),
	   @sRecCount	  BIGINT		= 0,
	   @sStartRID	  BIGINT		= 0,
	   @sNow		  DATETIME2	= dbo.fnUTC8Now();

    DECLARE @sRtn TABLE (wRowID BIGINT);

    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    WITH cteAgentCodeIn AS
    (
	   SELECT DISTINCT
		  est.wAgentCodeIn
	   FROM dbo.eSettleTran AS est
	   WHERE ISNULL(est.wSettleLineGrp, '') = ''
		    AND est.wStatus = 'O'
		    AND est.wYearMth = @pYearMth
		    AND (	  ISNULL(@pAgentCodeIn, '') = ''
				  OR @pAgentCodeIn = est.wAgentCodeIn
			   )
    )
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wAgentCodeIn),
	   99 AS wCompNo,
	   'SALARYPDF' AS wProcsType,
	   'spq.GetSalaryPDF_ByAgentCodeIn' AS wSpName,
	   '@pAgentCodeIn=''' + wAgentCodeIn + ''', @pYearMth=''' + @pYearMth + ''', @pType=''''' AS wSpParam,
	   'O' AS wStatus,
	   @sNow AS wCrtDt,
	   1000000000 AS wCrtBy,
	   @sNow AS wUpdDt,
	   1000000000 AS wUpdBy,
	   N'' AS wResponse,
	   10 AS wPriority
    INTO #sTemp
    FROM cteAgentCodeIn;

    SELECT @sRecCount = COUNT(*)FROM #sTemp AS ssq;

    EXEC spa.GetRowID_Mut
	   @pCompNo = 99,			-- int
	   @pTableName = 'eQueProcs', -- varchar(50)
	   @pRecNum = @sRecCount,	-- bigint
	   @pReturnRID = @sRowID OUTPUT; -- bigint

    SET @sStartRID = @sRowID - (@sRecCount);

    INSERT INTO dbo.eQueProcs (   RowID,
						    wCompNo,
						    wProcsType,
						    wSpName,
						    wSpParam,
						    wStatus,
						    wCrtDt,
						    wCrtBy,
						    wUpdDt,
						    wUpdBy,
						    wResponse,
						    wPriority
						)
    SELECT
	   @sStartRID + st.wRowNum,
	   st.wCompNo,
	   st.wProcsType,
	   st.wSpName,
	   st.wSpParam,
	   st.wStatus,
	   st.wCrtDt,
	   st.wCrtBy,
	   st.wUpdDt,
	   st.wUpdBy,
	   st.wResponse,
	   st.wPriority
    FROM #sTemp AS st;

    -- WHILE @sLoopStart <= (SELECT COUNT(*)FROM #sTemp AS st)
    -- BEGIN
    -- DECLARE @pReturnRID BIGINT;
    -- EXEC spa.GetRowID 99, 'eQueProcs', @sRowID OUTPUT;

    -- SET @sSpParam = '@pAgentCodeIn=''' + @sAgentCodeIn + ''', @pYearMth=''' + @pYearMth + '''';


    -- INSERT INTO dbo.eQueProcs (   RowID,
    --				   wCompNo,
    --				   wProcsType,
    --				   wSpName,
    --				   wSpParam,
    --				   wStatus,
    --				   wCrtDt,
    --				   wCrtBy,
    --				   wUpdDt,
    --				   wUpdBy,
    --				   wResponse,
    --				   wPriority
    --			    )
    -- VALUES (
    --    @sRowID,					   -- RowID - bigint
    --    99,						   -- wCompNo - int
    --    'SALARYPDF',				   -- wProcsType - varchar(50)
    --    'spq.GetSalaryPDF_ByAgentCodeIn', -- wSpName - varchar(50)
    --    @sSpParam,					   -- wSpParam - nvarchar(max)
    --    'O',						   -- wStatus - varchar(1)
    --    @sNow,					   -- wCrtDt - datetime2(7)
    --    1000000000,				   -- wCrtBy - bigint
    --    @sNow,					   -- wUpdDt - datetime2(7)
    --    1000000000,				   -- wUpdBy - bigint
    --    N'',						   -- wResponse - nvarchar(max)
    --    5						   -- wPriority - int
    --);

    -- INSERT INTO @sRtn (wRowID) VALUES (@sRowID);

    -- SET @sLoopStart = @sLoopStart + 1;
    -- END;

    SELECT @sStartRID + st.wRowNum AS wRowID FROM #sTemp AS st;

    IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
	   DROP TABLE #sTemp;
END;


GO
