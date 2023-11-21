SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAgentTypeLog]
	/*
	版面:報表 戶口資料表 戶口身份變動報表 
	 exec [spq].[GetRptAgentTypeLog] '1000010180','05/01/2016', '05/31/2017','N'
	*/
	@pAgentCodeIn varchar(14) = '',
	@pFDate DATETIME2,
	@pTDate DATETIME2,
	@pIncludeInactiveAccount AS			VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	--For dbml
/*	DECLARE @sRtn TABLE(
		wUpdDt datetime2,
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wLogDesc nvarchar(max),
		wUsrId varchar(15),
		wUsrCName nvarchar(30)
	)
	SELECT * FROM @sRtn sr RETURN  --*/

	IF DATEDIFF(MONTH, ISNULL(@pFDate, '19900101'), dbo.fnUTC8Now()) >= 6 BEGIN
		; THROW 99999, 'Date range can only be last 6 months', 1;
	END

	CREATE TABLE #tmpAgentTypeLog(
		wUpdDt datetime2,
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(50),
		wLogDesc nvarchar(max),
		wUsrId varchar(15),
		wUsrCName nvarchar(30)
	)

 --   DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)
	
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTranLog VARCHAR(1);

		SET @sTable = 'eTranLog';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTranLog OUTPUT;	--varchar(1)

	-------------SUM mAgentTypeRatio Table Data
	;WITH cteAllTranLog AS (
		SELECT RowID, wUpdDt, wLogDesc, wAgentCodeIn, wUpdBy, wDataCode FROM dbo.eTranLog AS etl WITH (nolock)
		UNION ALL
		SELECT RowID, wUpdDt, wLogDesc, wAgentCodeIn, wUpdBy, wDataCode FROM arch.vwTranLog AS vtl WITH (nolock) WHERE @sUseArchTranLog = 'Y'
	)
	INSERT INTO #tmpAgentTypeLog
	(
	    wUpdDt,
	    wAgentCode_Display,
	    wAgentCName,
	    wLogDesc,
	    wUsrId,
	    wUsrCName
	)
	SELECT tl.wUpdDt, a.wAgentCode_Display, a.wCName AS  wAgentCName , tl.wLogDesc, u.wUsrId, u.wCName AS wUsrCName
	FROM cteAllTranLog tl
	INNER JOIN dbo.mAgent a ON tl.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN dbo.mUsr u ON u.RowID = tl.wUpdBy
	WHERE 
		tl.wDataCode = 'mAgent_wAgentType' AND
		(@pAgentCodeIn = '' OR tl.wAgentCodeIn = @pAgentCodeIn) AND
		(tl.wUpdDt BETWEEN @pFDate AND @pTDate)
	AND (a.wStatus='A' OR @pIncludeInactiveAccount='Y')

	SELECT * FROM #tmpAgentTypeLog
	Order by wAgentCode_Display, wUpdDt DESC

	DROP TABLE IF EXISTS #tmpAgentTypeLog

END

GO
