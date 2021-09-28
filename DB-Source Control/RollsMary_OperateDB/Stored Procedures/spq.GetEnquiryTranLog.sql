SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetEnquiryTranLog]
(
	/*
	版面:	查詢->資料日誌查詢(營運)
	Remark:  用於初始化数据
	
	*/
	@pXML		    XML,
	@pCompNo		int,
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
	@pPageSize		int,

	@pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	DECLARE 
		@sBeginTranCount INT = 0,
		@sDocHandle INT,
		@dUpdBy AS bigint = -1;

	DECLARE @sKeyList TABLE(
		wAgentCodeIn   NVARCHAR(14),
		wLineGrp NVARCHAR(10)
		);

	SET @pErrMsg = '';
	SET @sBeginTranCount = @@trancount;
	SET @pLineGrp = ISNULL(@pLineGrp, '');
	SET @pDataCode = ISNULL(@pDataCode, '');
	SET @pLogDesc = ISNULL(@pLogDesc, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pLogDesc = ISNULL(@pLogDesc, '');
	
	SET @pOperation = ISNULL(@pOperation, -1);	
	SET @pCompNo = ISNULL(@pCompNo, 0);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	
	INSERT INTO @sKeyList(wAgentCodeIn, wLineGrp)
	SELECT
		wAgentCodeIn , wLineGrp
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1)
	WITH(
		wAgentCodeIn NVARCHAR(14), wLineGrp NVARCHAR(10)
	);
	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
	
	IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

	UPDATE  A
	SET  A.wLineGrp = B.wLineGrp, A.wIsSetLineGrp = 1 
	FROM    dbo.eTranLog AS A
	INNER JOIN @sKeyList AS B ON A.wAgentCodeIn = B.wAgentCodeIn; 

	;WITH tResult AS (
	SELECT e.RowID, e.wCompNo, e.wDataCode, e.wLogDesc, e.wOperation, e.wUpdBy, e.wUpdDt, e.wAgentCodeIn,
		(CASE e.wOperation WHEN 1 THEN N'刪除' WHEN 2 THEN N'新增' WHEN 3 THEN N'更新' END) AS wOperationDesc,e.wAuthBy,wLineGrp 
	FROM dbo.eTranLog AS e 
	WHERE  (e.wLineGrp = @pLineGrp OR @pLineGrp = '')
			AND (e.wCompNo = @pCompNo OR @pCompNo = 0)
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

	IF @sBeginTranCount = 0
		AND @@trancount > 0
		BEGIN
			COMMIT;
		END;
	END TRY
	BEGIN CATCH
		DECLARE 
			@sErrorNum INT, 
			@sCatchErrorMessage NVARCHAR(4000), 
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
			@sCatchErrorMessage = ERROR_MESSAGE(), 
			@xstate = XACT_STATE(), 
			@sProcedureName = OBJECT_NAME(@@PROCID)
			
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		print(@pErrMsg)
		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END
	       
	END CATCH;	
	
END
GO
