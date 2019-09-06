SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[WriteFlowLog]
(
/*
	DECLARE @sFlowGuid   UNIQUEIDENTIFIER = NEWID();
   EXEC  [util].[WriteFlowLog] @sFlowGuid,'<DataSet><Record RowID="0" wAgentCodeIn="1000010181"  wTableName="eBooking"/></DataSet>','demo'
   SELECT top 10 *  FROM [RollsMary_Sync].[dbo].[eFlowLog] ORDER BY RowID desc
*/
	@pFlowGuid   UNIQUEIDENTIFIER,
	@pContext	 XML,
	@pCreateSrc   NVARCHAR(100) = '',
	@pResult	  NVARCHAR(200) = '',
	@pCreateBy    BIGINT = ''

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @sSeqNo int,
			@sXMLStr  NVARCHAR(MAX);


	SELECT @sXMLStr = ISNULL(CONVERT(NVARCHAR(MAX),@pContext),'');

   EXEC [util].[WriteFlowLogStr] @pFlowGuid,@sXMLStr, @pCreateSrc,@pResult,@pCreateBy;

END
GO
