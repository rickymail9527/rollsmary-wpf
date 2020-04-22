SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SupportTools_ChangeRollTranStatus]
	/*
		DECLARE @pRenRtn INT, 
				@pRenErrMessage NVARCHAR(2000)
		EXEC	spa.SupportTools_ChangeRollTranStatus
				@pRowID='',
				@pAgentCode=N'001組 1',
				@pCompNo  = 10,
				@pDate='20151005',
				@pStatus='',
				@pPreview='Y',
				@pUpdBy = 1000001432,
				@pRtn=@pRenRtn OUTPUT, 
				@pErrMessage = @pRenErrMessage OUTPUT
		SELECT	@pRenRtn as N'@pRtn', 
				@pRenErrMessage as N'@pErrMessage'
	*/
	@pRowID BIGINT,
	@pAgentCode NVARCHAR(20) = '',
	@pCompNo INT = '',
	@pDate DATE = '',
	@pStatus VARCHAR(1),
	@pPreview VARCHAR(1) = 'N',
	@pUpdBy BIGINT,
    @pRtn INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT
AS
BEGIN 
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn VARCHAR(14), @sAgentCode NVARCHAR(14)
	DECLARE @sCompNo INT, @sCompCName NVARCHAR(20), @sCageCodeIn NVARCHAR(20), @sCompRowID BIGINT
	DECLARE @sCurrDateTime DATETIME = SYSDATETIME()
	
	/* Checking */
	----------------------------------------------------------------------------------------------
	
	IF(@pPreview = 'Y') 
	BEGIN
	   IF (@pAgentCode ='') BEGIN
			SET @pRtn = 1
			SET @pErrMessage = '@pAgentCode must be input'
			RAISERROR (@pErrMessage, 11, 1)
		END
	
		IF (SELECT COUNT(*) FROM dbo.mAgent WHERE wType='AGENT' AND (wAgentCode=@pAgentCode OR wAgentCode_Old=@pAgentCode OR wAgentCode_Src=@pAgentCode)) = 0 BEGIN
			SET @pRtn = 2
			SET @pErrMessage = 'Agent Not Found'
			RAISERROR (@pErrMessage, 11, 1)
		END
		
		IF (SELECT COUNT(1)	FROM dbo.mCompany mc WHERE wCompNo=@pCompNo) <> 1 BEGIN
			SET @pRtn = 3
			SET @pErrMessage = 'Company Not Found'
			RAISERROR (@pErrMessage, 11, 1)    
		END           
	END

	IF(@pUpdBy != '') BEGIN
		IF (SELECT COUNT(1) FROM dbo.mUsr mu
		WHERE mu.RowID = @pUpdBy ) <> 1 BEGIN
			SET @pRtn = 4
			SET @pErrMessage = 'No related user found'
			RAISERROR(@pErrMessage, 11, 1)
		END
	END

	/*  Find related user and company info  */
	----------------------------------------------------------------------------------------------
	IF(@pAgentCode != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode=wAgentCode
		FROM dbo.mAgent ma WHERE ma.wType = 'AGENT' AND (ma.wAgentCode_Old = @pAgentCode OR ma.wAgentCode = @pAgentCode) AND ma.wStatus IN ('A', 'I')
	END

	IF(@pCompNo != '') BEGIN
		SELECT @sCompNo=mc2.wCompNo, @sCompCName=mc2.wCName, @sCompRowID=mc2.RowID
		FROM dbo.mCompany mc2 
		WHERE mc2.wCompNo=@pCompNo

		SELECT @sCageCodeIn=mc.wCageCodeIn
		FROM dbo.mCage mc
		WHERE mc.RowID = @sCompRowID
	END
	--SELECT @sCompNo, @sCompCName, @sCageCodeIn
	/*  Get related RollTran row  */
	----------------------------------------------------------------------------------------------	
	IF(@pPreview = 'Y') 
	BEGIN
		SELECT ert.RowID, ma.wAgentCode, mc.wCName, ert.wDate, ert.wInDateTime, ert.wCurrCode, ert.wCardCode, ert.wChipCode, ert.wStatus 
		FROM dbo.eRollTran ert 
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = @sAgentCodeIn
		INNER JOIN dbo.mCage mc ON mc.wCageCodeIn = @sCageCodeIn
		WHERE ert.wAgentCodeIn = @sAgentCodeIn AND ert.wCageCodeIn = @sCageCodeIn AND ert.wDate = @pDate
		ORDER BY ert.RowID
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		BEGIN TRY
			DECLARE @sOldStatus char(1);
			SELECT @sOldStatus = er.wStatus 
			FROM dbo.eRollTran er
			WHERE er.RowID = @pRowID

			UPDATE ert2
			SET ert2.wStatus=@pStatus
			FROM dbo.eRollTran ert2
			WHERE ert2.RowID = @pRowID

			--2019-05-16 Support tools log 經手人
			DECLARE @pErrCode INT = 0 ,@pErrMsg NVARCHAR(200) ;
			DECLARE @sDataXmlNew xml,@sDataXmlOrg xml,@sDate date;
			SELECT @sDate = wDate FROM dbo.eRollTran WHERE RowID = @pRowID
			SELECT @sDataXmlOrg = (SELECT @sOldStatus AS wOldStatus FOR XML RAW('Record'), ROOT('DataSet'))
			IF(@sAgentCodeIn = '' OR @sCompNo = '' OR @sCageCodeIn = '' OR @pAgentCode = '' OR @sCompCName = '' OR @pDate = '' )
			BEGIN
				SELECT @sAgentCodeIn = wAgentCodeIn,@sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn,@sDate = wDate FROM eRollTran WHERE RowID = @pRowID
				SELECT @sCompCName = wCName FROM mCompany WHERE wCompNo = @sCompNo
				SELECT @sAgentCode = wAgentCode FROM mAgent WHERE wAgentCodeIn = @sAgentCodeIn
			END
			SELECT @sDataXmlNew = (SELECT @pRowID AS RowID,@sAgentCodeIn AS wAgentCodeIn,@sCompNo AS wCompNo,@sCageCodeIn AS wCageCodeIn,
										@sAgentCode AS wAgentCode,@sCompCName AS wCName,@sDate AS wDate,@pStatus AS wNewStatus FOR XML RAW('Record'), ROOT('DataSet')) 
			EXEC [spa].[WriteSupportToolsLog] 'CHANGE_ROLLTRAN_STATUS','eRollTran',@pUpdBy,@sDataXmlNew,@sDataXmlOrg,null,null,@pErrCode OUTPUT,@pErrMsg OUTPUT

			SELECT ert.RowID, ert.wAgentCodeIn, ert.wCageCodeIn, ert.wDate, ert.wInDateTime, ert.wStatus 
			FROM dbo.eRollTran ert
			WHERE ert.RowID=@pRowID
			ORDER BY ert.RowID		
			
	 
		END TRY
		BEGIN CATCH
			IF ISNULL(@pRtn, 0) = 0 BEGIN
				SET @pRtn = 3
				SET @pErrMessage = ERROR_MESSAGE()
			END			
			
			SELECT @pRtn, @pErrMessage
		END CATCH
	END
END


GO
