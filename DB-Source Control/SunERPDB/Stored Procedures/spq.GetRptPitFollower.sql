SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptPitFollower]
	/*
		exec [spq].[GetRptPitFollower] 80 ,'8000000001', '2019-02-01 10:00:00.0000000', '2019-03-11 10:00:00.0000000'
	*/
	@pCompNo			INT,
	@pCageCodeIn		varchar(14),
	@pStartDT			DATETIME2(7),
	@pEndDT				DATETIME2(7)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;



--DECLARE @sRtn TABLE
--(
--    PitTranRID BIGINT,
--    Step INT,
--    AgentCodeDisplay NVARCHAR(30),
--    AgentCName NVARCHAR(50),
--    UdByCName NVARCHAR(30),
--    OperationType VARCHAR(400),
--    OperationTypeDisplay NVARCHAR(300),
--    PitAuthType VARCHAR(10),
--    AgentType VARCHAR(15),
--    TableCName NVARCHAR(30),
--    SeatType VARCHAR(5),
--    SeatID INT,
--    SeatStatus CHAR(10),
--    CapitalRemark NVARCHAR(1000),
--    LeaveRemark NVARCHAR(400),
--    CurrCode VARCHAR(3),
--    WinLoss NUMERIC(18, 4),     --null
--    RollingAmt NUMERIC(18, 4),  --null
--    TableAmt NUMERIC(18, 4),    --null
--    TmpTableAmt NUMERIC(18, 4), --null
--    TableUpAmt NUMERIC(18, 4),  --null
--    CustName NVARCHAR(50),
--    AuthName NVARCHAR(50),
--    HandOverRemark NVARCHAR(100),
--    OperateType VARCHAR(5),
--	  TableFollowUsrId VARCHAR(15),
--    TableFollowStaff NVARCHAR(200),
--    UpdDT DATETIME2(7),
--    StartDT DATETIME2(7),
--    EndDT DATETIME2(7)
--);
--SELECT *
--FROM @sRtn;
--RETURN;

	/*  wOperationType:
		1	位置類型  SeatType
		2	位置  SeatID
		3	位置status  SeatStatus, TableRID
		4	升紅  TableUpAmt
		5	本金 CapitalRemark
		6	枱面數  TableAmt
		7 	上下數  WinLoss
		8	轉碼數  RollingAmt
		9	新增客人  PitAuthType
		10 	離場 PitStatus
		11	交接  FromFollowBy  ToFollowBy
		12	重新入場		PitStatus

	*/

CREATE TABLE #sPitTranLog
(	RowID BIGINT,
	PitTranRID BIGINT,
	Step INT,
	AgentCodeDisplay NVARCHAR(30),
	AgentCName NVARCHAR(50),
	UdByCName NVARCHAR(30),
	OperationType VARCHAR(400),
	PitAuthType VARCHAR(10),
	AgentType VARCHAR(15),
	TableCName NVARCHAR(30),
	SeatType VARCHAR(5),
	SeatID INT,
	SeatStatus CHAR(10),
	CapitalRemark NVARCHAR(1000),
	LeaveRemark NVARCHAR(400),
	CurrCode VARCHAR(3),
	WinLoss NUMERIC(18, 4),     --null
	RollingAmt NUMERIC(18, 4),  --null
	TableAmt NUMERIC(18, 4),    --null
	TmpTableAmt NUMERIC(18, 4), --null
	TableUpAmt NUMERIC(18, 4),  --null
	CustName NVARCHAR(50),
	AuthName NVARCHAR(50),
	FromFollowBy BIGINT,
	ToFollowBy BIGINT,
	OperateType VARCHAR(5),
	TableFollowUsrId VARCHAR(20), -- 跟單人號碼
    TableFollowStaff NVARCHAR(200),
	UpdDT DATETIME2(7),
	StartDT DATETIME2(7),
	EndDT DATETIME2(7)
);

INSERT INTO #sPitTranLog
(
    RowID,
    PitTranRID,
    Step,
    AgentCodeDisplay,
    AgentCName,
    UdByCName,
    OperationType,
    PitAuthType,
    AgentType,
    TableCName,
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
    CustName,
	AuthName,
    FromFollowBy,
	ToFollowBy,
    OperateType,
	TableFollowUsrId , -- 跟單人號碼
    TableFollowStaff,
    UpdDT,
    StartDT,
    EndDT
)

SELECT ptl.RowID,
       ptl.PitTranRID,
	   ISNULL(ptl.Step, 0) AS Step,
	   ISNULL(ma.wAgentCode_Display, '') AS AgentCodeDisplay,
	   ISNULL(ma.wCName, '') AS AgentCName,
	   ISNULL(mu.wCName, '') AS UdByCName,      
	   ISNULL(ptl.OperationType, '') AS OperationType,
	   ISNULL(ptl.PitAuthType, '') AS PitAuthType,
	   ISNULL(ptl.AgentType, '') AS AgentType,
       ISNULL(mt.wTableCName,0) AS TableCName,
	   ISNULL(ptl.SeatType, '') AS SeatType,
       ISNULL(ptl.SeatID,0) AS SeatID,
	   ISNULL(ptl.SeatStatus, '') AS SeatStatus,
	   ISNULL(ptl.CapitalRemark, '') AS CapitalRemark,
       ISNULL(ptl.LeaveRemark, '') AS LeaveRemark,
       ISNULL(ptl.CurrCode, '') AS CurrCode,
       ptl.WinLoss,
       ptl.RollingAmt,
       ptl.TableAmt,
       ptl.TmpTableAmt, 
       ptl.TableUpAmt,
	   ISNULL(ptl.CustName, '') AS CustName,
	   ISNULL(ptl.AuthName, '') AS AuthName,
	   ISNULL(ptl.FromFollowBy,0) AS FromFollowBy,
	   ISNULL(ptl.ToFollowBy,0) AS ToFollowBy,
	   ISNULL(ptl.OperateType,'') AS OperateType,
	   mu2.wUsrId AS TableFollowUsrId,
	   mu2.wCName AS TableFollowByCName,
       ptl.UpdDT,
       ptl.StartDT,
       ptl.EndDT
	   FROM dbo.PitTranLog ptl
		LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = ptl.AgentCodeIn
		LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = ptl.FollowBy
		LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = ptl.UpdBy 
		LEFT JOIN RollsMary.dbo.mTable mt ON mt.RowID = ptl.TableRID
		WHERE ptl.CompNo = @pCompNo AND ptl.CageCodeIn = @pCageCodeIn AND ptl.UpdDT >= @pStartDT AND ptl.UpdDT < = @pEndDT


	UPDATE #sPitTranLog
	SET OperationType = RIGHT(OperationType, LEN(OperationType) - 1)
	WHERE SUBSTRING(OperationType, 1, 1) = ','

	;WITH cteOperateType AS( 
	SELECT RowID, OperationType, value 
	FROM #sPitTranLog 
	 CROSS APPLY STRING_SPLIT(OperationType, ',')),
	
	cteOperateTypeString AS (
	 SELECT cteOperateType.RowID,
            cteOperateType.OperationType,
            CASE cteOperateType.value 
			WHEN  1 THEN N'位置類型' 
			WHEN  2 THEN N'位置' 
			WHEN  3 THEN N'位置status' 
			WHEN  4 THEN N'升紅' 
			WHEN  5 THEN N'本金' 
			WHEN  6 THEN N'枱面數' 
			WHEN  7 THEN N'上下數' 
			WHEN  8 THEN N'轉碼數' 
			WHEN  9 THEN N'新增客人' 
			WHEN  10 THEN N'離場'
			WHEN  11 THEN N'交接'
			WHEN  12 THEN N'重新入場'END AS Operation
			 from cteOperateType  
			 ),

			cteOperateTypeString2 AS (
			SELECT DISTINCT	spctl.RowID,	
		STUFF(
			(
				SELECT spctl2.Operation + N','
				FROM cteOperateTypeString spctl2
				WHERE spctl2.RowID = spctl.RowID
			
				FOR XML PATH('')
			), 1, 0, '') AS OperationTypeDisplay
	FROM cteOperateTypeString spctl
			),
		
	cteFollowByCName AS (
	SELECT sptl.RowID,mu.wCName AS FromFollowCName,
	mu2.wCName AS ToFollowCName
	 FROM #sPitTranLog sptl
	INNER JOIN RollsMary.dbo.mUsr mu ON sptl.FromFollowBy  = mu.RowID
	INNER JOIN RollsMary.dbo.mUsr mu2 ON sptl.ToFollowBy  = mu2.RowID
	WHERE sptl.FromFollowBy !=0 AND sptl.ToFollowBy !=0


)

	   	

SELECT 
       PitTranRID,
       Step,
       AgentCodeDisplay,
       AgentCName,
       UdByCName,
       OperationType,
	   cots2.OperationTypeDisplay,
       PitAuthType,
       AgentType,
       TableCName,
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
       CustName,
	   AuthName,
		CASE WHEN cfbc.FromFollowCName IS NOT NULL AND cfbc.ToFollowCName IS NOT NULL THEN cfbc.FromFollowCName + N' 交接至 ' +cfbc.ToFollowCName END AS HandOverRemark,
       OperateType,
	   TableFollowUsrId,
	   TableFollowStaff,
       UpdDT,
       StartDT,
       CASE WHEN CONVERT(DATE, ptl.EndDT) = '1900-01-01' THEN NULL ELSE ptl.EndDT END  AS EndDT
	   FROM #sPitTranLog ptl
		LEFT JOIN cteFollowByCName cfbc ON cfbc.RowID = ptl.RowID
		LEFT JOIN cteOperateTypeString2 cots2 ON cots2.RowID = ptl.RowID




	   
	 IF OBJECT_ID('tempdb..#sPitTranLog') IS NOT NULL
	 DROP TABLE #sPitTranLog

	 END












GO
