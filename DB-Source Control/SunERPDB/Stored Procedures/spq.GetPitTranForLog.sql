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

	DECLARE 	
	@sPitTranRID BIGINT = @pPitTranRID


	CREATE TABLE #sCustName_Log (
	CustName nvarchar(50)
	)

	CREATE TABLE #sAuthName_Log (
	AuthName nvarchar(50)
	)



	CREATE TABLE #sResult_Log (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn varchar(14), AgentCodeIn varchar(14), UUID varchar(30), PitAuthType varchar(10), AgentType varchar(15), TableRID BIGINT, 
		SeatType varchar(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark nvarchar(1000), LeaveRemark nvarchar(400), CurrCode varchar(3), WinLoss numeric(18, 4), RollingAmt numeric(18, 4), 
		TableAmt numeric(18, 4), TmpTableAmt numeric(18, 4), TableUpAmt numeric(18, 4), AuthName nvarchar(100), CustName nvarchar(50), FromFollowBy BIGINT, ToFollowBy BIGINT, 
		OperateType varchar(5), Remark Nvarchar(500), SMSRemark Nvarchar(500), FollowBy BIGINT, UpdBy BIGINT, UpdDT datetime2(7), StartDT datetime2(7), EndDT datetime2(7), PitStatus CHAR(1), 
		CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10), CustReferRID BIGINT, MemberClubCode nvarchar(200), 
		CustRemark nvarchar(500), ID nvarchar(100), Nationality varchar(3), ProvinceCode varchar(14), CityCode varchar(14), CountyCode varchar(14), CustomerRemark nvarchar(500), 
		AdmissionID BIGINT, IsNextShiftCheckIn char(1), IsNextShiftCheckOut char(1), PitDate DATE, CheckoutPitDate DATE, Contact nvarchar(2000), PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4),
		PitRemark NVARCHAR(500)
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
		IsCust CHAR(1),
		ReferRID BIGINT,
		CustRemark nvarchar(500),
		Remark nvarchar(500)
	)
	DECLARE 
	@sAuthName NVARCHAR(150),
	@sCustBirthDate DATE,
	@sCustType VARCHAR(10),
	@sCustIDs_Log	NVARCHAR(100),
	@sContact_Log	NVARCHAR(2000)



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
		IsCust,
		ReferRID,
		CustRemark,
		Remark
	)
	SELECT 
	pt.RowID AS PitTranRID,
	ptc.CustName,
	pt.AgentType,
	ptc.CustType,
	ISNULL(c.NickName, ptc.NickName) AS CustNickName,
	c.BirthDate AS CustBirthDate,
	ptc.IsCust,
	ptc.ReferRID,
	CASE WHEN ptc.CustType = 'CUST' THEN c.CustRemark WHEN ptc.CustType = 'WALKIN' THEN ptc.CustRemark ELSE '' END,
	ISNULL(c.Remark, '')
	FROM dbo.PitTranCust ptc 
	INNER JOIN dbo.pittran pt ON pt.RowID = @sPitTranRID -- AND ptc.RecStatus = 'A' -- removed on 19/02/2020
	LEFT JOIN dbo.Customer c ON ptc.ReferRID = c.RowID AND ptc.CustType = 'CUST' AND c.RecStatus = 'A'
	WHERE PitTranRID = @sPitTranRID

	--INSERT INTO #sCustName_Log
	--(
	--    CustName
	--)
	-- SELECT
	-- sptc.CustName
	-- FROM #sPitTranCust_Log sptc
	-- WHERE sptc.IsCust = 'Y'
	

	 INSERT INTO #sAuthName_Log
	 (
	     AuthName
	 )
	SELECT CustName + CASE WHEN CustNickName <> '' THEN ' (' + CustNickName + ')' ELSE '' END  FROM #sPitTranCust_Log WHERE IsCust = 'N'


	--SELECT @sCustName = STUFF(
	--		(SELECT 
	--			san.CustName + N'、 '
	--			FROM #sCustName_Log san			
	--			FOR XML PATH (''))
	--			, 1, 0, '')  
	--SELECT @sCustName =  LEFT(@sCustName, LEN(@sCustName)-1)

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
	
	SELECT
    @sCustIDs_Log = STRING_AGG(ci.IDType + N':' + ci.IDNo , N'、' )
	FROM #sPitTranCust_Log AS sptc 
	INNER JOIN dbo.CustomerID AS ci
		ON sptc.ReferRID = ci.CustomerRID
	WHERE
	sptc.IsCust = 'Y'
	AND
    sptc.CustType = 'CUST'
	AND 
	ci.RecStatus = 'A'
	GROUP BY ci.CustomerRID

	-- @sContact_Log
	SELECT
    @sContact_Log = STRING_AGG(ce.ExtType + N':' + ce.ExtValue , N'、' ) WITHIN GROUP (ORDER BY ce.CrtTimestamp)
	FROM #sPitTranCust_Log AS sptc 
	INNER JOIN dbo.CustomerExt AS ce
		ON sptc.ReferRID = ce.CustomerRID
	WHERE
	sptc.IsCust = 'Y'
	AND
    sptc.CustType = 'CUST'
	AND
    ce.ExtValue <> N''
	GROUP BY ce.CustomerRID

	--get the latest pittranRoll record
	;WITH cteLatestPitTranRoll AS (
		SELECT TOP 1 RowID,PitTranRID FROM dbo.PitTranRoll
		WHERE RecStatus = 'A' AND PitTranRID  = @sPitTranRID
		ORDER BY CrtTimestamp DESC -- updated on 31/12/2020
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
	    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, WinLoss, RollingAmt, 
		TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, 
		CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, 
		IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
	)
	SELECT 
	0 AS RowID,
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
	ISNULL(pt.CurrCode,'') AS CurrCode,
	ptr.WinLoss,
	ptr.Rolling AS RollingAmt,
	ptr.TableAmt,
	ptr.TmpTableAmt,
	pts.TableUpAmt,
	ISNULL(@sAuthName, '') AS AuthName,
	ISNULL(sptcl.CustName, N'') AS CustName,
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
	spc.CapitalAmt AS CapitalAmt, 
	clcst.ChangeSeatType,
	@sCustBirthDate AS CustBirthDate,
	@sCustType AS CustType,
	sptcl.ReferRID AS CustReferRID,
	CASE WHEN pt.MemberClubCode <> '' THEN  pt.MemberClubCode + N'-' + pt.MemberCodeID ELSE N'' END AS MemberClubCode,
	ISNULL(sptcl.CustRemark, N'') AS CustRemark,
	ISNULL(@sCustIDs_Log, N'') AS ID,
	ISNULL(c.Nationality, '') AS Nationality,
	ISNULL(c.ProvinceCode, '') AS ProvinceCode,
	ISNULL(c.CityCode, '') AS CityCode,
	ISNULL(c.CountyCode, '') AS CountyCode,
	ISNULL(sptcl.Remark, N'') As CustomerRemark,
	pt.AdmissionID,
	pt.IsNextShiftCheckIn,
	pt.IsNextShiftCheckOut,
	pt.PitDate,
	pt.CheckoutPitDate,
	ISNULL(@sContact_Log , N'') AS Contact,
	NULL AS PitTranRollPitDate, 
	NULL AS WinLossOld, 
	NULL AS TableAmtOld,
	pt.PitRemark
	FROM dbo.PitTran pt 
	INNER JOIN dbo.PitTranSMS ptsms ON ptsms.PitTranRID = @sPitTranRID
	AND ptsms.RecStatus = 'A'
	INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID = @sPitTranRID
	AND pts.RecStatus <> 'T'
	LEFT JOIN cteLatestPitTranRoll clptr ON clptr.PitTranRID = pt.RowID
	LEFT JOIN dbo.PitTranRoll ptr ON ptr.RowID = clptr.RowID
	LEFT JOIN #sPitCapital_Log spc ON spc.PitTranRID = @sPitTranRID
	LEFT JOIN #sPitLeave_Log spl ON spl.PitTranRID = @sPitTranRID
	LEFT JOIN #sPitTranCust_Log sptcl 
		ON sptcl.PitTranRID = @sPitTranRID AND sptcl.IsCust = 'Y' 
	LEFT JOIN dbo.Customer AS c
	ON c.RowID = sptcl.ReferRID AND sptcl.IsCust = 'Y' AND sptcl.CustType = 'CUST'
	LEFT JOIN ctelatestChangeSeatType clcst -- added on 18/02/2020
		ON clcst.PitTranRID = @sPitTranRID
	WHERE @sPitTranRID = pt.RowID

	

	SELECT 
	RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, WinLoss, RollingAmt, 
	TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, 
	CapitalAmt, ChangeSeatType,CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, 
	IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact , PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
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
