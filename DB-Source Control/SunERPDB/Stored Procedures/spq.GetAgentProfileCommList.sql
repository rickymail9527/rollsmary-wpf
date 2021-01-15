SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentProfileCommList]
(
   /*
    ******* 即將刪除 舊的AgentProfile SP,  已經不用 2019-06-19*********
    版面：個人化設定-[本戶/下線]佣金率&可得積分設定

    EXEC [spq].[GetAgentProfileCommList] '1000010180','SELF',''
   */
   @pAgentCodeIn  VARCHAR(14),
   @pProfileTranType VARCHAR(10) = '',
   @pLocationGrp  VARCHAR(15) = ''
)
AS
BEGIN
SET NOCOUNT ON;

  SELECT  'Y' AS IsGroup,
          lu.wCode AS LocationGrp,
		  lu.wTitle AS LocationGrpName,
		  '' AS CompNo,
		  '' AS CompCName,
		  '' AS CompShortName,
		  pt.ProfileTranType, 
		  '' AS AgentCodeIn,
		  '' AS CageCodeIn,
		  '' AS AgentCName,
		  '' AS AgentCodeDisplay,
		  null AS CrtTimestamp, 
		  '' AS CommConditionCaptital, 
		  0.0 AS AdjCommCaptital, 
		  0.0 AS SharePointCaptital, 
		  0.0 AS NoSharePointCaptital, 
		  CASE lu.wCode WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointCaptital,
		  '' AS CommConditionCash, 
		  0.0 AS AdjCommCash, 
		  0.0 AS SharePointCash, 
		  0.0 AS NoSharePointCash, 
		  CASE lu.wCode WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointCash,
		  '' AS CommConditionChip, 
		  0.0 AS AdjCommChip, 
		  0.0 AS SharePointChip, 
		  0.0 AS NoSharePointChip, 
		  CASE lu.wCode WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointChip,
		  'A' AS RecStatus, 
		  NULL AS UpdBy, 
		  NULL AS UpdDT
  FROM RollsMary.dbo.mLookUp lu
  LEFT JOIN (
        SELECT 'SELF' AS ProfileTranType UNION ALL
		SELECT 'DOWN' AS ProfileTranType 
   ) AS pt ON 1=1
  LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wStatus = 'A' AND ma.wType = 'AGENT'
  WHERE lu.wType = 'PROFILE_LOC' 
    AND ma.wAgentCodeIn ='1000010180' --@pAgentCodeIn
	AND (ISNULL(@pProfileTranType,'') = '' OR ISNULL(@pProfileTranType,'') = pt.ProfileTranType)
	AND (ISNULL(@pLocationGrp,'') = '' OR ISNULL(@pLocationGrp,'') = lu.wCode)
UNION ALL
 SELECT   'N' AS IsGroup,
          lu.wCode AS LocationGrp,
		  lu.wTitle AS LocationGrpName,
		  c.wCompNo AS CompNo,
		  c.wCName AS CompCName,
		  c.wShortName AS CompShortName,
		  pt.ProfileTranType, 
		  ma.wAgentCodeIn AS AgentCodeIn,
		  ma.wCageCodeIn AS CageCodeIn,
		  ma.wCName AS AgentCName,
		  ma.wAgentCode_Display AS AgentCodeDisplay,
		  apc1.CrtTimestamp, 
		  apc1.CommCondition AS CommConditionCaptital, 
		  apc1.AdjComm AS AdjCommCaptital, 
		  apc1.SharePoint AS SharePointCaptital, 
		  apc1.NoSharePoint AS NoSharePointCaptital, 
		  CASE c.wLocationGrp WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointCaptital,
		  apc2.CommCondition AS CommConditionCash, 
		  apc2.AdjComm AS AdjCommCash, 
		  apc2.SharePoint AS SharePointCash, 
		  apc2.NoSharePoint AS NoSharePointCash, 
		  CASE c.wLocationGrp WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointCash,
		  apc3.CommCondition AS CommConditionChip, 
		  apc3.AdjComm AS AdjCommChip, 
		  apc3.SharePoint AS SharePointChip, 
		  apc3.NoSharePoint AS NoSharePointChip, 
		  CASE c.wLocationGrp WHEN 'mac01' THEN 'N' ELSE 'Y' END AS EnableNoSharePointChip,
		  apc1.RecStatus, 
		  apc1.UpdBy, 
		  apc1.UpdDT
  FROM RollsMary.dbo.mLookUp lu
  LEFT JOIN RollsMary.dbo.mCompany c 
      ON lu.wCode = c.wLocationGrp OR (lu.wCode='overseas' AND c.wLocationGrp <> 'mac01' AND  c.wLocationGrp <> 'philip02')
  LEFT JOIN (
        SELECT 'SELF' AS ProfileTranType UNION ALL
		SELECT 'DOWN' AS ProfileTranType 
   ) AS pt ON 1=1
  LEFT JOIN RollsMary.dbo.mAgent ma ON ma.wStatus = 'A' AND ma.wType = 'AGENT'
  LEFT JOIN dbo.AgentProfileComm apc1 ON apc1.CompNo = c.wCompNo AND pt.ProfileTranType = apc1.ProfileTranType AND ma.wAgentCodeIn = apc1.AgentCodeIn AND apc1.RollTypeGroup = 'CAPTITAL' AND ISNULL(apc1.RecStatus,'A') = 'A' 
  LEFT JOIN dbo.AgentProfileComm apc2 ON apc2.CompNo = c.wCompNo AND pt.ProfileTranType = apc2.ProfileTranType AND ma.wAgentCodeIn = apc2.AgentCodeIn AND apc2.RollTypeGroup = 'CASH' AND ISNULL(apc2.RecStatus,'A') = 'A' 
  LEFT JOIN dbo.AgentProfileComm apc3 ON apc3.CompNo = c.wCompNo AND pt.ProfileTranType = apc3.ProfileTranType AND ma.wAgentCodeIn = apc3.AgentCodeIn AND apc3.RollTypeGroup = 'CHIP' AND ISNULL(apc3.RecStatus,'A') = 'A' 
  WHERE lu.wType = 'PROFILE_LOC' 
    AND ma.wAgentCodeIn = @pAgentCodeIn
	AND (ISNULL(@pProfileTranType,'') = '' OR ISNULL(@pProfileTranType,'') = pt.ProfileTranType)
	AND (ISNULL(@pLocationGrp,'') = '' OR ISNULL(@pLocationGrp,'') = lu.wCode)
END
GO
