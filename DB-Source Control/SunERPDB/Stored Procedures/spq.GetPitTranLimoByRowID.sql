SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranLimoByRowID]
	/*
		exec [spq].[GetPitTranLimoByRowID] 999900001
	*/
	@pPitTranLimoRID		BIGINT 

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 	@sPitTranLimoRID		BIGINT  = @pPitTranLimoRID

	--DECLARE @sResult TABLE (
	--	RowID				BIGINT,
	--	LimoTranNo			VARCHAR(20),
	--	AgentCodeIn			VARCHAR(14),
	--	AgentCode			NVARCHAR(20),
	--	AgentCodeDisplay	NVARCHAR(100),	
	--	BookingDT			DATETIME2(7),
	--	CustName			NVARCHAR(50),	
	--	BookingCustName		NVARCHAR(50),
	--	BookingTelNo		VARCHAR(30),
	--  RequestUsrRID		BIGINT,
	--  RequestUsrName		NVARCHAR(50),
	--	PointName			NVARCHAR(200),
	--	CustType			VARCHAR(10),
	--	Remark				NVARCHAR(50),
	--	OrderRID			BIGINT,
	--	RecStatus			CHAR(1),
	--	UpdBy				BIGINT,
	--  UpdDT				DATETIME2(7)
	--)
	/*SELECT * FROM @sResult AS sr;
	RETURN;
	--*/

	CREATE TABLE #sPitTranLimoDtlTmpList (
		RowID				BIGINT,
		LimoTranNo			VARCHAR(20),
		AgentCodeIn			VARCHAR(14),
		AgentCode			NVARCHAR(20),
		AgentCodeDisplay	NVARCHAR(100),	
		BookingDT			DATETIME2(7),
		CustName			NVARCHAR(50),	
		BookingCustName		NVARCHAR(50),
		BookingTelNo		VARCHAR(30),
		RequestUsrRID		BIGINT,
		RequestUsrName		NVARCHAR(50),
		CustType			VARCHAR(10),
		Remark				NVARCHAR(50),
		OrderRID			BIGINT,
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7)
	)


	CREATE TABLE #sLimoDtlPointName (
		PitTranLimoRID				BIGINT,
		PointName			NVARCHAR(200)
	)

	INSERT INTO #sPitTranLimoDtlTmpList
	(
	    RowID,
	    LimoTranNo,
	    AgentCodeIn,
	    AgentCode,
	    AgentCodeDisplay,
	    BookingDT,
		CustName,
	    BookingCustName,
	    BookingTelNo,
	    RequestUsrRID,
	    RequestUsrName,
	    CustType,
		Remark,
		OrderRID,
	    RecStatus,
		UpdBy,
		UpdDT
	)
	SELECT 
		ptl.RowID,
		ptl.LimoTranNo,
		ma.wAgentCodeIn,
		ma.wAgentCode,
		ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END ,
		ptl.BookingDT,
		ptl.CustName,
		ptl.BookingCustName,
	    ptl.BookingTelNo,
	    ptl.RequestUsrRID,
		ISNULL(mu.wCName, ''),
		ptl.CustType,
		ptl.Remark,
		ptl.OrderRID,
		ptl.RecStatus,
		ptl.UpdBy,
		ptl.UpdDT
	FROM dbo.PitTranLimo ptl
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptl.BookingAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ptl.RequestUsrRID
	WHERE ptl.RowID = @sPitTranLimoRID


	INSERT INTO #sLimoDtlPointName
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
                FROM dbo.PitTranLimoDtl ST1
                WHERE ST1.PitTranLimoRID = ST2.PitTranLimoRID
				AND ST1.pittranLimoRID = @sPitTranLimoRID
                ORDER BY ST1.SeqNo, ST1.PitTranLimoRID
                FOR XML PATH ('')
            ) [PointName]
        FROM dbo.PitTranLimoDtl ST2
    ) [Main]

	SELECT 
	sptltl.RowID,
	sptltl.LimoTranNo,
	sptltl.AgentCodeIn,
	sptltl.AgentCode,
	sptltl.AgentCodeDisplay,
	sptltl.BookingDT,
	sptltl.CustName,
	sptltl.BookingCustName,
	sptltl.BookingTelNo,
	sptltl.RequestUsrRID,
	sptltl.RequestUsrName,
	sptltl.CustType,
	sptltl.Remark,
	slapn.PointName,
	sptltl.OrderRID,
	sptltl.RecStatus,
	sptltl.UpdBy,
	sptltl.UpdDT
	FROM #sPitTranLimoDtlTmpList sptltl	
	INNER JOIN #sLimoDtlPointName slapn ON slapn.PitTranLimoRID = sptltl.RowID 
	 


	IF OBJECT_ID('tempdb..#sPitTranLimoDtlTmpList') IS NOT NULL 
		DROP TABLE #sPitTranLimoDtlTmpList
	IF OBJECT_ID('tempdb..#sLimoDtlPointName') IS NOT NULL 
		DROP TABLE #sLimoDtlPointName


		
END















GO
