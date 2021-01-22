SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [apiSet].[OP_SetCustomer]
(
/*
		版面:	運營管理Dtl
		Remark:
*/

	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnTable		CHAR(1),		-- Y | N
	@pRtnRowID		BIGINT  OUTPUT,
	@pErrCode		INT OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sThisTableName			VARCHAR(50) = 'mCustomer', -- For RowID
		@sBeginTranCount		INT = 0,
		@sRecCount				INT = 0,
		@sRuningIndex			INT = 1,
		@sRowID					BIGINT = 0,
		@sDocHandle				INT,

		@dXmlRowId BIGINT,
		@dAgentLineGrp AS varchar(10),
		@dAgentCodeIn AS varchar(14);


	DECLARE @sReturnRowID TABLE (
		RowID		BIGINT
	)
	--select * from @sReturnRowID return;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML


	--  mCustomer
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		*
	INTO
		#sDataSet_SetCustomer
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCustCName nvarchar(30),
					wCustEName nvarchar(40),wNickName nvarchar(40),wFeatureRemark nvarchar(200),wLikeRemark nvarchar(200),wAddress nvarchar(200),
					wOccupation nvarchar(50),wPost nvarchar(50),wSex char(1),wBirthDate date,wBirthNationality nvarchar(30),
					wIDType varchar(10),wIDNationality nvarchar(30),wStatus char(1),wType varchar(10),wUpdBy bigint,
					wUpdDt datetime2(7),wIDNo varchar(30),wEliteCodeIn varchar(14),wGroup varchar(10),wImportRid bigint,
					wIsTelbet char(1),wTelbCustomerID varchar(30),wTelbPw varchar(64),wTelbSMS varchar(200),wTelbCreditType varchar(10),
					wTelbCredit numeric(18, 4),wTelbExpireDate date,wTelbCurrCode varchar(3),wTelbWrittenLang varchar(10),
					wIsSetCustomerID varchar(1), wIsSetPassword varchar(1),wWebPassword varchar(64), wTelbCustomerNumID varchar(30), 
					wTelbShadowLoginID varchar(30), wTelbShadowLoginPw varchar(30), wTelbNotifyAgent varchar(10), wTelbBPlayRatio numeric(18, 4), wIsSysTelbPw char(1), 
					wGameOpUserId varchar(30),wRemark nvarchar(200), wIsTelbPremiumAcc CHAR(1), wUpLvlCustomerRid BIGINT, wTelbAcctVer INT
	)

	--  SetUsrSMSGroupSet
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		*
	INTO
		#sDataSet_SetUsrSMSGroupSet_Tmp
	FROM OPENXML (@sDocHandle, 'DataSet/DataSet/UsrSMSGroupSetRecord', 1)
	WITH (
		RowID BIGINT, wSMSGrp VARCHAR(50), wAgentCodeIn VARCHAR(14), wCustomerRid BIGINT, wOutputType VARCHAR(10), wStatus CHAR(1), RecordState VARCHAR(1)
	)


	--  Set_SetUsrSMSTel
	SELECT
		wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
		*
	INTO
		#sDataSet_SetUsrSMSTel_Tmp
	FROM OPENXML (@sDocHandle, 'DataSet/DataSet/UsrSMSTelRecord', 1)
	WITH (
		RowID BIGINT, wAgentCodeIn VARCHAR(14), wCustomerRid VARCHAR(14), wType VARCHAR(10), wUserLineGrp NVARCHAR(10), wDialCode VARCHAR(5), wTel VARCHAR(20), wSMSGrp VARCHAR(50), RecordState VARCHAR(1)
	)


	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		SELECT @sRowID = RowID FROM #sDataSet_SetCustomer;
		UPDATE #sDataSet_SetUsrSMSTel_Tmp SET wCustomerRid = @sRowID
		UPDATE #sDataSet_SetUsrSMSGroupSet_Tmp SET wCustomerRid = @sRowID

		--when isSyncFromQLine,@pNonceToken = 'QLine'	
		--QSyncUpdateMCustomer,QSyncInsertMCustomer
		--WebApi:Process_ApiCustomerFromQLine
		IF @pActionType IN('I','U','D') AND ISNULL(@pNonceToken,'') <> 'QLine' BEGIN
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer
			SET @sRuningIndex=1;
			DECLARE @vXML XML;
			DECLARE @dSyncUrl	AS nvarchar(3000);
			WHILE @sRuningIndex <= @sRecCount BEGIN
				SET @dSyncUrl = NULL;
				SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSet_SetCustomer WHERE wRowNum=@sRuningIndex;
				SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
				IF ISNULL(@dAgentLineGrp, '') = '' 
				BEGIN
					SET @dAgentLineGrp = '';
				END
				--EXEC spa.SynRecToOthLineGrp
				----(
				--	@pCompMainNo	 = @pMainCompNo,
				--	@pTableName		 = 'mCustomer',
				--	@pRowId			 = @dXmlRowId,
				--	@pActionType	 = @pActionType, -- I/U/D
				--	@pAgentLineGrp	 = @dAgentLineGrp,
				--	@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
				--	@pIsPostNow		 = 0,
				--	@pErrCode		 = @pErrCode OUTPUT,
				--	@pErrMsg		 = @pErrMsg OUTPUT
				----)
				SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
				IF @dSyncUrl IS NOT NULL
				BEGIN
					SELECT @vXML=
						(SELECT @pMainCompNo		AS pCompMainNo,
								'mCustomer'		AS pTableName,
								@dXmlRowId		AS pRowId,
								@pActionType	AS pActionType,
								@dAgentLineGrp  AS pAgentLineGrp,
								'DEFAULT'		AS pSyncType,
								0				AS pIsPostNow
						FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

				END
				SET @sRuningIndex = @sRuningIndex + 1;
			END
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END


		IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSTel_Tmp) > 0 
		BEGIN
			DECLARE @pUsrSMSTel XML = (SELECT * FROM #sDataSet_SetUsrSMSTel_Tmp FOR XML RAW('Record'), ROOT('DataSet') );

			-- Update eUsrSMSTel             
			EXEC spa.SetUsrSMSTel @pUsrSMSTel,@pMainCompNo,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT,'N' 

		END      

		IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSGroupSet_Tmp) > 0 
		BEGIN
			DECLARE @pUsrSMSGroupSet XML = (SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp FOR XML RAW('Record'), ROOT('DataSet') );
													
			-- Update eUsrSMSGroupSet             
			EXEC spa.SetUsrSMSGroupSet @pUsrSMSGroupSet,@pMainCompNo,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT,'N' 
		END   
		----------------------------------------------------------------------------------------------------------------------------
		-- Return RowID affected
		IF @pRtnTable = 'Y' BEGIN
			SELECT	@pRtnRowID = RowID
			FROM  #sDataSet_SetCustomer

			SELECT RowID = RowID FROM #sDataSet_SetCustomer
		END
		ELSE
		BEGIN
			SELECT @pRtnRowID = RowID FROM #sDataSet_SetCustomer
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

		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle


	IF object_id('tempdb..#sDataSet_SetCustomer') IS NOT NULL
		DROP TABLE #sDataSet_SetCustomer
	IF object_id('tempdb..#sDataSet_SetUsrSMSTel_Tmp') IS NOT NULL
		DROP TABLE #sDataSet_SetUsrSMSTel_Tmp
	IF object_id('tempdb..#sDataSet_SetUsrSMSGroupSet_Tmp') IS NOT NULL
		DROP TABLE #sDataSet_SetUsrSMSGroupSet_Tmp

										
END

GO
