SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzTransferIOU]
(
	/*
		** Transfer to other Agent, need to auto create customer info
	*/
	/*	
		-- Preview	
		declare	@sRtnCode int, @sErrMessage nvarchar(2000)
		declare @sIOURefNoStr NVARCHAR(1000) =''
		SET @sIOURefNoStr = 'A146905,A43130,A42698,A147703'
		exec [util].[spzTransferIOU] N'001組 77440', '', @sIOURefNoStr, 'N', @sRtnCode, @sErrMessage
	*/
	@pNewAgentCode NVARCHAR(20) ='',
	@pNewAgentCodeIn VARCHAR(14) ='',
	@pIOURefNoStr NVARCHAR(1000) ='',
	@pIsUpdate VARCHAR(1) = 'N',
	@pRtnCode INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
	------------------------------------------------
    CREATE TABLE #sIOUListDtl
        (
		  wRowId INT IDENTITY(1,1) PRIMARY KEY,
	      wIOURid BIGINT, 
          wAgentCodeIn VARCHAR(14) NOT NULL ,
          wAgentCodeInRoll VARCHAR(14) NULL ,
          wGuarantorCodeIn VARCHAR(14) NULL ,
          wCreditAgentCodeIn VARCHAR(14) NOT NULL ,
          wCustomerRid BIGINT NULL ,
          wCustCName NVARCHAR(30) NULL ,
          wIOUContractNo NVARCHAR(50) NULL ,
          wCashIOUContractNo NVARCHAR(50) NULL ,
          wRefNo VARCHAR(15) NULL ,
          wTranType VARCHAR(5) NOT NULL ,
          wCurrCode VARCHAR(3) NOT NULL ,
          wAmount NUMERIC NULL ,
          wSplit VARCHAR(2) NULL ,
          wNewAgentCodeIn VARCHAR(14) NULL ,
          wNewAgentCodeInRoll VARCHAR(14) NULL ,
          wNewGuarantorCodeIn VARCHAR(14) NULL ,
          wNewCreditAgentCodeIn VARCHAR(14) NULL ,
          wNewCustomerRid BIGINT NULL ,
          wNewCustCName NVARCHAR(30) NULL ,
          wNewIOUContractNo NVARCHAR(50) NULL ,
          wNewCashIOUContractNo NVARCHAR(50) NULL
        );
	
	------------------------------------------------	
	IF (@pNewAgentCode = '' AND @pNewAgentCodeIn = '') BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = 'please input if @pNewAgentCode or @pNewAgentCodeIn'
		RAISERROR (@pErrMessage, 11, 1)
	END
	IF (@pIOURefNoStr = '')BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = 'please input if @pIOURefNoStr (eg. A175185,A142518,A221807,A150788)'
		RAISERROR (@pErrMessage, 11, 1)
	END

	------------------------------------------------	
	Declare @sOldAgentCodeIn VARCHAR(14), @sOldAgentRid BIGINT, @sNewAgentCodeIn VARCHAR(14)
	-- Get New AgentCodeIn
	IF (@pNewAgentCodeIn = '') BEGIN
		SELECT @sNewAgentCodeIn = wAgentCodeIn
			FROM mAgent 
			WHERE wType ='AGENT' AND wStatus In ('A','I')
				AND (wAgentCode = @pNewAgentCode or wAgentCode_Src = @pNewAgentCode or wAgentCode_Old = @pNewAgentCode)
	END
	ELSE BEGIN
		SELECT @sNewAgentCodeIn = wAgentCodeIn
			FROM mAgent 
			WHERE wType ='AGENT' AND wStatus In ('A','I') AND wAgentCodeIn = @pNewAgentCodeIn
	END
	IF (@sNewAgentCodeIn IS NULL) BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = 'New Agent Not found or Agent Terminated'
		RAISERROR (@pErrMessage, 11, 1)
	END

	-- Get IOU List	
	SELECT item AS wIOURefNo
		INTO #sIOUList
		FROM dbo.fnSplit(@pIOURefNoStr, ',')

	-- Get IOU List Detail
	INSERT INTO #sIOUListDtl ( wIOURid, wAgentCodeIn, wAgentCodeInRoll,
	                           wGuarantorCodeIn, wCreditAgentCodeIn, wCustomerRid,
	                           wCustCName, wIOUContractNo, wCashIOUContractNo,
	                           wRefNo, wTranType, wCurrCode, wAmount, wSplit,
	                           wNewAgentCodeIn, wNewAgentCodeInRoll,
	                           wNewGuarantorCodeIn, wNewCreditAgentCodeIn,
	                           wNewCustomerRid, wNewCustCName, wNewIOUContractNo,
	                           wNewCashIOUContractNo )
		SELECT		
				i.RowID,	
				i.wAgentCodeIn, 
				i.wAgentCodeInRoll, 
				i.wGuarantorCodeIn, 
				i.wCreditAgentCodeIn, 
				i.wCustomerRid, 
				c.wCustCName, 
				i.wIOUContractNo, 			
				i.wCashIOUContractNo, 
				i.wRefNo, 
				i.wTranType, 
				i.wCurrCode, 
				i.wAmount, 
				'||' as wSplit, 
				@pNewAgentCodeIn as wNewAgentCodeIn, 
				(CASE WHEN i.wAgentCodeIn = i.wAgentCodeInRoll THEN @pNewAgentCodeIn ELSE i.wAgentCodeInRoll END) AS wNewAgentCodeInRoll,
				(CASE WHEN i.wAgentCodeIn = i.wGuarantorCodeIn THEN @pNewAgentCodeIn ELSE i.wGuarantorCodeIn END) AS wNewGuarantorCodeIn,
				(CASE WHEN i.wAgentCodeIn = i.wCreditAgentCodeIn THEN @pNewAgentCodeIn ELSE i.wCreditAgentCodeIn END) AS wNewCreditAgentCodeIn,
				cn.RowID as wNewCustomerRid, 
				cn.wCustCName as wNewCustCName,
				'' AS wNewIOUContractNo, 			
				'' AS wNewCashIOUContractNo 
			--INTO #sIOUListDtl
			FROM dbo.eIOUTran i
				INNER JOIN #sIOUList il ON i.wRefNo = il.wIOURefNo
				LEFT JOIN mCustomer c ON i.wAgentCodeIn = c.wAgentCodeIn AND i.wCustomerRid = c.RowID
				LEFT JOIN mCustomer cn ON @pNewAgentCodeIn = cn.wAgentCodeIn AND c.wCustCName = cn.wCustCName		
			ORDER BY i.wRefNo

	IF (SELECT COUNT(*) FROM (SELECT wagentcodein FROM #sIOUListDtl GROUP BY wAgentCodeIn) AS a) > 1 BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = 'IOU must be relate to same person'
		RAISERROR (@pErrMessage, 11, 1)
	END
	SET @sOldAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #sIOUListDtl)
	SET @sOldAgentRid = CAST(@sOldAgentCodeIn AS BIGINT)

	------------------------------------------------	
	DECLARE @sBeginTranCount INT
	DECLARE @sNow DATETIME2 = GETDATE()
	IF (@pIsUpdate ='Y') BEGIN
		-- skip RecalAgentIOU
		/*
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipRecalAgentIOU' as varbinary(128))
		set Context_info @sContext_info
		*/

		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount
		---------------------------------		
		BEGIN TRY
			BEGIN TRAN	
			--------------
			-- Create mCustomer
		    DECLARE @sRecCount INT, @sRID BIGINT, @sStartRID BIGINT
			DECLARE @sCustRID BIGINT, @sCustCName NVARCHAR(30)
			DECLARE @sCustCursor CURSOR
			SET @sCustCursor = CURSOR FAST_FORWARD FOR 
				SELECT max(i.wCustomerRid) as wCustomerRid, i.wCustCName				 
					FROM #sIOUListDtl i
					WHERE i.wNewCustomerRid IS NULL
					GROUP BY i.wCustCName
			
			OPEN @sCustCursor
			FETCH NEXT FROM @sCustCursor INTO @sCustRID, @sCustCName
			WHILE @@FETCH_STATUS = 0
			BEGIN
				SET @sRecCount = 1
				--EXEC spaGetRowID 95, 'mCustomer', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut 95, 'mCustomer',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				--	
				INSERT INTO dbo.mCustomer ( RowID, wCompNo, wCageCodeIn,
											wAgentCodeIn, wCustCName,
											wCustEName, wNickName,
											wFeatureRemark, wLikeRemark,
											wAddress, wOccupation, wPost, wSex,
											wBirthDate, wBirthNationality,
											wIDType, wIDNationality, wStatus,
											wType, wUpdBy, wUpdDt, wIDNo,
											wEliteCodeIn, wGroup, wImportRid,
											wIsTelbet, wTelbCustomerID,
											wTelbPw, wTelbSMS, wTelbCreditType,
											wTelbCredit, wTelbExpireDate,
											wTelbCurrCode, wTelbWrittenLang,
											wGameOpUserId, wTelbBPlayRatio,
											wTelbCustomerNumID,
											wTelbShadowLoginID,
											wTelbShadowLoginPw,
											wCreateDateTime, wTelbNotifyAgent,
											wIsSysTelbPw, wToUpdateRID,
											wRemark, wIsTelbPremiumAcc,
											wUpLvlCustomerRid, wTelbAcctVer,
											wPlatform )
						SELECT @sStartRID AS RowID, 95 AS wCompNo, '9500000001' AS wCageCodeIn, @sNewAgentCodeIn AS wAgentCodeIn, wCustCName,
								wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, wOccupation, wPost, wSex, wBirthDate, wBirthNationality, wIDType,
								wIDNationality, wStatus, wType, wUpdBy, @sNow AS wUpdDt, wIDNo, wEliteCodeIn, wGroup, wImportRid, wIsTelbet, wTelbCustomerID,
								wTelbPw, wTelbSMS, wTelbCreditType, wTelbCredit, wTelbExpireDate, wTelbCurrCode, wTelbWrittenLang, wGameOpUserId,
								wTelbBPlayRatio, wTelbCustomerNumID, wTelbShadowLoginID, wTelbShadowLoginPw, wCreateDateTime, wTelbNotifyAgent,
								wIsSysTelbPw, wToUpdateRID, wRemark, wIsTelbPremiumAcc, wUpLvlCustomerRid, wTelbAcctVer, wPlatform
							FROM mCustomer
							WHERE RowID = @sCustRID

						SELECT @sStartRID AS RowID, 95 AS wCompNo, '9500000001' AS wCageCodeIn, @sNewAgentCodeIn AS wAgentCodeIn, wCustCName,
								wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, wOccupation, wPost, wSex, wBirthDate, wBirthNationality, wIDType,
								wIDNationality, wStatus, wType, wUpdBy, @sNow AS wUpdDt, wIDNo, wEliteCodeIn, wGroup, wImportRid, wIsTelbet, wTelbCustomerID,
								wTelbPw, wTelbSMS, wTelbCreditType, wTelbCredit, wTelbExpireDate, wTelbCurrCode, wTelbWrittenLang, wGameOpUserId,
								wTelbBPlayRatio, wTelbCustomerNumID, wTelbShadowLoginID, wTelbShadowLoginPw, wCreateDateTime, wTelbNotifyAgent,
								wIsSysTelbPw, wToUpdateRID, wRemark, wIsTelbPremiumAcc, wUpLvlCustomerRid, wTelbAcctVer, wPlatform
							FROM mCustomer
							WHERE RowID = @sCustRID
				--
				UPDATE d SET d.wNewCustomerRid = @sStartRID, d.wNewCustCName = d.wCustCName
					FROM #sIOUListDtl d				
					WHERE d.wNewAgentCodeIn=@sNewAgentCodeIn AND wCustCName=@sCustCName
				
				--
				FETCH NEXT FROM @sCustCursor INTO @sCustRID, @sCustCName
			END			

			-- Update IOU
			UPDATE i SET
					/* move to 中央 */
					--i.wCompNo=95, 
					--i.wCageCodeIn='9500000001', 
					--i.wPeriodCodeIn= '95' +substring(i.wPeriodCodein, 3,20),
					----
					i.wAgentCodeIn = id.wNewAgentCodeIn,
					i.wAgentCodeInRoll = id.wNewAgentCodeInRoll,
					i.wGuarantorCodeIn = id.wNewGuarantorCodeIn,
					i.wCreditAgentCodeIn = id.wNewCreditAgentCodeIn,
					i.wCustomerRid = id.wNewCustomerRid,
					i.wIOUContractNo = id.wNewIOUContractNo,
					i.wCashIOUContractNo = id.wNewCashIOUContractNo
				FROM eioutran i
				INNER JOIN #sIOUListDtl id ON i.RowID = id.wIOURid

			-------------------------------------------
			-- Add Log when update
			DECLARE @sContentNew	NVARCHAR(1000),
					@sUpdDt			DATETIME2(7),
					@sLogRtnCode	NVARCHAR(1000),
					@sLogErrMsg		NVARCHAR(1000)
			SET @sContentNew = 'pNewAgentCode:' + fns.ToString(@pNewAgentCode) + ','  + 
								'pNewAgentCodeIn:' + fns.ToString(@pNewAgentCodeIn) + ','  + 
								'pIOURefNoStr:' + fns.ToString(@pIOURefNoStr)  + ',' +
								'pIsUpdate:' + fns.ToString(@pIsUpdate)
			SET @sUpdDt = GETDATE()
			--
			EXEC spa.WriteTableLog 10, N'1000000001', @sOldAgentCodeIn, @sOldAgentRid, N'spzTransferIOU', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
										   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT

			-------------------------------------------
			SET @pRtnCode = 0
			SET @pErrMessage = ''
			-- Result
			SELECT * FROM #sIOUListDtl ORDER BY wRefNo
			SELECT i.* FROM eIOUTran i INNER JOIN #sIOUListDtl id ON i.RowID = id.wIOURid ORDER BY i.wRefNo
			-- Update Commit
			--ROLLBACK	
			COMMIT

			-- RecalAgentIOU
			PRINT 'RecalAgentIOU-OldAGent: ' + @sOldAgentCodeIn
			PRINT 'RecalAgentIOU-NewAGent: ' + @sNewAgentCodeIn
			EXEC util.RecalAgentIOU @sOldAgentCodeIn
			EXEC util.RecalAgentIOU @sNewAgentCodeIn
		END TRY
		BEGIN CATCH
			DECLARE @error INT, @message NVARCHAR(4000), @xstate INT;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

			IF @xstate = -1 BEGIN
				IF @sBeginTranCount = 0
					ROLLBACK;
				ELSE
					RAISERROR (@message, 11, 1)
			END

			IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
				ROLLBACK
			END

			SET @pRtnCode = 1
			SET @pErrMessage = @message
			GOTO spReturn;
		END CATCH
	END 
	ELSE BEGIN
		-- Display Result
		SELECT * FROM #sIOUListDtl ORDER BY wRefNo
	END

spReturn:
	IF OBJECT_ID('tempdb..#sIOUList') IS NOT NULL 
		DROP TABLE #sIOUList
	IF OBJECT_ID('tempdb..#sIOUListDtl') IS NOT NULL 
		DROP TABLE #sIOUListDtl

END



/* 
	Check result:
	-------------
	Select wCompNo, wCageCodeIn, wPeriodCodeIn, wAgentCodeIn, wAgentCodeInRoll, wGuarantorCodeIn, wCustomerRid, wIOUContractNo, wCreditAgentCodeIn, wCashIOUContractNo, wRefNo, wCurrCode, wAmount, wTranType
	from eIOUTran iou
	Where wRefNo In ('A146905','A43130','A42698')
*/
GO
