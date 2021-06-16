SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[WriteJsonSpLog]
(
      @pSpName VARCHAR(100), --Name Of Stored procedure
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT,  爲了方便Debug, TestMode=999會select Input & 額外的信息
      @pJson NVARCHAR(MAX) ,
	  @pLogErrCode INT = 0, --不用OUTPUT
	  @pLogErrMsg NVARCHAR(200) --不用OUTPUT

/*
  用於Json格式的SP寫入Log,   ***s***
  暫時寫入SUNERP_Log.dbo.SpLog
  2019-07-01 Create  ***s***

  EXEC [spa].[WriteJsonSpLog] 
	'WriteJsonSpLog', 
	 N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'{"AgentCodeIn": "1000003001"}', 
	0,''
*/

)
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		PRINT(@pJson);
		INSERT INTO SUNERP_Log.dbo.SpLog
		(
		    CrtTimestamp,
		    NounceToken,
		    SpName,
		    SpParam,
		    TestMode
		)
		VALUES
		(   SYSDATETIME(), -- CrtTimestamp - datetime2(7)
		    '',            -- NounceToken - varchar(50)
		    @pSpName,            -- SpName - varchar(100)
		    @pJson,           -- SpParam - nvarchar(max)
		    0              -- TestMode - int
		    )

	END TRY
    BEGIN CATCH
		 PRINT(@pLogErrMsg)
		--RAISERROR(@pLogErrMsg, 10, 1) WITH NOWAIT;  -- Write The Error Message in The Windows Application Event Log
	END CATCH

END
GO
