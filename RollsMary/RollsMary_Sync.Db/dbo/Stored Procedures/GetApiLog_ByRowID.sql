CREATE PROCEDURE [dbo].[GetApiLog_ByRowID]
   @pRowID bigint
AS
BEGIN

	SET NOCOUNT ON;
	SELECT  [RowID]
		  ,[wCurDateTime]
		  ,[wApiName]
		  ,[wQueryStr]
		  ,[wPostData]
		  ,[wTranType]
		  ,[wSrc]
		  ,[wResponse]
		  ,[wFailCnt]
		  ,[wReferRID]
		  ,[wStatus]
		  ,[wUpdDt]
		  ,[wActionDt]
		  ,[wType]
		  ,[wQueueType]
		  ,[wPriority]
	FROM [dbo].[eAPILog]
	WHERE RowID = @pRowID;

END