--exec [spq].[GetEnquiryTranLog] 26,'2600000001','','',-1,'','','','2014/10/28 15:51:09','2017/02/24 18:51:09','',1,20
CREATE PROCEDURE [spq].[GetEnquiryTranLog]
(
	/*
		版面:	查詢->資料日誌查詢
		Remark:  用於查詢数据
		exec  [spq].[GetEnquiryTranLog]  24,N'2400000001',NULL,'',-1,N'',NULL,N'','2014-10-28 15:51:01','2017-04-28 15:38:53.667',NULL,1,20
	*/
	@pCompNo		int,
	@pCageCodeIn	varchar(14),	
	@pLineGrp		nvarchar(10),
	@pDataCode		varchar(50),
	@pOperation		smallint,
	@pLogDesc		nvarchar(300),
	@pAgentCodeIn	varchar(14),
	@pUpdBy			nvarchar(40),
	@pFromDate		datetime = NULL,
	@pToDate		datetime = NULL,
	
	@pSort			varchar(20),
	@pPageNum		int,
	@pPageSize		int
)
AS
BEGIN
	DECLARE @dUpdBy AS bigint = -1;

	SET @pLineGrp = ISNULL(@pLineGrp, '');
	SET @pDataCode = ISNULL(@pDataCode, '');
	SET @pLogDesc = ISNULL(@pLogDesc, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pLogDesc = ISNULL(@pLogDesc, '');
	
	SET @pOperation = ISNULL(@pOperation, -1);	
	SET @pCompNo = ISNULL(@pCompNo, 0);
	SET @pCageCodeIn = ISNULL(@pCageCodeIn , '');

	IF ISNULL(@pUpdBy, '') <> '' SELECT TOP 1 @dUpdBy = RowID FROM dbo.mUsr WHERE wUsrId = CONVERT(VARCHAR(15),@pUpdBy) OR wCName = @pUpdBy OR wName = @pUpdBy;

	;WITH tResult AS (
		SELECT e.RowID, e.wCompNo, e.wDataCode, e.wLogDesc, e.wOperation, e.wUpdBy, e.wUpdDt, c.wCName AS wCompCName, tt.wCName AS wDataCName, p.wCName AS wUpdCName, a.wAgentCode, a.wAgentCode_Display
			,a.wLineGrp, (CASE e.wOperation WHEN 1 THEN N'刪除' WHEN 2 THEN N'新增' WHEN 3 THEN N'更新' END) AS wOperationDesc,
			 a.wAgentCodeIn,(CASE WHEN e.wAuthBy = 0 THEN N'系統操作' ELSE t.wCName END) AS wAuthByCName,
			 cg.wCageCodeIn, cg.wCName AS wCageCName
		FROM dbo.eTranLog AS e LEFT OUTER JOIN
             dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
			 dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
             dbo.mUsr AS p ON p.RowID = e.wUpdBy LEFT OUTER JOIN
			 dbo.mUsr AS t ON t.RowID = e.wAuthBy LEFT OUTER JOIN
             dbo.mAgent AS a ON a.wAgentCodeIn = e.wAgentCodeIn LEFT OUTER JOIN
             dbo.mTranLogTable AS tt ON tt.wDataCode = e.wDataCode
		WHERE (@pLineGrp = '' OR a.wLineGrp = @pLineGrp 
					OR a.wViewGrp = @pLineGrp  --2017-4-28 R#30577 加上wLineGrp處理
				)
			  AND (e.wCompNo = @pCompNo OR @pCompNo = 0)
			  AND (e.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			  AND (e.wDataCode = @pDataCode OR @pDataCode = '')
			  AND (e.wOperation  = @pOperation OR @pOperation = -1)
			  AND (e.wLogDesc  LIKE '%'+ @pLogDesc +'%' OR @pLogDesc = '')
			  AND (e.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			  AND (e.wUpdBy = @dUpdBy OR @dUpdBy = -1)
			  AND (e.wCurDateTime >= @pFromDate OR @pFromDate IS NULL)
			  AND (e.wCurDateTime <= @pToDate OR @pToDate IS NULL)
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCompNo ASC, wUpdDt DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END