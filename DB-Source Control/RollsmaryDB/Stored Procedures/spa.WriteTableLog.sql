SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:          ACS
-- CREATE date: 2013/05/10
-- Description:     Insert Record Log to eTableLog Table
-- =============================================
CREATE PROCEDURE [spa].[WriteTableLog]
	/*
		select top 100 * from Rollex_Sync.dbo.eTableLog order by wUpdDt desc
		exec spa.WriteTableLog 0, 0, '', 1234, 'test', N'測試1',N'測試2','i', 0, '2015/05/21 08:33'
	*/
	@pCompNo int,
	@pCageCodeIn varchar(14),
	@pAgentCodeIn varchar(14),
	@pTableRowNo bigint,
	@pTableName varchar(50),
	@pContentOld nvarchar(max),
	@pContentNew nvarchar(max),
	@pOperation varchar(5),
	@pUpdBy bigint,
	@pUpdDt datetime2,
    @pRtnCode int = 0 output,
    @pErrMsg nvarchar(2000) = '' Output
AS

DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
SELECT @sDbName = db_name();

Begin Try
    --- SET NOCOUNT ON added to prevent extra result sets from
	Set Nocount On;
	set @pRtnCode = 0; 	
	-----------------------------------------------------------------------------------------------------------	
	-- Insert statements for procedure here   
    SET @sSql = 
    	'INSERT INTO ' + @sDbName + '_Sync.dbo.eTableLog (wcompno, wcagecodein, wagentcodein, wtablerowno, wtablename, wcontentold, wcontentnew, woperation, wupdby, wupddt) 
    	VALUES (' + 
        	CAST (ISNULL(@pCompNo, 0) AS VARCHAR(100)) + ', ' +
            '''' + ISNULL(@pCageCodeIn,'') + ''', ' +
            '''' + ISNULL(@pAgentCodeIn,'') + ''', ' + 
            CAST (ISNULL(@pTableRowNo, 0) AS VARCHAR(100)) + ', ' +
            'N'+'''' + ISNULL(@pTableName,'') + ''', ' + 
            'N'+'''' + REPLACE(ISNULL(@pContentOld,''),'''','''''') + ''', ' + 
            'N'+'''' + REPLACE(ISNULL(@pContentNew,''),'''','''''') + ''', ' + 
            '''' + ISNULL(@pOperation,'') + ''', ' + 
            CAST (ISNULL(@pUpdBy, 0) AS VARCHAR(100)) + ', ' +
            'GETDATE()) '
	--PRINT (@sSql)  
    EXECUTE(@sSql)
    /*
	INSERT INTO eTableLog 
			(wcompno, wcagecodein, wagentcodein, wtablerowno, wtablename, wcontentold, wcontentnew, woperation, wupdby, wupddt)
			Select @pCompNo, @pCageCodeIn, @pAgentCodeIn, @pTableRowNo, @pTableName,
				   @pContentOld, @pContentNew, @pOperation, @pUpdBy, @pUpdDt
	*/
	Return 0
     
End Try
Begin Catch
     Set @pRtnCode = -1
     RaisError(@pErrMsg, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
End Catch



GO
GRANT EXECUTE ON  [spa].[WriteTableLog] TO [scaudit]
GO
