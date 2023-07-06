SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--EXEC [spq].[GetSMSRolling] 10000000010712
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSWeeklyRollingGift]
(
	@pAgentCodeIn AS VARCHAR(14),
    @pRollTranID AS BIGINT
)
AS
--DECLARE
--	@pRollTranID AS BIGINT = 23000000050270, 
-- @pSection AS INT = NULL
BEGIN
    SET NOCOUNT ON;


	DECLARE @tmpPromotionPeroid TABLE(
		PeroidNo INT,
		StartDate DATETIME,
		EndDate DATETIME
	)

	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(1, '2020-10-01 08:00:00', '2020-10-12 07:59:59') --UAT
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(2, '2020-10-12 08:00:00', '2020-10-19 07:59:59')
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(3, '2020-10-19 08:00:00', '2020-10-26 07:59:59')
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(4, '2020-10-26 08:00:00', '2020-11-02 07:59:59')
	INSERT INTO @tmpPromotionPeroid(PeroidNo, StartDate, EndDate)VALUES(5, '2020-11-13 08:00:00', '2020-12-01 07:59:59')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-10-01', '2020-10-11') --UAT
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-10-12', '2020-10-18')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-10-19', '2020-10-25')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-10-26', '2020-11-01')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-06-29', '2020-07-05')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-06', '2020-07-12')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-13', '2020-07-19')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-20', '2020-07-26')
	--INSERT INTO @tmpPromotionPeroid(StartDate,EndDate)VALUES('2020-07-27', '2020-08-03')

	--DECLARE @tmpRollingGiftMap TABLE(
	--	GiftRank INT,
	--	PlayerRolling NUMERIC(18,4),
	--	AgentRolling NUMERIC(18,4),
	--	GiftAmount NUMERIC(18,4)
	--)

	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(1,8880000,18880000,5000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(2,16880000,38880000,10000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(3,38880000,68880000,15000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(4,68880000,128880000,20000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(5,108880000,228880000,50000)

	DECLARE @tmpRollingGiftMap TABLE(
		GiftRank INT,
		PlayerRolling NUMERIC(18,4),
		AgentRolling NUMERIC(18,4),
		GiftAmount NUMERIC(18,4)
	)

	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(1,40000000,40000000,10000)
	INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(2,80000000,80000000,20000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(3,150000000,150000000,60000)  --OP#41775
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(4,200000000,200000000,80000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(5,250000000,250000000,140000)
	--INSERT INTO @tmpRollingGiftMap(GiftRank,PlayerRolling,AgentRolling,GiftAmount)VALUES(6,350000000,350000000,200000)

	--SELECT TOP 100 * FROM RollsMary.dbo.eCompShift AS ecs ORDER BY ecs.wUpdDt DESC

	--SELECT TOP 10 * FROM RollsMary.dbo.eRollTranDtl AS ertd ORDER BY ertd.wRollDateTime DESC

	--SELECT TOP 100 * FROM RollsMary.dbo.eRollTran AS ert ORDER BY ert.wInDateTime DESC

	;WITH cteUser AS (
			SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
			FROM RollsMary.dbo.mAgentFollow maf 
			INNER JOIN RollsMary.dbo.mDepartment md
			ON maf.wDeptRid = md.RowID
			INNER JOIN RollsMary.dbo.eTeamMembers etm
			ON maf.wTeamRid = etm.wTeamRID
			INNER JOIN RollsMary.dbo.mUsr mu
			ON etm.wUsrRid = mu.RowID
			WHERE maf.wStatus = 'A' 
			AND maf.wYearMth = ''
			AND etm.wStatus = 'A'
			AND etm.wYearMth = ''
			AND etm.wRole = 'LEADER'
			AND maf.wDeptRid = 28
			AND maf.wAgentCodeIn = @pAgentCodeIn
			ORDER BY etm.wCreateDt DESC
            
			--UNION ALL
            
			--SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
			--FROM RollsMary.dbo.mAgentFollow maf 
			--INNER JOIN RollsMary.dbo.mDepartment md
			--ON maf.wDeptRid = md.RowID
			--INNER JOIN RollsMary.dbo.eTeamMembers etm
			--ON maf.wTeamRid = etm.wTeamRID
			--INNER JOIN RollsMary.dbo.mUsr mu
			--ON etm.wUsrRid = mu.RowID
			--WHERE maf.wStatus = 'A' 
			--AND maf.wYearMth = ''
			--AND etm.wStatus = 'A'
			--AND etm.wYearMth = ''
			--AND etm.wRole = 'LEADER'
			--AND maf.wDeptRid = 34
			--AND maf.wAgentCodeIn = @pAgentCodeIn
			--ORDER BY etm.wCreateDt desc
		), cteRollingHKD AS (
			--SELECT ert.wAgentCodeIn, SUM(ertd.wRollingHKD) AS wRollingHKD, ert.wOutDateTime
			--FROM RollsMary.dbo.eRollTran AS ert 
			--INNER JOIN RollsMary.dbo.eCompShift AS ecs ON ecs.wCompNo = ert.wCompNo AND ecs.wCageCodeIn = ert.wCageCodeIn AND ert.wOutDateTime BETWEEN ecs.wStartDateTime AND ISNULL(ecs.wEndDateTime,'2046-12-31')
			----INNER JOIN @tmpPromotionPeroid AS tpp ON ecs.wDate BETWEEN tpp.StartDate AND tpp.EndDate 
			----LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ertd.wDate BETWEEN tpp.StartDate AND tpp.EndDate AND ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn
			--INNER JOIN @tmpPromotionPeroid AS tpp ON ert.wOutDateTime BETWEEN tpp.StartDate AND tpp.EndDate -- #OP 41143 龍虎榜的每期時間段改用實際離場時候做判斷
			--LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn
			--INNER JOIN RollsMary.dbo.eRollTran AS ert2 ON ert2.wTranNo = ertd.wTranNo AND ert2.wStatus = 'C' AND ert2.wShowType IN ('','BX')
			--INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ert2.wCompNo AND mc.wLocation = 'macau'
			--WHERE ert.RowID = @pRollTranID
			--GROUP BY ert.wAgentCodeIn, ert.wOutDateTime
			SELECT ert.wAgentCodeIn, SUM(ertd.wRollingHKD) AS wRollingHKD, ert.wOutDateTime
			FROM RollsMary.dbo.eRollTran AS ert 
			--INNER JOIN @tmpPromotionPeroid AS tpp ON ecs.wDate BETWEEN tpp.StartDate AND tpp.EndDate 
			--LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ertd.wDate BETWEEN tpp.StartDate AND tpp.EndDate AND ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn
			INNER JOIN @tmpPromotionPeroid AS tpp ON ert.wOutDateTime BETWEEN tpp.StartDate AND tpp.EndDate -- #OP 41143 龍虎榜的每期時間段改用實際離場時候做判斷
			INNER JOIN RollsMary.dbo.eRollTran AS ert2 ON (ert2.wOutDateTime BETWEEN tpp.StartDate AND tpp.EndDate) AND ert2.wStatus = 'C' AND ert2.wShowType IN ('','BX') AND ert2.wAgentCodeIn = ert.wAgentCodeIn AND ert2.wCurrCode <> 'PHP'
			LEFT JOIN RollsMary.dbo.eRollTranDtl AS ertd ON ert2.wTranNo = ertd.wTranNo AND ISNULL(ertd.wSettleInstantTranNo,'') = '' AND ertd.wAgentCodeIn = ert.wAgentCodeIn
			--INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ert2.wCompNo AND mc.wLocation = 'macau'
			WHERE ert.RowID = @pRollTranID
			GROUP BY ert.wAgentCodeIn, ert.wOutDateTime
		), cteMaxGiftRank AS (
			SELECT cr.wAgentCodeIn, MAX(ISNULL(trgm.GiftRank,0)) AS GiftRank, MAX(ISNULL(trgm.GiftAmount,0)) AS GiftAmount
			FROM cteRollingHKD cr 
			INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = cr.wAgentCodeIn
			LEFT JOIN @tmpRollingGiftMap AS trgm ON wRollingHKD > IIF(LEFT(ma.wAccountType, 1) = 'G', trgm.PlayerRolling, trgm.AgentRolling)
			GROUP BY cr.wAgentCodeIn
		), cteAgentLevel AS (
			SELECT mal.wAgentCodeIn, ma.wAgentCode_Old AS UpLvlAgentCode_Old
			FROM RollsMary.dbo.mAgentLevel AS mal
			INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn AND ma.wAgentCode_Old IN ('AM1','ZU88')
			WHERE mal.wAgentCodeIn = @pAgentCodeIn 
		)
		SELECT ma.wAgentCodeIn AS AgentCodeIn, ma.wSex AS Sex, ma.wShareGrp AS AgentLine, ISNULL(cal.UpLvlAgentCode_Old,'') AS UpLvlAgentCode_Old, cr.wRollingHKD AS TotalRollingHKD, ISNULL(mgr.GiftAmount,0) AS GiftAmount,
			IIF(LEFT(ma.wAccountType, 1) = 'G', trgm.PlayerRolling, trgm.AgentRolling) - cr.wRollingHKD AS DiffRollingHKD, ISNULL(trgm.GiftAmount,0) AS NextGiftAmount,
			ISNULL(cu.wCName,'') AS FollowerCName, ISNULL(cu.wPrivateTel,'') AS FollowerPhoneNo, wOutDateTime AS OutDateTime
		FROM cteRollingHKD cr
		INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = cr.wAgentCodeIn
		INNER JOIN cteMaxGiftRank mgr ON mgr.wAgentCodeIn = cr.wAgentCodeIn
		LEFT JOIN @tmpRollingGiftMap AS trgm ON trgm.GiftRank = mgr.GiftRank + 1
		LEFT JOIN cteAgentLevel AS cal ON cal.wAgentCodeIn = cr.wAgentCodeIn
		LEFT JOIN cteUser cu ON cu.wAgentCodeIn = cr.wAgentCodeIn

END;









GO
