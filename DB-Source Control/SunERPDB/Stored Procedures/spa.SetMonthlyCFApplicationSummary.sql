SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMonthlyCFApplicationSummary]
(
	@pRecDate		DATE = NULL,
	@pMainCompNo INT
)
AS
BEGIN	
	SET NOCOUNT ON;

	DECLARE
		@sCurrDateTime			DATETIME2(7) = dbo.fnUTC8Now(),
		@sRecDate			DATE			= @pRecDate,
		@sStartDT		DATETIME,
		@sEndDT		DATETIME,
		@sJsonSMSQueRequest		NVARCHAR(MAX),
		@sXMLSMSQueProcs		NVARCHAR(MAX)

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID

	IF @sRecDate IS NULL
	BEGIN
		SET @sRecDate = @sCurrDateTime
	END

	
	SET @sStartDT = FORMAT(DATEADD(MONTH, DATEDIFF(MONTH, 0, @sRecDate)-1, 0),'yyyy-MM-dd 00:00:00');
	SET @sEndDT = FORMAT(EOMONTH(DATEADD(month, -1, @sRecDate)),'yyyy-MM-dd 23:59:59');

	--SET @sStartDT = FORMAT(DATEADD(MONTH, DATEDIFF(MONTH, 0, @sRecDate)-1, 0),'yyyy-MM-dd 00:00:00');
	--SET @sEndDT = FORMAT(EOMONTH(DATEADD(month, -1, @sRecDate)),'yyyy-MM-dd 23:59:59');

	-- Prepare call Set SP
	BEGIN
		SET @sJsonSMSQueRequest = (
			SELECT 'CF_APPLICATION_SUMMARY' AS pSMSType,
					0 AS pRowID,
					'1000010180' AS pAgentCodeIn,
					@sStartDT AS pStartDT,
					@sEndDT AS pEndDT
			FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
		)


		SET @sXMLSMSQueProcs = (
			SELECT			0					 AS RowID,
							@pMainCompNo         AS CompNo,
							'CF_APPLICATION_SUMMARY'	 AS SMSType,
							0              AS ReferRID,
							''					 AS UUID,
							@sJsonSMSQueRequest  AS JsonRequest,
							''                   AS JsonContent,
							'O'                  AS RecStatus,
							@sCurrDateTime		 AS CrtDT,
							1000000000			 AS CrtBy,
							@sCurrDateTime		 AS UpdDT,
							1000000000			 AS UpdBy,
							''                   AS Response,
							5                    AS Priority,
							@sCurrDateTime		 AS ActionDT
			FOR XML RAW('Record'), ROOT('DataSet')
		)


		DECLARE @pErrCode		INT = 0,
						@pErrMsg		NVARCHAR(200) = '';

		EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXMLSMSQueProcs,                 -- xml
										@pActionType = 'I',            -- char(1)
										@pMainCompNo = @pMainCompNo,             -- int
										@pTestMode = 0,               -- int
										@pIsReturnRID = 'N',           -- char(1)
										@pNonceToken = '',            -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF (@pErrCode <> 0) BEGIN
			RAISERROR(@pErrMsg, 16, 1);	
		END	
	END


END	
GO
