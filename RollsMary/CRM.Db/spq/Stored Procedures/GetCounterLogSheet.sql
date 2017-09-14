
CREATE PROCEDURE [spq].[GetCounterLogSheet]
	@pCompName		NVARCHAR(100) = null,
	@pDate			DATE = null,
	@pLangCd		VARCHAR(10) = 'en-GB',
	@pPageNum		INT = 1,
	@pPageSize		INT = 999
AS
	BEGIN
		SET NOCOUNT ON;

		IF @@TRANCOUNT = 0 
			SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 

		SET @pDate = ISNULL(@pDate, GETDATE());

		WITH eLog AS (
			SELECT wCompNo, COUNT(wCompNo) AS wCount 
			FROM [dbo].[eCounterLog] 
			WHERE CONVERT(VARCHAR(10), wCrtDt ,120)=CONVERT(VARCHAR(10), @pDate, 120) AND wStatus = 'A'
			GROUP BY wCompNo
		),
		mComp AS (
			SELECT msv.wCode AS wCompNo, 
				  --(CASE @pLangCd WHEN 'en-GB' THEN wEName ELSE wCName END) AS wCompName
				  msv.wName AS wCompName
			FROM [RollsMary].[dbo].[mCompany] mc
			INNER JOIN [CRM].[dbo].mServiceCounter msv ON mc.wCompNo = msv.wRollexCompNo
		),
		tResult AS(
				SELECT 
					mComp.wCompNo AS wCompNo, 
					mComp.wCompName AS wCompName, 
					@pDate AS wDate, 
					ISNULL(eLog.wCount, 0) AS wCount,
					(CASE WHEN CONVERT(VARCHAR(10), GETDATE(),120)=CONVERT(VARCHAR(10), @pDate, 120) THEN 'A' ELSE 'T' END) AS wStatus
				FROM mComp
				LEFT JOIN eLog ON eLog.wCompNo = mComp.wCompNo
				WHERE @pCompName IS NULL OR @pCompName = '' OR mComp.wCompName like CONCAT('%', @pCompName, '%')
		), 
		tCount AS (
			SELECT wRecordCount = COUNT(1) FROM tResult
		)

		SELECT tResult.*, wRecordCount FROM tResult, tCount
		ORDER BY wCompNo
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
		OPTION  ( RECOMPILE );
	END;