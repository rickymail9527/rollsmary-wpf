SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetRollingByYearMth]
(
	/*
		EXEC dbo.spqGetRollingByYearMth 10,'2014','10', '1000010180', 'HKD', 'HKD'

	*/
	@pCompNo int,
	@pYear varchar(4),
	@pMonth varchar(2),
	@pAgentCodeIn varchar(14),
	@pChipCode varchar(10),
	@pCurrCode varchar(3)
)
AS
BEGIN
	SET NOCOUNT ON
	-- edmx
	/*
	DECLARE @sRtnList TABLE
    (	RowID bigint, 
		wCompNo int,
		wYear  varchar(4),
		wMonth varchar(2),
		wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wChipCode varchar(10),
		wRollDateTime datetime2(7),
		wRolling NUMERIC(22,4) default 0,
		wCageDailyBal NUMERIC(22,4) default 0,
		wCageDailyBalByAll NUMERIC(22,4) default 0,
		wMthBalByAll NUMERIC(22,4) default 0,
		wDailyBalByCardCode NUMERIC(22,4) default 0, 
		wMthBalByCardCode NUMERIC(22,4) default 0, 
		wRemark nvarchar(100), 
		wSetType varchar(5), 
		wSetTypeDesc nvarchar(10),
		wUpdBy bigint,
		wUpdDt datetime2(7), 
		wUpdCName nvarchar(30)		
    );
	SELECT * from @sRtnList; return
	*/
	;with cteRollTranDtl as
	(
	select d.RowID, d.wCompNo, d.wYear, d.wMonth, d.wAgentCodeIn,  d.wCurrCode, h.wChipCode ,  d.wRollDateTime,
							  d.wRolling, d.wCageDailyBal, 0 as wCageDailyBalByAll, 0 as wMthBalByAll,
							  d.wDailyBal as wDailyBalByCardCode, wMthBal as wMthBalByCardCode, wRemark, 
							  d.wSetType, cast((case when d.wSetType='KEY' then N'加彩' else '' end) as nvarchar(10))as wSetTypeDesc,
							  d.wUpdBy, d.wUpdDt, u.wCName as wUpdCName						                        
	from eRollTranDtl d with (nolock)
	inner join eRollTran h with (nolock) on d.wTranNo =h.wTranNo
	left join mUsr u with (nolock) on u.RowID=d.wUpdBy
	where d.wCompNo =@pCompNo
		and d.wYear =@pYear 
		and d.wMonth =@pMonth 
		and d.wAgentCodeIn =@pAgentCodeIn 
		and h.wChipCode =@pChipCode 
		and d.wCurrCode =@pCurrCode 
	),
	cteRollBal as 
	(
	  select RowID, wCompNo, wYear, wMonth, wAgentCodeIn,  wCurrCode, 
			 wChipCode,  wRollDateTime,
			 wRolling, wCageDailyBal, 
			 wCageDailyBalByAll=(Select sum(dtl.wRolling) from cteRollTranDtl dtl
									where dtl.wRollDateTime <=b.wRollDateTime),
			 wMthBalByAll=(Select sum(dtl.wRolling) from eRollTranDtl dtl with (nolock)
									inner join eRollTran hd with (nolock) on hd.wTranNo = dtl.wTranNo 
									where dtl.wYear =@pYear 
										and dtl.wMonth =@pMonth 
										and dtl.wAgentCodeIn =@pAgentCodeIn 
										and hd.wChipCode =@pChipCode 
										and hd.wCurrCode =@pCurrCode
										and dtl.wRollDateTime <=b.wRollDateTime),
			 wDailyBalByCardCode, wMthBalByCardCode, wRemark, 
			 wSetType, wSetTypeDesc,
			 wUpdBy, wUpdDt, wUpdCName
	  from cteRollTranDtl b	
	)
	Select 
		RowID, wCompNo, wYear, wMonth, wAgentCodeIn,  wCurrCode, 
		wChipCode,  wRollDateTime,
		wRolling, wCageDailyBal, 
		wCageDailyBalByAll,
		wMthBalByAll,
		wDailyBalByCardCode, wMthBalByCardCode, wRemark, 
		wSetType, wSetTypeDesc,
		wUpdBy, wUpdDt, wUpdCName
	from cteRollBal
	order by wRollDateTime desc 
END
GO
