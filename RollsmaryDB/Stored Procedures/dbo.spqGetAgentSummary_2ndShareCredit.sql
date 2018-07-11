SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetAgentSummary_2ndShareCredit]
(
	/*
		-- ZX1
		exec spqGetAgentSummary_2ndShareCredit '1000010600', 'Y'
		exec spqGetAgentSummary_2ndShareCredit '1000010600', 'N'
	*/
    @pAgentCodeIn as VARCHAR(14),
	@pIsSummary as varchar(1)	-- 'Y' - Summary
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL read uncommitted
	/*
    DECLARE @sShareCredit Table 
    (
    	wAgentCodeIn varchar(14) NOT NULL DEFAULT '',
		wAgentCode_Display NVARCHAR(30) NOT NULL DEFAULT '',
		wAgentCName NVARCHAR(30) NOT NULL DEFAULT '',
		wCapitalAmt numeric(18,6) default 0,
		wMthInterestAmt numeric(18,6) default 0,
		wTotalCredit numeric(18,6) default 0
    );
	Select * from @sShareCredit;return;
	*/
    CREATE TABLE #sShareCredit
    (
    	wAgentCodeIn varchar(14) NOT NULL DEFAULT '',
		wAgentCode_Display NVARCHAR(30) NOT NULL DEFAULT '',
		wAgentCName NVARCHAR(30) NOT NULL DEFAULT '',
		wCapitalAmt numeric(18,6) default 0,
		wMthInterestAmt numeric(18,6) default 0,
		wTotalCredit numeric(18,6) default 0
    );
	--------------------------------------------------------------------------------------------------------------------------------
	;With Tmp2ndShare as (
			select m1.wAgentCodeIn, m1.wAgentCode_Display, m1.wCName from mAgentLevel v
				inner join mAgent m on m.wAgentCodeIn=v.wLvlAgentCodeIn
				inner join mAgent m1 on m1.wAgentCodeIn=v.wAgentCodeIn
			Where v.wLvlAgentCodeIn=@pAgentCodeIn And v.wExpireYearMth='' And m.wShareLevel <> m1.wShareLevel And m1.wIsShareGrp != 'Y' And m1.wStatus='A'
	)
	INSERT INTO #sShareCredit 		
		Select wAgentCodeIn, wAgentCode_Display, wCName, sum(convert(numeric(18,6), wCapitalAmt)) as wCapitalAmt, sum(wMthInterestAmt) as wMthInterestAmt,
				sum(convert(numeric(18,6), wCapitalAmt) + wMthInterestAmt) as wTotalCredit
		From 
			(Select s.wAgentCodeIn, s.wAgentCode_Display, s.wCName, wCapitalAmt, 0 as wMthInterestAmt from eCreditTran c
				inner Join Tmp2ndShare s on s.wAgentCodeIn=c.wAgentCodeIn
				Where c.wStatus = 'O'
			 union all
			 Select	s.wAgentCodeIn, s.wAgentCode_Display, s.wCName, 0,
					SUM(CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END * wAmount) AS wMthInterestAmt
				From eCapitalTran c
				inner Join Tmp2ndShare s on s.wAgentCodeIn=c.wAgentCodeIn
				Where c.wType = 'M' AND c.wStatus='O'
				group by s.wAgentCodeIn, s.wAgentCode_Display, s.wCName
			 ) vs
		Group by wAgentCodeIn, wAgentCode_Display, wCName
	-----
	If (select count(*) from #sShareCredit) = 0 begin
		Insert into #sShareCredit
			Select @pAgentCodeIn as wAgentCodeIn, '' as wAgentCode_Display, '' as wAgentCName, 0, 0, 0  
	end
	-----
	If (@pIsSummary = 'Y') begin
		Select @pAgentCodeIn as wAgentCodeIn, '' as wAgentCode_Display, '' as wAgentCName, sum(wCapitalAmt) as wCapitalAmt, sum(wMthInterestAmt) as wMthInterestAmt ,
			sum(wTotalCredit) as wTotalCredit
			From #sShareCredit
	end
	else begin
		Select * from #sShareCredit
	end

	IF OBJECT_ID('tempdb..#sShareCredit') IS NOT NULL
		DROP TABLE #sShareCredit

END





GO
