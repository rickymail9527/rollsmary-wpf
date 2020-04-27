SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranLimoList]
	/*
		exec [spq].[GetPitTranLimoList] 80, '8000000001'
	*/
	@pCompNo		INT,
	@pCageCodeIn	varchar(14)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	varchar(14) = @pCageCodeIn

	--DECLARE @sResult TABLE (
	--	RowID				BIGINT,
	--	LimoTranNo			VARCHAR(20),
	--	AgentCodeIn			VARCHAR(14),
	--	AgentCode			NVARCHAR(20),
	--	AgentCodeDisplay	NVARCHAR(100),	
	--	BookingDT			DATETIME2(7),
	--	PointName			NVARCHAR(200),
	--	UpdBy				BIGINT,
	--	UpdDT				DATETIME2(7),
	--	OrderRID			BIGINT,
	--	RecStatus			CHAR(1)
	--)
	/*SELECT * FROM @sResult AS sr;
	RETURN;
	--*/

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();
	CREATE TABLE #sPitTranLimoTmpList (
		RowID				BIGINT,
		LimoTranNo			VARCHAR(20),
		AgentCodeIn			VARCHAR(14),
		AgentCode			NVARCHAR(20),
		AgentCodeDisplay	NVARCHAR(100),	
		BookingDT			DATETIME2(7),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		OrderRID			BIGINT,
		RecStatus			CHAR(1)
	)

	CREATE TABLE #sLimoPointName (
		PitTranLimoRID				BIGINT,
		SeqNo INT,
		PointName			NVARCHAR(200)
	)

	CREATE TABLE #sLimoAllPointName (
		PitTranLimoRID				BIGINT,
		PointName			NVARCHAR(200)
	)

	INSERT INTO #sPitTranLimoTmpList
	(
	    RowID,
	    LimoTranNo,
	    AgentCodeIn,
	    AgentCode,
	    AgentCodeDisplay,
	    BookingDT,
		UpdBy,
		UpdDT,
		OrderRID,
	    RecStatus
	)
	SELECT 
		ptl.RowID,
		ptl.LimoTranNo,
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END ,
		ptl.BookingDT,
		ptl.UpdBy,
		ptl.UpdDT,
		ptl.OrderRID,
		ptl.RecStatus
	FROM dbo.PitTranLimo ptl
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptl.BookingAgentCodeIn
	WHERE ptl.CompNo = @sCompNo AND ptl.CageCodeIn = @sCageCodeIn


	INSERT INTO #sLimoPointName
	(
	    PitTranLimoRID,
	    SeqNo,
	    PointName
	)
	SELECT ptld.PitTranLimoRID,
	ptld.SeqNo,
	ptld.PointName
	FROM dbo.PitTranLimoDtl ptld
	INNER JOIN #sPitTranLimoTmpList sptltl ON sptltl.RowID = ptld.PitTranLimoRID

	INSERT INTO #sLimoAllPointName
	(
	    PitTranLimoRID,
	    PointName
	)
	SELECT Main.PitTranLimoRID,
       LEFT(Main.PointName,Len(Main.PointName)-1) As "PointName"
FROM
    (
        SELECT DISTINCT ST2.PitTranLimoRID, 
            (
                SELECT ST1.PointName + ',' AS [text()]
                FROM #sLimoPointName ST1
                WHERE ST1.PitTranLimoRID = ST2.PitTranLimoRID
                ORDER BY ST1.SeqNo, ST1.PitTranLimoRID
                FOR XML PATH ('')
            ) [PointName]
        FROM #sLimoPointName ST2
    ) [Main]

	
  	;WITH cteExpiredRequest AS (
		SELECT sptltl.RowID FROM #sPitTranLimoTmpList sptltl
		WHERE sptltl.UpdDT < DATEADD(DAY, -1, @sNow) AND (sptltl.RecStatus = 'T' OR sptltl.RecStatus = 'C' OR sptltl.RecStatus = 'R')
	)	
	DELETE sptltl
	FROM #sPitTranLimoTmpList sptltl
	INNER JOIN cteExpiredRequest cer
		ON cer.RowID = sptltl.RowID

	SELECT 
	sptltl.RowID,
	sptltl.LimoTranNo,
	sptltl.AgentCodeIn,
	sptltl.AgentCode,
	sptltl.AgentCodeDisplay,
	sptltl.BookingDT,
	slapn.PointName,
	sptltl.UpdBy,
	sptltl.UpdDT,
	sptltl.OrderRID,
	sptltl.RecStatus
	FROM #sPitTranLimoTmpList sptltl	
	INNER JOIN #sLimoAllPointName slapn ON slapn.PitTranLimoRID = sptltl.RowID
	ORDER BY sptltl.LimoTranNo DESC
	 
	 
	

	IF OBJECT_ID('tempdb..#sPitTranLimoTmpList') IS NOT NULL 
		DROP TABLE #sPitTranLimoTmpList
	IF OBJECT_ID('tempdb..#sLimoPointName') IS NOT NULL 
		DROP TABLE #sLimoPointName
	IF OBJECT_ID('tempdb..#sLimoAllPointName') IS NOT NULL 
		DROP TABLE #sLimoAllPointName


		
END















GO
