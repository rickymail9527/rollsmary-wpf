SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomer]
(
/*
		版面: 營運管理Dtl
		Remark : 
*/
	@pXML		    XML,
	@pAgentCodeIn AS VARCHAR(14),
	@pCName NVARCHAR(30),
	@pGroup VARCHAR(10),
	@pActionType	CHAR(1), -- I/U/D/C:check
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pRtnRowID		BIGINT OUTPUT,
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
		@sIDNo VARCHAR(30),
		@sDocHandle				INT,

		@dXmlRowId BIGINT,
		@dAgentLineGrp AS varchar(10),
		@dAgentCodeIn AS varchar(14);


	DECLARE @sReturn AS TABLE
	(
		RowID	BIGINT
	)

	--SELECT * FROM @sReturn RETURN;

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
					wGameOpUserId varchar(30),wRemark nvarchar(200), wIsTelbPremiumAcc CHAR(1),wCreateDateTime DATETIME2, wToUpdateRID BIGINT, wUpLvlCustomerRid BIGINT, wTelbAcctVer INT,
					wIsBlackList CHAR(1),wBlackListRemark NVARCHAR(400)
	)

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking	
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		IF @pActionType = 'C' BEGIN

			SELECT TOP 1 @sRowID = c.RowID, @sIDNo = c.wIDNo
			FROM dbo.mCustomer  c  WITH(NOLOCK)
			WHERE c.wAgentCodeIn = @pAgentCodeIn AND
					c.wCustCName = @pCName AND
					c.wStatus = 'A' AND
					(c.wGroup = @pGroup OR ISNULL(@pGroup,'') ='')
			ORDER BY c.wUpdDt DESC

			IF(@sRowID > 0) BEGIN
			   --SET @pCustRID = @sRowID;
			   IF(@sIDNo != '') BEGIN
				  UPDATE c
				  SET c.wIDNo = '', c.wUpdDt = dbo.fnUTC8Now()
				  FROM dbo.mCustomer  c
				  WHERE c.RowID = @sRowID
			   END
			END
		
			--SET @pRtnRowID = @sRowID;


		END

		IF @pActionType = 'I' BEGIN
			-- Check AgentCodeIn and wCustCName

			IF (SELECT COUNT(*) FROM #sDataSet_SetCustomer WHERE ISNULL(wAgentCodeIn,'') = '' OR ISNULL(wCustCName,'') = '') > 0 BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Null Agent or Customer Name, Error in SetCusomter', 16, 1);
			END
			-- Check customer. if have customer return Row ID else Insert
			-- need to update Customer ID
			IF(SELECT COUNT(*) FROM mCustomer cust WITH (NOLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				-- AND data.wIsTelbet <> 'Y'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )) > 0 
			BEGIN

				UPDATE data SET
					RowID = cust.RowID
				FROM mCustomer cust WITH (NOLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )

				UPDATE cust SET
					wIDNo = data.wIDNo
					,wUpdDt = dbo.fnUTC8Now()
				FROM mCustomer cust (ROWLOCK)
				INNER JOIN #sDataSet_SetCustomer data
				ON cust.RowID = data.RowID
				AND cust.wAgentCodeIn = data.wAgentCodeIn
				AND cust.wCustCName = LTRIM(RTRIM(data.wCustCName))
				AND cust.wStatus = 'A'
				AND (ISNULL(data.wGroup,'') = '' OR cust.wGroup = data.wGroup )
				AND ISNULL(cust.wIDNo,'') <> ISNULL(data.wIDNo,'')				

			END
			ELSE
			BEGIN

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCustomer SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCustomer;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetCustomer SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				-- MAIN Logic here, example here is inserting dataset to mCustomer
				INSERT INTO 
					[dbo].[mCustomer](RowID, wCompNo, wCageCodeIn, wAgentCodeIn,wCustCName, wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, wOccupation, wPost, wSex,
									 wBirthDate, wBirthNationality, wIDType, wIDNationality, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn, wGroup, wImportRid, 
									 wGameOpUserId, wCreateDateTime, wToUpdateRID, wRemark, wUpLvlCustomerRid,wIsBlackList,wBlackListRemark)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('mCustomer','','N','N','N','') to get below string
					RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName,wCustEName, wNickName, wFeatureRemark, wLikeRemark, wAddress, wOccupation, wPost, wSex,
					 wBirthDate, wBirthNationality, wIDType, wIDNationality, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn, wGroup, wImportRid, 
					 wGameOpUserId, dbo.fnUTC8Now(), wToUpdateRID, wRemark,  ISNULL(wUpLvlCustomerRid,0),wIsBlackList,wBlackListRemark
				FROM
					#sDataSet_SetCustomer
			END				
		END
		ELSE IF @pActionType = 'U' BEGIN
			-- Comment field(s) not allow to update
			-- For exmaple Here, wCashChip & wNNChip is not allowed to update

			UPDATE 
				ct
			SET
				-- Can use dbo.fnGetAllFieldNameInTable('mCustomer','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wAgentCodeIn = tmp.wAgentCodeIn,wCustCName = tmp.wCustCName,wCustEName = tmp.wCustEName,
					wNickName = tmp.wNickName,wFeatureRemark = tmp.wFeatureRemark,wLikeRemark = tmp.wLikeRemark,wAddress = tmp.wAddress,wOccupation = tmp.wOccupation,
					wPost = tmp.wPost,wSex = tmp.wSex,wBirthDate = tmp.wBirthDate,wBirthNationality = tmp.wBirthNationality,wIDType = tmp.wIDType,
					wIDNationality = tmp.wIDNationality,wStatus = tmp.wStatus,wType = tmp.wType,wUpdBy = tmp.wUpdBy,wUpdDt = dbo.fnUTC8Now(),
					wIDNo = CASE WHEN ISNULL(tmp.wIDNo,'') = '' THEN ct.wIDNo ELSE tmp.wIDNo END,wEliteCodeIn = tmp.wEliteCodeIn,wGroup = tmp.wGroup,wImportRid = tmp.wImportRid,
					wRemark = tmp.wRemark, wIsBlackList = tmp.wIsBlackList, wBlackListRemark = tmp.wBlackListRemark
			FROM
				[dbo].[mCustomer] ct (ROWLOCK)
			INNER JOIN
				#sDataSet_SetCustomer tmp ON ct.RowID = tmp.RowID;

			SELECT @sRowID = RowID FROM #sDataSet_SetCustomer;

		END
		ELSE IF @pActionType = 'D' BEGIN
			--DELETE [dbo].[mCustomer] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetCustomer);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

		SET @pRtnRowID = @sRowID;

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
