SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileBPlayRatioList]
(
   /*
	  API>SUNV2  18.5.1 GetAgentProfileBPlayRatioList    B仔佔成

	  2019-06-23 優化SP編寫
	  2019-06-23 SP改名 [apiGet].[SUN_GetAgentProfileBPlayRatio] -->[apiGet].[SUN_GetAgentProfileBPlayRatioList]

	  exec [apiGet].[SUN_GetAgentProfileBPlayRatioList] '1000010180','I'
	  exec [apiGet].[SUN_GetAgentProfileBPlayRatioList] '1000010180','D'
	  exec [apiGet].[SUN_GetAgentProfileBPlayRatioList] '1000010180000','D'

	*/
	@pAgentCodeIn VARCHAR(14),
	@pProfileTranType VARCHAR(10)   --I自己/D下線預設
)
AS
BEGIN
	SET NOCOUNT ON

	--Location List沒有Data時也要返回
	;WITH cteLocationList AS (
		SELECT  mc.wLocation
			,LocationGrpName = ISNULL(ml.wTitle, mc.wLocation)
			,LocationGrp = ISNULL(mc.wLocationGrp, '')
			,LocationSeqNo = ml.wSeqNo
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
	),
	--基本(沒有Data時的Default)
	cteBaseAgentProfileBPlayRatioDefault AS (
		SELECT AgentCodeIn = @pAgentCodeIn,
			ProfileTranType = @pProfileTranType,
			BaseLevel = 1,
			LocationGrp = 'all',
			LocationGrpName = 'ALL',
			UseAdvanced = 'N',
			CanBPlayMaxRatio = 'N'
	),
	---基本,只有一條
	cteBaseAgentProfileBPlayRatio AS (
		SELECT apbr.RowID,
               apbr.CrtTimestamp,
               apbr.AgentCodeIn,
               apbr.ProfileTranType,
               apbr.BaseLevel,
               apbr.UseAdvanced,
               apbr.LocationGrp,
               apbr.CompNo,
               apbr.CageCodeIn,
               apbr.CanBPlayMaxRatio,
               apbr.RecStatus,
               apbr.UpdBy,
               apbr.UpdDT
			FROM dbo.AgentProfileBPlayRatio apbr
			WHERE 
			    apbr.AgentCodeIn = @pAgentCodeIn
			   AND apbr.ProfileTranType = @pProfileTranType
			   AND apbr.BaseLevel =  1
			   AND apbr.RecStatus = 'A'
	),
	--List有多條
	cteAgentProfileBPlayRatio AS (
		SELECT * 
			FROM dbo.AgentProfileBPlayRatio apbr
			where	apbr.AgentCodeIn = @pAgentCodeIn
			   AND apbr.ProfileTranType = @pProfileTranType
			   AND apbr.BaseLevel =  2
			   AND apbr.RecStatus = 'A'
	)
	--基本 Join Default
	SELECT RowID = ISNULL(bapbr.RowID,0),
		   JsonType = 'DATA',---用於API Json時的第一層
		   LocationSeqNo = 0,
           bapbr.CrtTimestamp,
           AgentCodeIn = ISNULL(bapbr.AgentCodeIn,bapbrd.AgentCodeIn),
           ProfileTranType = ISNULL(bapbr.ProfileTranType,bapbrd.ProfileTranType),
           BaseLevel =  ISNULL(bapbr.BaseLevel,bapbrd.BaseLevel),
           UseAdvanced = ISNULL(bapbr.UseAdvanced,bapbrd.UseAdvanced),
           LocationGrp = ISNULL(bapbr.LocationGrp,bapbrd.LocationGrp),
		   bapbrd.LocationGrpName , --基本都是ALL
           CanBPlayMaxRatio = ISNULL(bapbr.CanBPlayMaxRatio,bapbrd.CanBPlayMaxRatio),
           bapbr.UpdBy,
           bapbr.UpdDT 
		FROM cteBaseAgentProfileBPlayRatioDefault bapbrd
		  LEFT  JOIN cteBaseAgentProfileBPlayRatio bapbr 
		  ON 1 = 1

	UNION ALL
	--多條List 地區 Join AgentProfileBPlayRatio Data(沒有Data時也要Default)
	SELECT RowID = ISNULL(apbr.RowID,0),
		   JsonType = 'SUBLIST', ---用於API JSON的Sub List
		   loc.LocationSeqNo,
           apbr.CrtTimestamp,
           AgentCodeIn = ISNULL(apbr.AgentCodeIn,@pAgentCodeIn),
           ProfileTranType = ISNULL(apbr.ProfileTranType,@pProfileTranType),
           BaseLevel =  ISNULL(apbr.BaseLevel,2),--第一層
           UseAdvanced = ISNULL(apbr.UseAdvanced,'N'),
           LocationGrp = ISNULL(apbr.LocationGrp,loc.LocationGrp),
		   loc.LocationGrpName , 
           CanBPlayMaxRatio = ISNULL(apbr.CanBPlayMaxRatio,'N'),
           apbr.UpdBy,
           apbr.UpdDT 
		FROM cteLocationList loc
		  LEFT  JOIN cteAgentProfileBPlayRatio apbr 
		  ON loc.LocationGrp = apbr.LocationGrp
		ORDER BY LocationSeqNo
		    
		
	--SELECT l.RowID,JsonType,LocationGrp,LocationGrpName,AgentCodeIn,ProfileTranType,BaseLevel,UseAdvanced,CanBPlayMaxRatio,UpdBy,UpdDT 
	--FROM (
	--	SELECT ap.RowID,JsonType = 'DATA',al.LocationGrp,al.LocationGrpName, al.AgentCodeIn, ProfileTranType = ISNULL(ap.ProfileTranType,@pProfileTranType), al.BaseLevel, ISNULL(ap.UseAdvanced,'N') AS UseAdvanced,
	--		   ISNULL(ap.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, ap.UpdBy, ap.UpdDT,SeqNo = 0
	--	FROM (
	--	  SELECT LocationGrp = 'all',LocationGrpName = 'ALL',AgentCodeIn =  @pAgentCodeIn, BaseLevel = 1
	--	) AS al 
	--	LEFT JOIN  dbo.AgentProfileBPlayRatio ap 
	--			ON al.LocationGrp = ap.LocationGrp 
	--		   AND al.AgentCodeIn = ap.AgentCodeIn 
	--		   AND ap.ProfileTranType = @pProfileTranType
	--		   AND ap.BaseLevel = al.BaseLevel 
	--		   AND ap.RecStatus = 'A'
	--	UNION ALL
	--	SELECT ap.RowID,JsonType = 'SUBLIST',al.wLocationGrp AS LocationGrp,al.wTitle AS LocationGrpName, AgentCodeIn  =  @pAgentCodeIn, ProfileTranType = ISNULL(ap.ProfileTranType,@pProfileTranType), 
	--		   ISNULL(ap.BaseLevel,2) AS BaseLevel, ISNULL(ap.UseAdvanced,'N') AS UseAdvanced,
	--		   ISNULL(ap.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, ap.UpdBy, ap.UpdDT,al.wSeqNo AS SeqNo
	--	FROM cteLocation al
	--	LEFT JOIN dbo.AgentProfileBPlayRatio ap  
	--			ON al.wLocationGrp = ap.LocationGrp 
	--		   AND ap.AgentCodeIn = @pAgentCodeIn
	--		   AND ap.ProfileTranType = @pProfileTranType
	--		   AND ap.BaseLevel = 2
	--		   AND ap.RecStatus = 'A'
 --   ) AS l ORDER BY SeqNo
END
GO
