SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spa].[SetRollTranSMSStatus] 
	@pRollTranRid BIGINT,
	@pRtnCode INT = 0 OUTPUT,
	@pErrMessage NVARCHAR(MAX) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sCntRollTran INT = 0

	SELECT @sCntRollTran = COUNT(1) 
	FROM RollsMary.dbo.eRollTran ert
	WHERE ert.RowID = @pRollTranRid

	IF (SELECT ert.wStatus_SMS FROM RollsMary.dbo.eRollTran ert	WHERE ert.RowID = @pRollTranRid) = 'C'
	BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = '已發送SMS';
	END 
	ELSE
	IF (@sCntRollTran = 1)
	BEGIN 
		UPDATE ert
		SET ert.wStatus_SMS = 'C'
		FROM RollsMary.dbo.eRollTran ert
		WHERE ert.RowID = @pRollTranRid

		DECLARE @sTripXMLStr NVARCHAR(MAX), @sCompNo INT, @sRollTranNo VARCHAR(14)

		SELECT @sCompNo = ert.wCompNo, @sRollTranNo = ert.wTranNo FROM RollsMary.dbo.eRollTran ert
		WHERE ert.RowID = @pRollTranRid

		SELECT @sTripXMLStr =
		(SELECT rt.wAgentCodeIn,'MARY' AS wFromType,rt.wInDateTime AS wStartDateTime,rt.wOutDateTime AS wEndDateTime, rt.wCompNo AS wCompNo,'' AS wExtSMSType,
			'PlaceInfoEnd' AS wExtInfoType, rt.wUpdBy AS wUpdBy, rt.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction
		FROM RollsMary.dbo.eRollTran rt
		WHERE rt.wTranNo = @sRollTranNo 
		FOR XML RAW('Record'),ROOT('DataSet'));

		EXEC RollsMary.[spa].[SetProcessTripActionFlow] @sTripXMLStr, @sCompNo, 0,'','N','','','',@pRtnCode OUTPUT,@pErrMessage OUTPUT
		IF ISNULL(@pErrMessage,'') <> ''
		BEGIN
			RAISERROR(@pErrMessage, 11, 1);
		END
	END
	ELSE
	BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = '沒有找到轉碼卡';
	END
END



GO
