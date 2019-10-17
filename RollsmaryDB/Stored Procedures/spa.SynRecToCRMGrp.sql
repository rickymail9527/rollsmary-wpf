SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SynRecToCRMGrp]
(
	@pCompMainNo	int,
	@pTableName		varchar(100),
	@pRowID			bigint,  ---  data 
	@pActionType	varchar(10), -- I/U/D
	@pErrCode		int = 0 OUTPUT,
	@pErrMsg		nvarchar(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @dCurDt					AS datetime = GETDATE(),
	    @dCurYearMth			AS varchar(6),
	    @dSettleExcludeLineGrp	AS nvarchar(40),
		@dSyncUrl				AS nvarchar(3000),
		@dPushVerNo				AS nvarchar(100),
		@dSuncityToCaliSysId	AS varchar(20) = 'ACSRollex2RollexApi',
		@dSuncityToCaliLicKey	AS varchar(40) = 'F0819B38847740A3A822D975CAA7E30A',
		@dApiName				AS varchar(50) = 'CRM_API_',
		@dDataXml				AS xml,
		@dCntTmp				AS int = 0,
		@dDataStr				AS nvarchar(max) = ''

	SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
	SET @dSyncUrl = dbo.fnTrim(@dSyncUrl);
	
	BEGIN TRY
		IF @pTableName ='mAgent' --// Agent Master
		BEGIN
			SET @dDataXml = (
					SELECT TOP 1 wAgentCodeIn as AgentId
					FROM dbo.mAgent WHERE RowID = @pRowID
					FOR XML PATH ('magent')
				);
			
				SET @dSyncUrl = @dSyncUrl + '/api/updateAgent'+'?key='+@dSuncityToCaliSysId;
				SET @dApiName = @dApiName + 'Agent'
				SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));				
				SET @dDataStr = @dDataStr + '&action=' + @pActionType;
		END
		IF @dDataStr <> ''
		begin
			EXEC [spa].[WriteApiLog]
			--(
				@pCompNo = @pCompMainNo,
				@pApiName = @dApiName,
				@pQueryStr = @dSyncUrl,
				@pPostData = @dDataStr,
				@pTranType = 'O',
				@pSrc = 'MARY',
				@pResponse = '',
				@pFailCnt = 0,
				@pReferRID = @pRowId,
				@pStatus = 'O',
				@pActionDt = NULL,
				@pType = 'SYNC',
				@pRtnCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
			--)		
		end		
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pCompMainNo, @pCompMainNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
