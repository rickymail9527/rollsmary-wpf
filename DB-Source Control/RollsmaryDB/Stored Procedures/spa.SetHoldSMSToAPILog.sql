SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetHoldSMSToAPILog]
(
	@pTableRowID BIGINT,
	--@pRollTranNo VARCHAR(14),
	@pCompNo BIGINT,
	@pIsExpired CHAR(1),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;

	RETURN;

	DECLARE @sNow			DATETIME2	  = dbo.fnUTC8Now(),
			@sCustName	 NVARCHAR(50) = '',
			@sAgentType NVARCHAR(50) = '',
			@sSMSType varchar(50) = '';

	CREATE TABLE #tmpApiLog ( 
			wSMSHoldLogRowID bigint,
			wCompNo int, 
			wApiName 		VARCHAR(50), 
			wQueryStr 		NVARCHAR(MAX), 
			wPostData 		NVARCHAR(MAX), 
			wTranType 		VARCHAR(1), 
			wSrc 			VARCHAR(10), 
			wResponse 		NVARCHAR(MAX), 
			wFailCnt 		INT, 
			wReferRID 		BIGINT, 
			wStatus 		VARCHAR(1),
			wActionDt		DATETIME2,
			wType			VARCHAR(10),
			wTableName     VARCHAR(50),
			wTableRowID    bigint
		)

		INSERT INTO #tmpApiLog(
			wSMSHoldLogRowID,wCompNo,wApiName,wQueryStr,wPostData,wTranType,wSrc,wResponse,wFailCnt,wReferRID,
			wStatus,wActionDt,wType,wTableName,wTableRowID
		)
		SELECT
			esl.RowID,
			@pCompNo,
			esl.wApiName,
			esl.wQueryStr,
			esl.wPostData,
			esl.wTranType,
			esl.wSrc,
			esl.wResponse,
			esl.wFailCnt,
			esl.wReferRID,
			esl.wStatus,
			esl.wActionDt,
			esl.wType,
			esl.wTableName,
			esl.wTableRowID
		  FROM  dbo.eSMSHoldLog esl 
		  WHERE esl.wTableName = 'eRollTran' AND esl.wTableRowID = @pTableRowID AND esl.wStatus = 'O'
		  ORDER BY esl.wCurDateTime

		  DECLARE 
			@cSMSHoldLogRowID	bigint,
			@cCompNo			int, 
			@cApiName 			VARCHAR(50), 
			@cQueryStr 			NVARCHAR(500), 
			@cPostData 			NVARCHAR(4000), 
			@cTranType 			VARCHAR(1), 
			@cSrc 				VARCHAR(10), 
			@cResponse 			NVARCHAR(500), 
			@cFailCnt 			INT, 
			@cReferRID 			BIGINT, 
			@cStatus 			VARCHAR(1),
			@cActionDt			DATETIME2,
			@cType				VARCHAR(10)

		  DECLARE cuApiLog CURSOR FORWARD_ONLY
		  FOR
		  SELECT wSMSHoldLogRowID,
			wCompNo,
		  	wApiName,
			wQueryStr,
			wPostData,
			wTranType,
			wSrc,
			wResponse,
			wFailCnt,
			wReferRID,
			wStatus,
			wActionDt,
			wType
		  FROM #tmpApiLog tal
		  
		  OPEN cuApiLog
		  
		  FETCH NEXT
		  FROM cuApiLog
		  INTO 
			@cSMSHoldLogRowID,
			@cCompNo,
		  	@cApiName,
			@cQueryStr,
			@cPostData,
			@cTranType,
			@cSrc,
			@cResponse,
			@cFailCnt,
			@cReferRID,
			@cStatus,
			@cActionDt,
			@cType
		  
		  WHILE (@@FETCH_STATUS = 0)
		  BEGIN
			SET @sCustName = ''
			SET @sAgentType = ''

			 SELECT
				@sCustName = ecwlt.wCustName,
				@sAgentType = IIF(ecwlt.wAgentType = 'AGENT', N'代理', N'玩家'),
				@sSMSType = es.wType
			 FROM dbo.eSMSDtl AS esd
			 INNER JOIN dbo.eSMS AS es ON es.RowID = esd.wRefRowID
			 INNER JOIN dbo.eCustWinLossTran AS ecwlt ON ecwlt.RowID = es.wReferRid
			 WHERE es.wType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2')
				  AND esd.RowID = @cReferRID;

			DECLARE @sOrgCustWLAgentType nvarchar(50)
			DECLARE @sNewCustWLAgentType nvarchar(50)
			DECLARE @sOrgCustWLCustName nvarchar(50)
			DECLARE @sNewCustWLCustName nvarchar(50)
			DECLARE @sWLAgentTypeStartIndex int, @sWLAgentTypeEndIndex int
			DECLARE @sWLCustNameStartIndex int, @sWLCustNameEndIndex int

			IF @sSMSType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT') BEGIN
				SELECT @sWLAgentTypeStartIndex = CHARINDEX(N'本場身份', @cPostData)
				SELECT @sWLAgentTypeEndIndex = CHARINDEX(N'系統身份', @cPostData)
				IF (ISNULL(@sWLAgentTypeStartIndex,0) <> 0) AND ISNULL(@sWLAgentTypeEndIndex,0) <> 0 BEGIN
					SELECT @sOrgCustWLAgentType = SUBSTRING(@cPostData, @sWLAgentTypeStartIndex, @sWLAgentTypeEndIndex-@sWLAgentTypeStartIndex)

					SET @sNewCustWLAgentType = N'本場身份：' + @sAgentType + (CASE WHEN @sOrgCustWLAgentType LIKE N'%(股東)%' THEN N'(股東)' ELSE '' END) +'
'
					SET @cPostData = replace(@cPostData,@sOrgCustWLAgentType,@sNewCustWLAgentType)
				END

				SELECT @sWLCustNameStartIndex = CHARINDEX(N'客人名稱', @cPostData)
				SELECT @sWLCustNameEndIndex = CHARINDEX(N'客戶分類', @cPostData)
				
				IF (ISNULL(@sWLCustNameStartIndex,0) <> 0) AND ISNULL(@sWLCustNameEndIndex,0) <> 0 BEGIN
					SELECT @sOrgCustWLCustName = SUBSTRING(@cPostData, @sWLCustNameStartIndex, @sWLCustNameEndIndex-@sWLCustNameStartIndex)
				
					SET @sNewCustWLCustName = N'客人名稱：' + @sCustName +'
'
					SET @cPostData = replace(@cPostData,@sOrgCustWLCustName,@sNewCustWLCustName)
				END
			END 
			ELSE IF @sSMSType = 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2' BEGIN
				SELECT @sWLCustNameStartIndex = CHARINDEX(N'客人名稱', @cPostData)
				SELECT @sWLCustNameEndIndex = CHARINDEX(N'需求', @cPostData)
				IF (ISNULL(@sWLCustNameStartIndex,0) <> 0) AND ISNULL(@sWLCustNameEndIndex,0) <> 0 BEGIN
					SELECT @sOrgCustWLCustName = SUBSTRING(@cPostData, @sWLCustNameStartIndex, @sWLCustNameEndIndex-@sWLCustNameStartIndex)

					SET @sNewCustWLCustName = N'客人名稱：' + @sCustName +'
'
					SET @cPostData = replace(@cPostData,@sOrgCustWLCustName,@sNewCustWLCustName)
				END
			END

			IF @pIsExpired = 'Y' BEGIN
				
				SET @cPostData += '&bubble_color=#FFE9E9&text_color=#D55C5C&ts_color=#D55C5C'

			END

		  	EXEC [spa].[WriteApiLog]
				@pCompNo = @cCompNo,
				@pApiName = @cApiName,
				@pQueryStr = @cQueryStr,
				@pPostData = @cPostData,
				@pTranType = @cTranType,
				@pSrc = @cSrc,
				@pResponse = @cResponse,
				@pFailCnt = @cFailCnt,
				@pReferRID = @cReferRID,
				@pStatus = @cStatus,
				@pActionDt = @cActionDt,
				@pType = @cType,
				@pRtnCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;
			
			WAITFOR DELAY '00:00:03';

			IF @pErrCode = 0 BEGIN
				UPDATE esl SET esl.wStatus = CASE WHEN @pIsExpired = 'Y' THEN 'E' ELSE 'C' END, esl.wUpdDt = @sNow
				FROM dbo.eSMSHoldLog esl
				WHERE esl.RowID = @cSMSHoldLogRowID
			END
		  
		  	fetch next from cuApiLog into 
					@cSMSHoldLogRowID,
					@cCompNo,
		  			@cApiName,
					@cQueryStr,
					@cPostData,
					@cTranType,
					@cSrc,
					@cResponse,
					@cFailCnt,
					@cReferRID,
					@cStatus,
					@cActionDt,
					@cType
		  END

		  CLOSE cuApiLog

		  DEALLOCATE cuApiLog


	
	END
GO
