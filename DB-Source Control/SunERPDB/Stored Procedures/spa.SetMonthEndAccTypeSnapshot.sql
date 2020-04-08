SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMonthEndAccTypeSnapshot]
/*
 2019-12-31_08:59:52  Skip all trigger
*/
	@pIsPreview	VARCHAR(1) = 'Y',
	@pErrCode	INT OUTPUT,
	@pErrMsg	NVARCHAR(200) OUTPUT

AS
BEGIN
	DECLARE
		@sDate			DATE = DATEADD(DAY, 1, dbo.fnUTC8Now()),
		@sYearMth		VARCHAR(6) = '',
		@sUpdDT			DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML			XML
    
	-- Skip all trigger, test Use
	DECLARE @sContext_info VARBINARY(128);
	SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
	SET CONTEXT_INFO @sContext_info;


	SET @sYearMth = CAST(YEAR(@sDate) AS VARCHAR(4)) + RIGHT('00' + CAST(MONTH(@sDate) AS VARCHAR(2)), 2)

	IF @sYearMth = '' RETURN

	CREATE TABLE #sSpecialSet (
		AgentCodeIn			VARCHAR(14)
	)

	CREATE TABLE #sSnapshotList (
		AgentCodeIn		VARCHAR(14),
		YearMth			VARCHAR(6),
		AccountType		VARCHAR(5),
		UpdDT			DATETIME2(7),
		RecordState		VARCHAR(1)
	)

	INSERT INTO #sSpecialSet
	(
	    AgentCodeIn
	)
	SELECT 
		awpss.AgentCodeIn 
	FROM dbo.AgentWynnPointSpecialSet awpss
	WHERE 
		awpss.RecStatus = 'ACTIVE'
		AND (awpss.EffectYearMth <= @sYearMth AND (awpss.ExpiredYearMth >= @sYearMth OR awpss.ExpiredYearMth = ''))


	INSERT INTO #sSnapshotList
	(
	    AgentCodeIn,
	    YearMth,
	    AccountType,
	    UpdDT,
	    RecordState
	)
	SELECT
		ma.wAgentCodeIn,
		@sYearMth, 
		ma.wAccountType,
		@sUpdDT,
		'I'
	FROM RollsMary.dbo.mAgent ma
	WHERE ma.wType = 'AGENT'
	AND ma.wStatus IN ('A', 'I')

	UPDATE sl
	SET sl.AccountType = 'G01'	
	FROM #sSnapshotList sl
	INNER JOIN #sSpecialSet sss
		ON sss.AgentCodeIn = sl.AgentCodeIn

	DELETE sl
	FROM #sSnapshotList sl
	INNER JOIN dbo.AgentAccTypeSnapshot aats
		ON aats.AgentCodeIn = sl.AgentCodeIn
		AND aats.YearMth = sl.YearMth
		AND aats.AccountType = sl.AccountType

	UPDATE sl
	SET sl.RecordState = 'U'	
	FROM #sSnapshotList sl
	INNER JOIN dbo.AgentAccTypeSnapshot aats
		ON aats.AgentCodeIn = sl.AgentCodeIn
		AND aats.YearMth = sl.YearMth


	IF ISNULL(@pIsPreview, '') = 'Y' 
	BEGIN
		SELECT * FROM #sSnapshotList ssl
	END
	ELSE
	BEGIN
		SET @sXML = '';					
		SELECT @sXML = (
			SELECT 
				sl.AgentCodeIn,
                sl.YearMth,
                sl.AccountType,
                sl.UpdDT,
                sl.RecordState
			FROM #sSnapshotList sl
			FOR XML RAW('Record'),
				ROOT('DataSet')
			);
 
		EXEC spa.SetAgentAccTypeSnapshot @pXML = @sXML,                 -- xml
										 @pMainCompNo = 10,             -- int
										 @pTestMode = 0,               -- int
										 @pNonceToken = NULL,            -- varchar(64)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	END


	IF OBJECT_ID('tempdb..#sSpecialSet') IS NOT NULL 
		DROP TABLE #sSpecialSet

	IF OBJECT_ID('tempdb..#sSnapshotList') IS NOT NULL 
		DROP TABLE #sSnapshotList
END
GO
