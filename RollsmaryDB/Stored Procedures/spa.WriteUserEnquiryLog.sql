SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteUserEnquiryLog]
	--	EXEC [spa].[WriteUserEnquiryLog] 'Login', 'Me', '434:343', '', '\Login', 'Login', '', 10, 1000000001

	@pRecordType VARCHAR(50),
    @pComputerName NVARCHAR(30),
	@pMacAddress VARCHAR(100),
	@pAgentCodeIn varchar(14),
	@pPage VARCHAR(50),
	@pAction VARCHAR(50),
	@pImgType NVARCHAR(50),
	@pCompNo int,
	@pUserRID bigint,
	@pActionDesc NVARCHAR(1000)=''
AS

DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
    @pPageName AS			NVARCHAR(MAX)


Begin Try

if @pPage='/Dashboard' 
BEGIN
	set @pPageName=N'主畫面'
END 
else BEGIN
	SELECT @pPageName= wcTitle from mProg where wPath='Nav:' + @pPage
END 
SET @pPage='Nav:'+ @pPage

   -- INSERT INTO [RollsMary_Sync].dbo.eUserEnquiryLog (wRecordType, wComputerName,wAgentCodeIn,wPage,wPageName, wAction,wImgType, wCompNo,wUserRID,wDateTime,wMacAddress,wActionDesc) 
   -- 	VALUES ( + 
   --     	CAST (ISNULL(@pRecordType, 0) AS VARCHAR(50))  ,
   --         CAST (ISNULL(@pComputerName, 0) AS NVARCHAR(30))  ,
			--CAST (ISNULL(@pAgentCodeIn, 0) AS VARCHAR(14))  ,
			--CAST (ISNULL(@pPage, 0) AS VARCHAR(50)) ,
			--CAST (ISNULL(@pPageName, 0) AS NVARCHAR(50)) ,
			--CAST (ISNULL(@pAction, 0) AS VARCHAR(50)),
			--CAST (ISNULL(@pImgType, 0) AS NVARCHAR(50)),
			--CAST (ISNULL(@pCompNo, 0) AS int) ,
			--CAST (ISNULL(@pUserRID, 0) AS bigint) ,
   --         GETDATE(),
			--CAST (ISNULL(@pMacAddress, 0) AS VARCHAR(100)), 
			--ISNULL(@pActionDesc, 0)
			--)

	SET @sSql = '
	INSERT INTO ' + @sDbName + '_Sync.dbo.eUserEnquiryLog (wRecordType, wComputerName,wAgentCodeIn,wPage,wPageName, wAction,wImgType, wCompNo,wUserRID,wDateTime,wMacAddress,wActionDesc) 
    	VALUES (
        	''' + CAST (ISNULL(@pRecordType, 0) AS VARCHAR(50)) + ''',
			''' + CAST (ISNULL(@pComputerName, 0) AS NVARCHAR(30)) + ''',
			''' + CAST (ISNULL(@pAgentCodeIn, 0) AS VARCHAR(14)) + ''',
			''' + CAST (ISNULL(@pPage, 0) AS VARCHAR(50)) + ''',
			''' + CAST (ISNULL(@pPageName, 0) AS NVARCHAR(50)) + ''',
			''' + CAST (ISNULL(@pAction, 0) AS VARCHAR(50)) + ''',
			''' + CAST (ISNULL(@pImgType, 0) AS NVARCHAR(50)) + ''',
			' + CAST (ISNULL(@pCompNo, 0) AS VARCHAR(MAX)) + ',
			' + CAST (ISNULL(@pUserRID, 0) AS VARCHAR(MAX)) + ',
			''' + CONVERT(VARCHAR(MAX),GETDATE(),121) + ''',
			''' + CAST (ISNULL(@pMacAddress, 0) AS VARCHAR(100)) + ''',
			' + ISNULL(@pActionDesc, '0') + '
			)
	'


	--exec dbo.spaGetRowID 10, 'eErrorLog', 1, @vRowNo output
	/*
	insert into dbo.eErrorLog2 (wMainCompNo, wCompNo,wCurDateTime, wFormID, wError)
		values (@pMainCompNo, @pCompNo, getdate(), @pLogCode, isnull(@pErrMsg + char(13) + char(10),'') + @pLogInfo)
    */


End Try
Begin Catch
  --  Set @pRtnCode = -1
   --  RaisError(@pErrMsg, 10, 1) with Log, NoWait;  -- Write The Error Message in The Windows Application Event Log     
End Catch


GO
