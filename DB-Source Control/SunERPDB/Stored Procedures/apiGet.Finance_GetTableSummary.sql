SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetTableSummary] ( 
	/*
		SunFinance Apps API
		14.2 Get Table Summary 實時包房-獲取貴賓廳列表
		 
		 EXEC [apiGet].[Finance_GetTableSummary]  0 , '' , 'zh-TW', 'M'


		EXEC [apiGet].[Finance_GetTableSummary]  35 , '' 
		EXEC [apiGet].[Finance_GetTableSummary]  10 , '' ,'zh-TW', 'O'
		EXEC [apiGet].[Finance_GetTableSummary]  10 , '' ,'zh-TW', 'S'
		EXEC [apiGet].[Finance_GetTableSummary]  10 , '' ,'zh-TW', 'M'
	*/
	@pCompNo	INT = 0,
	@pLocation	VARCHAR(50) = '',
	@pLang		VARCHAR(50) = 'zh-TW',
	@pSizeType  NVARCHAR(1) = 'M'
)
AS
BEGIN
	CREATE TABLE #sTableImageLst
	(
		wRefRID					BIGINT,
		wFileData			VARBINARY(max),
		wDocExt			VARCHAR(5)
	)
	
	INSERT INTO #sTableImageLst
	(
	    wRefRID,
	    wFileData,
	    wDocExt
	)
	SELECT ed.wRefRID, 
			ed.wFileData,
			ed.wDocExt
	FROM RollsMary_Doc.dbo.eDocument ed 
	WHERE ed.wRefTable = 'FinanceAppsCageInfo' 
		AND ed.wSizeType= ISNULL(@pSizeType,'M') 
		AND ed.wStatus = 'A'


	;WITH cteView
	AS
	(
		SELECT 	t.RowID, 
				t.wCompNo, 
				t.wCageCodeIn, 
				t.wTableCodeIn,
				t.wRoomCName, 
				t.wRoomEName, 
				t.wTableCName, 
				t.wTableEName, 
				t.wRemark, 
				t.wStatus, 
				t.wUpdBy, 
				t.wUpdDt, 
				ISNULL(tt.wBookingCount, 0) AS wBookingCount, 
				ISNULL(cwt.wCustomerCount, 0) AS wCustomerCount,
				c.wCName AS wCompCName, 
				c.wEName AS wCompEName, 
				mc.wCName AS wCageCName, 
				c.wSortSeq AS wCompSeq,
				p.wCName AS wUpdCName, 
				p.wName AS wUpdEName,	  
				CASE WHEN ISNULL(cwt.wCustomerCount, 0)<>0 THEN 'OCCUPIED'
						WHEN ISNULL(tt.wBookingCount, 0)<>0 THEN 'BOOKED'
						ELSE 'EMPTY' END wUsagedStatus
		FROM
			RollsMary.dbo.mTable t 
		LEFT JOIN
			(SELECT
    			wTableCodeIn,
				COUNT(*) AS wBookingCount
			FROM
				RollsMary.dbo.eTableTran 
			WHERE
    			wStatus = 'O'
			GROUP BY
    			wTableCodeIn
			) AS tt ON tt.wTableCodeIn = t.wTableCodeIn
		LEFT JOIN
			(SELECT
    			pts.TableRID AS wTableCodeIn,
				COUNT(*) AS wCustomerCount
			FROM
				dbo.PitTran pt WITH (NOLOCK)
				INNER JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
			WHERE
    			pt.RecStatus = 'A'
			GROUP BY
    			pts.TableRID 
			) AS cwt ON t.wTableCodeIn = cwt.wTableCodeIn
		LEFT JOIN
			RollsMary.dbo.mCompany c ON c.wCompNo = t.wCompNo 
		LEFT JOIN
			RollsMary.dbo.mUsr p WITH (NOLOCK) ON p.RowId = t.wUpdBy
		LEFT JOIN 
			RollsMary.dbo.mCage mc ON t.wCompNo = mc.wCompNo AND t.wCageCodeIn = mc.wCageCodeIn
	),cteFinanceAppsCageInfo AS(
		SELECT * 
		FROM [SUNERP].[dbo].[FinanceAppsCageInfo] faci
		WHERE faci.Lang = (CASE 
				WHEN ISNULL(@pLang, '') = '' THEN 'zh-TW'
				ELSE @pLang
				END) AND faci.SysStatus = 'A'
	)
	SELECT 
		cv.wCompNo,
		cv.wCageCodeIn,
		cv.wCompCName,
		cv.wCageCName,
		wOccupied = SUM(CASE WHEN cv.wCustomerCount <> 0 THEN 1 ELSE 0 END),
		wBooked = SUM(CASE WHEN cv.wBookingCount <> 0 THEN 1 ELSE 0 END),
		wAvailable = SUM(CASE WHEN cv.wCustomerCount <> 0 OR cv.wBookingCount <> 0 THEN 0 ELSE 1 END),
		ISNULL(cfaci.CageAddress, '') AS CageAddress,
		ISNULL(cfaci.CageDesc, '') AS CageDesc,
		ISNULL(cfaci.UpdDt, '') AS CageUpdDt,
		doc.wFileData AS FileData,
		doc.wDocExt AS FileType,
		mc.wCurrCodeAvailable
	FROM cteView cv
	LEFT JOIN [RollsMary].[dbo].[mCompany] mc ON  cv.wCompNo = mc.wCompNo
	LEFT JOIN cteFinanceAppsCageInfo cfaci ON cv.wCageCodeIn = cfaci.CageCodeIn AND cv.wCompNo = cfaci.CompNo
	LEFT JOIN #sTableImageLst AS doc ON cv.wCageCodeIn = doc.wRefRID
	WHERE cv.wStatus = 'O'
		AND (cv.wCompNo = @pCompNo OR ISNULL(@pCompNo, 0)  = 0)
		AND (mc.wLocation = @pLocation OR ISNULL(@pLocation,'') = '')
	GROUP BY cv.wCompNo, cv.wCageCodeIn, cv.wCompCName, cv.wCageCName, cv.wCompSeq, cfaci.CageAddress, cfaci.CageDesc,cfaci.UpdDt, doc.wFileData, doc.wDocExt, mc.wCurrCodeAvailable
	ORDER BY cv.wCompSeq


		IF OBJECT_ID('tempdb..#sTableImageLst') IS NOT NULL
	   DROP TABLE #sTableImageLst;


END

GO
