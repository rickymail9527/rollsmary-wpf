SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetSettleTranMgmDtl] 
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6),
	@pGuid varchar(30)
AS
BEGIN
	SET NOCOUNT ON;	

	--DECLARE @Result AS TABLE(
	--	  wSettleTranRID  bigint,
	--	  wRollBackRID  varchar(17),
	--	  wCompNo		   INT,
	--	  wCompCName	   NVARCHAR(20),
	--	  wLocationGrp    varchar(20),
	--	  wLocation	   NVARCHAR(15),
	--	  wAgentCode	   nvarchar(20),
	--	  wAgentCodeIn	   varchar(14),
	--	  wAgentCName	   nvarchar(20),
	--	  wCurrCode	   varchar(3),
	--	  wComm		   NUMERIC(18,4)
	--   )
	--SELECT * FROM  @Result	RETURN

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

    select 
	   es.RowID as wSettleTranRID,
	   es.wGUIDSettle as wRollBackRID,
	   case when es.wCommissionCutoffHKD > 0 then 95 ELSE CASE WHEN es.wCompNo = 33 THEN 97 ELSE es.wCompNo END END as wCompNo,
	   case when es.wCommissionCutoffHKD > 0 then N'中央賬房' ELSE CASE WHEN es.wCompNo = 33 THEN N'菲律賓中央帳房' ELSE mc.wCName END END as wCompCName,	   
	   case when es.wCommissionCutoffHKD > 0 then 'mac01' else CASE WHEN es.wCompNo = 33 THEN 'philip02' ELSE mc.wLocationGrp END END as wLocationGrp,
	   case when es.wCommissionCutoffHKD > 0 then N'澳門' else CASE WHEN es.wCompNo = 33 THEN N'馬尼拉' ELSE lg.wTitle END end as wLocation,
	   ma.wAgentCode,
	   esd.wAgentCodeIn,
	   ma.wCName as wAgentCName,
	   esd.wSettleCurrCode AS wCurrCode,
	   SUM(esd.wComm) as wComm
    from eSettleTran es
    inner join eSettleTranDtlSum esd 
	   on es.wGuid = esd.wGuid
	   and es.wAgentCodeIn = esd.wAgentCodeIn
	   and es.wSettleTranNo = esd.wSettleTranNo
	   and esd.wTranType = 'H_Paid'
    inner join mAgent ma
	   on ma.wAgentCodeIn = es.wAgentCodeIn
    inner join mCompany mc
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
	   mc.wLocationGrp,
	   lg.wTitle,
	   ma.wAgentCode,
	   esd.wAgentCodeIn,
	   ma.wCName,
	   esd.wSettleCurrCode,
	   es.wCommissionCutoffHKD

    IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
	   DROP TABLE #sLocGrp
END
GO
