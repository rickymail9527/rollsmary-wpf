SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTranRedemptionLst]
	/*
		版面:其他-->禮品換領管理Lst

		exec [spq].[GetGiftTranRedemptionLst] '',N'','2014-10-28','2017-05-17','','Q',20,1
	*/
	@pAgentCodeIn varchar(14),
	@pEventName nvarchar(100),
	@pFormDate date,
	@pToDate date,
	@pEventStatus varchar(1),
	@pLineGrp NVARCHAR(10), --2017-05-17 R#30577 加上wLineGrp處理
	@pPageSize INT = 20,
	@pPageNum INT = 1
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFormDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheEvent VARCHAR(1);

	SET @sTable = 'eEvent';
	SET @sDateTime = @pFormDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheEvent OUTPUT;

	;WITH cteAllGiftTranRedemption AS (
	   SELECT RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid 
	   FROM dbo.eGiftTranRedemption AS egtr WITH (NOLOCK)
	--    UNION ALL
	--    SELECT RowID, wCurDateTime, wAgentCodeIn, wEventDtlRid, wGiftRid, wValue, wUpdBy, wUpdDt, wIsVoid  
	--    FROM arch.vwGiftTranRedemption AS vgtr WITH (NOLOCK)
	),
	cteAllEvent AS (
	   SELECT ee.wName, ee.RowID, ee.wStatus FROM dbo.eEvent AS ee WITH (NOLOCK)
	   UNION ALL
	   SELECT ve.wName, ve.RowID, ve.wStatus FROM arch.vwEvent AS ve WITH (NOLOCK) WHERE @sUseArcheEvent = 'Y'
	),
	cteAllEventDtl AS (
		  SELECT wEventRid, RowID FROM dbo.eEventDtl AS eed WITH (NOLOCK)
		  UNION ALL
		  SELECT wEventRid, RowID FROM arch.vwEventDtl AS ved WITH (NOLOCK) WHERE @sUseArcheEvent = 'Y'
	),
	cteData
	AS (
		SELECT
			egtr.RowID,
			egtr.wCurDateTime,
			egtr.wAgentCodeIn,
			a.wCName,
			a.wAgentCode,
			a.wAgentCode_Display,
			egtr.wEventDtlRid,
			ee.wName AS wEventName,
			eed.wEventRid,
			egtr.wGiftRid,
			egtr.wValue,
			egtr.wUpdBy,
			egtr.wUpdDt,
			egtr.wIsVoid,
			mg.wName AS wGiftName,
			u.wCName AS wUpdByCName
		FROM 
			cteAllGiftTranRedemption egtr
		INNER JOIN 
			dbo.mGift mg ON egtr.wGiftRid = mg.RowID
		INNER JOIN 
			cteAllEventDtl eed ON eed.RowID = egtr.wEventDtlRid
		INNER JOIN 
			cteAllEvent ee ON ee.RowID = eed.wEventRid
		INNER JOIN
			dbo.mAgent a ON a.wAgentCodeIn = egtr.wAgentCodeIn
		LEFT OUTER JOIN 
			dbo.mUsr AS u WITH ( NOLOCK ) ON egtr.wUpdBy = u.RowID
		WHERE 
			(egtr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND 
			egtr.wIsVoid <> 'Y'
		AND 
			(ee.wName LIKE '%'+@pEventName+'%' OR @pEventName = '')
		AND 
			(@pEventStatus <> 'Y' OR ee.wStatus = 'Y')
		AND
			egtr.wCurDateTime BETWEEN @pFormDate AND @pToDate
		AND
			(@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-17 R#30577 加上wLineGrp處理
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.*, cc.wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY cd.wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END
GO
