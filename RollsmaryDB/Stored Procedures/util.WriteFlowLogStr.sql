SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[WriteFlowLogStr]
(
/*
	DECLARE @sFlowGuid   UNIQUEIDENTIFIER = NEWID();
   EXEC  [util].[WriteFlowLog] @sFlowGuid,'<DataSet><Record RowID="0" wAgentCodeIn="1000010181"  wTableName="eBooking"/></DataSet>','demo'
   SELECT top 10 *  FROM [RollsMary_Sync].[dbo].[eAgentActivitiesFlowLog] ORDER BY RowID desc
*/
	@pFlowGuid   UNIQUEIDENTIFIER,
	@pContextStr	 NVARCHAR(MAX),
	@pCreateSrc   NVARCHAR(100) = '',
	@pResult	  NVARCHAR(200) = '',
	@pCreateBy    BIGINT = ''

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @sSeqNo INT,
			@sPrintContext NVARCHAR(4000) = @pContextStr;



    SELECT @sSeqNo = MAX(wSeqNo) FROM [RollsMary_Sync].[dbo].[eFlowLog] WITH (ROWLOCK) WHERE wFlowGuid = @pFlowGuid;
	SET @sSeqNo = ISNULL(@sSeqNo,0) + 1;

	--PRINT(@sSeqNo);
	--print('CreateSrc:'+ @pCreateSrc)
	--PRINT('    Context:'+@sPrintContext)
	--IF @pResult <> ''
	--begin
	--	PRINT('    Result:/*'+@pResult +'*/');
	--END	
	INSERT INTO [RollsMary_Sync].[dbo].[eFlowLog](wFlowGuid,wSeqNo,wContext,wResult,wCreateDateTime,wCreateBy,wCreateSrc)
	VALUES(@pFlowGuid, @sSeqNo, @pContextStr,@pResult,SYSDATETIME(),@pCreateBy,@pCreateSrc);

END
GO
