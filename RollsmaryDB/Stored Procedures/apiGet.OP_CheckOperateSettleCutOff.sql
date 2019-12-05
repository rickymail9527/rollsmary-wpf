SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_CheckOperateSettleCutOff]
(
	/*
		Declare @result bit
		exec [spq].[CheckOperateSettleCutOff] '284', @result output
		Select @result
	
	*/
	--@pOperateRID bigint,
	@pGameSite AS VARCHAR(30),
    @pReturn   AS BIT OUTPUT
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
	
	IF ISNULL(@pGameSite,'') != '' 
			AND @pGameSite IN (SELECT item FROM dbo.fnSplit((SELECT wValue FROM mSysTable WHERE wItemCode = 'BPLAYCUTOFF_GAMESITELIST'), ','))
	BEGIN
		Set @pReturn = 1;
	END
	---------------------------------------------------------------------------------------------
	RETURN
END
GO
