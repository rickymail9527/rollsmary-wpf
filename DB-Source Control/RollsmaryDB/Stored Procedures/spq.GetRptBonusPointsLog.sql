SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- EXEC [spq].[GetRptBonusPointsLog] '201405',''
CREATE PROCEDURE [spq].[GetRptBonusPointsLog]
(
	@pYearMth		varchar(6),
	@pStatusA		varchar(1)
)
AS
BEGIN
	SET @pStatusA = ISNULL(@pStatusA, '');

	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;

	WITH cteAllBonusPointsLog AS (
	   SELECT RowID, wBatchNo, wYearMth, wCurDateTime, wCompNo, wLineGrp, wAgentCodeIn, wLineRolling, wPoints, wReceive,
	   wSubReceive, wExpired, wUpdBy, wUpdDt, wStatus, wApproveBy, wApproveDt, wIsVoid, wRemark, wSMSStatus, wRealReceive, wRolling 
	   FROM dbo.eBonusPointsLog AS ebpl
	--    UNION ALL
	--    SELECT RowID, wBatchNo, wYearMth, wCurDateTime, wCompNo, wLineGrp, wAgentCodeIn, wLineRolling, wPoints, wReceive,
	--    wSubReceive, wExpired, wUpdBy, wUpdDt, wStatus, wApproveBy, wApproveDt, wIsVoid, wRemark, wSMSStatus, wRealReceive, wRolling FROM arch.vwBonusPointsLog AS vbpl
	), etcBoundsPointsLog AS (
		SELECT DISTINCT bpl.RowID, bpl.wBatchNo, bpl.wYearMth, bpl.wCurDateTime, bpl.wCompNo, bpl.wLineGrp, bpl.wAgentCodeIn, bpl.wLineRolling, bpl.wPoints, bpl.wReceive, 
                bpl.wSubReceive, bpl.wExpired, DATEADD(DAY, - 1, DATEADD(MONTH, bpl.wExpired, CONVERT(date, bpl.wYearMth + '01', 102))) AS wExpireDate, bpl.wUpdBy, 
                bpl.wUpdDt, bpl.wStatus, UpdUsr.wCName AS wUpdByCName, bpl.wApproveBy, bpl.wApproveDt, CASE WHEN bpl.wApproveBy IS NOT NULL 
                THEN 'A' ELSE 'N' END AS wStatusA, AppUsr.wCName AS wAppByCName, bpl.wIsVoid, bpl.wRemark, ag.wAgentCode, ag.wCName, bpl.wSMSStatus, 
                ag.wWrittenLang, ag.wTitle, ag.wAgentCode_Old, ISNULL(bpl.wRealReceive, bpl.wReceive) AS wRealReceive, ISNULL(bpl.wRolling, 0) AS wRolling, 
                ag.wAccountType, ml.wTitle AS wAccountTypeTitle
		FROM	cteAllBonusPointsLog AS bpl INNER JOIN
                dbo.mAgent AS ag ON ag.wAgentCodeIn = bpl.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS UpdUsr ON bpl.wUpdBy = UpdUsr.RowID LEFT OUTER JOIN
                dbo.mUsr AS AppUsr ON bpl.wApproveBy = AppUsr.RowID LEFT OUTER JOIN
                dbo.mAgentLevel AS al ON al.wLvlAgentCodeIn = ag.wAgentCodeIn AND al.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                dbo.mLookUp AS ml ON ml.wType = 'AGENT_ACCT_TYPE' AND ag.wAccountType = ml.wCode
		WHERE   (bpl.wIsVoid = 'N') AND (al.wAgentLevel >= 3) AND (ag.wIsShareGrp <> 'Y')
	), tResult AS (
		SELECT 
			ROW_NUMBER() OVER (ORDER BY RowID ASC) AS wRowNum
		  ,[RowID]
		  ,[wBatchNo]
		  ,[wYearMth]
		  ,[wCurDateTime]
		  ,[wCompNo]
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
		  FROM etcBoundsPointsLog WHERE 
			wYearMth = @pYearMth AND (@pStatusA = '' OR @pStatusA = wStatusA)
	  ), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	  )

	  SELECT tResult.*, tCount.* FROM tResult, tCount
END
GO
