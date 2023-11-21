SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeleteCustomer]
/*
	Description:
	************
	版面 : 個人資料 - 聯絡紀錄更新 (打電話後popup)

	Remarks: 
	********
	 
	如果有其他AGENT跟緊, 只 T CUSTOMERRELATE

	*/
		@pCustomerRID		BIGINT,
		@pAgentCodeIn		VARCHAR(14),
		@pUpdBy				BIGINT,
		@pUpdDT				DATETIME2(7),
		@pMainCompNo		INT,
		@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pNonceToken		 VARCHAR(64) ,
		@pErrCode			INT = 0 OUTPUT,
		@pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN


DECLARE @CustomerRIDTable AS TABLE( --only for store RowID when exec spa.SetCustomer
	RowID BIGINT
)

--DECLARE
--		@pCustomerRID		BIGINT = 28000000064573,
--		@pAgentCodeIn		VARCHAR(14) = N'9500028900',
--		@pUpdBy				BIGINT = 10000000019759,
--		@pUpdDT				DATETIME2(7) = '2018-08-24 01:30:00 +00:00',
--		@pMainCompNo		INT = 10,
--		@pTestMode			INT = 1,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
--		@pNonceToken		 VARCHAR(64) = N'',
--		@pErrCode			INT = 0 ,
--		@pErrMsg			NVARCHAR(200) 

	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.

	 /*
	1.1 Checking
	1.3 @sAgentFollowCount > 1
	1.3 @sAgentFollowCount = 1
	1.4 exec sp

	

	Checking
	
	1. 此記錄不存在, 請更新頁面
	2. 該實名客己有關聯場面記錄，請電郵IT Support處理。

	*/

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sNow					DATETIME2(7) = dbo.fnUTC8Now(), 
	@sUpdBy					BIGINT = @pUpdBy,
	@sXML					XML,
	@sXML_ID				XML,
	@sXML_Ext				XML,
	@sXML_Member			XML,
	@sXML_CustRelate		XML,
	@sAgentFollowCount		INT



	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY
	
	  
	--1.1 Checking -----------------------------------------------------------------------------------------------------------------------------------------
		SELECT @sAgentFollowCount = COUNT(1) 
		FROM dbo.Customer AS c 
		INNER JOIN dbo.CustomerRelate AS cr
		ON cr.CustomerRID = c.RowID
		WHERE c.RowID = @pCustomerRID
		AND c.RecStatus = 'A'
		AND cr.RecStatus = 'A'

		IF @sAgentFollowCount = 0 BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'此記錄不存在, 請更新頁面'
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(ptc.RowID) FROM dbo.PitTranCust ptc WHERE ptc.CustType = 'CUST' AND ptc.ReferRID = @pCustomerRID) > 0 BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'該實名客己有關聯場面記錄，請電郵IT Support處理'
			RAISERROR(@pErrMsg, 11, 1);
		END

	--1.2 @sAgentFollowCount > 1 --------------------------------------------------------------------------------------------------------------------------------------		
		IF @sAgentFollowCount > 1 BEGIN --如果有其他AGENT跟緊, 只 T CUSTOMERRELATE
						
			SET @sXML_CustRelate = '';
			SELECT @sXML_CustRelate = (
			SELECT
				cr.CustomerRID,
                cr.AgentCodeIn,
                'T' AS RecStatus,
                cr.RecType,
				'D' AS RecordState,
				@pUpdBy AS DelBy,
                @pUpdBy AS UpdBy,
                @sNow AS UpdDT FROM dbo.CustomerRelate AS cr
				WHERE cr.CustomerRID = @pCustomerRID
				AND cr.AgentCodeIn = @pAgentCodeIn
				AND cr.RecStatus = 'A'
			FOR XML RAW('Record'), ROOT('DataSet')
			);


		END
		--1.3 @sAgentFollowCount = 1 --------------------------------------------------------------------------------------------------------------------------------------		
		ELSE IF @sAgentFollowCount = 1 BEGIN
			SET @sXML = '';
			SELECT @sXML = (
			SELECT c.RowID,
                   c.CustomerID,
                   c.CustName,
                   c.NickName,
                   c.BirthDate,
                   c.CrtTimestamp,
                   c.Nationality,
                   c.PlaceOfBirth,
                   c.Sex,
                   c.Lang,
                   c.SMSLang,
                   c.IsOwner,
                   c.Introducer,
                   c.CustRemark,
                   c.ProvinceCode,
                   c.CityCode,
                   c.CountyCode,
                   c.Remark,
                   'T' AS RecStatus,
                   @pUpdBy AS UpdBy,
                   @sNow AS UpdDt 
				   FROM dbo.Customer AS c
			WHERE c.RowID = @pCustomerRID
			AND c.RecStatus = 'A'
			FOR XML RAW('Record'), ROOT('DataSet')
			);
	
			SET @sXML_ID = '';
			SELECT @sXML_ID = (
			SELECT ci.RowID,
                   ci.CustomerRID,
                   ci.CrtTimestamp,
                   ci.IDType,
                   ci.IDNo,
                   ci.IDNationality,
                   ci.IDName,
                   'T' AS RecStatus,
                   @pUpdBy AS UpdBy,
                   @sNow AS UpdDT,
				   'D' AS RecordState
				   FROM dbo.CustomerID AS ci
			WHERE ci.CustomerRID = @pCustomerRID
			AND ci.RecStatus = 'A'
			FOR XML RAW('Record'), ROOT('DataSet')
			)
			
			SET @sXML_CustRelate = '';
			SELECT @sXML_CustRelate = (
			SELECT
				cr.CustomerRID,
                cr.AgentCodeIn,
                'T' AS RecStatus,
                cr.RecType,
				@pUpdBy AS DelBy,
                @pUpdBy AS UpdBy,
                @sNow AS UpdDT,
				'D' AS RecordState
				FROM dbo.CustomerRelate AS cr
				WHERE cr.CustomerRID = @pCustomerRID
				AND cr.AgentCodeIn = @pAgentCodeIn
				AND cr.RecStatus = 'A'
			FOR XML RAW('Record'), ROOT('DataSet')
			)
			
			SET @sXML_Ext = '';
			SELECT @sXML_Ext = (
			SELECT ce.RowID,
                   ce.CustomerRID,
                   ce.CrtTimestamp,
                   ce.ExtType,
                   ce.ExtValue,
                   @pUpdBy AS UpdBy,
				   @sNow AS UpdDT,
				   'D' AS RecordState
				   FROM dbo.CustomerExt AS ce
				   WHERE ce.CustomerRID = @pCustomerRID	
				   FOR XML RAW('Record'), ROOT('DataSet')
			)
			
			SET @sXML_Member = '';
			SELECT @sXML_Member = (
			SELECT cmc.CustomerRID,
                   cmc.MemberClubCode,
                   cmc.MemberCodeID,
                   'T' AS RecStatus,
                    @pUpdBy AS UpdBy,
				   @sNow AS UpdDT,
				   cmc.Remark,
				   'D' AS RecordState
				   FROM dbo.CustomerMemberClub AS cmc
			WHERE cmc.CustomerRID = @pCustomerRID
			FOR XML RAW('Record'), ROOT('DataSet')
			)
		END

		
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		--1.4 exec sp---------------------------------------------------------------------------------------------------------------------------------
		IF @sAgentFollowCount > 1 BEGIN --如果有其他AGENT跟緊, 只 T CUSTOMERRELATE
			IF @sXML_CustRelate IS NOT NULL BEGIN
				EXEC spa.SetCustomerRelate @pXML = @sXML_CustRelate,    -- xml
				@pMainCompNo = @pMainCompNo,             -- int
				@pTestMode = @pTestMode,               -- int
				@pNonceToken = @pNonceToken,            -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;
			END			
		END
		IF @sAgentFollowCount = 1 BEGIN
			IF @sXML IS NOT NULL BEGIN
			INSERT INTO @CustomerRIDTable
			(
			    RowID
			)
				EXEC spa.SetCustomer @pXML = @sXML,                 -- xml
									 @pActionType = 'U',            -- char(1)
									 @pMainCompNo = @pMainCompNo,             -- int
									 @pTestMode = @pTestMode,               -- int
									 @pNonceToken = @pNonceToken,           -- varchar(64)
									 @pErrCode = @pErrCode OUTPUT, -- int
									 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;		
			END

			IF @sXML_ID IS NOT NULL
			BEGIN			
				EXEC spa.SetCustomerID @pXML = @sXML_ID,                 -- xml
				                       @pMainCompNo = @pMainCompNo,             -- int
				                       @pTestMode = @pTestMode,               -- int
				                       @pIsReturnRID = 'N',           -- char(1)
				                       @pNonceToken = @pNonceToken,            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;					
			END

			IF @sXML_CustRelate IS NOT NULL
			BEGIN			
				EXEC spa.SetCustomerRelate @pXML = @sXML_CustRelate,                 -- xml
				                           @pMainCompNo = @pMainCompNo,             -- int
				                           @pTestMode = @pTestMode,               -- int
				                           @pNonceToken = @pNonceToken,            -- varchar(64)
				                           @pErrCode = @pErrCode OUTPUT, -- int
				                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;					
			END	
	
			IF @sXML_Ext IS NOT NULL
			BEGIN			
				EXEC spa.SetCustomerExt @pXML = @sXML_Ext,                 -- xml
										@pPitTranRID = 0, -- 呢個SP 同場面冇關, 入0 就OK
				                        @pMainCompNo = @pMainCompNo,             -- int
				                        @pTestMode = @pTestMode,               -- int
				                        @pNonceToken = @pNonceToken,            -- varchar(64)
				                        @pErrCode = @pErrCode OUTPUT, -- int
				                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;					
			END

			IF @sXML_Member IS NOT NULL
			BEGIN			
				EXEC spa.SetCustomerMemberClub @pXML = @sXML_Member,                 -- xml			
											   @pMainCompNo = @pMainCompNo,             -- int
											   @pTestMode = @pTestMode,               -- int
											   @pNonceToken = @pNonceToken,            -- varchar(64)
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
					PRINT @pErrMsg
				END;					
			END

		END



	   IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
				
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		PRINT @pErrMsg
		--PRINT @pErrCode
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
	
END
GO
