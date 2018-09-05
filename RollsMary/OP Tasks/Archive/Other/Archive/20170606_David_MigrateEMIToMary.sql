/*
	UAT
*/

DECLARE
	@sBeginTranCount INT		   = 0,
	@sNow			 DATETIME2	   = dbo.fnUTC8Now(),
	@sAgentCodeIn	 VARCHAR(14),
	@sUsrXML		 XML,
	@pErrCode		 INT		   = 0,
	@pErrMsg		 NVARCHAR(200) = N'';

SET @sBeginTranCount = @@trancount;

BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN;
	END;

	/**************Update Existing User****************/
	SET @sUsrXML = (   SELECT
						   mu.RowID,
						   mu.wCompNo,
						   mu.wCageCodeIn,
						   mu.wUsrId,
						   mu.wPass,
						   mu.wRoleCd,
						   mu.wTitle,
						   mu.wCName,
						   mu.wName,
						   wEmail = CASE WHEN ISNULL(mu.wEmail, '') = '' THEN e.email ELSE mu.wEmail END, -- email
						   mu.wLineGrp,
						   mu.wStatus,
						   mu.wLstLogin,
						   mu.wLstFailed,
						   mu.wFailCnt,
						   mu.wCrtBy,
						   mu.wCrtDt,
						   wUpdBy = 1000000000,															  --mu.wUpdBy,
						   wUpdDt = @sNow,																  --.wUpdDt,
						   mu.wTerminationDate,
						   mu.wActionCode,
						   mu.wDept,
						   mu.wSysLang,
						   mu.wACExpiryDate,
						   mu.wPwdExpiryDate,
						   mu.wStaffSMS,
						   mu.wDomain,
						   mu.wUserDefActionCode,
						   mu.wStaffCardActionCode,
						   mu.wCardActCodeCrtDt,
						   mu.wCheckActionMode,
						   mu.wSMSOption,
						   mu.wSMSTel,
						   wPrivateTel = RIGHT(dbo.fnTrim(e.phone), 8),									  -- phone
						   mu.wAutoCheck,
						   mu.wTelExt,
						   wIDNo = e.id_no,																  -- IDNo
						   wSex = e.gender,
						   wBTMCardNo = e.btm_card,														  -- btm
						   wPrivateTelCountryCode = LEFT(dbo.fnTrim(e.phone), 4),						  -- country code
						   mu.wADAccount
					   FROM dbo.mUsr AS mu
					   INNER JOIN test.EMI_emp AS e -- testing table to create
						   ON e.code = mu.wUsrId
					   WHERE e.status = '01'
							 AND mu.wStatus = 'ACTIVE' -- No need to update the deleted user
					   FOR XML RAW('Record'), ROOT('DataSet')
				   );

	--SELECT @sUsrXML;

	EXEC spa.SetUsr @sUsrXML, 'U', 10, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, 0;

	IF @pErrCode <> 0
	BEGIN
		RAISERROR('Update current user fail', 16, 1);
	END;

	/**************Insert New User****************/
	SET @sUsrXML = (   SELECT
						   RowID = 0,
						   wCompNo = 10,
						   wCageCodeIn = '1000000001',
						   wUsrId = e.code,
						   wPass = 'NOPASSWORD',
						   wRoleCd = 'EMI', --ISNULL(mr.wRoleCd, 'EMI'),
						   wTitle = N'',	-- ed.wTitle,
						   wCName = e.name,
						   wName = e.name,
						   wEmail = e.email,
						   wLineGrp = '',
						   wStatus = 'ACTIVE',
						   wLstLogin = NULL,
						   wLstFailed = NULL,
						   wFailCnt = 0,
						   wCrtBy = 1000000000,
						   wCrtDt = @sNow,
						   wUpdBy = 1000000000,
						   wUpdDt = @sNow,
						   wTerminationDate = NULL,
						   wActionCode = NEWID(),
						   wDept = 'CRM',	--md.wCode,
						   wSysLang = NULL,
						   wACExpiryDate = NULL,
						   wPwdExpiryDate = NULL,
						   wStaffSMS = NULL,
						   wDomain = NULL,
						   wUserDefActionCode = NULL,
						   wStaffCardActionCode = NULL,
						   wCardActCodeCrtDt = NULL,
						   wCheckActionMode = NULL,
						   wSMSOption = NULL,
						   wSMSTel = NULL,
						   wPrivateTel = RIGHT(dbo.fnTrim(e.phone), 8),
						   wAutoCheck = 'N',
						   wTelExt = '',
						   wIDNo = e.id_no,
						   wSex = e.gender,
						   wBTMCardNo = e.btm_card,
						   wPrivateTelCountryCode = LEFT(dbo.fnTrim(e.phone), 4),
						   wADAccount = ''
					   FROM test.EMI_emp AS e -- testing table to create
					   LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = e.code
												   AND mu.wStatus = 'ACTIVE'
					   WHERE mu.RowID IS NULL
							 AND e.status = '01'
					   FOR XML RAW('Record'), ROOT('DataSet')
				   );

	--SELECT @sUsrXML;

	EXEC spa.SetUsr @sUsrXML, 'I', 10, '', @pErrCode OUTPUT, @pErrMsg OUTPUT, 0;

	IF @pErrCode <> 0
	BEGIN
		RAISERROR('Insert new user fail', 16, 1);
	END;
	/******************************************************/

	/**************Handle UsrCapitalMapping****************/
	INSERT INTO dbo.mUsrCapitalMapping (   wCapitalTranRefNo,
										   wUsrRid,
										   wIsVoid,
										   wUpdBy,
										   wUpdDt
									   )
	SELECT
		ri.inv_no,
		mu.RowID,
		'N',
		1000000000,
		@sNow
	FROM test.EMI_rollex_inv AS ri -- testing table to create
	INNER JOIN test.EMI_emp AS e ON ri.emp_id = e.id -- testing table to create
									AND e.status = '01'
	INNER JOIN dbo.mUsr AS mu ON mu.wUsrId = e.code
	LEFT JOIN dbo.mUsrCapitalMapping AS mucm ON mucm.wCapitalTranRefNo = ri.inv_no
												AND mucm.wUsrRid = mu.RowID
	WHERE mu.wStatus = 'ACTIVE' -- No need to map the deleted user
		  AND ISNULL(mucm.wCapitalTranRefNo, '') = ''
		  AND ISNULL(mucm.wUsrRid, '') = '';

	SELECT * FROM dbo.mUsrCapitalMapping WHERE wUpdDt = @sNow;
	/*******************************************************/

	/**************Handle UsrChipTran****************/
	DECLARE
		@sRecCount	  INT	 = 0,
		@sRuningIndex INT	 = 1,
		@sRowID		  BIGINT = 0;

	SELECT @sAgentCodeIn = mst.wValue FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'AGENTFORUSR';

	/**************UPADATE existing UsrChipTran (FOR UAT ONLY)****************/
	SELECT
		euct.wCashChip,
		e.interest_balance
	FROM test.EMI_emp AS e -- testing table to create
	LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = e.code
	LEFT JOIN dbo.eUsrChipTran AS euct ON euct.wUsrRid = mu.RowID
	WHERE e.status = '01'
		  AND mu.wStatus <> 'DELETED'
		  AND euct.wTranType = 'CS'
		  AND CAST(euct.RowID AS VARCHAR(MAX)) = euct.wGuid
		  AND euct.wCashChip <> e.interest_balance;

	UPDATE euct
	SET
		euct.wCashChip = e.interest_balance,
		euct.wTotSetAmt_Cash = e.interest_balance,
		euct.wGrpTotAmt_Cash = e.interest_balance,
		euct.wLocGrpTotAmt_Cash = e.interest_balance,
		euct.wSysRemark = 'Starting Balance',
		euct.wUpdDt = @sNow
	FROM test.EMI_emp AS e -- testing table to create
	LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = e.code
	LEFT JOIN dbo.eUsrChipTran AS euct ON euct.wUsrRid = mu.RowID
	WHERE e.status = '01'
		  AND mu.wStatus <> 'DELETED'
		  AND euct.wTranType = 'CS'
		  AND CAST(euct.RowID AS VARCHAR(MAX)) = euct.wGuid
		  AND euct.wCashChip <> e.interest_balance;
	/**************************************************************************/

	SELECT
		wRowNum = ROW_NUMBER() OVER (ORDER BY e.code),
		RowID = CAST(0 AS BIGINT),
		wCompNo = 10,
		wCageCodeIn = '1000000001',
		wDate = CAST(@sNow AS DATE),
		wCurDateTime = @sNow,
		wShift = 1,
		wOrgDate = @sNow,
		wCounter = 1,
		wTranType = 'CS',
		wUsrRid = mu.RowID,
		wAgentCodeIn = @sAgentCodeIn,
		wDepositor = mu.wCName,
		wRefNo = '',
		wCashChip = e.interest_balance,
		wType = 'B',
		wSysRemark = 'Starting Balance',
		wRemark = '',
		wStatus = 'O',
		wTotSetAmt_Cash = e.interest_balance,
		wPeriodCodeIn = '',
		wLinkRefNo = '',
		wGuid = CAST('' AS VARCHAR(30)),
		wUpdBy = 1000000000,
		wUpdDt = @sNow,
		wGrpTotAmt_Cash = e.interest_balance,
		wIsInternal = 'N',
		wAuthBy = 1000000000,
		wCurrCode = 'HKD',
		wFxRate = 1,
		wLocGrpTotAmt_Cash = e.interest_balance,
		wLineGrp = ''
	INTO #sDataSet_SetUsrChipTran
	FROM test.EMI_emp AS e -- testing table to create
	LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = e.code
	LEFT JOIN dbo.eUsrChipTran AS euct ON euct.wUsrRid = mu.RowID
	WHERE e.status = '01'
		  AND e.interest_balance > 0
		  AND euct.RowID IS NULL;

	SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetUsrChipTran;

	WHILE @sRuningIndex <= @sRecCount
	BEGIN
		EXEC spa.GetRowID 10, 'eUsrChipTran', @sRowID OUTPUT;

		UPDATE #sDataSet_SetUsrChipTran SET RowID = @sRowID, wGuid = @sRowID WHERE wRowNum = @sRuningIndex;

		SET @sRuningIndex = @sRuningIndex + 1;
	END;

	SELECT * FROM #sDataSet_SetUsrChipTran AS sdssuct;

	-- MAIN Logic here, example here is inserting dataset to eUsrChipTran
	INSERT INTO [dbo].[eUsrChipTran] (	 [RowID],
										 [wCompNo],
										 [wCageCodeIn],
										 [wDate],
										 [wCurDateTime],
										 [wShift],
										 [wOrgDate],
										 [wCounter],
										 [wTranType],
										 [wUsrRid],
										 [wAgentCodeIn],
										 [wDepositor],
										 [wCashChip],
										 [wType],
										 [wSysRemark],
										 [wRemark],
										 [wStatus],
										 [wTotSetAmt_Cash],
										 [wPeriodCodeIn],
										 [wGuid],
										 [wUpdBy],
										 [wUpdDt],
										 [wGrpTotAmt_Cash],
										 [wAuthBy],
										 [wCurrCode],
										 [wFxRate],
										 [wLocGrpTotAmt_Cash],
										 [wLineGrp]
									 )
	SELECT
		-- Can use dbo.fnGetAllFieldNameInTable('eUsrChipTran','','N','N','N','') to get below string
		RowID,
		wCompNo,
		wCageCodeIn,
		wDate,
		wCurDateTime,
		wShift,
		wOrgDate,
		wCounter,
		wTranType,
		wUsrRid,
		wAgentCodeIn,
		wDepositor,
		wCashChip,
		wType,
		wSysRemark,
		wRemark,
		wStatus,
		wTotSetAmt_Cash,
		wPeriodCodeIn,
		wGuid,
		wUpdBy,
		wUpdDt,
		wGrpTotAmt_Cash,
		wAuthBy,
		wCurrCode,
		wFxRate,
		wLocGrpTotAmt_Cash,
		wLineGrp
	FROM #sDataSet_SetUsrChipTran;
	/**************End Handle UsrChipTran****************/

	ROLLBACK; -- Comment to run real

	IF @sBeginTranCount = 0
	   AND @@trancount > 0
	BEGIN
		COMMIT;
	END;
END TRY
BEGIN CATCH
	DECLARE
		@sErrorNum			INT,
		@sCatchErrorMessage NVARCHAR(4000),
		@xstate				INT,
		@sProcedureName		VARCHAR(100),
		@sRtnCodeLog		INT,
		@sErrMessageLog		NVARCHAR(4000);

	SELECT
		@sErrorNum = ERROR_NUMBER(),
		@sCatchErrorMessage = ERROR_MESSAGE(),
		@xstate = XACT_STATE(),
		@sProcedureName = OBJECT_NAME(@@PROCID);

	IF ISNULL(@pErrCode, 0) = 0
	BEGIN
		SET @pErrCode = 999;
	END;

	SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	PRINT @pErrMsg;

	IF @sBeginTranCount = 0
	   AND (   @xstate = 1
			   OR @xstate = -1
		   )
	BEGIN
		-- transaction created within this sp
		ROLLBACK;
	END;

	PRINT @pErrMsg;
END CATCH;

IF OBJECT_ID('tempdb..#sDataSet_SetUsrChipTran') IS NOT NULL
	DROP TABLE #sDataSet_SetUsrChipTran;