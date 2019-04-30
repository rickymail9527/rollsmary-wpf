SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustWinLossTranForTable] 
(
	/*
	版面： Ipad場面平面圖
	備註 : 拖動左面list的item到平面圖的update
			[spa].[SetCustWinLossTranForTable]  10000000020843, '0','10000000010007',3,'',0,10,null,null
	*/
	@pWinLossRowID	BIGINT,
	@pRollTranID	BIGINT,
	@pTableCodeIn	VARCHAR(14), --新的枱號
	@pSeatId		INT	,  --新的座位號		
	@pSeatType		VARCHAR(5),	 --Task #38389 場面app修改ver3_修改sp(增加移到企位的功能) 20171011
	@pLineGrp		NVARCHAR(10),
	@pUpdBy			BIGINT,
	@pMainCompNo	INT,
	@pErrCode		INT OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN

SET NOCOUNT ON;
	DECLARE  @sBeginTranCount INT = 0;

	SET @sBeginTranCount = @@TRANCOUNT;
	
	DECLARE @sCurrCode		VARCHAR(3), 
			@sWinLossXML	XML ,
			@sCustXML		XML,
			@sRtnRowID		BIGINT,
			@sDate			DATE,
			@sCageCodeIn	VARCHAR(14),
			@sCustomerRowID	BIGINT,
			@sCompNo		INT
	
	DECLARE @sReturnRowID TABLE (RowID BIGINT)

	--SELECT * FROM @sReturnRowID RETURN;
	
	CREATE TABLE #sCust(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCustCName nvarchar(30),
	    wCustEName nvarchar(40),wNickName nvarchar(40),wFeatureRemark nvarchar(200),wLikeRemark nvarchar(200),wAddress nvarchar(200),
	    wOccupation nvarchar(50),wPost nvarchar(50),wSex char(1),wBirthDate date,wBirthNationality nvarchar(30),
	    wIDType varchar(10),wIDNationality nvarchar(30),wStatus char(1),wType varchar(10),wUpdBy bigint,
	    wUpdDt datetime2(7),wIDNo varchar(30),wEliteCodeIn varchar(14),wGroup varchar(10),wImportRid bigint,
	    wIsTelbet char(1),wTelbCustomerID varchar(30),wTelbPw varchar(64),wTelbSMS varchar(200),wTelbCreditType varchar(10),
	    wTelbCredit numeric(18, 4),wTelbExpireDate date,wTelbCurrCode varchar(3),wTelbWrittenLang varchar(10),
		wIsSetCustomerID varchar(1), wIsSetPassword varchar(1),wWebPassword varchar(64), wTelbCustomerNumID varchar(30), 
		wTelbShadowLoginID varchar(30), wTelbShadowLoginPw varchar(30), wCreateDateTime DATETIME2,wTelbNotifyAgent varchar(10), wTelbBPlayRatio numeric(18, 4), wIsSysTelbPw char(1), 
		wGameOpUserId varchar(30),wRemark nvarchar(200), wIsTelbPremiumAcc CHAR(1), wUpLvlCustomerRid BIGINT, wTelbAcctVer INT
	)

	CREATE TABLE #sWinLoss(
		RowID bigint ,
		wCompLocation varchar(50) ,
		wCompLocationGrp varchar(15) ,
		wCompNo int ,
		wCageCodeIn varchar(14) ,
		wRollTranNo varchar(14) ,
		wDate date ,
		wCustName nvarchar(100) ,
		wIDNo varchar(50),
		wIDType varchar(50),
		wIsCertification char(1),
		wCapitalAmt numeric(18,4) ,
		wCapitalRemark nvarchar(1000) ,
		wLeaveRemark nvarchar(400) ,
		wCustRemark nvarchar(100) ,
		wLikeRemark nvarchar(400) ,
		wStartTime datetime2 ,
		wEndTime datetime2 ,
		wWinLoss numeric(18,4) ,
		wWinLossHKD numeric(18,4) ,
		wTableCodeIn varchar(14) ,
		wRealStartTime datetime2 ,
		wCurrCode varchar(3) ,
		wFxRate numeric(12,6) ,
		wOperateType varchar(5) ,
		wPlayType varchar(10) ,
		wRealEndTime datetime2 ,
		wStatus char(1) ,
		wRemark nvarchar(400) ,
		wUpdBy bigint ,
		wUpdDt datetime2 ,
		wAgentCodeIn bigint ,
		wAgentCode nvarchar(40) ,
		wCardCode nvarchar(5) ,
		wLineGrp nvarchar(10) ,
		wViewGrp nvarchar(10) ,
		wAgentCName nvarchar(30) ,
		wAgentEName nvarchar(40) ,
		wAgentNickName NVARCHAR(40),
		wCreateDate datetime2 ,
		wAccountType varchar(10) ,
		wSort1 nvarchar(20) ,
		wSort2 nvarchar(20) ,
		wSort3 nvarchar(20) ,
		wMthInterestAmt int ,
		wShareAmt numeric(18,4) ,
		wStoreCashChip numeric(18,4) ,
		wCustomerRid bigint ,
		wAgentStaffName nvarchar(50) ,
		wUpdByCName nvarchar(30) ,
		wUsrId varchar(15) ,
		wCompCName nvarchar(30) ,
		wRollingAmt numeric(18,4) ,
		wBatchNo varchar(14) ,
		wAgentCode_Display nvarchar(60) ,
		wTableName nvarchar(30) ,
		wRoomCName nvarchar(50) ,
		wEliteCodeIn varchar(14) ,
		wIsOperateTran char(1) ,
		wTranNo varchar(14) ,
		wOperateTranDtlRID bigint ,
		wOpStatusOperate varchar(5) ,
		wOpStatusPlace varchar(5) ,
		wOpAmount numeric(18,4) ,
		wOpRolling numeric(18,4) ,
		wOpWinLoss numeric(18,4) ,
		wRouteUsrID nvarchar(50) ,
		wRouteSessionID nvarchar(50) ,
		wRefNoBPlay varchar(200) ,
		wBPlaySeqNo int ,
		wAgentType varchar(15) ,
		wMDAgentType NVARCHAR(15),
		wChipCode varchar(10) ,
		wSeatID int ,
		wRollTranRollingAmt numeric(18,4) ,
		wRelateCustWLTranRID bigint ,
		wGameCName nvarchar(50) ,
		wGameRid bigint ,
		wIsShareGame char(1) ,
		wIsGambleTableUp char(1) ,
		wGambleTableUpAmt numeric(18,4) ,
		wPotentialSMS char(1) ,
		wSeatType varchar(5) ,
		wOccupiedTable char(1) ,
		wSMSRemark nvarchar(200) ,
		wShowSMSRemark char(1),
		wIpadRemark NVARCHAR(400),
		wIpadWinLoss NUMERIC(18,4),
		wIpadStatus CHAR(1),
		wIpadEndTime DATETIME2,
		wIpadCapitalRemark NVARCHAR(1000),
		wIpadLeaveRemark NVARCHAR(200),	
		wIpadTableAmount numeric(18,4) ,
		wFollower NVARCHAR(30),
		wOpenSMSStatus CHAR(1),
		wLastRowID bigint,
		wLastStatus char(1),
		wLastPotentialSMS CHAR(1),
		wCnt int ,
		wGuid VARCHAR(30)
	)


	BEGIN TRY
	IF @sBeginTranCount = 0 
		BEGIN
			BEGIN TRAN
		END
				
			SET @pSeatType = ISNULL(@pSeatType,'SIT');

			-- Check SeatID  參考[spa].[SetWinLoss_PLACE] 
			IF (ISNULL(@pTableCodeIn, '') != '') 
			BEGIN
				IF (SELECT COUNT(ecwlt.RowID)
					FROM dbo.eCustWinLossTran ecwlt
					INNER JOIN dbo.eCustWinLossDtl ecwld
						ON ecwld.wCustWinLossTranRID = ecwlt.RowID
					WHERE 
						ecwlt.RowID != @pWinLossRowID					
						AND ecwlt.wSeatType = @pSeatType
						AND ecwlt.wTableCodeIn = @pTableCodeIn
						AND ecwld.wSeatID = @pSeatID
						AND ecwlt.wStatus = 'O') > 0
				BEGIN 
					SET @pErrCode = 1
					SET @pErrMsg = N'這位置已有客人, 請重新選擇'
					RAISERROR (@pErrMsg, 11, 1)
				END 
			END


		SELECT @sCurrCode = cwl.wCurrCode 
			FROM dbo.eCustWinLossTran AS cwl
			LEFT JOIN dbo.eCustWinLossDtl AS cwdtl ON cwl.RowID = cwdtl.wCustWinLossTranRID
		WHERE cwl.RowID = @pWinLossRowID
	
		--查找已入場客人
		IF @pWinLossRowID >0 BEGIN

			INSERT INTO #sWinLoss
					( RowID, wCompLocation, wCompLocationGrp, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCustName, wIDNo, wIDType,
						wIsCertification, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark, wLikeRemark, wStartTime, wEndTime,
						wWinLoss, wWinLossHKD, wTableCodeIn, wRealStartTime, wCurrCode, wFxRate, wOperateType, wPlayType,
						wRealEndTime, wStatus, wRemark, wUpdBy, wUpdDt, wAgentCodeIn, wAgentCode, wCardCode, wLineGrp, wViewGrp,
						wAgentCName, wAgentEName, wAgentNickName, wCreateDate, wAccountType, wSort1, wSort2, wSort3, wMthInterestAmt,
						wShareAmt, wStoreCashChip, wCustomerRid, wAgentStaffName, wUpdByCName, wUsrId, wCompCName, wRollingAmt,
						wBatchNo, wAgentCode_Display, wTableName, wRoomCName, wEliteCodeIn, wIsOperateTran, wTranNo,
						wOperateTranDtlRID, wOpStatusOperate, wOpStatusPlace, wOpAmount, wOpRolling, wOpWinLoss, wRouteUsrID,
						wRouteSessionID, wRefNoBPlay, wBPlaySeqNo, wAgentType, wMDAgentType, wChipCode, wSeatID, wRollTranRollingAmt,
						wRelateCustWLTranRID, wGameCName, wGameRid, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS,
						wSeatType, wOccupiedTable, wSMSRemark, wShowSMSRemark, wIpadRemark, wIpadWinLoss, wIpadStatus, wIpadEndTime,
						wIpadCapitalRemark, wIpadLeaveRemark, wIpadTableAmount, wFollower, wOpenSMSStatus, wLastRowID ,wLastStatus,
						wLastPotentialSMS, wCnt )
			EXEC [spq].[GetCustWinLoss_PLACE] 
			@pLineGrp = '', --現時無check linegrp 20171129
			@pRowID = @pWinLossRowID,
			@pCurrCode = @sCurrCode,
			@pPageSize = 1,
			@pPageNum = 1
		
			UPDATE #sWinLoss SET wTableCodeIn = @pTableCodeIn,wSeatID = @pSeatId ,wSeatType = @pSeatType;

			SET @sWinLossXML = (SELECT  * FROM #sWinLoss FOR XML RAW('Record'), ROOT('DataSet'))		;		

			EXEC  [spa].[SetCustWinLossTran]
			@pXML =	@sWinLossXML ,
			@pActionType =	'U' ,
			@pMainCompNo =	@pMainCompNo ,
			@pNonceToken =	NULL ,
			@pErrCode =	@pErrCode OUTPUT,
			@pErrMsg =	@pErrMsg OUTPUT

			IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
			BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
			

		END

		----未入場客人 
		ELSE IF @pRollTranID > 0 BEGIN

			SELECT @sCageCodeIn = wCageCodeIn ,@sCompNo = wCompNo  FROM dbo.mTable WHERE wTableCodeIn = @pTableCodeIn 
			SET @pMainCompNo = ISNULL(@pMainCompNo,@sCompNo);
			SELECT @sDate = wDate FROM dbo.ePlaceShift WHERE wCompNo = @pMainCompNo AND wComplete = 0 AND wCageCodeIn = @sCageCodeIn;
						
			DECLARE @wGuid VARCHAR(30) = CONCAT(FORMAT(dbo.fnUTC8Now(), 'yyyyMMddHHmmssfff'), '_', LEFT(CONCAT(@pMainCompNo, '0000'), 4), '_CWL');
			DECLARE @pRtnCode int , @pErrMessage VARCHAR(200);
			--Check double Insert
			IF ((SELECT COUNT(*) FROM dbo.eCustWinLossTran cwlt WHERE cwlt.wGuid = @wGuid) > 0 AND ISNULL(@wGuid,'') != '')
			BEGIN
				set @pRtnCode = 9999
				set @pErrMessage = N'記錄已新增,請刷新介面後檢查'
				RAISERROR (@pErrMessage, 11, 1)
			END 

			--參考[spq].[GetRollTranInForPlaceByCage]
			;WITH  cteCust AS (
				SELECT MAX(RowID) AS wCustomerRID,wAgentCodeIn,wCustCName 
				FROM mCustomer 
				WHERE wCompNo = @pMainCompNo   AND wStatus = 'A' and wCageCodeIn = @sCageCodeIn			
				GROUP BY wAgentCodeIn,wCustCName  
			)	
			 ,cteCustWinLossTran
				AS (
					SELECT wRollTranNo,
						COUNT(*) AS wPlaceCount,
						SUM(wWinLoss) AS wPlaceWinLoss,
						wMDAgentType
					FROM dbo.eCustWinLossTran
					GROUP BY wRollTranNo, wMDAgentType
					),					
				cteRollTranDtl
				AS (
					SELECT MAX(wSeqNo) AS wSeqNo,
						wTranNo
					FROM eRollTranDtl
					GROUP BY wTranNo
					HAVING COUNT(*) > 1
					),
				cteRollTran
				AS (
					SELECT DISTINCT rtd.wTranNo,
						'KEY' AS wSetType
					FROM dbo.eRollTran rt
					INNER JOIN dbo.eRollTranDtl rtd
						ON rt.wTranNo = rtd.wTranNo
					INNER JOIN cteRollTranDtl crtd
						ON rtd.wTranNo = crtd.wTranNo
							AND rtd.wSeqNo = crtd.wSeqNo
					WHERE rtd.wSetType = 'KEY'
					GROUP BY rtd.wTranNo,
						rtd.wSetType
					),
				cteHasOperate
				AS (
					SELECT wTranNo,
						COUNT(*) AS wOpCnt
					FROM dbo.eRollTranDtlOperate
					GROUP BY wTranNo
					)

				INSERT INTO #sWinLoss
				        (						
							RowID ,
							wCompNo ,
							wCageCodeIn ,
							wRollTranNo ,
							wDate ,
							wCustName ,
							wCapitalAmt ,
							wStartTime ,
							wWinLoss ,
							wTableCodeIn ,
							wRealStartTime ,
							wCurrCode ,
							wFxRate ,
							wOperateType ,
							wPlayType ,
							wStatus ,
							wUpdBy ,
							wUpdDt ,
							wAgentCodeIn ,
							wLineGrp ,
							wCreateDate ,
							wCustomerRid ,
							wRollingAmt ,
							wTranNo ,
							wOpAmount ,
							wOpRolling ,
							wOpWinLoss ,
							wAgentType ,
							wChipCode ,
							wSeatID ,
							wRollTranRollingAmt ,
							wIsShareGame ,
							wIsGambleTableUp ,
							wPotentialSMS ,
							wSeatType ,
							wOccupiedTable ,
							wShowSMSRemark,
							wRelateCustWLTranRID,
							wMDAgentType,
							wOpenSMSStatus,
							wGuid
				        )			
				SELECT
					0,
					rt.wCompNo,
					rt.wCageCodeIn,
					rt.wTranNo,
					@sDate,
					a.wCName,  
					0,
					rt.wInDateTime,
					0 ,		
					@pTableCodeIn,
					GETDATE(),
					rt.wCurrCode,
					rt.wFxRate,
					(CASE WHEN ISNULL(rt.wRefNoOperate,'') <> '' THEN 'OP' ELSE NULL END ),
					'',
					'O',
					@pUpdBy,
					GETDATE(),
					rt.wAgentCodeIn,
					@pLineGrp,
					GETDATE(),
					c.wCustomerRID, --ecer.wCustomerRid,
					0,
					rt.wTranNo,
					otd.wAmount AS wOpAmount,
					otd.wRolling AS wOpRolling,
					otd.wWinLoss AS wOpWinLoss,					
					NULL,
					rt.wChipCode,
					@pSeatId,
					rt.wRolling,
					'N',
					'N',
					'N',
					@pSeatType,
					'N',
					'Y',
					0,
					cwt.wMDAgentType,
					'N',
					@wGuid
				FROM eRollTran rt
				LEFT JOIN cteRollTran cteRt
					ON rt.wTranNo = cteRt.wTranNo
				LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
					ON rt.wAgentCodeIn = a.wAgentCodeIn
						AND a.wStatus = 'A'
				LEFT OUTER JOIN cteCustWinLossTran AS cwt
					ON cwt.wRollTranNo = rt.wTranNo
				LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
					ON otd.wRollTranNo = rt.wTranNo
				--LEFT OUTER JOIN cteHasOperate AS hasOp
				--	ON hasOp.wTranNo = rt.wTranNo
				--LEFT OUTER JOIN dbo.mCage AS mc
				--	ON mc.wCageCodeIn = rt.wCageCodeIn
				--		AND mc.wStatus = 'A'
				--LEFT JOIN dbo.eCustExternalRoll ecer
				--	ON ecer.wRollTranRid = rt.RowID
				--LEFT JOIN dbo.mCustExternal mce
				--	ON mce.wCustomerRid = ecer.wCustomerRid
				LEFT JOIN cteCust AS c ON c.wAgentCodeIn = rt.wAgentCodeIn  AND c.wCustCName = a.wCName
				WHERE 
					 rt.RowID = @pRollTranID;

				--客人名稱儲空白 20170502
				--IF ( SELECT ISNULL( wCustomerRid,0) FROM #sWinLoss ) = 0 BEGIN
					
				--	EXEC spa.GetRowID @pMainCompNo,
				--	'mCustomer',
				--	@sCustomerRowID OUTPUT;
										
				--	INSERT INTO #sCust
				--	    ( 
				--		  RowID,
				--		  wCompNo ,
				--		  wCageCodeIn ,
				--		  wAgentCodeIn ,
				--		  wCustCName ,
				--		  wCustEName ,
				--		  wNickName ,       
				--		  wStatus ,
				--		  wType ,
				--		  wUpdBy ,
				--		  wUpdDt ,
				--		  wIDNo ,     
				--		  wIsTelbet ,        
				--		  wTelbBPlayRatio ,        
				--		  wCreateDateTime,       
				--		  wIsTelbPremiumAcc ,
				--		  wUpLvlCustomerRid ,
				--		  wTelbAcctVer
				--		)

				--	SELECT @sCustomerRowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCustName,wCustName ,wCustName ,'A','CUST',@pUpdBy,GETDATE(),'','N',0,GETDATE(),'C',0,0 FROM #sWinLoss 
					
				--	SET @sCustXML = (SELECT * FROM #sCust FOR XML RAW('Record'),ROOT('DataSet'))
					
				--	EXEC [spa].[SetCustomer] @sCustXML,
				--		'I',
				--		@pMainCompNo,
				--		NULL,
				--		'N',
				--		@sCustomerRowID OUTPUT,
				--		@pErrCode OUTPUT,
				--		@pErrMsg OUTPUT

				--	IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
				--	BEGIN
				--		RAISERROR(@pErrMsg,16,1);
				--	END

				--	UPDATE #sWinLoss SET wCustomerRid = @sCustomerRowID ;

				--END


				
				SET @sWinLossXML = (SELECT  * FROM #sWinLoss FOR XML RAW('Record'), ROOT('DataSet'))		;		

				EXEC  [spa].[SetCustWinLossTran]
				@pXML =	@sWinLossXML ,
				@pActionType =	'I' ,
				@pMainCompNo =	@pMainCompNo ,
				@pNonceToken =	NULL ,
				@pErrCode =	@pErrCode OUTPUT,
				@pErrMsg =	@pErrMsg OUTPUT

				IF @pErrMsg <>  '' AND @pErrMsg <> 'OK'
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END

		END




		IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
		BEGIN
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

	END CATCH	
	
	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
		DROP TABLE #sWinLoss
	IF OBJECT_ID('tempdb..#sCust') IS NOT NULL 
		DROP TABLE #sCust
	
END
GO
