SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqCheckSettleItemFinishDtl]
(
	/*
		exec dbo.spqCheckSettleItemFinishDtl '201404', '', 'Y', 'mac01', 0
		exec dbo.spqCheckSettleItemFinishDtl '201404', '', 'Y', 'aust01', 0

		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	@pYearMth varchar(6), 
    @pLineGrp nvarchar(10),
	@pShowCheckResult nvarchar(1),
	@pLocationGrp varchar(15),
    @rtn AS	bit OUTPUT
)
AS
BEGIN
/* For edmx 
	DECLARE @sCheckSettleItemFinishDtl Table
	(
		wAgentCode nvarchar(20),
		wCName nvarchar(30),
		wCompNo int,
		wAgentCodeIn VARCHAR(20),
		wRollTypeCode nvarchar(5),
		wSettingStatus nvarchar(5)
	);	   
	Select * from @sCheckSettleItemFinishDtl;return;
*/
	SET NOCOUNT ON;	
	CREATE TABLE #sAgentList
    (
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wRollTypeCode varchar(5)
    );
    CREATE TABLE #sLineGrpLst
    (
        wLineGrp nvarchar(10)
    );    
    ---------------------------------------------------------------------------------------------
	Declare @sYear varchar(4), @sMonth varchar(2), @sOutstandingCnt int, @sShowCheckResult varchar(1)
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);
	SET @rtn = 1;
	SET @sShowCheckResult = @pShowCheckResult
	---------------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth,'') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/
	---------------------------------------------------------------------------------------------
	/*
			Select m.wAgentCode, c.wCName, rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, SUM(rr.wRollRatio)
			From mCompany c
				inner Join mSettlePeriod s on s.wCompNo = c.wCompNo 
				inner Join eRollTranDtl rd on rd.wCompNo = s.wCompNo And rd.wPeriodCodeIn = s.wPeriodCodeIn 
				inner Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
				inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
				inner Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn		
				Left Join eSettleItemSet v on v.wCompNo = rd.wCompNo And v.wRollTypeCode = rr.wRollTypeCode 
										And v.wAgentCodeIn = t.wAgentCodeIn			
			Where s.wYear = '2012' And s.wMonth = '09' And rr.wRollRatio !=0
				  And m.wLineGrp=''	
				  And v.wEffectYearMth <= '201209' And (v.wExpireYearMth='' or v.wExpireYearMth>= '201209') And v.wStatus='O'								
			Group by  m.wAgentCode, c.wCName, rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
			Having SUM(rr.wRollRatio)<>0
	*/	
	-- Get Current Rolling Account
	Insert into #sAgentList
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
			From mCompany c
				Left Join mSettlePeriod s on s.wCompNo = c.wCompNo 
				Left Join eRollTranDtl rd on rd.wCompNo = s.wCompNo And rd.wPeriodCodeIn = s.wPeriodCodeIn 
				Left Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
				Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
				Left Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp in (m.wLineGrp,m.wViewGrp)			
			Where s.wYear = @sYear And s.wMonth = @sMonth And rr.wRollRatio !=0
				  And ((@sInclude=0 And g.wLineGrp is null) 
						Or (@sInclude=1 And g.wLineGrp is not null))
				  And rd.wPeriodCodeIn is not null And t.wAgentCodeIn is not null And rr.wReferRID is not null	
				  And c.wLocationGrp = @pLocationGrp
				  AND ISNULL(t.wShowType,'') in ('','BX','E')
			Group by rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
			Having SUM(rr.wRollRatio)<>0
	-- Get count of outstanding setting
		Select @sOutstandingCnt=COUNT(*) From #sAgentList as r
			Left Join dbo.eSettleItemSetV2 v on v.wCompNo = r.wCompNo And v.wRollTypeCode = r.wRollTypeCode 
						And v.wAgentCodeIn = r.wAgentCodeIn
						And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
			Where v.wStatus='O'	or v.RowID is null
	
	-- Sbow Check Result	
	IF (@sShowCheckResult = 'Y') BEGIN
		Select m.wAgentCode, c.wCName, r.*, v.wStatus as wSettingStatus 
			From #sAgentList as r
				inner join mAgent m on m.wAgentCodeIn = r.wAgentCodeIn 
				inner join mCompany c on c.wCompNo = r.wCompNo
				Left Join dbo.eSettleItemSetV2 v on v.wCompNo = r.wCompNo And v.wRollTypeCode = r.wRollTypeCode 
						And v.wAgentCodeIn = r.wAgentCodeIn 
						And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
			Where  v.wStatus='O' or v.RowID is null						  
	END
--select @sOutstandingCnt
	-- return result
	--IF (@sOutstandingCnt >0)
	--BEGIN
	--	Set @rtn =0;
	--END
	---------------------------------------------------------------------------------------------

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst

	RETURN
END





GO
