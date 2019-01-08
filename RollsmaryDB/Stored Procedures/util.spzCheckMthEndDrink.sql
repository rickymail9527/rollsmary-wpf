SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCheckMthEndDrink]
(
	--- exec spzCheckMthEndDrink '201303'
	@pYearMth varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON 
;With TmpDrink as (
		Select wAgentCodeIn, substring(wSettleTranNo, 4, 6) as wYearMth, wCompNo, sum(wInAmt) as wTranDrink from eBFTran 
		Where wSettleTranNo !='' And wActionType='' And wItemGrp = 'DRINK' And substring(wSettleTranNo, 4, 6) = @pYearMth
		Group by wAgentCodeIn, substring(wSettleTranNo, 4, 6), wCompNo
		)
	,TmpSettle as (
		Select wAgentCodeIn, wYearMth, wSettleCompNo, Sum(wDrinkRemain) as wTotDrinkRemain
		from eSettleTranDtl where  wYearMth = @pYearMth
			And wTranType='H'
		Group by wAgentCodeIn, wYearMth, wSettleCompNo
		)
	,TmpBFUsed as (
		Select bs.wBFRID, sum(bs.wAmount) as wDrinkUsed from eBFTranSettle bs		
			inner join eBFTran b on bs.wSettleRID=b.RowID
			inner join mAgent m on m.wAgentCodeIn=b.wAgentCodeIn
			Where b.wActionType!='' And b.wItemGrp = 'DRINK' And substring(b.wPeriodCodeIn, 4, 6) <=@pYearMth
			Group by bs.wBFRID
		)
	,TmpBFDrinkRemain as (
		Select bb.wAgentCodeIn, (CASE WHEN bb.wCompNo In (22,60,70,18) THEN 60 ELSE 10 END) as wCompNo, sum(wInAmt - isnull(u.wDrinkUsed,0)) as wBFDrinkRemain
		from eBFTran bb 
			left join TmpBFUsed u on u.wBFRID=bb.RowID
			inner join mAgent m on m.wAgentCodeIn=bb.wAgentCodeIn
			LEFT JOIN dbo.mSettlePeriod sp ON bb.wPeriodCodeIn = sp.wPeriodCodeIn
		Where bb.wActionType='' And bb.wItemGrp = 'DRINK' 
			--AND dbo.fnGetPeriodCodeInYearMth(bb.wPeriodCodeIn, 'N', 'N') < @pYearMth
			AND sp.wYear + sp.wMonth < @pYearMth
			And bb.wExpirePeriod>@pYearMth
			And bb.wCurDateTime < (Select max(wCurDateTime) From eSettleTranDtl where wYearMth = @pYearMth And wTranType='H')
		Group by bb.wAgentCodeIn, (CASE WHEN bb.wCompNo In (22,60,70,18) THEN 60 ELSE 10 END)
		)	
	,TmpCurDrink as (
		Select m.wAgentCode, m.wAgentCodeIn, @pYearMth as wYearMth, wSettleCompNo, s.wTotDrinkRemain, b.wTranDrink, de.wBFDrinkRemain, 
				round(isnull(s.wTotDrinkRemain,0) - isnull(de.wBFDrinkRemain,0),0) as wCurTotDrinkRemain,
				round(isnull(s.wTotDrinkRemain,0) - isnull(de.wBFDrinkRemain,0) - isnull(b.wTranDrink,0),0) as wDiff 
			From TmpSettle s
				Left Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn
				Left Join TmpDrink b on b.wAgentCodeIn=s.wAgentCodeIn and b.wYearMth=s.wYearMth And b.wCompNo=s.wSettleCompNo
				Left Join TmpBFDrinkRemain de on de.wAgentCodeIn=s.wAgentCodeIn And de.wCompNo=s.wSettleCompNo
			Where wTotDrinkRemain <>0
		)
	Select * from TmpCurDrink Where wDiff !=0

	--------------------
	/*
	;With TmpLineGrp AS
		(select '201205' as wEffectYearMth, '201209' as wExpireYearMth, 'V,P,Q,F' as wExcludeLineGrp
			union all
			select '201210', '201212', 'V,Q,F,U'
			union all
			select '201301', '201302', 'V,Q,F,U,N'
			union all
			select '201303', '201312', 'V,Q,F,H,U,N'
		)
	Select substring(wSettleTranNo,4,6), b.wItemGrp, m.wAgentCode, m.wStatus, wInAmt, b.wstatus, b.wSettleTranNo, b.*,g.* 
		From eBFTran b
		Left Join mAgent m on m.wAgentCodeIn=b.wAgentCodeIn
		Left Join TmpLineGrp g on SUBSTRING(wPeriodCodeIn,4,6) between g.wEffectYearMth and g.wExpireYearMth
	Where wSettleTranNo != ''
		   And right(b.wSettleTranNo,1) <> (CASE WHEN PATINDEX('%'+ m.wLineGrp +'%', g.wExcludeLineGrp)>0 THEN m.wLineGrp ELSE 'M' END)
	Order by SUBSTRING(wPeriodCodeIn,4,6), wAgentCodeIn
	*/

	/*
	Declare @pYearMth varchar(6)= '201212'
	;With TmpSettleDrink as (
		Select wAgentCodeIn, sum(isnull(wCurTotDrinkRemain,0)) as wSettleDrink from eSettleTranDtl_Temp 
		Where wYearMth =@pYearMth and wTranType ='H' Group by wAgentCodeIn Having sum(isnull(wCurTotDrinkRemain,0)) <>0)
	,TmpBFDrink as (
		Select wAgentCodeIn, sum(wInAmt) as wBFDrink from eBFTran b Where wItemGrp='DRINK' And wActiontype ='' And wSettleTranNo !='' and SUBSTRING(wSettleTranNo,4,6)=@pYearMth
			Group by wAgentCodeIn)
	Select *, isnull(wBFDrink,0)- isnull(wSettleDrink,0) as wDiff from TmpSettleDrink s
		full join TmpBFDrink b on b.wAgentCodeIn=s.wAgentCodeIn
		Where isnull(s.wSettleDrink,0) <> isnull(b.wBFDrink,0)
		Order by s.wAgentCodeIn

	Declare @pAgenCodeIn nvarchar(20)='1000032319'
	Declare @pYearMth varchar(6)='201212'
	select d.RowID, wSettleCompNo, wBFDrink, wBFDrinkDeduct, wCurTotDrink, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wCurTotDrinkRemain 
		From eSettleTranDtl_Temp d inner join mCompany c on c.wCompNo=d.wSettleCompNo 
		Where wAgentCodeIn=@pAgenCodeIn And wYearMth =@pYearMth And wTranType='H'
		Order by c.wDrinkGrp, c.wSortSeq
	select b.* from eBFTran b inner join mCompany c on c.wCompNo=b.wCompNo 
		Where b.wAgentCodeIn=@pAgenCodeIn And b.wItemGrp='DRINK' And b.wActionType='' And b.wSettleTranNo!='' And substring(b.wPeriodCodeIn,4,6)=@pYearMth
		Order by c.wDrinkGrp, c.wSortSeq
	*/
END




GO
