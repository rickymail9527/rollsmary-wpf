SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetEAgentMDInfoByRefRID]
(
	@pRefRID		    BIGINT,
	@pAgentCodeIn	VARCHAR(14),
	@pMainCompNo	INT,
	@pLoyaltyRating VARCHAR(10),
	@pFundSourceRemark NVARCHAR(4000),
	@pUpdBy			BIGINT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eAgentMDInfo', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRowID					BIGINT = 0,
		@sNow						DATETIME2 = dbo.fnUTC8Now()
	        
	--DECLARE @sReturnRowID TABLE (
	--    RowID		BIGINT
	--)

	--SELECT RowID from @sReturnRowID
	--RETURN 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	IF @pRefRID <> 0 BEGIN
		SELECT 
			@sRowID = RowID 
		FROM 
			[SUNERP].[dbo].[AgentMDInfo]
		WHERE
			RefRID = @pRefRID
	END

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	    IF @pRefRID = 0 BEGIN
			EXEC SUNERP.spa.GetRowId @pMainCompNo, 'eAgentMD', @pRefRID OUTPUT
			-- MAIN Logic here, example here is inserting dataset to mCurrency
			INSERT INTO 
				[SUNERP].[dbo].[AgentMD](
					RowID,
					RefNo,
					AgentCodeIn,
					DeptRid,
					TeamRid,
					FollowBy,
					CurDateTime,
					RecStatus,
					UpdBy,
					UpdDt,
					AuthBy,
					AuthDt,
					EditCount,
					FollowDt,
					IDNo)
			SELECT
	            	@pRefRID,
					wAgentCodeIn + '-1',
					wAgentCodeIn,
					0,
					0,
					0,
					@sNow,
					'C',
					@pUpdBy,
					@sNow,
					0,
					@sNow,
					0,
					@sNow,
					wIDNo
			FROM
				[dbo].[mAgent] a
			WHERE
				[wAgentCodeIn] = @pAgentCodeIn
			AND
				NOT EXISTS
				(SELECT 1 FROM [SUNERP].[dbo].[AgentMD] md WITH (HOLDLOCK) WHERE md.AgentCodeIn = @pAgentCodeIn AND md.RecStatus = 'C')

			SELECT
				@pRefRID = RowID
			FROM
				[SUNERP].[dbo].[AgentMD]
			WHERE
				[AgentCodeIn] = @pAgentCodeIn
			AND 
				RecStatus = 'C'
		END
	    IF @sRowID = 0 BEGIN
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
			-- MAIN Logic here, example here is inserting dataset to mCurrency
			INSERT INTO 
				[SUNERP].[dbo].[AgentMDInfo](
					RowID,
					RefRID,
					AgentCodeIn,
					Feature,
					Address,
					PostCode,
					AccountBook,
					AccountBookRemark,
					Character,
					AgentExperience,
					CName,
					EName,
					NickName,
					Sex,
					BirthDate,
					AgentType,
					AccountType,
					Nationality,
					IDType,
					IDNo,
					PassptExpiry,
					Lang1,
					Email,
					SMS_Remark,	
					QQ,
					WeChat,	
					Whatsapp,
					Line,
					ProvinceCode,
					CityCode,
					CountyCode,
					LoyaltyRating,
					FundSourceRemark)
			SELECT
	            	@sRowID,
					@pRefRID,
					@pAgentCodeIn,
					'',
					'',
					'',
					'N',
					'',
					'',
					'',
					wCName,
					wEName,
					wNickName,
					wSex,
					wBirthDate,
					ISNULL(wAgentType, ''),
					ISNULL(wAccountType, ''),
					wNationality,
					wIDType,
					wIDNo,
					wPassptExpiry,
					wLang1,
					wEmail,
					ISNULL(wSMS_Remark, ''),	
					ISNULL(wQQ, ''),
					ISNULL(wWeChat, ''),	
					ISNULL(wWhatsapp, ''),
					ISNULL(wLine, ''),
					'',
					'',
					'',
					ISNULL(@pLoyaltyRating, ''),
					ISNULL(@pFundSourceRemark, '')
			FROM
				[dbo].[mAgent]
			WHERE
				[wAgentCodeIn] = @pAgentCodeIn
			AND
				NOT EXISTS
				(SELECT 
					1 
				FROM 
					[SUNERP].[dbo].[AgentMDInfo] mdInfo WITH (HOLDLOCK)
				INNER JOIN
					[SUNERP].[dbo].[AgentMD] md WITH (HOLDLOCK)
				ON 
					mdInfo.RefRID = md.RowID
				WHERE 
					md.AgentCodeIn = @pAgentCodeIn
				AND
					md.RecStatus = 'C'
				)

			IF(NOT EXISTS(SELECT 1
			FROM
				[SUNERP].[dbo].[AgentMDInfo]
			WHERE
				RefRID = @pRefRID))
			BEGIN
				UPDATE 
					am
				SET
					LoyaltyRating = ISNULL(@pLoyaltyRating, LoyaltyRating),
					FundSourceRemark = ISNULL(@pFundSourceRemark, FundSourceRemark)
				FROM
					[SUNERP].[dbo].[AgentMDInfo] am
				WHERE
					AgentCodeIn = @pAgentCodeIn
			END
	    END
	    ELSE BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				am
	        SET
				LoyaltyRating = ISNULL(@pLoyaltyRating, LoyaltyRating),
				FundSourceRemark = ISNULL(@pFundSourceRemark, FundSourceRemark)
	        FROM
	            [SUNERP].[dbo].[AgentMDInfo] am
	        WHERE
				[RowID] = @sRowID
	    END
		UPDATE
			[SUNERP].[dbo].[AgentMD]
		SET
			EditCount = EditCount + 1,
			UpdBy = @pUpdBy,
			UpdDt = @sNow
		WHERE
			AgentCodeIn = @pAgentCodeIn
		-- Return RowID affected
		--SELECT
	--      	RowID = RowID
	--      FROM
	--      	#sDataSet_setDepartment
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
		SELECT @pRefRID AS RowID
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
END
GO
