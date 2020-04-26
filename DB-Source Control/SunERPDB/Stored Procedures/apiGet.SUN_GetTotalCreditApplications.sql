SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
CREATE PROCEDURE [apiGet].[SUN_GetTotalCreditApplications](
	/*
		
		EXEC apiGet.SUN_GetTotalCreditApplications '1000000124'
	*/
	@pUserID BIGINT
)
   
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE 
	@sUserID BIGINT = @pUserID,
	@sApprovedCount INT = 0,
	@sPendingCount INT = 0,
	@sRejectedCount INT = 0,
	@sWaitingSupCount INT = 0,
	@sWaitingPreCount INT = 0;

	/*
	DECLARE @sRtnLst TABLE
	(
		KeyValue			VARCHAR(10),
		Total				INT,
		NeedToBeFollowed	INT
	);
	SELECT * FROM @sRtnLst 
	return
	*/

	CREATE TABLE #sResult(
		KeyValue		VARCHAR(10),
		Total			INT,
		ApproverType	VARCHAR(20)
	)


	 
	-- insert count  to variales
	SELECT
	@sApprovedCount = SUM(CASE WHEN ccn.ApprovalStatus = 'A' THEN 1 ELSE 0 END )
	, @sPendingCount = SUM(CASE WHEN ccn.ApprovalStatus = 'P' THEN 1 ELSE 0 END )
	, @sRejectedCount = SUM(CASE WHEN ccn.ApprovalStatus = 'R' THEN 1 ELSE 0 END )
	, @sWaitingSupCount = SUM(CASE WHEN ccn.ApprovalStatus = 'S' THEN 1 ELSE 0 END )
	, @sWaitingPreCount = SUM(CASE WHEN ccn.ApprovalStatus = 'C' THEN 1 ELSE 0 END )
	FROM dbo.CreditControlNotice ccn
		INNER JOIN dbo.LookUpItem lui
		ON lui.RecCode = ccn.NoticeGrp
		AND lui.RecType = 'CREDIT_NOTICE_GRP'


	INSERT INTO #sResult
	(
		KeyValue,
		Total,
		ApproverType
	)
	VALUES
	(   
		'APPROVED', 
		@sApprovedCount,
		''
	),
	(   
		'PENDING', 
		@sPendingCount,
		'APPROVER'
	),
	(   
		'REJECTED', 
		@sRejectedCount,
		''
	),
	(   
		'WAITINGSUP', 
		@sWaitingSupCount,
		'SUPERVISOR'
	),
	(   
		'WAITINGPRE', 
		@sWaitingPreCount,
		'PRESIDENT'
	)


	SELECT
	sr.KeyValue,
	sr.Total,
	CASE WHEN a.ApproverType IS NOT NULL THEN sr.Total ELSE 0 END NeedToBeFollowed
	FROM #sResult sr
	LEFT JOIN dbo.Approver a
	ON a.UserID = @sUserID
	AND a.ApproverType = sr.ApproverType
	AND a.RecStatus = 'A'
	AND a.GroupType = 'CREDITNOTICEV2'



	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
	DROP TABLE #sResult


END






GO
