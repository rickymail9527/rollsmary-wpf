SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapRemittanceTranDtl_byRefRID] (
	@pInJson NVARCHAR(max)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapRemittanceTranDtl (

		RowID			BIGINT	
		,RefRID			BIGINT	
		,CrtTimestamp	DATETIME2	
		,Amt			DECIMAL(18,4)
		,McType			CHAR(1)
		,Mc				NVARCHAR(100)
		,AgentCodeIn	VARCHAR(14)
		,Bank			NVARCHAR(50)
		,Branch			NVARCHAR(100)
		,CardName		NVARCHAR(100)
		,CardHolder		NVARCHAR(100)
		,CardNo			VARCHAR(50)
		,RecStatus		CHAR(1)
		,UpdBy			BIGINT
		,UpdDT			DATETIME2
		,Remark			NVARCHAR(1000)				
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapRemittanceTranDtl
		(
			RowID
			,RefRID
			,CrtTimestamp
			,Amt
			,McType
			,Mc
			,AgentCodeIn
			,Bank
			,Branch
			,CardName
			,CardHolder
			,CardNo
			,RecStatus
			,UpdBy
			,UpdDT
			,Remark
		)
		SELECT RowID
			,RefRID
			,CrtTimestamp
			,Amt
			,McType
			,Mc
			,AgentCodeIn
			,Bank
			,Branch
			,CardName
			,CardHolder
			,CardNo
			,RecStatus
			,UpdBy
			,UpdDT
			,Remark
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID			BIGINT				'$.RowID'
			,RefRID			BIGINT				'$.RefRID'
			,CrtTimestamp	DATETIME2			'$.CrtTimestamp'
			,Amt			DECIMAL(18,4)		'$.Amt'
			,McType			CHAR(1)				'$.McType'
			,Mc				NVARCHAR(100)		'$.Mc'
			,AgentCodeIn	VARCHAR(14)			'$.AgentCodeIn'
			,Bank			NVARCHAR(50)		'$.Bank'
			,Branch			NVARCHAR(100)		'$.Branch'
			,CardName		NVARCHAR(100)		'$.CardName'
			,CardHolder		NVARCHAR(100)		'$.CardHolder'
			,CardNo			VARCHAR(50)			'$.CardNo'
			,RecStatus		CHAR(1)				'$.RecStatus'
			,UpdBy			BIGINT				'$.UpdBy'
			,UpdDT			DATETIME2			'$.UpdDT'
			,Remark			NVARCHAR(1000)		'$.Remark'
		) 
	END
	
	SELECT rt.RowID,
            rt.RefRID,
            rt.CrtTimestamp,
            rt.Amt,
            rt.McType,
            rt.Mc,
            rt.AgentCodeIn,
            rt.Bank,
            rt.Branch,
            rt.CardName,
            rt.CardHolder,
            rt.CardNo,
            rt.RecStatus,
            rt.UpdBy,
            rt.UpdDT,
			rt.Remark,  			   
			ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			ISNULL(ma.wCName,'') AS CName,
			ISNULL(mu.wCName,'') AS UpdByCName
	FROM #sGetMapRemittanceTranDtl rt
	LEFT JOIN RollsMary.dbo.mAgent ma
	ON rt.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON rt.UpdBy = mu.RowID	

	IF OBJECT_ID('tempdb..#sGetMapRemittanceTranDtl') IS NOT NULL
    DROP TABLE #sGetMapRemittanceTranDtl;

END




















GO
