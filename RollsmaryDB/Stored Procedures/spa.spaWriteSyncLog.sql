SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[spaWriteSyncLog]
(
	/*
		select top 100 * from Rollex_Sync.dbo.eSyncLog order by wCurDateTime desc
		exec spa.spaWriteSyncLog 0, '','',N'001組 1',N'測試1','',0,'',N'測試2',N'測試3', '',N'測試4' , ''
	*/
	@pCompNo		int,
	@pCageCodeIn	varchar(14),
	@pAgentCodeIn	varchar(14),
	@pAgentCode		nvarchar(20),
	@pApiName		nvarchar(50),	
	@pTableName		nvarchar(50),
	@pImportRid		bigint,
	@pImportKey		varchar(50),
	@pContentFrom	nvarchar(100),
	@pContent		nvarchar(max),
	@pAction		nvarchar(10),
	@pResult		nvarchar(max),
    @pMsg		AS nvarchar(2000) = '' Output
)
AS
BEGIN TRY
    --- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	
	DECLARE	@sDbName	AS NVARCHAR(100),
			@sSql		AS NVARCHAR(MAX);
    
	SET @sDbName = DB_NAME();
	SET @pMsg = 'OK';
	-----------------------------------------------------------------------------------------------------------	
	-- Insert statements for procedure here   
    SET @sSql = 
    	'INSERT INTO ' + @sDbName + '_Sync.dbo.eSyncLog (wCurDateTime, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wApiName, wTableName, wImportRid, wImportKey, wContentFrom, wContent, wAction, wResult) 
    	VALUES (' + 
			'GETDATE(), ' +
        	CAST (ISNULL(@pCompNo, 0) AS VARCHAR(100)) + ', ' +
            '''' + ISNULL(@pCageCodeIn,'') + ''', ' +
            '''' + ISNULL(@pAgentCodeIn,'') + ''', ' + 
			'N'+'''' + ISNULL(@pAgentCode,'') + ''', ' + 
			'N'+'''' + ISNULL(@pApiName,'') + ''', ' + 
			'N'+'''' + ISNULL(@pTableName,'') + ''', ' + 
            CAST (ISNULL(@pImportRid, 0) AS VARCHAR(100)) + ', ' +
            '''' + ISNULL(@pImportKey,'') + ''', ' + 
			'N'+'''' + ISNULL(@pContentFrom,'') + ''', ' + 
			'N'+'''' + ISNULL(@pContent,'') + ''', ' + 
			'N'+'''' + ISNULL(@pAction,'') + ''', ' + 
			'N'+'''' + ISNULL(@pResult,'') + ''' ' + 
            ') '
	--PRINT (@sSql)  
    EXECUTE(@sSql)
    /*
	INSERT INTO eTableLog 
			(wcompno, wcagecodein, wagentcodein, wtablerowno, wtablename, wcontentold, wcontentnew, woperation, wupdby, wupddt)
			Select @pCompNo, @pCageCodeIn, @pAgentCodeIn, @pTableRowNo, @pTableName,
				   @pContentOld, @pContentNew, @pOperation, @pUpdBy, @pUpdDt
	*/
	RETURN 0     
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		= N'[spa].[spaWriteSyncLog]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @ErrMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH



GO
