SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetMDContactNoteOptionList]	
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetMDContactNoteOptionList]
*/
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #tmpMDOptionLst(
		RowID bigint,
	    wType varchar(30),
	    wCode varchar(30),
	    wTitle nvarchar(50)
	)

	INSERT INTO #tmpMDOptionLst(
	    RowID,
	    wType,
	    wCode,
	    wTitle
	)
	Select mlu.RowID, mlu.wType, mlu.wCode, mlu.wTitle
	From  dbo.mLookUp mlu
	Where wType in ('MD_VISFATOR','MD_TRANFOLLOW','MD_SWITCHEDCOMM','MD_SERCOUNTER')
	AND wActive = 'Y'

	INSERT INTO #tmpMDOptionLst
	(
	    RowID,
	    wType,
	    wCode,
	    wTitle
	)
	VALUES
	(cast(1 AS bigint),'MD_THISTIMEIDENTITY', 'AGENT', N'代理'),
	(cast(2 AS bigint),'MD_THISTIMEIDENTITY', 'GAMBLERS', N'玩家'),
	(cast(3 AS bigint),'MD_IDENTITY', '', N'沒有'),
	(cast(4 AS bigint),'MD_IDENTITY', 'AUTH', N'授權人'),
	(cast(5 AS bigint),'MD_IDENTITY', 'AGENT', N'戶主'),
	(cast(6 AS bigint),'MD_IDENTITY', 'BOSS', N'幕後老闆'),
	(cast(7 AS bigint),'MD_IDENTITY', 'MDBOSS', N'幕佬-MD提供'),
	(cast(8 AS bigint),'MD_IDENTITY', 'CLIENT', N'客人')

	SELECT * FROM #tmpMDOptionLst tml

	IF OBJECT_ID('tempdb..#tmpMDOptionLst') IS NOT NULL
	DROP TABLE #tmpMDOptionLst;
END


GO
