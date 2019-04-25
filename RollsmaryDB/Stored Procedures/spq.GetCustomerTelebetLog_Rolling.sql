SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerTelebetLog_Rolling] (
	@pRowID bigint,
	@pCustomerID VARCHAR(25),
	@pOperateType VARCHAR(10),
	@pRollTranID BIGINT,
	@pSessionID BIGINT,
	@pType VARCHAR(20),
	@pRequestStatus VARCHAR(1)
	/*
		EXEC [spq].[GetCustomerTelebetLog] NULL, '', NULL, NULL, NULL, NULL, 'I'
	*/
	)
AS
BEGIN
	SELECT RowID ,
           wDate ,
           wShift ,
           wCurDateTime ,
           wAgentCodeIn ,
           wCustomerID ,
           wSessionID ,
           wRollTranID ,
           wType ,
           wRequestStatus ,
           wRollingStatus ,
           wResponse ,
           wUpdDt ,
           wRolling ,
           wExtNo ,
           wCompNo ,
           wOperateType ,
           wCallBackStatus ,
           wCreditType ,
           wCustomerRid ,
           wTelSMS ,
           wCurrCode ,
           wUpdby ,
           wInProgress ,
           wActivationDt ,
           wReservationRid,
		   wReservedBy
	FROM [dbo].[mCustomerTelebetLog]
	WHERE (
			@pRowID IS NULL
			OR RowID = @pRowID
			)
		AND (
			@pCustomerID IS NULL
			OR wCustomerID = @pCustomerID
			)
		AND (
			@pOperateType IS NULL
			OR wOperateType = @pOperateType
			)
		AND (
			@pRollTranID IS NULL
			OR wRollTranID = @pRollTranID
			)
		AND (
			@pSessionID IS NULL
			OR wSessionID = @pSessionID
			)
		AND (
			@pType IS NULL
			OR wType = @pType
			)
		AND (
			@pRequestStatus IS NULL
			OR wRequestStatus = @pRequestStatus
			)
END
GO
