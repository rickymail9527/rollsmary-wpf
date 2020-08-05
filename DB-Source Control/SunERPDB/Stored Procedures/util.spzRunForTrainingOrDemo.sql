SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure

CREATE PROCEDURE [util].[spzRunForTrainingOrDemo]
(
	@pSaftyStr		VARCHAR(10),
    @pTrainOrDemo	VARCHAR(10)

	-- EXEC [util].[spzRunForTrainingOrDemo]  '1234','demo'
	--2020-06-30 ,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument
)
AS
BEGIN
	IF @pSaftyStr = '1234' BEGIN
		----------------------------------------------------------------------------------------
		-- Skip all trigger
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info
		----------------------------------------------------------------------------------------
		--wPass: sunsun, wActionCode: je63
		UPDATE RollsMary.dbo.mUSr SET wPass = 'udYgQQBe8DfBiR0SpXUBBcpfV8k=', wActionCode='rplycCC8IPMbr495UN72IA==' WHERE wUsrId LIKE 'test'
		DELETE RollsMary.dbo.mUsr WHERE wUsrId LIKE '%admin%'

		-- mAgent --
		----ALTER TABLE mAgent DISABLE TRIGGER trmAgentLog;
			UPDATE RollsMary.dbo.mAgent SET 
			    wTel = '+85344668822', wTelSMS = '+85344668822,+85288442266',
    			wTelSMS_Roll = '+85344668822', wTelSMS_IOU = '+85344668822,+85288442266',
	    		wTelSMS_Exp = '+85211223344',
	            wWebPassword = 'udYgQQBe8DfBiR0SpXUBBcpfV8k='
        IF (UPPER(@pTrainOrDemo) = 'DEMO') BEGIN        	 
			UPDATE RollsMary.dbo.mAgent SET 
				wCName = N'陳' + REPLACE(REPLACE(SUBSTRING(wCName, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wCName, 2, 1)
        END
		----ALTER TABLE mAgent ENABLE TRIGGER trmAgentLog;

		IF (UPPER(@pTrainOrDemo) = 'DEMO') BEGIN
    		-- mAgentPhoto --
			--TRUNCATE TABLE mAgentPhoto

        	-- eChipTran --
			----ALTER TABLE eChipTran DISABLE TRIGGER treChipTranLog;
			----ALTER TABLE eChipTran DISABLE TRIGGER treChipTranInsert;
				--ALTER TABLE eChipTran DISABLE TRIGGER treChipTranUpdate;
			UPDATE RollsMary.dbo.eChipTran SET 
				wDepositor = N'陳' + REPLACE(REPLACE(SUBSTRING(wDepositor, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wDepositor, 2, 1),
                wRemark = ''      
			----ALTER TABLE eChipTran ENABLE TRIGGER treChipTranLog;
			----ALTER TABLE eChipTran ENABLE TRIGGER treChipTranInsert;
				--ALTER TABLE eChipTran ENABLE TRIGGER treChipTranUpdate;

			-- mCusrtomer --
			----ALTER TABLE mCustomer DISABLE TRIGGER trmCustomerLog;
			UPDATE RollsMary.dbo.mCustomer SET 
				wCustCName = N'陳' + REPLACE(REPLACE(SUBSTRING(wCustCName, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wCustCName, 2, 1)
			----ALTER TABLE mCustomer ENABLE TRIGGER trmCustomerLog;

			-- mCusrtomerPhoto --
    		--TRUNCATE TABLE mCustomerPhoto

			-- eIOU --
			----ALTER TABLE eIOUTran DISABLE TRIGGER treIOUTranLog;
    		UPDATE RollsMary.dbo.eIOUTran SET 
				wBorrower = N'陳' + REPLACE(REPLACE(SUBSTRING(wBorrower, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wBorrower, 2, 1),
                wRemark = ''      
			----ALTER TABLE eIOUTran ENABLE TRIGGER treIOUTranLog;

			-- wCustWinLossTran
			----ALTER TABLE eCustWinLossTran DISABLE TRIGGER treCustWinLossTranLog;
    		UPDATE RollsMary.dbo.eCustWinLossTran SET
        		wCustName = N'陳' + REPLACE(REPLACE(SUBSTRING(wCustName, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wCustName, 2, 1)
			----ALTER TABLE eCustWinLossTran ENABLE TRIGGER treCustWinLossTranLog;


			-- eROllTran
				--ALTER TABLE eRollTran  DISABLE TRIGGER treRollTranInsert;
    		----ALTER TABLE eRollTran DISABLE TRIGGER treRollTranLog;
        	UPDATE RollsMary.dbo.eRollTran SET
            	wAgentStaffName = N'陳' + REPLACE(REPLACE(SUBSTRING(wAgentStaffName, 3, 1), N'焯', N'明'), N'華', N'龍') + SUBSTRING(wAgentStaffName, 2, 1)
				--ALTER TABLE eRollTran ENABLE TRIGGER treRollTranInsert;
			----ALTER TABLE eRollTran ENABLE TRIGGER treRollTranLog;
            
            UPDATE RollsMary.dbo.mLookUp SET
            	wTitle = REPLACE(wTitle, N'太陽城', 'Alliance')
                
            UPDATE RollsMary.dbo.mSysTable SET
            	wValue = REPLACE(wValue, N'太陽城', 'Alliance')
		END
	END
END



GO
