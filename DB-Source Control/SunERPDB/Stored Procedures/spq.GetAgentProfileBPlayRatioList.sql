SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileBPlayRatioList]
(
   /*
	  股東下線設定 --> 下線預設條件/下線獨立戶口設定--> B仔下線佔成設定 GetAgentProfileBPlayRatioList    B仔佔成

	  2019-06-25 創建

	  exec [spq].[GetAgentProfileBPlayRatioList] '1000010180','I'
	  exec [spq].[GetAgentProfileBPlayRatioList] '1000010180','D'
	  exec [spq].[GetAgentProfileBPlayRatioList] '1000010180000','D'

	*/
	@pAgentCodeIn VARCHAR(14),
	@pProfileTranType VARCHAR(10)   --I下線獨立戶口設定/D下線預設條件
)
AS
BEGIN
	SET NOCOUNT ON

	--Location List沒有Data時也要返回
	;WITH cteLocationList AS (
		SELECT  mc.wLocation,
			LocationGrpName = ISNULL(ml.wTitle, mc.wLocation),
			LocationGrp = ISNULL(mc.wLocationGrp, ''),
			LocationSeqNo = ml.wSeqNo,
			CompNo = 0,
			CompCName = N'',
			CageCodeIn = N'',
			CageCName = N''
		FROM RollsMary.dbo.mCompany mc WITH(NOLOCK)
		LEFT JOIN RollsMary.dbo.mLookUp ml WITH(NOLOCK)
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
		GROUP BY ml.wSeqNo
			,ml.wTitle
			,mc.wLocation
			,mc.wLocationGrp
	), cteCompList AS(
		SELECT  mc.wLocation,
			LocationGrpName = ISNULL(ml.wTitle, mc.wLocation),
			LocationGrp = ISNULL(mc.wLocationGrp, ''),
			LocationSeqNo = ml.wSeqNo,
			CompNo = mc.wCompNo, 
			SortSeq = mc.wSortSeq,
			CompCName = mc.wCName,  
			CageCodeIn = mcg.wCageCodeIn,   
			CageCName = mcg.wCName 
		FROM RollsMary.dbo.mCompany mc WITH(NOLOCK)
		INNER JOIN  RollsMary.dbo.mCage mcg WITH(NOLOCK) ON mc.wCompNo = mcg.wCompNo
		LEFT JOIN RollsMary.dbo.mLookUp ml WITH(NOLOCK)
			ON mc.wLocation = ml.wCode
		WHERE ml.wType = 'COUNTRY'
			AND ml.wActive = 'Y'
			AND mc.wStatus = 'A'
	),
	--基本(沒有Data時的Default)
	cteBaseAgentProfileBPlayRatioDefault AS (
		SELECT AgentCodeIn = @pAgentCodeIn,
			ProfileTranType = @pProfileTranType,
			BaseLevel = 1,
			LocationGrp = 'all',
			LocationGrpName = 'ALL',
			CompNo = 0,
			CompCName = N'',
			CageCodeIn = N'',
			CageCName = N'',
			UseAdvanced = 'N',
			CanBPlayMaxRatio = 'N'
	),
	---基本,只有一條
	cteAgentProfileBPlayRatio_Level1 AS (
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
	cteAgentProfileBPlayRatio_Level2 AS (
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
		WHERE apbr.AgentCodeIn = @pAgentCodeIn
			   AND apbr.ProfileTranType = @pProfileTranType
			   AND apbr.BaseLevel =  2
			   AND apbr.RecStatus = 'A'
	),
	--List有多條
	cteAgentProfileBPlayRatioBase_Level3 AS (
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
		WHERE apbr.AgentCodeIn = @pAgentCodeIn
			AND apbr.ProfileTranType = @pProfileTranType
			AND apbr.BaseLevel =  3
			AND apbr.RecStatus = 'A'
	),cteData AS (
		--基本 Join Default
		SELECT RowID = ISNULL(bapbrl1.RowID,0),
			   LocationSeqNo = 0,
			   SortSeqNo = 0,
			   bapbrl1.CrtTimestamp,
			   AgentCodeIn = ISNULL(bapbrl1.AgentCodeIn,bapbrd.AgentCodeIn),
			   ProfileTranType = ISNULL(bapbrl1.ProfileTranType,bapbrd.ProfileTranType),
			   BaseLevel =  ISNULL(bapbrl1.BaseLevel,bapbrd.BaseLevel),
			   UseAdvanced = ISNULL(bapbrl1.UseAdvanced,bapbrd.UseAdvanced),
			   LocationGrp = ISNULL(bapbrl1.LocationGrp,bapbrd.LocationGrp),
			   bapbrd.LocationGrpName,
			   CompNo = ISNULL(bapbrl1.CompNo,0),
			   bapbrd.CompCName,
			   CageCodeIn = ISNULL(bapbrl1.CageCodeIn,N''),
			   bapbrd.CageCName , --基本都是ALL
			   CanBPlayMaxRatio = ISNULL(bapbrl1.CanBPlayMaxRatio,bapbrd.CanBPlayMaxRatio),
			   bapbrl1.UpdBy,
			   bapbrl1.UpdDT 
			FROM cteBaseAgentProfileBPlayRatioDefault bapbrd
			  LEFT  JOIN cteAgentProfileBPlayRatio_Level1 bapbrl1 
			  ON 1 = 1

		UNION ALL
		--多條List 地區 Join AgentProfileBPlayRatio Data(沒有Data時也要Default)
		SELECT RowID = ISNULL(apbrl2.RowID,0),
			   loc.LocationSeqNo,
			   SortSeqNo = 0,
			   apbrl2.CrtTimestamp,
			   AgentCodeIn = ISNULL(apbrl2.AgentCodeIn,@pAgentCodeIn),
			   ProfileTranType = ISNULL(apbrl2.ProfileTranType,@pProfileTranType),
			   BaseLevel =  ISNULL(apbrl2.BaseLevel,2),--第一層
			   UseAdvanced = ISNULL(apbrl2.UseAdvanced,'N'),
			   LocationGrp = ISNULL(apbrl2.LocationGrp,loc.LocationGrp),
			   loc.LocationGrpName , 
			   CompNo = ISNULL(apbrl2.CompNo,0),
			   loc.CompCName,
			   CageCodeIn = ISNULL(apbrl2.CageCodeIn,N''),
			   loc.CageCName , --基本都是ALL
			   CanBPlayMaxRatio = ISNULL(apbrl2.CanBPlayMaxRatio,'N'),
			   apbrl2.UpdBy,
			   apbrl2.UpdDT 
			FROM cteLocationList loc
			  LEFT  JOIN cteAgentProfileBPlayRatio_Level2 apbrl2 
			  ON loc.LocationGrp = apbrl2.LocationGrp
		UNION ALL
		--多條List 地區 Join AgentProfileBPlayRatio Data(沒有Data時也要Default)
		SELECT RowID = ISNULL(apbrl3.RowID,0),
			   ccl.LocationSeqNo,
			   ccl.SortSeq,
			   apbrl3.CrtTimestamp,
			   AgentCodeIn = ISNULL(apbrl3.AgentCodeIn,@pAgentCodeIn),
			   ProfileTranType = ISNULL(apbrl3.ProfileTranType,@pProfileTranType),
			   BaseLevel =  ISNULL(apbrl3.BaseLevel,3),--第一層
			   UseAdvanced = ISNULL(apbrl3.UseAdvanced,'N'),
			   LocationGrp = ISNULL(apbrl3.LocationGrp,ccl.LocationGrp),
			   ccl.LocationGrpName , 
			   ccl.CompNo,
			   ccl.CompCName,
			   ccl.CageCodeIn,
			   ccl.CageCName , --基本都是ALL
			   CanBPlayMaxRatio = ISNULL(apbrl3.CanBPlayMaxRatio,'N'),
			   apbrl3.UpdBy,
			   apbrl3.UpdDT 
			FROM cteCompList ccl
			LEFT  JOIN cteAgentProfileBPlayRatioBase_Level3 apbrl3 
			  ON ccl.LocationGrp = apbrl3.LocationGrp AND ccl.CompNo = apbrl3.CompNo AND ccl.CageCodeIn = apbrl3.CageCodeIn
	)
	SELECT SortSeqNo = ROW_NUMBER() OVER (ORDER BY cd.BaseLevel,cd.LocationSeqNo,cd.SortSeqNo),
		   cd.RowID,
		   cd.CrtTimestamp,
		   cd.AgentCodeIn,
		   cd.ProfileTranType,
		   cd.BaseLevel,
		   cd.UseAdvanced,
		   cd.LocationGrp,
		   cd.LocationGrpName,
		   cd.CompNo,
		   cd.CompCName,
		   cd.CageCodeIn,
		   cd.CageCName,
		   cd.CanBPlayMaxRatio,
		   cd.UpdBy,
		   cd.UpdDT
	FROM cteData cd

END
GO
