SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetOperateSetting] 
(
	@pCompNo INT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sOPERATE_COMPCOMMRATE nvarchar(10),
	@sOPERATE_GUARANTEE_COMP nvarchar(20),
	@sOPERATE_OUTSIDE_INTRODUCER nvarchar(20),
	@sROLLEX_OPERATE nvarchar(3000),
	@sIS_OPERATESMS_SEND_BY_PLACE nvarchar(1),
	@sIS_OPERATE_CHECK_CREDIT nvarchar(1),
	@sOPERATE_CHECK_UUID nvarchar(1)

	CREATE TABLE #OperateSetting(
	RowID bigint,
	wOperateCompcommrate nvarchar(10),
	wOperateGuaranteeComp nvarchar(20),
	wOperateOutsideIntroducer nvarchar(20),
	wRollexOperate nvarchar(3000),
	wIsOperatesmsSendByPlace nvarchar(1),
	wIsOperateCheckCredit nvarchar(1),
	wOperateCheckUUID nvarchar(1)
	)

	--DECLARE @sOperateSetting table(
	--RowID bigint,
	--wOperateCompcommrate nvarchar(10),
	--wOperateGuaranteeComp nvarchar(20),
	--wOperateOutsideIntroducer nvarchar(20),
	--wRollexOperate nvarchar(3000),
	--wIsOperatesmsSendByPlace nvarchar(1),
	--wIsOperateCheckCredit nvarchar(1),
	--wOperateCheckUUID nvarchar(1)
	--);

	--select * from @sOperateSetting

	SELECT @sOPERATE_COMPCOMMRATE = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'OPERATE_COMPCOMMRATE'
	SELECT @sOPERATE_GUARANTEE_COMP = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'OPERATE_GUARANTEE_COMP'
	SELECT @sOPERATE_OUTSIDE_INTRODUCER = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'OPERATE_OUTSIDE_INTRODUCER'
	SELECT @sROLLEX_OPERATE = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'ROLLEX_OPERATE'
	SELECT @sIS_OPERATESMS_SEND_BY_PLACE = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_OPERATESMS_SEND_BY_PLACE'
	SELECT @sIS_OPERATE_CHECK_CREDIT = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_OPERATE_CHECK_CREDIT'
	SELECT @sOPERATE_CHECK_UUID = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'OPERATE_CHECK_UUID'

	INSERT INTO #OperateSetting
	(
	    RowID,
	    wOperateCompcommrate,
	    wOperateGuaranteeComp,
	    wOperateOutsideIntroducer,
	    wRollexOperate,
	    wIsOperatesmsSendByPlace,
	    wIsOperateCheckCredit,
	    wOperateCheckUUID
	)
	VALUES
	(
	    1, -- RowID - bigint
	    @sOPERATE_COMPCOMMRATE, -- OPERATE_COMPCOMMRATE - nvarchar
	    @sOPERATE_GUARANTEE_COMP, -- OPERATE_GUARANTEE_COMP - nvarchar
	    @sOPERATE_OUTSIDE_INTRODUCER, -- OPERATE_OUTSIDE_INTRODUCER - nvarchar
	    @sROLLEX_OPERATE, -- ROLLEX_OPERATE - nvarchar
	    @sIS_OPERATESMS_SEND_BY_PLACE, -- IS_OPERATESMS_SEND_BY_PLACE - nvarchar
	    @sIS_OPERATE_CHECK_CREDIT, -- IS_OPERATE_CHECK_CREDIT - nvarchar
	    @sOPERATE_CHECK_UUID -- OPERATE_CHECK_UUID - nvarchar
	)

	SELECT * FROM #OperateSetting os

END


GO
