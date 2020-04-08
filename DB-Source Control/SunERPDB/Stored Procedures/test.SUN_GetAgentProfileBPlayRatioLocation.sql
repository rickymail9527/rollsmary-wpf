SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SUN_GetAgentProfileBPlayRatioLocation]
(
   /*
	  API>SUNV2  18.5.3 Get Agent Profile BPlayRatio  Location   B仔佔成-公司 
	  exec [test].[SUN_GetAgentProfileBPlayRatioLocation] '1000010180','mac01','D'

	*/
	@pAgentCodeIn VARCHAR(14),
	@pLocationGrp VARCHAR(15),
	@pProfileTranType VARCHAR(10)   --I自己/D下線預設
)
AS
BEGIN
	SET NOCOUNT ON

	;WITH cteLocation AS (
		SELECT  mc.wLocation
			,wTitle = ISNULL(ml.wTitle, mc.wLocation)
			,wLocationGrp = ISNULL(mc.wLocationGrp, '')
			,ml.wSeqNo
		FROM [RollsMary].dbo.mCompany mc
		LEFT JOIN [RollsMary].dbo.mLookUp ml
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
		GROUP BY ml.wSeqNo
			,ml.wTitle
			,mc.wLocation
			,mc.wLocationGrp
	)
	SELECT LocationGrp,LocationGrpName,CompNo,CompCName,CageCodeIn,CageCName,AgentCodeIn,ProfileTranType,BaseLevel,JsonType,UseAdvanced,CanBPlayMaxRatio,UpdBy,UpdDT 
	FROM (
		SELECT al.wLocationGrp AS LocationGrp,al.wTitle AS LocationGrpName, ISNULL(ap.CompNo,0) AS CompNo, CompCName = '', ISNULL(ap.CageCodeIn,'') AS CageCodeIn,CageCName = '', AgentCodeIn  =  @pAgentCodeIn, ISNULL(ap.ProfileTranType,@pProfileTranType) AS ProfileTranType, 
			   ISNULL(ap.BaseLevel,2) AS BaseLevel, ISNULL(ap.UseAdvanced,'N') AS UseAdvanced,
			   ISNULL(ap.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, ap.UpdBy, ap.UpdDT,SeqNo = 0,JsonType = 'LOCATION'
		FROM cteLocation al
		LEFT JOIN dbo.AgentProfileBPlayRatio ap  
				ON al.wLocationGrp = ap.LocationGrp 
			   AND ap.BaseLevel = 2
			   AND ap.RecStatus = 'A'
			   AND ap.AgentCodeIn = @pAgentCodeIn
			   AND ap.LocationGrp = @pLocationGrp
			   AND ap.ProfileTranType = @pProfileTranType
        WHERE al.wLocationGrp = @pLocationGrp 
		UNION ALL 
		SELECT al.wLocationGrp AS LocationGrp,al.wTitle AS LocationGrpName, mc.wCompNo AS CompNo, mc.wCName AS CompCName, mg.wCageCodeIn AS CageCodeIn, mg.wCName AS CageCName, AgentCodeIn  =  @pAgentCodeIn, ISNULL(ap.ProfileTranType,@pProfileTranType) AS ProfileTranType, 
			   ISNULL(ap.BaseLevel,3) AS BaseLevel, ISNULL(ap.UseAdvanced,'N') AS UseAdvanced,
			   ISNULL(ap.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, ap.UpdBy, ap.UpdDT,SeqNo = mc.wSortSeq,JsonType = 'LOCATION'
		FROM [RollsMary].dbo.mCompany mc 
		INNER JOIN [RollsMary].dbo.mCage mg ON mg.wCompNo = mc.wCompNo
		LEFT JOIN cteLocation al ON mc.wLocationGrp = al.wLocationGrp
		LEFT JOIN dbo.AgentProfileBPlayRatio ap  
				ON mc.wLocationGrp = ap.LocationGrp 
			   AND mc.wCompNo = ap.CompNo
			   AND mg.wCageCodeIn = ap.CageCodeIn
			   AND ap.BaseLevel = 3
			   AND ap.RecStatus = 'A'
			   AND ap.AgentCodeIn = @pAgentCodeIn
			   AND ap.ProfileTranType = @pProfileTranType
        WHERE mc.wStatus = 'A' AND mg.wStatus = 'A' AND mc.wLocationGrp = @pLocationGrp
    ) AS l ORDER BY SeqNo
END
GO
