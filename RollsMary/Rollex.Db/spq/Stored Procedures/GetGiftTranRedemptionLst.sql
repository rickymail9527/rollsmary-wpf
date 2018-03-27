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

	WITH cteData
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
			dbo.eGiftTranRedemption egtr
		INNER JOIN 
			dbo.mGift mg ON egtr.wGiftRid = mg.RowID
		INNER JOIN 
			dbo.eEventDtl eed ON eed.RowID = egtr.wEventDtlRid
		INNER JOIN 
			dbo.eEvent ee ON ee.RowID = eed.wEventRid
		INNER JOIN
			mAgent a ON a.wAgentCodeIn = egtr.wAgentCodeIn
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
	SELECT cd.*, wRecordCount
	FROM cteData cd
		,cteCnt cc
	ORDER BY wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
	
END