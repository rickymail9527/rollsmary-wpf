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
		  wAmount			NUMERIC(18,4)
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


	;WITH cteComp AS (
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
	   case when es.wCommissionCutoffHKD > 0 then 95 else es.wCompNo end as wCompNo,
	   case when es.wCommissionCutoffHKD > 0 then N'中央賬房' else mc.wCName end as wCompCName,
	   case when es.wCommissionCutoffHKD > 0 then '9500000001' else mc.wCageCodeIn end as wCageCodeIn,
	   case when es.wCommissionCutoffHKD > 0 then 'mac01' else mc.wLocationGrp end as wLocationGrp,
	   case when es.wCommissionCutoffHKD > 0 then N'澳門' else lg.wTitle end as wLocation,
	   ma.wAgentCode,
	   esd.wAgentCodeIn,
	   ma.wCName as wAgentCName,
	   esd.wCurrCode,
	   SUM(esd.wComm) as wAmount
    from eSettleTran es
    inner join eSettleTranDtlSum esd 
	   on es.wGuid = esd.wGuid
	   and es.wAgentCodeIn = esd.wAgentCodeIn
	   and es.wSettleTranNo = esd.wSettleTranNo
	   and esd.wTranType = 'H_Paid'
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
	   esd.wCurrCode,
	   es.wCommissionCutoffHKD

    IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
	   DROP TABLE #sLocGrp
END