SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleInstantRollingDtl]
(	

	/*			
		exec spq.GetSettleInstantRollingDtl '', '43_20170306_000011'
	
	*/
	@pLineGrp nvarchar(10)='',
	@pSettleTranNo varchar(20)	
	/** 		
	**/
)
AS
BEGIN
	SET NOCOUNT ON

	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wCommRate,
		wExpDeduct, wBFExpDeduct, wCommOrg, wComm, wRefNoBPlay, wSettleTranNo, wSettleCageCodeIn, wTranType, wType
		FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wCommRate,
		wExpDeduct, wBFExpDeduct, wCommOrg, wComm, wRefNoBPlay, wSettleTranNo, wSettleCageCodeIn, wTranType, wType 
		FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	), cteAllSettleTranInstant AS (
		SELECT wCompNo, wSettleTranNo FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		GROUP BY esti.wCompNo, esti.wSettleTranNo
		UNION ALL
		SELECT wCompNo, wSettleTranNo  FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
		GROUP BY vsti.wCompNo, vsti.wSettleTranNo
	)
	SELECT
		h.wCompNo,
		c.wCName as wCompCName,
		ds.wAgentCodeIn,
		m.wCName as wAgentCName,
		m.wAgentCode,
		m.wAgentCode_Old,
		m.wAgentCode_Display,
		ds.wSettleCompNo,
		mc.wCName as wSettleCompCName,
		mg.wCName AS wSettleCageCName,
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
		CASE WHEN ds.wExpDeduct = 0 AND ds.wBFExpDeduct = 0 AND ds.wCommOrg = 0 THEN ds.wComm ELSE ds.wCommOrg END AS wCommOrg,
		ds.wRefNoBPlay
	from 
		cteAllSettleTranInstantDtlSum ds with (nolock)
	inner join 
		cteAllSettleTranInstant h with (nolock) on h.wSettleTranNo=ds.wSettleTranNo
	inner join 
		dbo.mAgent m with (nolock) on m.wAgentCodeIn =ds.wAgentCodeIn
	inner join 
		dbo.mCompany mc with (nolock) on mc.wCompNo =ds.wSettleCompNo
	INNER JOIN 
		dbo.mCage mg WITH (NOLOCK) ON mg.wCompNo = ds.wSettleCompNo AND mg.wCageCodeIn = ds.wSettleCageCodeIn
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

GO
