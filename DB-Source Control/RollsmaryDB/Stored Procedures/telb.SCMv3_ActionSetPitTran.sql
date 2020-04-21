SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_ActionSetPitTran] (
/*
	版面：好E投生成場面記錄，
	有轉碼數，生成了轉碼卡後，就可以生成前一天的客人記錄出來，即場面記錄出來
	從[telb].[SCMv3_ActionSetTelebetRolling]的SP Call
	Insert 入CustWinLossTran 或 PitTran（IS_ENABLE_SCMV3_CUSTWINLOSSTRAN='Y' / IS_ENABLE_SCMV3_PITTRAN='Y'）

	2019-04-01 CompNo & CageCodeIn, Date 生成場面記錄的數據，改爲用外面傳過來的，不能用TelebetTran裏面的
	2019-05-01 生成的場面記錄離場(PitTran.RecStatus='T'), 用當日更期的Start, End DateTime
*/
	@pMainCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pAdmissionID BIGINT,
	@pRollTranRID BIGINT,
	@pPitDate DATE,
	@pNonceToken VARCHAR(64),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT

	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [telb].[SCMv3_ActionSetPitTran] @pMainCompNo = 10,             -- int
	                                            @pAdmissionID = 3146,            -- bigint
	                                            @pPitDate = '2018-11-09',     -- date
	                                            @pNonceToken = '',            -- varchar(64)
	                                            @pErrCode = @pErrCode OUTPUT, -- int
	                                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
	SELECT @pErrCode, @pErrMsg
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sUpdBy  BIGINT = 0,
			@sRowID BIGINT,--2019-04-01好E投（@sTelbTranVer=2）一個場同一天只會生成一條PitTran，所以寫入時要Check
			@sCompNo INT,
			@sIDNo VARCHAR(30),
			@sIsCertification CHAR(1),
			@sIDType VARCHAR(30),
			@sCageCodeIn VARCHAR(14),
			@sPeriodCodeIn VARCHAR(20),
			@sDate DATE,
			@sCheckInDT DATETIME2 = dbo.fnUTC8Now(),
			@sCheckOutDT DATETIME2 = dbo.fnUTC8Now(),
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sShift CHAR(1),
			@sCustWinLossRowID BIGINT = 0,
			@sCustomerRID BIGINT,
			@sLikeRemark NVARCHAR(200),
			@sCustWinLossRemarkXMLStr XML,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sAgentCodeIn VARCHAR(14),
			@sAgentCName NVARCHAR(50),
			@sCustNickName NVARCHAR(30) = '',
			@sCurrCode VARCHAR(3),
			@sFxRate NUMERIC(12,6),
			@sRefNoOperate VARCHAR(200),
			@sCustName NVARCHAR(30) = '',
			@sAmount NUMERIC(18,4) = 0,
			@sRolling NUMERIC(18,4) = 0,
			@sWinLoss NUMERIC(18,4) = 0, 
			@sIsUsedMarker VARCHAR(1) = 'N'





	--OP#24352 加上場面記錄 Call SetPit
	DECLARE @sIsEnableSCMV3PitTran VARCHAR(1) = 'N', --SCMV3是否Call新的場面記錄PitTran
			@sIsEnableSCMV3CustWinLossTran VARCHAR(1) = 'Y',  --SCMV3是否Call舊的場面記錄eCustWinLossTran
			@sPitTranRid  BIGINT,
			@sXMLStr XML,
			@sXMLCustStr XML, --Cust
			@sXMLCapitalStr XML,--加彩
			@sXMLCustomerStr XML,--客人Customer
			@sXMLPreferenceStr XML,--Preference
			@sXMLAgentStr	XML; -- Agent

	--OP#24352 ChipCode 改爲跟公司從SUNERP.dbo.TelebetCompSet取
	--  TelebetTran.TelbTranVer  1: TelbetChipCode , 2: EasyBetChipCode
	DECLARE @sChipCode VARCHAR(10),
			@sTelbTranVer INT;

	--如果TelebetGameHis沒記錄，是不需要生成場面記錄的
	IF NOT EXISTS(SELECT 1
				 FROM SUNERP.dbo.TelebetGameHist tgh
				 WHERE tgh.AdmissionID = @pAdmissionID AND
					   tgh.PitDate = @pPitDate AND
					   tgh.CompNo = @pMainCompNo AND
					   tgh.CageCodeIn = @pCageCodeIn AND
					   tgh.TranTypeCd = 'BH')
	BEGIN
		RETURN;
	END

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	
		
							                
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		SELECT @sIsEnableSCMV3PitTran = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_PITTRAN';
		SELECT @sIsEnableSCMV3CustWinLossTran = wValue  FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SCMV3_CUSTWINLOSSTRAN';

		--2019-04-01 CompNo & CageCodeIn, Date跟傳進來的，生成場面記錄的數據，改爲用外面傳過來的，不能用TelebetTran裏面的
		 --2019-05-01 生成的場面記錄離場(PitTran.RecStatus='T'), 用當日更期的Start, End DateTime
		 SELECT @sCheckInDT = ps.StartDT,
				@sCheckOutDT = ps.EndDT
			FROM SUNERP.dbo.PitShift ps WITH(NOLOCK)
			WHERE ps.CageCodeIn = @pCageCodeIn AND ps.PitDate = @pPitDate

		SET @sCompNo =  @pMainCompNo;
		SET @sCageCodeIn = @pCageCodeIn;
		SET @sDate = @pPitDate;

		SELECT --@sCompNo = tt.CompNo,
			--@sCageCodeIn = tt.CageCodeIn,
			@sAgentCodeIn = tt.AgentCodeIn,
			@sCurrCode = tt.CurrCode, 
			--@sShowType = IIF(tt.Ratio = 0, 'E', 'BE'),
			@sCustomerRID = tt.CustomerRID,
			@sTelbTranVer = tt.TelbTranVer
			--@sCheckInDT = tt.CrtTimestamp, --2019-05-01修改, 用當日更期的Start, End DateTime
			---@sCheckOutDT = tt.CheckOutDT
		FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
		WHERE tt.AdmissionID = @pAdmissionID

		SELECT @sRolling = ISNULL(SUM(ttds.Rolling),0),
			    @sWinLoss = ISNULL(SUM(ttds.WinLoss),0)
			FROM SUNERP.dbo.TelebetTranDailySnapshot ttds 
			WHERE ttds.AdmissionID = @pAdmissionID AND ttds.CompNo = @sCompNo AND ttds.CageCodeIn = @sCageCodeIn AND ttds.PitDate = @pPitDate;

		--取ChipCode
		SELECT @sChipCode = (CASE WHEN @sTelbTranVer = 1 THEN TelebetChipCode ELSE EasyBetChipCode END) 
				FROM SUNERP.dbo.TelebetCompSet WHERE CompNo = @sCompNo --AND CageCodeIn = @sCageCodeIn;

		IF EXISTS (SELECT 1
				   FROM SUNERP.dbo.TelebetTranDtlFundInRef ttdfir WITH(NOLOCK)
				   WHERE ttdfir.AdmissionID= @pAdmissionID AND
						 ttdfir.ActionType = 'MARKER')
		BEGIN
			SET @sIsUsedMarker = 'Y'
		END

		SELECT @sRefNoOperate = ttpti.RefNo
		FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK)
		WHERE ttpti.AdmissionID = @pAdmissionID AND
				ttpti.PlayType = 'OPERATE' AND
				ISNULL(ttpti.RefNo,'') <> '' 


	     --2019-04-01直接用外面傳過來的

		--SELECT @sDate = ecs.wDate, @sShift = ecs.wShift
		--FROM RollsMary.dbo.eCompShift ecs WITH(NOLOCK)
		--WHERE ecs.wCompNo = @sCompNo AND
		--	  ecs.wCageCodeIn = @sCageCodeIn AND
		--	  ecs.wComplete = 0

		SELECT @sYear = msp.wYear, @sMonth = msp.wMonth, @sPeriodCodeIn = msp.wPeriodCodeIn
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = @sCompNo AND
				msp.wCageCodeIn = @sCageCodeIn AND
				(@sDate BETWEEN msp.wStartDate AND msp.wEndDate)

		SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYear+@sMonth, '', '')), 0)

		SELECT @sCustName = mc.wCustCName,  @sLikeRemark = mc.wLikeRemark,
				@sCustNickName = ISNULL(mc.wNickName,''),
			   @sIDNo = mc.wIDNo, @sIsCertification = mc.wIsCertification, @sIDType = mc.wIDType
		FROM RollsMary.dbo.mCustomer mc WITH(NOLOCK)
		WHERE mc.RowID = @sCustomerRID 

		SELECT @sAgentCName = ma.wCName
		FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
		WHERE ma.wAgentCodeIn = @sAgentCodeIn

		--2019-03-17 OP#24352 加上場面記錄 Call SetPit
		IF @sIsEnableSCMV3PitTran = 'Y'
		BEGIN	
			PRINT('set pit')
			SET @sRowID = 0;
			--好E投才需要Check
			IF @sTelbTranVer = 2
			BEGIN
				SELECT @sRowID  = pt.RowID
					FROM SUNERP.dbo.PitTran pt WHERE pt.CompNo = @sCompNo AND pt.CageCodeIn = @sCageCodeIn AND pt.PitDate = @sDate AND pt.AdmissionID = @pAdmissionID;
			END

			IF ISNULL(@sRowID, 0) = 0 
			BEGIN
				SET @sXMLStr = (
					SELECT 0 AS RowID,  -- bigint
							@sCompNo AS CompNo, -- int =eCustWinLossTran.wCompNo
							@sCageCodeIn AS CageCodeIn, -- varchar =eCustWinLossTran.wCageCodeIn
							@sDate AS PitDate,--要改爲從PitShift取  =eCustWinLossTran.wDate
							@sCheckInDT AS CheckInDT, -- =eCustWinLossTran.wStartTime
							@sCheckOutDT AS CheckOutDT, -- = eCustWinLossTran.wEndTime
							@sAgentCodeIn AS AgentCodeIn, -- =eCustWinLossTran.wAgentCodeIn 
							'NONE' AS PitAuthType,-- 2019-03-11 OP#24352 不需要操作人，操作人全部空白就可以了
							'AGENT' AS AgentType, 
							'' AS MDAgentType, -- =eCustWinLossTran.wMDAgentType
							CAST(@pRollTranRID AS VARCHAR(14)) AS RollTranNo,
							@sAgentCName AS AgentStaffName,  -- =eCustWinLossTran.wAgentStaffName
							@sCurrCode AS CurrCode, -- eCustWinLossTran.wCurrCode
							@sChipCode AS ChipCode, --ChipCode從TelebetCompSet取
							'TEL_RM' AS PlayType, -- =eCustWinLossTran.wPlayType
							@sFxRate AS FxRate,-- =eCustWinLossTran.wFxRate
							IIF(ISNULL(@sRefNoOperate,'') <> '','OP','') AS OperateType, -- =eCustWinLossTran.wOperateType
							'' AS RouteUsrID, --=eCustWinLossTran.wRouteUsrID
							'' AS Remark, -- =eCustWinLossTran.wRemark
							'' AS SMSRemark,-- =eCustWinLossTran.wSMSRemark
							@pAdmissionID AS AdmissionID,
							'' AS MacAddress,
							--2019-05-01 生成的場面記錄離場(PitTran.RecStatus='T')
							'T' AS RecStatus, --P/A/T 不是直接等，兩者值不同eCustWinLossTran.wStatus O/C
							'SCM' AS InputType,
							0 AS TableRID,-- =eCustWinLossTran.wTableCodeIn, 
							'' AS SeatType, -- =eCustWinLossTran.wSeatType
							'N' AS OccupiedTable,-- =eCustWinLossTran.wOccupiedTable
							0 AS SeatID, -- eCustWinLossDtl.wSeatID
							'N' AS IsTableUp,--eCustWinLossTran.wIsGambleTableUp
							0 AS TableUpAmt,--eCustWinLossTran.wGambleTableUpAmt
							0 AS FollowBy, --PitTran 不需要操作人，操作人全部空白就可以了
							0 AS TableAmt,
							0 AS TmpTableAmt,
							'N' AS IsSendSMS,
							@sRolling AS Rolling,--eCustWinLossTran.wRollingAmt，
							@sWinLoss AS WinLoss, --eCustWinLossTran.wWinLoss
							@sUpdBy AS UpdBy,
							@sNow AS UpdDT
					FOR XML RAW('Record'),
						ROOT('DataSet')
					);

				SELECT @sXMLCustStr = (
					SELECT  0 AS RowID,
							0 AS PitTranRID,
							'TELBCUST' AS CustType,
							@sCustomerRID AS ReferRID,--
							ISNULL(@sCustName,'') AS CustName, 
							ISNULL(@sCustNickName,'') AS NickName,
							@sUpdBy AS UpdBy,
							@sNow AS UpdDT, 
							'I' AS RecordState
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);
				---好E投場面記錄不需要本金備註和離枱備註
				SELECT sXMLCapitalStr = N'<DataSet></DataSet>';
				/*
				SELECT @sXMLCapitalStr = (
					SELECT  0 AS RowID, 
							0 AS PitTranRID,	
							1 AS SeqNo,
							@sDate AS PitDate,	--=eCustWinLossRemark.wDate "pitDate":"2018-11-27",
							'CAPITAL' AS RecType, -- =eCustWinLossRemark.wRemarkType, CAPITAL 本金 / LEAVE 離場 
							'' AS 	LeaveAction,-- =eCustWinLossRemark.wAction
							@sAmount AS Amt,	-- =eCustWinLossRemark.wAmt
							IIF(@sIsUsedMarker = 'Y','M','C')  AS AmtType,	--"amtType":"C", =eCustWinLossRemark.wAmtType
							'Y' AS IsAddCapital,	-- =eCustWinLossRemark.wIsAddCapital
							'A' AS RecStatus,	
							'' AS UUID,	--"UUID":"",
							@sUpdBy AS UpdBy,	
							@sNow  AS UpdDT,	
							'' AS VoidUUID,
							'' AS VoidBy,	-- 0/NULL  ?"VoidBy":0,
							@sNow AS VoidDT,--2019-03-12 正常VoidDT是傳NULL的，但GO Lang不能傳NULL，所以傳值	
							'I' AS RecordState
					FOR XML RAW('Record'),
					ROOT('DataSet')
				);
				*/
				--Customer不用Param in
				SELECT @sXMLCustomerStr = N'<DataSet></DataSet>';

				--客人喜好不用Param in
				SELECT @sXMLPreferenceStr = N'<DataSet></DataSet>';

				--Agnet 不用Param In
				SELECT @sXMLAgentStr = N'<DataSet></DataSet>';

							
				EXEC SUNERP.spa.SetPit @pXML = @sXMLStr,                 -- xml
								@pXMLCust = @sXMLCustStr,             -- xml
								@pXMLCapital = @sXMLCapitalStr,          -- xml
								@pXMLCustomer = @sXMLCustomerStr,         -- xml
								@pXMLPreference = @sXMLPreferenceStr,       -- xml
								@pXMLAgent = @sXMLAgentStr,            -- xml
								@pMainCompNo = @pMainCompNo,             -- int
								@pTestMode = 0,               -- int
								@pErrCode = @pErrCode OUTPUT, -- int
								@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			END --End ISNULL(@sRowID, 0) = 0  Check重複
				
		END --End  @sIsEnableSCMV3PitTran = 'Y'

		--Call舊的場面記錄eCustWinLossTran
		IF @sIsEnableSCMV3CustWinLossTran = 'Y'
		BEGIN
			EXEC RollsMary.spa.GetRowID @sCompNo,
					'eCustWinLossTran',
					@sCustWinLossRowID OUTPUT;

			SET @sXMLStr = (
				SELECT @sCustWinLossRowID AS RowID, -- bigint
					@sCompNo AS wCompNo, -- int
					@sCageCodeIn AS wCageCodeIn, -- varchar
					CAST(@pRollTranRID AS VARCHAR(14)) AS wRollTranNo, -- varchar
					@sDate AS wDate, -- date
					@sCustName AS wCustName, -- nvarchar
					@sIDNo AS wIDNo, --varchar
					@sIsCertification AS wIsCertification, -- char
					@sIDType AS wIDType, --varchar
					CONCAT(dbo.FormatNumber(@sAmount/10000.0,4,0),IIF(@sIsUsedMarker = 'Y','M','C')) AS wCapitalRemark, -- nvarchar
					N'' AS wLeaveRemark, -- nvarchar
					N'' AS wCustRemark, -- nvarchar
					@pAdmissionID AS wAdmissionID,
					@sLikeRemark AS wLikeRemark, -- nvarchar
					@sCheckInDT AS wStartTime, -- datetime2
					@sCheckOutDT AS wEndTime, -- datetime2
					@sWinLoss AS wWinLoss, -- numeric
					NULL AS wTableCodeIn, -- varchar
					@sCheckInDT AS wRealStartTime, -- datetime2
					@sCheckOutDT AS wRealEndTime, -- datetime2
					'C' AS wStatus, -- char
					'' AS wRemark, -- nvarchar
					@sUpdBy AS wUpdBy, -- bigint
					@sNow AS wUpdDt, -- datetime2
					NULL AS wCapitalAmt, -- numeric
					@sCustomerRID AS wCustomerRid, -- bigint
					@sRolling AS wRollingAmt, -- numeric
					NULL AS wBatchNo, -- varchar
					@sCurrCode AS wCurrCode, -- char
					@sFxRate AS wFxRate, -- numeric
					IIF(ISNULL(@sRefNoOperate,'') <> '','OP','') AS wOperateType, -- varchar
					'TEL_RM' AS wPlayType, -- varchar
					NULL AS wRouteUsrID, -- varchar
					NULL AS wRouteSessionID, -- varchar
					'AGENT' AS wAgentType, -- varchar
					NULL AS wSeatID,
					NULL AS wRelateCustWLTranRID, 
					NULL AS wIsShareGame,
					NULL AS wIsGambleTableUp,
					NULL AS wGambleTableUpAmt,
					NULL AS wPotentialSMS,
					'' AS wSeatType,
					NULL AS wOccupiedTable,
					NULL AS wGunterLogin,
					NULL AS wGunterPassword,
					NULL as wSMSRemark,
					NULL AS wShowSMSRemark,
					@sAgentCName AS wAgentStaffName,
					NULL AS wAgentNickName,
					NULL AS wIpadWinLoss,
					NULL  AS wIpadRemark,
					NULL AS wIpadStatus,
					NULL AS wIpadEndTime,
					NULL AS wIpadCapitalRemark,
					NULL AS wIpadLeaveRemark,
					NULL AS wMDAgentType,
					NULL AS wOpenSMSStatus,
					@sAgentCodeIn AS wAgentCodeIn 
				FOR XML RAW('Record'),
					ROOT('DataSet')
				);

			EXEC [RollsMary].[spa].[SetCustWinLossTran] @sXMLStr,
				'I',
				@pMainCompNo,
				@pNonceToken,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

			IF ISNULL(@pErrMsg,'') <> ''
			BEGIN
				RAISERROR(@pErrMsg, 11, 1);
			END
			
			--好E投場面記錄不需要本金備註和離枱備註
			--SET @sCustWinLossRemarkXMLStr = (
			--	SELECT RowID = 0,
			--			wCustWinLossTranRID = @sCustWinLossRowID,
			--			wRemarkType = 'CAPITAL',
			--			wAction = NULL,
			--			wAmt = @sAmount/10000.0,
			--			wAmtType = IIF(@sIsUsedMarker = 'Y','M','C'),
			--			wSeqNo = 1,
			--			wUpdDt = @sNow,
			--			wDate = @sDate,
			--			wIsAddCapital = 'Y',
			--			wInputType = '',
			--			RecordState = 'I' 
			--	FOR XML RAW('Record'),
			--		ROOT('DataSet')
			--);

			--EXEC [RollsMary].[spa].[SetCustWinLossRemark] @pXML = @sCustWinLossRemarkXMLStr, --這個用SUNERP db的就好，因為[spa].[SetTelebetChangeZone]也是用這個
			--		@pMainCompNo = @pMainCompNo, 
			--		@pNonceToken = @pNonceToken, 
			--		@pErrCode = @pErrCode OUTPUT,
			--		@pErrMsg = @pErrMsg OUTPUT 

			--IF ISNULL(@pErrMsg,'') <> ''
			--BEGIN
			--	RAISERROR(@pErrMsg, 11, 1);
			--END
		END --End  @sIsEnableSCMV3CustWinLossTran = 'Y'


		IF @sBeginTranCount = 0
		AND @@trancount > 0
		BEGIN
			COMMIT
		END

   END TRY
   BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

END
GO
