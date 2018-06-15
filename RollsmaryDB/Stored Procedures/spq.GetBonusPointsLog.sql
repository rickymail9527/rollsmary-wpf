SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBonusPointsLog]
(
	/*
		版面:贈送積分批核
		
		exec [spq].[GetBonusPointsLog] '201405','',0,'',1,1000
	*/
	@pYearMth		varchar(6),
	@pStatusA		varchar(1),
	@pIsApprove		bit = 0,		
	@pLineGrp       nvarchar(10), --2017-05-16 R#30577 加上wLineGrp處理
	@pPageNum		int,
	@pPageSize		int
)
AS
BEGIN
	SET @pStatusA = ISNULL(@pStatusA, '');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	DECLARE @dBoundsPointsLog TABLE (
		[wRowNum]			bigint
		,[RowID]			bigint
		,[wBatchNo]			bigint
		,[wYearMth]			char(6)
		,[wCurDateTime]		datetime2(7)
		,[wCompNo]			int
		--,[wCageCodeIn]		varchar(14)
		,[wLineGrp]			varchar(10)
		,[wAgentCodeIn]		varchar(14)
		,[wLineRolling]		numeric(22,4)
		,[wPoints]			numeric(18,4)
		,[wReceive]			numeric(18,4)
		,[wSubReceive]		numeric(18,4)
		,[wExpired]			int
		,[wExpireDate]		date
		,[wUpdBy]			bigint
		,[wUpdDt]			datetime2(7)
		,[wStatus]			char(1)
		,[wUpdByCName]		nvarchar(30)
		,[wApproveBy]		bigint
		,[wApproveDt]		datetime2(7)
		,[wStatusA]			varchar(1)
		,[wAppByCName]		nvarchar(30)
		,[wIsVoid]			char(1)
		,[wRemark]			nvarchar(400)
		,[wAgentCode]		nvarchar(20)
		,[wCName]			nvarchar(30)
		,[wSMSStatus]		char(1)
		,[wWrittenLang]		varchar(50)
		,[wTitle]			nvarchar(30)
		,[wAgentCode_Old]	nvarchar(20)
		,[wRealReceive]		numeric(18,4)
		,[wRolling]			numeric(22,4)
		,[wAccountType]		varchar(10)
		,[wAccountTypeTitle]	nvarchar(50)
		,[wAgentCode_Display] nvarchar(30)
	);

	DECLARE @dRowNum AS TABLE(
		wRowNum	 BIGINT
	);

	;WITH cteAllBonusPointsLog AS (
	   SELECT RowID, wBatchNo, wYearMth, wCurDateTime, wCompNo, wLineGrp, wAgentCodeIn, wLineRolling, wPoints, wReceive, 
       wSubReceive, wExpired, wUpdDt, wStatus, wApproveBy, wApproveDt,wIsVoid, wRemark, wRealReceive, wUpdBy, wRolling, wSMSStatus  
	   FROM dbo.eBonusPointsLog AS ebpl WITH (nolock)
	--    UNION ALL
	--    SELECT RowID, wBatchNo, wYearMth, wCurDateTime, wCompNo, wLineGrp, wAgentCodeIn, wLineRolling, wPoints, wReceive, 
    --    wSubReceive, wExpired, wUpdDt, wStatus, wApproveBy, wApproveDt,wIsVoid, wRemark, wRealReceive, wUpdBy, wRolling, wSMSStatus   
	--    FROM arch.vwBonusPointsLog AS vbpl WITH (nolock)
	), etcBoundsPointsLog AS (
		SELECT /*DISTINCT*/ bpl.RowID, bpl.wBatchNo, bpl.wYearMth, bpl.wCurDateTime, bpl.wCompNo, --bpl.wCageCodeIn,
				bpl.wLineGrp, bpl.wAgentCodeIn, bpl.wLineRolling, bpl.wPoints, bpl.wReceive, 
                bpl.wSubReceive, bpl.wExpired, DATEADD(DAY, - 1, DATEADD(MONTH, bpl.wExpired, CONVERT(date, bpl.wYearMth + '01', 102))) AS wExpireDate, bpl.wUpdBy, 
                bpl.wUpdDt, bpl.wStatus, UpdUsr.wCName AS wUpdByCName, bpl.wApproveBy, bpl.wApproveDt, CASE WHEN bpl.wApproveBy IS NOT NULL 
                THEN 'A' ELSE 'N' END AS wStatusA, AppUsr.wCName AS wAppByCName, bpl.wIsVoid, bpl.wRemark, ag.wAgentCode, ag.wCName, bpl.wSMSStatus, 
                ag.wWrittenLang, ag.wTitle, ag.wAgentCode_Old, ISNULL(bpl.wRealReceive, bpl.wReceive) AS wRealReceive, ISNULL(bpl.wRolling, 0) AS wRolling, 
                ag.wAccountType, ml.wTitle AS wAccountTypeTitle, ag.wAgentCode_Display
		FROM	cteAllBonusPointsLog AS bpl INNER JOIN
                dbo.mAgent AS ag ON ag.wAgentCodeIn = bpl.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS UpdUsr ON bpl.wUpdBy = UpdUsr.RowID LEFT OUTER JOIN
                dbo.mUsr AS AppUsr ON bpl.wApproveBy = AppUsr.RowID LEFT OUTER JOIN
                dbo.mAgentLevel AS al ON al.wLvlAgentCodeIn = ag.wAgentCodeIn AND al.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                dbo.mLookUp AS ml ON ml.wType = 'AGENT_ACCT_TYPE' AND ag.wAccountType = ml.wCode
		WHERE   (bpl.wIsVoid = 'N') AND (al.wAgentLevel >= 3) AND (ag.wIsShareGrp <> 'Y') AND
			    (@pLineGrp = '' OR @pLineGrp IN (ag.wLineGrp,ag.wViewGrp)) --2017-05-16 R#30577 加上wLineGrp處理
	), tResult AS (  -- 结果集，有重复RowID
		SELECT 
			ROW_NUMBER() OVER (ORDER BY wYearMth ASC) AS wRowNum
		  ,[RowID]
		  ,[wBatchNo]
		  ,[wYearMth]
		  ,[wCurDateTime]
		  ,[wCompNo]
		  --,[wCageCodeIn]
		  ,[wLineGrp]
		  ,[wAgentCodeIn]
		  ,[wLineRolling]
		  ,[wPoints]
		  ,[wReceive]
		  ,[wSubReceive]
		  ,[wExpired]
		  ,[wExpireDate]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wStatus]
		  ,[wUpdByCName]
		  ,[wApproveBy]
		  ,[wApproveDt]
		  ,[wStatusA]
		  ,[wAppByCName]
		  ,[wIsVoid]
		  ,[wRemark]
		  ,[wAgentCode]
		  ,[wCName]
		  ,[wSMSStatus]
		  ,[wWrittenLang]
		  ,[wTitle]
		  ,[wAgentCode_Old]
		  ,[wRealReceive]
		  ,[wRolling]
		  ,[wAccountType]
		  ,[wAccountTypeTitle]
		  ,[wAgentCode_Display]
		  FROM etcBoundsPointsLog WHERE 
			wYearMth = @pYearMth AND 
			(((@pStatusA = '' OR @pStatusA = wStatusA) AND @pIsApprove = 0) OR (@pIsApprove = 1 AND (wStatus <> 'N' AND wStatusA = 'N' OR wStatus = 'C' AND wStatusA = 'A' AND wSMSStatus = 'N')))
	)
	INSERT INTO @dBoundsPointsLog SELECT * FROM tResult;

	INSERT INTO @dRowNum 
		SELECT MIN(wRowNum) FROM @dBoundsPointsLog GROUP BY RowID

	;WITH tResult AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER BY t1.wRowNum ASC) AS wRowNum
		  ,[RowID]
		  ,[wBatchNo]
		  ,[wYearMth]
		  ,[wCurDateTime]
		  ,[wCompNo]
		  --,[wCageCodeIn]
		  ,[wLineGrp]
		  ,[wAgentCodeIn]
		  ,[wLineRolling]
		  ,[wPoints]
		  ,[wReceive]
		  ,[wSubReceive]
		  ,[wExpired]
		  ,[wExpireDate]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wStatus]
		  ,[wUpdByCName]
		  ,[wApproveBy]
		  ,[wApproveDt]
		  ,[wStatusA]
		  ,[wAppByCName]
		  ,[wIsVoid]
		  ,[wRemark]
		  ,[wAgentCode]
		  ,[wCName]
		  ,[wSMSStatus]
		  ,[wWrittenLang]
		  ,[wTitle]
		  ,[wAgentCode_Old]
		  ,[wRealReceive]
		  ,[wRolling]
		  ,[wAccountType]
		  ,[wAccountTypeTitle]
		  ,[wAgentCode_Display]
		  FROM @dBoundsPointsLog t1
		  INNER JOIN @dRowNum t2 ON t1.wRowNum  = t2.wRowNum
	) , tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)

	SELECT tResult.*, tCount.* FROM tResult, tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END

GO
