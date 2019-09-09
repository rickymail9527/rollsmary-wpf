CREATE PROCEDURE [spq].[GetIOUPenaltyDailyDtl]
(	
	/*
		exec dbo.spqGetIOUPenaltyDailyDtl '1000010180', 'A32522', '201302', null
		exec dbo.spqGetIOUPenaltyDailyDtl '1000010180', '', '', 1000416714
		exec dbo.spqGetIOUPenaltyDailyDtl '', '', '', 1000411724
		exec dbo.spqGetIOUPenaltyDailyDtl '', '', '', 1000418675		
	*/
	@pAgentCodeIn varchar(14),
	@pRefNo varchar(15),
	@pYearMth varchar(6),
	@pPenaltyRid bigint,
	@pMType varchar(5)
)
AS
BEGIN
	SET NOCOUNT ON
	---------------------------------------------------------------------------------------
	;With TmpPenaltyRID as (
		Select RowID, wRefNo,wSystem From eIOUPenalty p
		Where (isnull(@pPenaltyRid,0)=0 And p.wActiontype = '' And p.wAgentCodeIn = @pAgentCodeIn And p.wRefno = @pRefNo And p.wYearMth = @pYearMth)
				Or p.RowID = @pPenaltyRid
	)
	Select pd.RowID, pd.wPenaltyRID, pd.wYearMth, pd.wDate, pd.wIOURid,pd.wCurrCode,pd.wFxRate, pd.wBFRemain,pd.wBFRemainHKD, pd.wRtnAmt,pd.wRtnAmtHKD, pd.wRtnDate, pd.wPenaltyDays, 
           pd.wPenaltyRate, pd.wCurPenalty,pd.wCurPenaltyHKD, pd.wRemainAmt,pd.wRemainAmtHKD, pd.wStatus, pd.wUpdBy, pd.wUpdDt, pd.wType, p.wRefNo,p.wSystem,
		   (CASE WHEN isnull(pd.wMType,'') = '' THEN 'IOU' ELSE pd.wMType END) as wMType
	From eIOUPenaltyDtl pd
		inner join TmpPenaltyRID p on p.RowID = pd.wPenaltyRid 
	Where wStatus = 'A' And (isnull(wRtnAmt,0) = 0 Or (isnull(wRtnAmt,0) != 0 And wCurPenalty <>0)) AND (@pMType IS NULL OR pd.wMType = @pMType)
	Order by pd.wPenaltyRID, pd.wDate desc, pd.RowID desc
END
