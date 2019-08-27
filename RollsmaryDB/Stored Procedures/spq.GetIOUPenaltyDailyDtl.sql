SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUPenalty VARCHAR(1);

	SET @sTable = 'eIOUPenalty';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUPenalty OUTPUT;

	---------------------------------------------------------------------------------------
	;With cteAllIOUPenalty AS
     (
	   SELECT RowID, wRefNo, wSystem, wActionType, wAgentCodeIn, wYearMth FROM dbo.eIOUPenalty AS eip WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRefNo, wSystem, wActionType, wAgentCodeIn, wYearMth FROM arch.vwIOUPenalty AS vip WITH (NOLOCK) WHERE @sUseArcheIOUPenalty = 'Y'
     ),
	cteAllIOUPenaltyDtl AS (
	   SELECT RowID, wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, 
	   wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wStatus, wUpdBy, wUpdDt, wType, wMType 
	   FROM dbo.eIOUPenaltyDtl AS eipd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, 
	   wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wStatus, wUpdBy, wUpdDt, wType, wMType  
	   FROM arch.vwIOUPenaltyDtl AS vipd WITH (NOLOCK) WHERE @sUseArcheIOUPenalty = 'Y'
	),
	TmpPenaltyRID as (
		Select p.RowID, p.wRefNo,p.wSystem From cteAllIOUPenalty p
		Where (isnull(@pPenaltyRid,0)=0 And p.wActionType = '' And p.wAgentCodeIn = @pAgentCodeIn And p.wRefNo = @pRefNo And p.wYearMth = @pYearMth)
				Or p.RowID = @pPenaltyRid
	)
	Select pd.RowID, pd.wPenaltyRID, pd.wYearMth, pd.wDate, pd.wIOURid,pd.wCurrCode,pd.wFxRate, pd.wBFRemain,pd.wBFRemainHKD, pd.wRtnAmt,pd.wRtnAmtHKD, pd.wRtnDate, pd.wPenaltyDays, 
           pd.wPenaltyRate, pd.wCurPenalty,pd.wCurPenaltyHKD, pd.wRemainAmt,pd.wRemainAmtHKD, pd.wStatus, pd.wUpdBy, pd.wUpdDt, pd.wType, p.wRefNo,p.wSystem,
		   (CASE WHEN isnull(pd.wMType,'') = '' THEN 'IOU' ELSE pd.wMType END) as wMType
	From cteAllIOUPenaltyDtl pd
		inner join TmpPenaltyRID p on p.RowID = pd.wPenaltyRID 
	Where pd.wStatus = 'A' And (isnull(pd.wRtnAmt,0) = 0 Or (isnull(pd.wRtnAmt,0) != 0 And pd.wCurPenalty <>0)) AND (@pMType IS NULL OR pd.wMType = @pMType)
	Order by pd.wPenaltyRID, pd.wDate desc, pd.RowID desc
END


GO
