SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranForLog] (
/*

*/

	@pPitTranRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 	@sPitTranRID BIGINT = @pPitTranRID

	CREATE TABLE #sCustName_Log (
	CustName nvarchar(50)
	)

	CREATE TABLE #sAuthName_Log (
	AuthName nvarchar(50)
	)



	CREATE TABLE #sResult_Log (
		RowID  BIGINT,
		PitTranRID  BIGINT,
		CompNo  INT,
		CageCodeIn  varchar(14),
		AgentCodeIn  varchar(14),
		UUID  varchar(30),
		PitAuthType  varchar(10),
		AgentType  varchar(15),
		TableRID  BIGINT,
		SeatType  varchar(5),
		SeatID   INT,
		SeatStatus CHAR(1),
		CapitalRemark   nvarchar(1000),
		LeaveRemark   nvarchar(400),
		CurrCode   varchar(3),
		WinLoss   numeric(18, 4),
		RollingAmt   numeric(18, 4),
		TableAmt   numeric(18, 4),
		TmpTableAmt   numeric(18, 4),
		TableUpAmt   numeric(18, 4),
		AuthName   nvarchar(50),
		CustName   nvarchar(50),
		FromFollowBy BIGINT,
		ToFollowBy BIGINT,
		OperateType   varchar(5),
		Remark   Nvarchar(500),
		SMSRemark   Nvarchar(500),
		FollowBy   BIGINT,
		UpdBy   BIGINT,
		UpdDT   datetime2(7),
		StartDT   datetime2(7),
		EndDT   datetime2(7),
		PitStatus CHAR(1),
		CustNickName NVARCHAR(50), -- added on 10/02/2020
		CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
		ChangeSeatType CHAR(1), -- added on 18/02/2020
		CustBirthDate DATE, -- added on 29/06/2020
		CustType VARCHAR(10) -- added on 29/06/2020
		)

	CREATE TABLE #sPitCapital_Log (
		PitTranRID				BIGINT,
		CapitalAmt				NUMERIC(18,4), -- added on 18/02/2020
		CapitalDisplay			NVARCHAR(1000)
	)

	
	CREATE TABLE #sPitLeave_Log (
		PitTranRID		BIGINT,		
		LeaveDisplay	NVARCHAR(2000)
	)

	CREATE TABLE #sPitTranCust_Log (
		PitTranRID BIGINT,
		CustName nvarchar(50),
		AgentType varchar(15),
		CustType varchar(10),
		CustNickName NVARCHAR(50),
		CustBirthDate DATE,
		IsCust CHAR(1)
	)
	DECLARE 
	@sAuthName NVARCHAR(150),
	@sCustName NVARCHAR(150),
	@sCustBirthDate DATE,
	@sCustType VARCHAR(10)


		-- 拎本金
	;WITH cteCapitalRemark AS (		
		SELECT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.PitTranRID = @sPitTranRID
			AND ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
			
	)			
	INSERT INTO #sPitCapital_Log
	(
		PitTranRID,
		CapitalAmt, -- added on 18/02/2020
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		SUM(clr.Amt) AS CapitalAmt,
		STRING_AGG(clr.AmtDisplay, N' + ' ) AS CapitalDisplay
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	--UPDATE srll SET srll.CapitalDisplay = LEFT(srll.CapitalDisplay, LEN(srll.CapitalDisplay)-1)
	--FROM #sPitCapital_Log srll
	--WHERE LEN(srll.CapitalDisplay) > 2


	;WITH cteLeaveRemark AS (
		SELECT
			ptc.PitTranRID,
			ISNULL(lui.Title, '') + CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui2.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.LeaveAction
			AND lui.RecType = 'PIT_LEAVE_ACTION'
		LEFT JOIN dbo.LookUpItem lui2
			ON lui2.RecCode = ptc.AmtType
			AND lui2.RecType = 'PIT_LEAVE_TYPE'
		WHERE 
			ptc.PitTranRID = @sPitTranRID
			AND ptc.RecStatus = 'A'
			AND ptc.RecType = 'LEAVE'

	)
	INSERT INTO #sPitLeave_Log
	(
	    PitTranRID,
	    LeaveDisplay
	)
	SELECT 
		clr.PitTranRID,
		STRING_AGG(clr.AmtDisplay, N' + ' ) AS LeaveDisplay
	FROM cteLeaveRemark clr
	GROUP BY clr.PitTranRID





	INSERT INTO #sPitTranCust_Log
	(
		PitTranRID,
	    CustName,
	    AgentType,
	    CustType,
		CustNickName,
		CustBirthDate,
		IsCust
	)
	SELECT 
	pt.RowID AS PitTranRID,
	ptc.CustName,
	pt.AgentType,
	ptc.CustType,
	ISNULL(c.NickName, ptc.NickName) AS CustNickName,
	c.BirthDate AS CustBirthDate,
	ptc.IsCust
	FROM dbo.PitTranCust ptc 
	INNER JOIN dbo.pittran pt ON pt.RowID = @sPitTranRID -- AND ptc.RecStatus = 'A' -- removed on 19/02/2020
	LEFT JOIN dbo.Customer c ON ptc.ReferRID = c.RowID AND ptc.CustType = 'CUST' AND c.RecStatus = 'A'
	WHERE PitTranRID = @sPitTranRID

	INSERT INTO #sCustName_Log
	(
	    CustName
	)
	 SELECT
	 sptc.CustName
	 FROM #sPitTranCust_Log sptc
	 WHERE sptc.IsCust = 'Y'
	

	 INSERT INTO #sAuthName_Log
	 (
	     AuthName
	 )
	SELECT CustName FROM #sPitTranCust_Log WHERE CustType = 'AUTH'


	SELECT @sCustName = STUFF(
			(SELECT 
				san.CustName + N'、 '
				FROM #sCustName_Log san			
				FOR XML PATH (''))
				, 1, 0, '')  
	SELECT @sCustName =  LEFT(@sCustName, LEN(@sCustName)-1)

	SELECT @sAuthName = STUFF(
			(SELECT 
				san.AuthName + N'、 '
				FROM #sAuthName_Log san			
				FOR XML PATH (''))
				, 1, 0, '')  
	SELECT @sAuthName =  LEFT(@sAuthName, LEN(@sAuthName)-1)

	SELECT 
	@sCustBirthDate = sptcl.CustBirthDate,
	@sCustType = CustType
	FROM #sPitTranCust_Log sptcl
	WHERE sptcl.IsCust = 'Y'
	


	--get the latest pittranRoll record
	;WITH cteLatestPitTranRoll AS (
		SELECT TOP 1 RowID,PitTranRID FROM dbo.PitTranRoll
		WHERE RecStatus = 'A' AND PitTranRID  = @sPitTranRID
		ORDER BY UpdDT DESC
	),
	-- added on 18/02/2020
	ctelatestChangeSeatType AS (
		SELECT TOP 1
		PitTranRID,
		ChangeSeatType
		FROM dbo.PitTranLog ptl
		WHERE ptl.PitTranRID = @sPitTranRID
		ORDER BY Step DESC
	)


	INSERT INTO #sResult_Log
	(
	    RowID,
	    PitTranRID,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
	    UUID,
	    PitAuthType,
	    AgentType,
	    TableRID,
	    SeatType,
	    SeatID,
	    SeatStatus,
	    CapitalRemark,
	    LeaveRemark,
	    CurrCode,
	    WinLoss,
	    RollingAmt,
	    TableAmt,
	    TmpTableAmt,
	    TableUpAmt,
	    AuthName,
	    CustName,
	    FromFollowBy,
	    ToFollowBy,
	    OperateType,
		Remark,
		SMSRemark,
	    FollowBy,
	    UpdBy,
	    UpdDT,
	    StartDT,
	    EndDT,
	    PitStatus,
		CustNickName, -- added on 10/02/2020
		CapitalAmt, -- added on 18/02/2020
		ChangeSeatType, -- added on 18/02/2020
		CustBirthDate, -- added on 29/06/2020
		CustType -- added on 29/06/2020
	)
	SELECT 0 AS RowID,
	@sPitTranRID AS PitTranRID,
	ISNULL(pt.CompNo, 0) AS CompNo,
	ISNULL(pt.CageCodeIn, '') AS CageCodeIn,
	ISNULL(pt.AgentCodeIn, '') AS AgentCodeIn,
	ISNULL(ptsms.UUID, '') AS UUID,
	ISNULL(pt.PitAuthType, '') AS PitAuthType,
	ISNULL(pt.AgentType, '') AS AgentType,
	ISNULL(pts.TableRID, 0) AS TableRID,
	ISNULL(pts.SeatType, '') AS SeatType,
	ISNULL(pts.SeatID, 0) AS SeatID,
	ISNULL(pts.RecStatus, '') AS SeatStatus,
	ISNULL(spc.CapitalDisplay, '') AS CapitalRemark,
	ISNULL(spl.LeaveDisplay, '') AS LeaveRemark,
	--ISNULL(LEFT(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display ,
	--		CASE WHEN (LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display) - 2) > 0 THEN LEN(spc.CapitalAmt_M_Display + spc.CapitalAmt_C_Display + spc.CapitalAmt_NN_Display) - 2 ELSE 0 END), '') AS CapitalRemark,
	--ISNULL(LEFT(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display, 
	--		CASE WHEN (LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display) - 2) > 0 THEN LEN(spc.LeaveAmt_M_Display + spc.LeaveAmt_C_Display + spc.LeaveAmt_NN_Display) - 2 ELSE 0 END), '') AS LeaveRemark, 
	ISNULL(pt.CurrCode,'') AS CurrCode,
	ptr.WinLoss,
	ptr.Rolling AS RollingAmt,
	ptr.TableAmt,
	ptr.TmpTableAmt,
	pts.TableUpAmt,
	ISNULL(@sAuthName, '') AS AuthName,
	ISNULL(@sCustName, '') AS CustName,
	0 AS FromFollowBy, 
	0 AS ToFollowBy,
	ISNULL(pt.OperateType, '') AS OperateType,
	pt.Remark,
	pt.SMSRemark,
	ISNULL(pts.FollowBy, 0) AS FollowBy,
	ISNULL(pt.UpdBy, 0) AS UpdBy,
	pt.UpdDT,
	pt.CheckInDT,
	pt.CheckOutDT,
	ISNULL(pt.RecStatus, '-') AS PitStatus,
	ISNULL(sptcl.CustNickName, N'') AS CustNickName,
	spc.CapitalAmt AS CapitalAmt, -- added on 18/02/2020
	clcst.ChangeSeatType, -- added on 18/02/2020
	@sCustBirthDate AS CustBirthDate,
	@sCustType AS CustType
	FROM dbo.PitTran pt 
	LEFT JOIN dbo.PitTranSMS ptsms ON ptsms.PitTranRID = @sPitTranRID
	AND ptsms.RecStatus = 'A'
	LEFT JOIN dbo.PitTranSeat pts ON pts.PitTranRID = @sPitTranRID
	AND pts.RecStatus <> 'T'
	LEFT JOIN cteLatestPitTranRoll clptr ON clptr.PitTranRID = pt.RowID
	LEFT JOIN dbo.PitTranRoll ptr ON ptr.RowID = clptr.RowID
	LEFT JOIN #sPitCapital_Log spc ON spc.PitTranRID = @sPitTranRID
	LEFT JOIN #sPitLeave_Log spl ON spl.PitTranRID = @sPitTranRID
	LEFT JOIN #sPitTranCust_Log sptcl 
		ON sptcl.PitTranRID = @sPitTranRID AND sptcl.CustType IN ('CUST', 'TELBCUST', 'WALKIN') 
	LEFT JOIN ctelatestChangeSeatType clcst -- added on 18/02/2020
		ON clcst.PitTranRID = @sPitTranRID
	WHERE @sPitTranRID = pt.RowID

	SELECT RowID,
           PitTranRID,
           CompNo,
           CageCodeIn,
           AgentCodeIn,
           UUID,
           PitAuthType,
           AgentType,
           TableRID,
           SeatType,
           SeatID,
           SeatStatus,
           CapitalRemark,
           LeaveRemark,
           CurrCode,
           WinLoss,
           RollingAmt,
           TableAmt,
           TmpTableAmt,
           TableUpAmt,
           AuthName,
           CustName,
           FromFollowBy,
           ToFollowBy,
           OperateType,
		   Remark,
		   SMSRemark,
           FollowBy,
           UpdBy,
           UpdDT,
           StartDT,
           EndDT,
           PitStatus,
		   CustNickName,
		   CapitalAmt, -- added on 18/02/2020
		   ChangeSeatType, -- added on 18/02/2020
		   CustBirthDate,
		   CustType
	FROM #sResult_Log
	


	IF OBJECT_ID('tempdb..#sCustName_Log') IS NOT NULL
		DROP TABLE #sCustName_Log;

	IF OBJECT_ID('tempdb..#sAuthName_Log') IS NOT NULL
        DROP TABLE #sAuthName_Log;

	IF OBJECT_ID('tempdb..#sPitTranCust_Log') IS NOT NULL
        DROP TABLE #sPitTranCust_Log;

	IF OBJECT_ID('tempdb..#sPitCapital_Log') IS NOT NULL 
		DROP TABLE #sPitCapital_Log

	IF OBJECT_ID('tempdb..#sPitLeave_Log') IS NOT NULL 
		DROP TABLE #sPitLeave_Log

	IF OBJECT_ID('tempdb..#sResult_Log') IS NOT NULL
        DROP TABLE #sResult_Log;	


END











GO
