SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[InsertVLineSync]
(
	/*
	--K147037
	EXEC util.InsertVLineSync 'eIOUTran', 2600045363, 'u'
	EXEC util.InsertVLineSync 'eIOUTran', 2600045370, 'i'
	*/
	@pTableName		VARCHAR(30),
	@pReferRid		BIGINT,
	@pAction		CHAR(1)		--i:Insert, u:Update, d:Delete
)
AS
BEGIN
SET NOCOUNT ON;

BEGIN TRY

	DECLARE @sApiName	NVARCHAR(50) = 'SMART_API_',
			@sQueryStr	NVARCHAR(500),
			@sPostData	NVARCHAR(MAX),
			@sAPILogRtnCode	INT, 
			@sAPILogErrMsg	NVARCHAR(2000)


	IF @pTableName = 'eIOUTran'
	BEGIN
		SET @sApiName += CASE WHEN @pAction = 'i' THEN 'vInsIOUTran' WHEN @pAction = 'u' THEN 'vUpdIOUTran' WHEN @pAction = 'd' THEN 'vDelIOUTran' ELSE '' END
		SET @sQueryStr = 'http://192.168.155.43:5152/forward.aspx/loan/'

		SELECT @sPostData = 
		(SELECT	RowID AS loanID,
				wRefNo AS loanSeqNumber,
				wAgentCodeIn AS agentCodeIn,
				wAgentCode AS agentCode,
				wAgentCName AS agentName,
				wBorrower AS borrower,
				wAmountHKD AS loanAmount,
				wPendingAmount AS pendingAmount,
				wCompNo AS hallID,
				wCompCName AS hallName,
				REPLACE(CONVERT(VARCHAR, wCurDateTime, 126), 'T', ' ') AS createdDateTime,
				wCreditDay AS interestFreeDay,
				wIOUType AS loanType,
				wUserName AS handlerName,
				wRemark AS remark,
				--(CASE WHEN @pAction = 'i' THEN 1 WHEN @pAction = 'u' THEN 2 WHEN @pAction = 'd' THEN 3 END) AS operationType,
				(CASE WHEN ISNULL(wVoidRid,'') <> '' THEN 3 WHEN RIGHT(wTranType, 1) = 'O' THEN 1 ELSE 2 END) AS operationType,
				(CASE WHEN RIGHT(wTranType, 1) = 'R' THEN NULL WHEN wDate is NULL THEN 0
								ELSE DATEDIFF(Day, wCurDateTime, wCheckOutDateTime) + 1 END) AS daysPassed,
				wDate AS shiftDate,
				wShift AS shiftNum,
				wVoidRid AS refLoanID
		FROM vwIOUTran
		WHERE RowID = @pReferRid
		FOR XML PATH('loan')
		) 

		
	END
	--ELSE CHIPTRAN, ROLLTRAN.... (TODO)

	--URIEncode
    SET @sPostData = dbo.fn_UrlEncode(@sPostData);
	SET @sPostData = CONCAT('data=', @sPostData, '&httpMethod=POST')

	--BEGIN TRANSACTION

			EXEC [spa].[WriteApiLog]
					@pCompNo = 0,
					@pApiName = @sApiName,
					@pQueryStr = @sQueryStr,
					@pPostData = @sPostData,
					@pTranType = 'O',
					@pSrc = 'DB',
					@pResponse = N'',
					@pFailCnt = 0,
					@pReferRID = @pReferRid,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = 'SYNC',
					@pRtnCode = @sAPILogRtnCode OUTPUT,
					@pErrMsg = @sAPILogErrMsg OUTPUT

	--COMMIT
	SELECT sPostData = @sPostData, sAPILogRtnCode = @sAPILogRtnCode, sAPILogErrMsg = @sAPILogErrMsg
	RETURN 0
END TRY

BEGIN CATCH
	--IF @@trancount <> 0
	--	ROLLBACK TRAN
		SELECT error_message()
	RETURN - 1
END CATCH

END


GO
