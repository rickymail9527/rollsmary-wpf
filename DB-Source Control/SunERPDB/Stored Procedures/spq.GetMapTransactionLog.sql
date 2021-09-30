SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMapTransactionLog] (
	@pInJson NVARCHAR(max) 
)
AS
BEGIN
	SET NOCOUNT ON;
	
	CREATE TABLE #sGetMapTransactionLog
	(
		[RowID] [BIGINT] NOT NULL,
		[ReferRID] [BIGINT] NOT NULL,
		[RecType] [VARCHAR](10) NOT NULL,
		[Remark] [NVARCHAR](500) NOT NULL,
		[UpdBy] [BIGINT] NOT NULL,
		[UpdDT] [DATETIME2](7) NOT NULL,
		[AuthBy] [BIGINT] NULL
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sGetMapTransactionLog
		(
		    RowID,
		    ReferRID,
		    RecType,
		    Remark,
		    UpdBy,
		    UpdDT,
		    AuthBy
		)
		SELECT  
			RowID,
		    ReferRID,
		    RecType,
		    Remark,
		    UpdBy,
		    UpdDT,
		    AuthBy		
		FROM OPENJSON (@pInJson) 
		WITH (
			RowID		BIGINT			'$.RowID',
			ReferRID	BIGINT			'$.ReferRID',
			RecType		VARCHAR(10)		'$.RecType',
			Remark		NVARCHAR(500)	'$.Remark',
			UpdBy		BIGINT			'$.UpdBy',
			UpdDT		DATETIME2(7)	'$.UpdDT',
			AuthBy		BIGINT			'$.AuthBy' 	
		) 
	END

		
	SELECT 
		tl.RowID	
		,tl.ReferRID
		,tl.RecType	
		,tl.Remark	
		,tl.UpdBy	
		,tl.UpdDT	
		,tl.AuthBy	
		,ISNULL(mu.wCName,'') AS UpdByCName
		,ISNULL(muA.wCName,'') AS AuthByCName
	FROM #sGetMapTransactionLog tl
	LEFT JOIN RollsMary.dbo.mUsr mu
	ON tl.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr muA
	ON tl.AuthBy = muA.RowID

	IF OBJECT_ID('tempdb..#sGetMapTransactionLog') IS NOT NULL
    DROP TABLE #sGetMapTransactionLog;

END














GO
