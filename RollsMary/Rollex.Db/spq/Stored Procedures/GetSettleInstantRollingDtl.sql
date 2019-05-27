
CREATE PROCEDURE [spq].[GetSettleInstantRollingDtl]
(	

	/*			
		exec spq.GetSettleInstantRollingDtl '', '10_20151003_000828'
	
	*/
	@pLineGrp nvarchar(10)='',
	@pSettleTranNo varchar(20)	
	/** 		
	**/
)
AS
BEGIN
	SET NOCOUNT ON
	select 
		h.wCompNo,
		c.wCName as wCompCName,
		ds.wAgentCodeIn,
		m.wCName as wAgentCName,
		m.wAgentCode,
		m.wAgentCode_Old,
		m.wAgentCode_Display,
		ds.wSettleCompNo,
		mc.wCName as wSettleCompCName,
		ds.wRollType,
		ds.wPlayType,
		cast((case when ds.wRollType  ='C' then N'現金' else N'月息' end) +N'轉碼' as nvarchar(10))  as wRollType_Display,
		cast((case when ds.wPlayType ='LIVE' then N'現場'
				   when ds.wPlayType ='TEL'  then N'電投' 
			       else '' end) as nvarchar(10)) as wPlayType_Display,
		ds.wChipCode,
		ds.wCurrCode,
		ds.wShowType,
		cast((case when ds.wShowType='' then 'A' else ds.wShowType end) as varchar(10)) as wShowType_Display,
		ds.wRolling,
		ds.wCommRate *10000 as wCommRate,
		ds.wCommOrg,
		ds.wRefNoBPlay
	from 
		dbo.eSettleTranInstantDtlSum ds with (nolock)
	inner join 
		dbo.eSettleTranInstant h with (nolock) on h.wSettleTranNo=ds.wSettleTranNo
	inner join 
		dbo.mAgent m with (nolock) on m.wAgentCodeIn =ds.wAgentCodeIn
	inner join 
		dbo.mCompany mc with (nolock) on mc.wCompNo =ds.wSettleCompNo
	inner join 
		dbo.mCompany c with (nolock) on c.wCompNo =h.wCompNo
	where
		ds.wSettleTranNo=@pSettleTranNo		
		and ds.wTranType ='D'
		and ds.wType='NORMAL'
	order by 
		mc.wSortSeq, ds.wShowType, ds.wPlayType, ds.wChipCode, wCurrCode

	--IF OBJECT_ID('tempdb..#sTm') IS NOT NULL
	--	DROP TABLE #sRateList_Special
	
				
END
SET ANSI_NULLS ON