SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[FinApp_SetSMSIVRInputRemind]
(
	@pAgentCodeIn	  VARCHAR(14)='',
    @pRequestID	      BIGINT,
    @pErrCode         INT = 0 OUTPUT ,
    @pErrMsg          NVARCHAR(200) OUTPUT
)
AS
BEGIN
        DECLARE        
			@sNow		DATETIME2 = dbo.fnUTC8Now(),
            @sSMSXML    XML,
			@sHashKey   VARCHAR(50)

			SELECT @sSMSXML= (SELECT RowID = 0,
										CompNo = 97,
										SMSType = 'SFV2_IVR_INPUT',
										ReferRID = 0,
										UUID = '',
										JsonRequest = CONCAT(N'{"pSMSType":"SFV2_IVR_INPUT","pRequestId":"', @pRequestID, '","pAgentCodeIn":"', @pAgentCodeIn, '","pOTPHashKey":"', ISNULL(@sHashKey, ''), '"}'),
										JsonContent = '',
										RecStatus= 'O',
										CrtDT = @sNow,
										CrtBy = 1000000000,
										UpdBy = 1000000000,
										UpdDt = @sNow,
										Response = '',
										Priority = 1, --因為有時間限制，所以優先發
										ActionDT = @sNow
						FOR XML RAW('Record'), ROOT('DataSet'))

			--SELECT @vXML 
			EXEC [spa].[SetSMSQueProcs] @sSMSXML,'I',0,0,'N','', @pErrCode OUTPUT, @pErrMsg OUTPUT

			IF @pErrCode <> 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
END

GO
