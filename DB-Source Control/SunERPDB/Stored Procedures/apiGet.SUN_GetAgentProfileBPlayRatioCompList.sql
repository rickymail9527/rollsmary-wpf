SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileBPlayRatioCompList]
(
   /*
	  API>SUNV2  18.5.2  getAgentProfileBPlayRatioCompList    B仔佔成-公司 

	  2019-06-23 優化SP寫法
	  2019-06-23 SP改名 [apiGet].[SUN_GetAgentProfileBPlayRatioLocation] -->[apiGet].[SUN_GetAgentProfileBPlayRatioCompList]
	  2016-06-23 19:30 公司List時加上AND wNotForRolling = 0(中央賬房不用顯示)

	  exec [apiGet].[SUN_GetAgentProfileBPlayRatioCompList] '1000010180','mac01','D'
	  exec [apiGet].[SUN_GetAgentProfileBPlayRatioCompList] '1000010180','aust01','D'
	   --修改前的版本
	  exec [test].[SUN_GetAgentProfileBPlayRatioLocation] '1000010180','mac01','D'

	*/
	@pAgentCodeIn VARCHAR(14),
	@pLocationGrp VARCHAR(15),
	@pProfileTranType VARCHAR(10)   --I自己/D下線預設
)
AS
BEGIN
	SET NOCOUNT ON
	--Base基本 睇BaseLevel= 2 地區,用於確定整個JSON的進階(UseAdvanced)
	--List睇 BaseLevel=3, 查公司
	
	--Base睇BaseLevel= 2 地區(沒有Data時的Default) 
	;WITH cteBaseLocation AS (
		SELECT  mc.wLocation
			,LocationGrpName = ISNULL(ml.wTitle, mc.wLocation)
			,LocationGrp = ISNULL(mc.wLocationGrp, '')
		FROM [RollsMary].dbo.mCompany mc
		LEFT JOIN [RollsMary].dbo.mLookUp ml
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
			AND mc.wLocationGrp = @pLocationGrp --只找對應的那一條
		GROUP BY ml.wSeqNo
			,ml.wTitle
			,mc.wLocation
			,mc.wLocationGrp
	),	
	---Base基本,只有一條(睇BaseLevel= 2)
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
			   AND apbr.LocationGrp = @pLocationGrp
			   AND apbr.BaseLevel =  2
			   AND apbr.RecStatus = 'A'
	),
	--List公司(沒有Data時用此作爲公司Default)
	cteListComp AS (
		SELECT  mc.wLocation
			,LocationGrpName = ISNULL(ml.wTitle, mc.wLocation)
			,LocationGrp = ISNULL(mc.wLocationGrp, '')
			,CompNo = mc.wCompNo 
			,SortSeq = mc.wSortSeq
			,CompCName = mc.wCName  
			,CageCodeIn = mcg.wCageCodeIn   
			,CageCName = mcg.wCName 
		FROM RollsMary.dbo.mCompany mc
		INNER JOIN  RollsMary.dbo.mCage mcg ON mc.wCompNo = mcg.wCompNo
		LEFT JOIN RollsMary.dbo.mLookUp ml
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
			AND mc.wNotForRolling = 0
			AND mc.wLocationGrp = @pLocationGrp --只找對應的那一條
	
	),
	--List有多條
	cteAgentProfileBPlayRatio AS (
		SELECT * 
			FROM dbo.AgentProfileBPlayRatio apbr
			where	apbr.AgentCodeIn = @pAgentCodeIn
			   AND apbr.ProfileTranType = @pProfileTranType
			   AND apbr.LocationGrp = @pLocationGrp
			   AND apbr.BaseLevel =  3
			   AND apbr.RecStatus = 'A'
	)
	--基本 Join Default
	SELECT RowID = ISNULL(bapbr.RowID,0),
		   JsonType = 'DATA',---用於API Json時的第一層
		   LocationGrp = ISNULL(bapbr.LocationGrp,bloc.LocationGrp),
		   bloc.LocationGrpName , 
		   CompNo = 0,
		  SortSeq = 0,
		   CageCodeIn = '',
		   CageCName = '',
           bapbr.CrtTimestamp,
           AgentCodeIn = ISNULL(bapbr.AgentCodeIn,@pAgentCodeIn),
           ProfileTranType = ISNULL(bapbr.ProfileTranType,@pProfileTranType),
           BaseLevel =  ISNULL(bapbr.BaseLevel,2),
           UseAdvanced = ISNULL(bapbr.UseAdvanced,'N'),
           CanBPlayMaxRatio = ISNULL(bapbr.CanBPlayMaxRatio,'N'),
           bapbr.UpdBy,
           bapbr.UpdDT 
		FROM cteBaseLocation bloc
		  LEFT  JOIN cteBaseAgentProfileBPlayRatio bapbr 
		  ON 1 = 1

	UNION ALL
	--多條List 地區 Join AgentProfileBPlayRatio Data(沒有Data時也要Default)
	SELECT RowID = ISNULL(apbr.RowID,0),
		   JsonType = 'SUBLIST', ---用於API JSON的Sub List
		    LocationGrp = ISNULL(apbr.LocationGrp,lcom.LocationGrp),
		   lcom.LocationGrpName , 
		   lcom.CompNo,
		   lcom.SortSeq,
		   lcom.CageCodeIn,
		   lcom.CageCName,
           apbr.CrtTimestamp,
           AgentCodeIn = ISNULL(apbr.AgentCodeIn,@pAgentCodeIn),
           ProfileTranType = ISNULL(apbr.ProfileTranType,@pProfileTranType),
           BaseLevel =  ISNULL(apbr.BaseLevel,3),
           UseAdvanced = ISNULL(apbr.UseAdvanced,'N'),
           CanBPlayMaxRatio = ISNULL(apbr.CanBPlayMaxRatio,'N'),
           apbr.UpdBy,
           apbr.UpdDT 
		FROM cteListComp lcom
		  LEFT  JOIN cteAgentProfileBPlayRatio apbr 
		  ON lcom.CageCodeIn = apbr.CageCodeIn
		ORDER BY SortSeq

	/* 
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
			   ISNULL(ap.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, ap.UpdBy, ap.UpdDT,SeqNo = mc.wSortSeq,JsonType = 'COMMLIST'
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
	*/
END
GO
