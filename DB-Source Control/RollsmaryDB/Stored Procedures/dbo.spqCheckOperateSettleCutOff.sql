SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqCheckOperateSettleCutOff]
(
	/*
		Declare @result bit
		exec spqCheckOperateSettleCutOff '284', @result output
		Select @result
	
	*/
	--@pOperateRID bigint,
	@pGameSite varchar(30),
    @pReturn AS	bit OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;			
	SET @pReturn = 0;
	/*
	---------------------------------------------------------------------------------------------
	/* 	當營運結算時,   在Rolling中, 要是 (營運 and Ｂ仔數 and 韓國LocationGrp) 	 */	
	Select @sCnt = Count(*) From eOperateTranDtl d
		inner join eOperateTran h on h.RowID=d.wOperateTranRID
		inner join eRollTran e on e.wRefNoOperate =h.wRefNo 
		inner join mCompany m on m.wCompNo =e.wCompNo 
		Where wOperateTranRID = @pOperateRID 
				and (d.wStatusOperate In (10)) 
				and m.wLocationGrp in ('kor01')
				and isnull(e.wRefNoBPlay,'')<>''
	*/
	
	if isnull(@pGameSite,'') !='' 
			and @pGameSite in (Select item  from dbo.fnSplit((Select wValue from mSysTable where wItemCode='BPLAYCUTOFF_GAMESITELIST'), ','))
	BEGIN
		Set @pReturn = 1;
	END
	---------------------------------------------------------------------------------------------
	RETURN
END




GO
