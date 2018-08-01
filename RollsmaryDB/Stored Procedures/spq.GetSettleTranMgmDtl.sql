SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSettleTranMgmDtl] 
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6),
	@pGuid varchar(30)
AS
BEGIN
	SET NOCOUNT ON;	

	/*
	DECLARE @Result AS TABLE(
		  wSettleTranRID	bigint,
		  wRollBackRID		VARCHAR(17),
		  wCompNo			INT,
		  wCompCName		NVARCHAR(20),
		  wCageCodeIn		VARCHAR(14),
		  wLocationGrp		VARCHAR(20),
		  wLocation			NVARCHAR(15),
		  wAgentCode		nvarchar(20),
		  wAgentCodeIn		varchar(14),
		  wAgentCName		nvarchar(20),
		  wCurrCode			VARCHAR(3),
		  wAmount			NUMERIC(18,4),
		  wRewards			NUMERIC(18,4)
	   )
	SELECT * FROM  @Result	RETURN
	--*/

	SELECT 
	   mc.wCurrCode, 
	   wTitle = ISNULL(ml.wTitle,mc.wLocation),
	   mc.wLocation, 
	   wLocationGrp = ISNULL(mc.wLocationGrp, '')
	into #sLocGrp
	FROM 
	    mCompany mc 
	LEFT JOIN 
	    mLookUp ml on mc.wLocation=ml.wCode 
	WHERE 
	    ml.wType='COUNTRY' 
	    and ml.wActive='Y'
	    and mc.wStatus= 'A'
	GROUP BY 
	   mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp


	;WITH cteAllSettleTranDtlSum AS (
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wComm, wGuid, wTranType, wSettleTranNo FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wComm, wGuid, wTranType, wSettleTranNo FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
	), cteAllSettleTran AS (
		 SELECT RowID, wGUIDSettle, wCommissionCutoffHKD, wGuid, wAgentCodeIn, wSettleTranNo, 
		 case when est.wCommissionCutoffHKD > 0 then 95 ELSE CASE WHEN est.wCompNo = 33 THEN 97 ELSE est.wCompNo END END as wCompNo, 
		 wStatus, wYearMth 
		 FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT RowID, wGUIDSettle, wCommissionCutoffHKD, wGuid, wAgentCodeIn, wSettleTranNo, 
		 case when vst.wCommissionCutoffHKD > 0 then 95 ELSE CASE WHEN vst.wCompNo = 33 THEN 97 ELSE vst.wCompNo END END as wCompNo, 
		 wStatus, wYearMth 
		 FROM arch.vwSettleTran AS vst
	), cteComp AS (
	SELECT 
		mc.wCompNo, 
		MIN(mc2.wCageCodeIn) AS wCageCodeIn, 
		mc.wCName, 
		mc.wLocationGrp FROM dbo.mCompany mc
	INNER JOIN dbo.mCage mc2
		ON mc2.wCompNo = mc.wCompNo
	GROUP BY 
		mc.wCompNo,
		mc.wCName, 
		mc.wLocationGrp
	)
    select 
	   es.RowID as wSettleTranRID,
	   es.wGUIDSettle as wRollBackRID,
	   --case when es.wCommissionCutoffHKD > 0 then 95 ELSE CASE WHEN es.wCompNo = 33 THEN 97 ELSE es.wCompNo END END as wCompNo,
	   --case when es.wCommissionCutoffHKD > 0 then N'中央賬房' ELSE CASE WHEN es.wCompNo = 33 THEN N'菲律賓中央帳房' ELSE mc.wCName END END as wCompCName,
	   --case when es.wCommissionCutoffHKD > 0 then '9500000001' else CASE WHEN es.wCompNo = 33 THEN '9700000001' ELSE mc.wCageCodeIn END END as wCageCodeIn,
	   --case when es.wCommissionCutoffHKD > 0 then 'mac01' else CASE WHEN es.wCompNo = 33 THEN 'philip02' ELSE mc.wLocationGrp END END as wLocationGrp,
	   --case when es.wCommissionCutoffHKD > 0 then N'澳門' else CASE WHEN es.wCompNo = 33 THEN N'馬尼拉' ELSE lg.wTitle END end as wLocation,
	   es.wCompNo,
	   mc.wCName AS wCompCName,
	   mc.wCageCodeIn,
	   mc.wLocationGrp,
	   lg.wTitle AS wLocation,
	   ma.wAgentCode,
	   esd.wAgentCodeIn,
	   ma.wCName as wAgentCName,
	   esd.wSettleCurrCode AS wCurrCode,
	   SUM(CASE WHEN esd.wTranType = 'H_Paid' THEN esd.wComm ELSE 0 END) as wAmount,
	   SUM(CASE WHEN esd.wTranType = 'H_Paid_Rewards' THEN esd.wComm ELSE 0 END) as wRewards
    from cteAllSettleTran es
    inner join cteAllSettleTranDtlSum esd 
	   on es.wGuid = esd.wGuid
	   and es.wAgentCodeIn = esd.wAgentCodeIn
	   and es.wSettleTranNo = esd.wSettleTranNo
	   and esd.wTranType IN ('H_Paid', 'H_Paid_Rewards')
    inner join mAgent ma
	   on ma.wAgentCodeIn = es.wAgentCodeIn
    inner join cteComp mc
	   on mc.wCompNo = es.wCompNo
    LEFT JOIN #sLocGrp lg
	   on mc.wLocationGrp = lg.wLocationGrp	   	   
    where 
	   es.wStatus <> 'X' 
	   and es.wYearMth = @pYearMth
	   and esd.wAgentCodeIn = @pAgentCodeIn
	   and esd.wGuid = @pGuid
	   --AND esd.wComm > 0
    group by
	   es.RowID, 
	   es.wGUIDSettle,
	   es.wCompNo,
	   mc.wCName,
	   mc.wCageCodeIn,
	   mc.wLocationGrp,
	   lg.wTitle,
	   ma.wAgentCode,
	   esd.wAgentCodeIn,
	   ma.wCName,
	   esd.wSettleCurrCode--,
	   --es.wCommissionCutoffHKD

    IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
	   DROP TABLE #sLocGrp
END
GO
