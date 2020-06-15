SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[CheckOperateStatusBeforeSettle]
(
	/*
	版面:	運營管理Dtl->營運結算
	Remark:  結算		@OperateSettle   function
	*/
	/*
		Declare @result bit
		exec [spq].[CheckOperateStatusBeforeSettle] 109, @result output
		Select @result
		select * from eoperatetrandtl where woperatetranrid =109
	*/
	@pOperateRID bigint,
    @pReturn AS	bit OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;			
	Declare @sFailCnt int
	SET @pReturn = 0;
	---------------------------------------------------------------------------------------------
	/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	, 11 已結算	 */	
	Select @sFailCnt = Count(*) From eOperateTranDtl
		Where wOperateTranRID = @pOperateRID And Not (wStatusOperate In (9, 10))
			
	-- return result
	IF (@sFailCnt >0)
	BEGIN
		Set @pReturn = 1;
	END
	---------------------------------------------------------------------------------------------
	RETURN
END

GO
