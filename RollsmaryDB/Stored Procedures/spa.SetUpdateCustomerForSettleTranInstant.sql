SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/***
 * 插入表mCustomer
 * 返回新行
 * 参数来自spqGetSettleInstantInfoResult
 */
CREATE PROCEDURE [spa].[SetUpdateCustomerForSettleTranInstant](
	@pCustomerCName		NVARCHAR(30),
	@pAgentCodeIn		VARCHAR(14),
	@pCompNo			INT,
	@pIDNo				VARCHAR(30),
	@pUpdBy				BIGINT,
	@pUpdDt				DATETIME,

	@pNewRow			BIGINT OUTPUT
)
AS 
BEGIN
BEGIN TRY
	DECLARE @_wGroup AS VARCHAR(30) = 'ST';
	DECLARE @sRtnCode INT, @sErrMessage NVARCHAR(MAX) 	
	DECLARE @sCustomerRID BIGINT, @sLoopStart INT = 1, @sXMLStr NVARCHAR(MAX)

	SET @pNewRow = 0;
	SET @pCustomerCName = ISNULL(@pCustomerCName, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	
	SET @sRtnCode = 0;
	SET @sErrMessage = '';

	IF @pCustomerCName = '' OR @pAgentCodeIn = '' BEGIN
		RETURN;
	END

	DECLARE @sBeginTranCount	INT,
			@dIDNo				VARCHAR(30),
			@aCName				NVARCHAR(30),
			@dRowID				BIGINT,		-- 表示表的RowID
			
			@_wCageCodeIn		VARCHAR(14) = '',
			@_wType				VARCHAR(10) = '',
			@_wLikeRemark		VARCHAR(10) = '',
			@_wFeatureRemark	VARCHAR(30)	= ''; 
	SET @sBeginTranCount = @@trancount;

	IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END

	SELECT TOP 1 @dRowID = RowID, @dIDNo = wIDNo FROM mCustomer WHERE wAgentCodeIn = @pAgentCodeIn AND wCustCName = @pCustomerCName AND wStatus = 'A' 
														AND @_wGroup = wGroup ORDER BY wUpdDt DESC;

	IF @dRowID IS NOT NULL BEGIN
		SET @pNewRow = @dRowID;
		IF @dIDNo <> @pIDNo AND @_wGroup <> 'ROVE' BEGIN
			--UPDATE mCustomer SET wIDNo = @pIDNo, wUpdDt = DATEADD(HOUR, 8 ,GETUTCDATE()) WHERE RowID = @dRowID
			SET @sXMLStr = ''
			SELECT @sXMLStr = (	Select RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, wOccupation, 
									wPost, wSex, wBirthDate, wBirthNationality, wIDType, wIDNationality, wStatus, wType, wUpdBy, 
									DATEADD(HOUR, 8 ,GETUTCDATE()) as wUpdDt, 
									@pIDNo as wIDNo, 
									wEliteCodeIn, wGroup, wImportRid, wIsTelbet, 
									wTelbCustomerID, wTelbPw, wTelbSMS, wTelbCreditType, wTelbCredit, wTelbExpireDate, wTelbCurrCode, wTelbWrittenLang, wGameOpUserId, wTelbBPlayRatio, 
									wTelbCustomerNumID, wTelbShadowLoginID, wTelbShadowLoginPw, wCreateDateTime, wTelbNotifyAgent, wIsSysTelbPw
								FROM 
									mCustomer
								WHERE 
									RowID = @dRowID
								FOR XML RAW('Record'), ROOT('DataSet')
								)
			IF (ISNULL(@sXMLStr,'') != '')
			BEGIN
				EXEC [spa].[SetCustomer] @sXMLStr,'U',@pCompNo,'','N',@sCustomerRID OUTPUT, @sRtnCode OUTPUT,@sErrMessage OUTPUT			
			END 
		END
	END
	ELSE BEGIN
		IF ISNULL(@pIDNo, '') = '' BEGIN
			SET @dRowID = NULL;
			SELECT TOP 1 @dRowID = RowID, @dIDNo = wIDNo, @aCName = wCName  FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn;
			IF @dRowID IS NULL BEGIN
				SET @pNewRow = 0;
				RETURN;
			END
			ELSE IF @aCName = @pCustomerCName BEGIN
				SET @pIDNo = @dIDNo;
			END
		END
		--INSERT INTO mCustomer(wCageCodeIn, wCompNo, wAgentCodeIn, wType, wCustCName, wFeatureRemark, wLikeRemark, wIDNo, wStatus, wGroup, wUpdBy, wUpdDt)
		--VALUES(@_wCageCodeIn, @pCompNo, @pAgentCodeIn, @_wType, @pCustomerCName, @_wFeatureRemark, @_wLikeRemark, @pIDNo, 'A', @_wGroup, @pUpdBy, @pUpdDt)
		--SET @pNewRow = @@IDENTITY;		
		SET @_wType='SETTLTRAN'
		SELECT @sXMLStr = (
			SELECT
			0 as RowID
			,@pCompNo AS wCompNo
			,(SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = @pCompNo) AS wCageCodeIn
			,@pAgentCodeIn AS wAgentCodeIn
			,@pCustomerCName AS wCustCName
			--,wCustEName
			--,wNickName
			,@_wFeatureRemark AS wFeatureRemark
			,@_wLikeRemark AS wLikeRemark
			--,wAddress
			--,wOccupation
			--,wPost
			--,wSex
			--,wBirthDate
			--,wBirthNationality
			--,wIDType
			--,wIDNationality
			,'A' AS wStatus
			, @_wType AS wType
			, @pUpdBy AS wUpdBy
			, @pUpdDt AS wUpdDt
			, @pIDNo AS wIDNo
			--,wEliteCodeIn
			, @_wGroup AS wGroup
			--,wImportRid
			,'N' AS wIsTelbet
			--,wTelbCustomerID
			--,wTelbPw
			--,wTelbSMS
			--,wTelbCreditType
			--,wTelbCredit
			--,wTelbExpireDate
			--,wTelbCurrCode
			--,wTelbWrittenLang	
			FOR XML RAW('Record'), ROOT('DataSet')
			)

		IF (ISNULL(@sXMLStr,'') != '')
		BEGIN
			EXEC [spa].[SetCustomer] @sXMLStr,'I',@pCompNo,'','N',@sCustomerRID OUTPUT, @sRtnCode OUTPUT,@sErrMessage OUTPUT
			SET @pNewRow=@sCustomerRID
		END 
	END


	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END
END TRY
BEGIN CATCH
	DECLARE 
	    @sErrorNum INT, 
	    @sCatchErrorMessage NVARCHAR(4000), 
	    @xstate INT,
	    @sProcedureName VARCHAR(100),
	    @sRtnCodeLog INT,
	    @sErrMessageLog NVARCHAR(4000)
	        
	SELECT 
	    @sErrorNum = ERROR_NUMBER(), 
	    @sCatchErrorMessage = ERROR_MESSAGE(), 
	    @xstate = XACT_STATE(), 
	    @sProcedureName = OBJECT_NAME(@@PROCID)
			
			
	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp
	    ROLLBACK;
	END
	        
	-- Write Log
	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, '', @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH
END
GO
