SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [apiSet].[OP_CheckBeforeSetCustomer]
(
/*
		版面:		營運管理Dtl
		Remark:		OperateDb的[spa].[SetCustomer]的一部分		參考 RollsMary.[spa].[SetCustomer]	
					Task #32100 營運客人可以都儲存到Rollsmary_operate db
*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT  OUTPUT,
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
		@sDocHandle				INT


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	/*for demo*/
	--DECLARE @sRtn AS TABLE
	--(
	--	RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCustCName nvarchar(30),
	--	wCustEName nvarchar(40),wNickName nvarchar(40),wFeatureRemark nvarchar(200),wLikeRemark nvarchar(200),wAddress nvarchar(200),
	--	wOccupation nvarchar(50),wPost nvarchar(50),wSex char(1),wBirthDate date,wBirthNationality nvarchar(30),
	--	wIDType varchar(10),wIDNationality nvarchar(30),wStatus char(1),wType varchar(10),wUpdBy bigint,
	--	wUpdDt datetime2(7),wIDNo varchar(30),wEliteCodeIn varchar(14),wGroup varchar(10),wImportRid bigint,
	--	wIsTelbet char(1),wTelbCustomerID varchar(30),wTelbPw varchar(64),wTelbSMS varchar(200),wTelbCreditType varchar(10),
	--	wTelbCredit numeric(18, 4),wTelbExpireDate date,wTelbCurrCode varchar(3),wTelbWrittenLang varchar(10),
	--	wIsSetCustomerID varchar(1), wIsSetPassword varchar(1),wWebPassword varchar(64), wTelbCustomerNumID varchar(30), 
	--	wTelbShadowLoginID varchar(30), wTelbShadowLoginPw varchar(30), wTelbNotifyAgent varchar(10), wTelbBPlayRatio numeric(18, 4), wIsSysTelbPw char(1), 
	--	wGameOpUserId varchar(30),wRemark nvarchar(200), wIsTelbPremiumAcc CHAR(1), wUpLvlCustomerRid BIGINT, wTelbAcctVer INT
	
	--)
	--SELECT * FROM @sRtn RETURN ;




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


	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'I' BEGIN
			-- Check AgentCodeIn and wCustCName

			IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer WHERE ISNULL(wAgentCodeIn,'') = '' OR ISNULL(wCustCName,'') = '') > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Null Agent or Customer Name, Error in SetCusomter', 16, 1);
			END

			--IF(SELECT COUNT(*) FROM mCustomer cust WITH (INDEX(PI_mCustomer03), NOLOCK)
			--	INNER JOIN #sDataSet_SetCustomer data
			--	ON cust.wAgentCodeIn = data.wAgentCodeIn
			--	AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
			--	AND cust.wStatus = 'A'
			--	-- AND data.wIsTelbet <> 'Y'
			--	AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )) <= 0 
			--BEGIN
				IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer WHERE ISNULL(wIDNo,'') = '') > 0
				BEGIN
					-- Fill Back wIDNo
					IF (SELECT TOP 1 wGroup FROM #sDataSet_SetCustomer) = 'ROVE'
					BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer data 
						INNER JOIN mAgentRove rove
						ON data.wAgentCodeIn = rove.wAgentCodeIn) = 0 
						BEGIN
							SET @pErrCode = 1;
							RAISERROR ('Null Agent in Agent Rove, Error in SetCusomter', 16, 1);
						END
						ELSE
						BEGIN
							UPDATE data SET wIDNo = rove.wIDNo 
							FROM #sDataSet_SetCustomer data
							INNER JOIN mAgentRove rove
							ON data.wAgentCodeIn = rove.wAgentCodeIn
							AND data.wCustCName = rove.wCLastName + rove.wCFirstName
						END
					END
					ELSE
					BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer data 
						INNER JOIN mAgent ag
						ON data.wAgentCodeIn = ag.wAgentCodeIn) = 0 
						BEGIN
							SET @pErrCode = 1;
							RAISERROR ('Null Agent in Agent , Error in SetCusomter', 16, 1);
						END
						ELSE
						BEGIN
							UPDATE data SET wIDNo = ag.wIDNo 
							FROM #sDataSet_SetCustomer data
							INNER JOIN mAgent ag
							ON data.wAgentCodeIn = ag.wAgentCodeIn
						END
					END
				END

				-- Set RowID by Sequence
				--UPDATE #sDataSet_SetCustomer SET RowID = 0;
				--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer;
				--SET @sRuningIndex = 1 ;
				--WHILE @sRuningIndex <= @sRecCount BEGIN
				--	EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				--	UPDATE #sDataSet_SetCustomer SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				--	SET @sRuningIndex = @sRuningIndex + 1;
				--END    		        

			--END				
		END
		   
		   SELECT * FROM #sDataSet_SetCustomer;
		----------------------------------------------------------------------------------------------------------------------------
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
END

GO
