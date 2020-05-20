SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderDtl]

/*
			exec [spq].[GetPitTranFoodOrderDtl] 80000000010018
	*/

	@pPitTranFoodOrderRID		BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitTranFoodOrderRID BIGINT = @pPitTranFoodOrderRID

	/*
	DECLARE @sResult TABLE (
		PitTranFoodOrderRID	BIGINT, 
		AgentCodeIn			varchar(41), 
		AgentCodeDisplay	NVARCHAR(30),
		CustNameDisplay		NVARCHAR(50),
		OrderTranNo			varchar(20),		
		RecStatus			CHAR(1), 
		Qty					INT,
		OrderItem			NVARCHAR(30),
		Amt					NUMERIC(18, 4),
		CustType			VARCHAR(10),
		Remark				NVARCHAR(50),
		LocationName		NVARCHAR(500), -- updated on 16/04/2020
		OrderUpdDT			DATETIME2(7)
	)
	--*/

	CREATE TABLE #sFoodOrder(
		PitTranFoodOrderRID	BIGINT, 
		AgentCodeIn			VARCHAR(41), 
		OrderTranNo			VARCHAR(20),		
		RecStatus			CHAR(1), 
		Qty					INT,
		OrderItem			NVARCHAR(30),
		Amt					NUMERIC(18, 4),
		CustType			VARCHAR(10),
		Remark				NVARCHAR(50),
		LocationName		NVARCHAR(500), -- updated on 16/04/2020
		CustName			NVARCHAR(50),
		OrderUpdDT			DATETIME2(7)		
	)

	
	
	CREATE TABLE #sPitCustTmpList (
	PitTranRID			BIGINT,
	CustType			VARCHAR(10),
	ReferRID			BIGINT,
	CustName			NVARCHAR(50),
	CustNickName		NVARCHAR(50),
	CustNameDisplay	NVARCHAR(110)
	)

	CREATE TABLE #sPitCustList (
	PitTranRID			BIGINT,
	CustType			VARCHAR(10),
	CustNameDisplay	NVARCHAR(500),
	)



	INSERT INTO #sFoodOrder
	(	PitTranFoodOrderRID,
		AgentCodeIn,
	    OrderTranNo,
	    RecStatus,
	    Qty,
	    OrderItem,
	    Amt,
		CustType,
		Remark,
		LocationName,  -- updated on 16/04/2020
		CustName,
	    OrderUpdDT
		
	)
	SELECT 
	ptfod.PitTranFoodOrderRID,
	ptfo.AgentCodeIn,
	ptfo.OrderTranNo,
	ptfo.RecStatus,
	ptfod.Qty,
	ot.SubCategoryCName,
	ot.amt,
	ptfo.CustType,
	ptfod.Remark,
	ptfo.LocationName,  -- updated on 16/04/2020
	ptfo.CustName,
	ptfo.CrtTimestamp
	FROM dbo.PitTranFoodOrderDtl ptfod
	INNER JOIN dbo.PitTranFoodOrder ptfo ON ptfo.RowID = @sPitTranFoodOrderRID
	INNER JOIN dbo.OrderItem ot ON ot.RowID = ptfod.OrderItemRID
	WHERE ptfod.PitTranFoodOrderRID = @sPitTranFoodOrderRID

	




	SELECT 
	so.PitTranFoodOrderRID,
	so.AgentCodeIn,
	ISNULL(ma.wAgentCode_Display + ' | ' + ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END, '' ) AS AgentCodeDisplay,
	ISNULL(so.CustName, '' ) AS CustNameDisplay,
	so.OrderTranNo,
	so.RecStatus,
	so.Qty,
	so.OrderItem,
	so.Amt,
	so.CustType,
	so.Remark,
	so.LocationName,  -- updated on 16/04/2020
	so.OrderUpdDT
	FROM #sFoodOrder so
	INNER JOIN RollsMary.dbo.mAgent ma ON so.AgentCodeIn = ma.wAgentCodeIn



	

	IF OBJECT_ID('tempdb..#sFoodOrder') IS NOT NULL 
	DROP TABLE #sFoodOrder

	IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
	DROP TABLE #sPitCustTmpList
	
	IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
	DROP TABLE #sPitCustList



END





GO
