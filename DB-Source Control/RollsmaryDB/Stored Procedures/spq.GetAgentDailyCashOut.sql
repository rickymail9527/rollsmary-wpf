SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentDailyCashOut]
(
	@pAgentCodeIn		AS NVARCHAR(14),
	@pCashOut			AS NUMERIC(18,4)
)
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		
	DECLARE @sAgentCodeIn AS	VARCHAR(14) = @pAgentCodeIn
	, @sCashOut AS NUMERIC(18,4) = @pCashOut
	, @sDailyLimit_In AS NUMERIC(18,4) = 10000000
	, @sDailyLimit_Out AS NUMERIC(18,4) = 10000000
	, @sDailyIn AS NUMERIC(18,4) = 0
	, @sDailyOut AS NUMERIC(18,4) = 0
	, @sToday AS DATE = GETDATE()
	, @sLineGrp AS VARCHAR(20) = ''

	IF (SELECT COUNT(1) FROM dbo.mAgentCompRelate macr WHERE macr.wAgentCodeIn = @sAgentCodeIn) > 0
	BEGIN
		RETURN
	END

	IF @sAgentCodeIn IN (
		'1000010180'
		,'1000011769'
		,'1000031510'
		,'1000029881'
		,'9500026037'
		,'1000011770'
		,'1000011771'
	)
	BEGIN
		RETURN
	END


	IF (SELECT wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn) = 'AGENT' 
	BEGIN

		;WITH cteRollingCentre AS (
			SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
			INNER JOIN dbo.eRollingCentre erc
			ON erc.wBatchGuid = ercd.wBatchGuid
			WHERE ercd.wCurDateTime >= @sToday
			AND erc.wAgentCodeIn = @sAgentCodeIn
			AND ercd.wType = 'ECHIP_B'
		), cteBPlay AS (
			SELECT ect.* FROM dbo.eChipTran ect 
			INNER JOIN dbo.eChipTranMapping ectm
			ON ect.RowID = ectm.wChipTranRid
			WHERE ect.wAgentCodeIn = @sAgentCodeIn
			AND ect.wCurDateTime >= @sToday
		), cteGuid AS (
			SELECT wGuid FROM cteRollingCentre
			UNION ALL 
			SELECT wGuid FROM cteBPlay
		)

		SELECT
		@sDailyIn = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType = 'CASH' AND etcd.wRelatType = 'CHIP' AND etcd.wRelatSubType = 'B' THEN 1 ELSE 0 END) ,
		@sDailyOut = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
		@sLineGrp = ma.wLineGrp
		FROM dbo.mAgent ma
		LEFT JOIN dbo.eTransferCentreDtl etcd 		
		ON etcd.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN cteGuid cg
		ON etcd.wGuid = cg.wGuid
		WHERE etcd.wAgentCodeIn = @sAgentCodeIn
		AND etcd.wCurDateTime >= @sToday
		AND etcd.wProcessType = 'STC'
		AND cg.wGuid IS NULL
		GROUP BY etcd.wAgentCodeIn, ma.wLineGrp
	
		;WITH cteUser AS (
			SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
			FROM dbo.mAgentFollow maf 
			INNER JOIN dbo.mDepartment md
			ON maf.wDeptRid = md.RowID
			INNER JOIN dbo.eTeamMembers etm
			ON maf.wTeamRid = etm.wTeamRID
			INNER JOIN dbo.mUsr mu
			ON etm.wUsrRid = mu.RowID
			WHERE maf.wStatus = 'A' 
			AND maf.wYearMth = ''
			AND etm.wStatus = 'A'
			AND etm.wYearMth = ''
			AND etm.wRole = 'LEADER'
			AND maf.wDeptRid = 28
			AND maf.wAgentCodeIn = @sAgentCodeIn
			ORDER BY etm.wCreateDt DESC
            
			UNION ALL
            
			SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
			FROM dbo.mAgentFollow maf 
			INNER JOIN dbo.mDepartment md
			ON maf.wDeptRid = md.RowID
			INNER JOIN dbo.eTeamMembers etm
			ON maf.wTeamRid = etm.wTeamRID
			INNER JOIN dbo.mUsr mu
			ON etm.wUsrRid = mu.RowID
			WHERE maf.wStatus = 'A' 
			AND maf.wYearMth = ''
			AND etm.wStatus = 'A'
			AND etm.wYearMth = ''
			AND etm.wRole = 'LEADER'
			AND maf.wDeptRid = 34
			AND maf.wAgentCodeIn = @sAgentCodeIn
			ORDER BY etm.wCreateDt desc

		), cteResult AS (
			SELECT @sAgentCodeIn AS wAgentCodeIn, 
			ISNULL(@sDailyIn, 0) AS wInAmountHKD, 
			ISNULL(@sDailyOut, 0) AS wOutAmountHKD, 
			--(@sCashOut + ISNULL(@sDailyOut, 0)) - ISNULL(@sDailyIn, 0) - @sDailyLimit AS wDailyLimit,
		
			CASE 
				WHEN @sCashOut > 0 
				THEN (@sCashOut + ISNULL(@sDailyOut, 0)) - ISNULL(@sDailyIn, 0) - @sDailyLimit_Out
				ELSE (@sCashOut * -1 + ISNULL(@sDailyIn, 0)) - ISNULL(@sDailyOut, 0) - @sDailyLimit_In 
			END 
			AS wDailyLimit,

			CASE WHEN wCode = 'DEVELOP' THEN cu.wCName ELSE '' END AS wMDCName,
			CASE WHEN wCode = 'DEVELOP' THEN cu.wPrivateTel ELSE '' END AS wMDTel,
			CASE WHEN wCode = 'HOUSEKEEPER' THEN cu.wCName ELSE '' END AS wVIPCName,
			CASE WHEN wCode = 'HOUSEKEEPER' THEN cu.wPrivateTel ELSE '' END AS wVIPTel 
			FROM dbo.mAgent ma
			LEFT JOIN cteUser cu
			ON ma.wAgentCodeIn = cu.wAgentCodeIn
			WHERE ma.wAgentCodeIn = @sAgentCodeIn
		), cteLvAgent AS (
			--CASE 1: 原始股東及其下線 (B.C.G.M.K線)
			--CASE 2: 股東下線
			--CASE 3: 有MD/VIP 跟進人戶口
			--CASE 4: 其他 (無跟進人)
			SELECT ma.wAgentCodeIn,mal.wLvlAgentCodeIn,ma2.wIsDirectCreditAcc	
			FROM dbo.mAgent ma
			INNER JOIN dbo.mAgentLevel mal
			ON ma.wAgentCodeIn = mal.wAgentCodeIn
			AND mal.wExpireYearMth = ''
			INNER JOIN dbo.mAgent ma2
			ON mal.wLvlAgentCodeIn = ma2.wAgentCodeIn
			WHERE ma.wAgentCodeIn = @sAgentCodeIn
			AND ma2.wIsDirectCreditAcc = 'Y'
		), cteLvAgentCapital AS (
			SELECT la.wAgentCodeIn, COUNT(*) AS wCnt
			FROM cteLvAgent la
			INNER JOIN dbo.mAgentBal mab
			ON la.wLvlAgentCodeIn = mab.wAgentCodeIn
			WHERE mab.wCapitalAmt > 0
			GROUP BY la.wAgentCodeIn
		)


		SELECT cr.wAgentCodeIn,
			   cr.wInAmountHKD,
			   cr.wOutAmountHKD,
			   cr.wDailyLimit,
			   CASE 
			   WHEN @sLineGrp IN ('B','C','G','M','K') THEN '1' 
			   WHEN ct.wCnt > 0 THEN '2'
			   WHEN Max(cr.wMDCName) <> '' OR Max(cr.wVIPCName) <> '' THEN '3'
			   ELSE '4' END AS wType,
			   Max(cr.wMDCName) AS wMDCName, 
			   Max(cr.wMDTel) AS wMDTel,
			   Max(cr.wVIPCName) AS wVIPCName,
			   Max(cr.wVIPTel) AS wVIPTel
		FROM cteResult cr
		LEFT JOIN cteLvAgentCapital ct
		ON cr.wAgentCodeIn = ct.wAgentCodeIn
		GROUP BY 
			cr.wAgentCodeIn,
			cr.wInAmountHKD,
			cr.wOutAmountHKD,
			cr.wDailyLimit,
			ct.wCnt
	END
	ELSE
	BEGIN

		RETURN


	END
GO
