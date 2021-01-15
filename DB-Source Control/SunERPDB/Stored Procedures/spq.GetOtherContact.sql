SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOtherContact] 
	-- Add the parameters for the stored procedure here
	-- exec spq.GetOtherContact @pAgentCodeIn=NULL,@pAgentCName=NULL,@pCompNo=NULL,@pFmDate=NULL,@pToDate=NULL,@pDept="IT",@pUsrRid=NULL,@pPageNum=2,@pPageSize=20, @pOrderByFieldName='AgentCName', @pIsDesc=true
	-- exec spq.GetOthertContact @pAgentCodeIn=NULL,@pAgentCName=NULL,@pCompNo=NULL,@pFmDate=NULL,@pToDate=NULL,@pDept=NULL,@pUsrRid=1000000263,@pPageNum=1,@pPageSize=10
	-- exec spq.GetOtherContact @pAgentCodeIn=NULL,@pAgentCName=NULL,@pCompNo=NULL,@pFmDate='2019-12-02 00:00:00 +00:00',@pToDate='2019-12-09 00:00:00 +00:00',@pDept=NULL,@pUsrRid=NULL,@pPageNum=1,@pPageSize=10
	@pAgentCodeIn VARCHAR(14),
	@pAgentCName NVARCHAR(50),
	@pCompNo INT,
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pDept VARCHAR(30),
	@pUsrRid BIGINT,
	@pPageNum INT ,
    @pPageSize INT,
	@pOrderByFieldName VARCHAR(20) = NULL,
	@pIsDesc BIT = 1

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	DECLARE @sAgentCodeIn VARCHAR(14),
			@sAgentCName NVARCHAR(50),
			@sCompNo INT,
			@sFmDate DATETIME2,
			@sToDate DATETIME2,
			@sDept NVARCHAR(14),
			@sUsrRid BIGINT,
			@sPageNum INT,
			@sPageSize INT,
			@sOrderByFieldName VARCHAR(20),
			@sIsDesc BIT
			

	SET @sAgentCodeIn = ISNULL(@pAgentCodeIn, '')
	SET @sAgentCName = ISNULL(@pAgentCName, '')
	SET @sCompNo = ISNULL(@pCompNo, '')
	SET @sFmDate = @pFmDate
	SET @sToDate = @pToDate
	SET @sDept = ISNULL(@pDept, '')
	SET @sUsrRid = ISNULL(@pUsrRid, '')
	SET @sPageNum = ISNULL(@pPageNum, 1)
	SET @sPageSize = ISNULL(@pPageSize, 0)
	SET @sOrderByFieldName = ISNULL(@pOrderByFieldName, '')
	SET @sIsDesc = @pIsDesc;


	WITH tResult AS (
	SELECT 
		oc.RowID,
		oc.AgentCodeIn,
		ma.wCName AS AgentCName,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		oc.CompNo,
		oc.Location,
		ISNULL(mc2.wCageCodeIn, '') AS CageCodeIn,
		ISNULL(mc2.wCName, '') AS CageCName,
		oc.ContactBy,
		ISNULL(mu.wUsrId, '') AS UserID,
		ISNULL(mu.wName, '') AS Username,
		mu.wCName AS UserCName,
		md.wCode AS DeptCd,
		md.wCName AS DeptCName,
		oc.Remark,
		oc.RecDate,
		oc.RecStatus,
		oc.CrtTimestamp,
		oc.UpdDT
	FROM dbo.OtherContact oc
	INNER JOIN RollsMary.dbo.mAgent ma
	ON oc.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON oc.ContactBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mCompany mc
	ON mc.wCompNo = oc.CompNo
	LEFT JOIN RollsMary.dbo.mCage mc2
	ON mc2.RowID = mc.RowID
	INNER JOIN RollsMary.dbo.mDepartment md
	ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp
	WHERE oc.RecStatus = 'A' 
	AND
		(@sAgentCodeIn = '' OR (oc.AgentCodeIn = @sAgentCodeIn))
	AND
		(@sAgentCName = '' OR (ma.wCName = @sAgentCName))
	AND (
				(@sFmDate IS NOT NULL AND @sToDate IS NOT NULL AND oc.RecDate >= @sFmDate AND oc.RecDate <= @sToDate)
			OR
				(@sFmDate IS NOT NULL AND (oc.RecDate >= @sFmDate) AND (@sToDate IS NULL OR oc.RecDate <= @sToDate))
			OR
				(@sToDate IS NOT NULL AND (oc.RecDate IS NULL OR oc.RecDate <= @sToDate) AND (@sFmDate IS NULL OR oc.RecDate >= @sFmDate))
			OR 
				(@sFmDate IS NULL AND @sToDate IS NULL)
		)
	AND 
		((@sCompNo = '' AND oc.CompNo IS NOT NULL AND @pCompNo IS NULL) OR (oc.CompNo = @sCompNo))
	AND	
		(@sDept = '' OR (md.wCode = @sDept))
	AND
		(@sUsrRid = '' OR (oc.ContactBy = @sUsrRid))
	),
	tCount AS (SELECT COUNT(*) AS RecordCount FROM tResult)

	SELECT tr.*, tc.RecordCount FROM tResult tr, tCount tc
	ORDER BY
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 1 
		THEN tr.CrtTimestamp
		END DESC,		
		CASE WHEN (@sOrderByFieldName = '') AND @sIsDesc = 0 
		THEN tr.CrtTimestamp 
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AgentCodeDisplay' THEN tr.AgentCodeDisplay
			WHEN 'AgentCName' THEN tr.AgentCName
			WHEN 'CageCName' THEN tr.CageCName
			WHEN 'Remark' THEN tr.Remark
			WHEN 'DeptCName' THEN tr.DeptCName
			WHEN 'UserName' THEN tr.UserCName
				
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 0
		THEN
			CASE @sOrderByFieldName 
			WHEN 'Date' THEN tr.RecDate
			END
		END ASC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'AgentCodeDisplay' THEN tr.AgentCodeDisplay
			WHEN 'AgentCName' THEN tr.AgentCName
			WHEN 'CageCName' THEN tr.CageCName
			WHEN 'Remark' THEN tr.Remark
			WHEN 'DeptCName' THEN tr.DeptCName
			WHEN 'UserName' THEN tr.UserCName

			END
		END DESC,
		CASE WHEN (@sOrderByFieldName <> '') AND @sIsDesc = 1
		THEN
			CASE @sOrderByFieldName 
			WHEN 'Date' THEN tr.RecDate
			END
		END DESC
	OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY

	
END
GO
