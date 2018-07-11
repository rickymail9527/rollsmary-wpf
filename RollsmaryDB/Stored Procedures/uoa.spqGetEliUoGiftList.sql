SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetEliUoGiftList]
(
	@pEliteCodeIn AS nvarchar(64)
)
AS
Begin
		declare @stemptable table ( wRowId varchar(20),wTypeCd varchar(20), wTypeDesc nvarchar(20), wAmt int, wDtExp DateTime,
		wCreateDate DateTime, wEliteCodeIn NVARCHAR(64), wWtDtId varchar(20), wWtId varchar(20),  wPid varchar(20), wAmt_O varchar(20),
		wIsUsed varchar(20),wUnitPrice varchar(20),wRemark varchar(20), wStatus varchar(20))
		--select * from @stemptable ; return;

		--CREATE TABLE #temptable( wRowId varchar(20),wTypeCd varchar(20), wTypeDesc nvarchar(20), wAmt int, wDtExp DateTime,
		--wCreateDate DateTime, wEliteCodeIn NVARCHAR(64), wWtDtId varchar(20), wWtId varchar(20),  wPid varchar(20), wAmt_O varchar(20),
		--wIsUsed varchar(20),wUnitPrice varchar(20),wRemark varchar(20), wStatus varchar(20))

        INSERT INTO @stemptable ( wRowId ,wTypeCd , wTypeDesc , wAmt , wDtExp ,
		wCreateDate , wEliteCodeIn , wWtDtId , wWtId ,  wPid , wAmt_O ,
		wIsUsed ,wUnitPrice ,wRemark , wStatus)
		EXEC  EliteCard.[dbo].[spqEliteWalletLst] @pEliteCodeIn,'','','OUTPUT'
		select t.wEliteCodeIn, mC.wCustCName, wDtExp, wTypeCd, wTypeDesc  from @stemptable as t
		join mCustomer as mC on mc.wEliteCodeIn = t.wEliteCodeIn
		--Drop table #temptable
		
End



GO
