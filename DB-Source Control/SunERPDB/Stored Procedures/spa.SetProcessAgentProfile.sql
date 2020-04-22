SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentProfile]
(
/*
	   	******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
     版面：個人化設定-> 個人化設定page保存
	 
     DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [spa].[SetProcessAgentProfile] 
	 N'<DataSet><Record AgentCodeIn = "1000010020" CageCodeIn = "10000001" CompNo = "10" ProfileTranType = "SELF" CommConditionCaptital = "CASH_CON" AdjCommCaptital = "10" SharePointCaptital = "50" NoSharePointCaptital = "100" CommConditionCash = "CASH_CON" AdjCommCash = "10" SharePointCash = "50" NoSharePointCash = "100" CommConditionChip = "SHARE_CON" AdjCommChip = "10" SharePointChip = "50" NoSharePointChip = "100"  RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03" /></DataSet>',
	 N'<DataSet><Record CrtTimestamp = "2018-12-09" AgentCodeIn = "1000010020" PointExpiryPeriod = "3" PointDiscount = "0.7" InstHavePoint = "Y" InstIncludeShareArchive = "Y" InstMthCommLocationGrp = "mac01" CanBPlayMaxRatio = "Y" IsBPlaySecretPlay = "Y" BPlayMaxLimitMultiple = "2" CreditDay = "20" PenaltyRate = "0.01" EnableAppsSetting = "Y" NotifyBeforeDueDate = "10" EnableOverdueApproval = "Y" ConditionOverdueDay = "10" ConditionOverAmout = "20000" ApproveRolling = "Y" ApproveWithdrawal = "Y" RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03"/></DataSet>',
	 N'<DataSet></DataSet>', --暫時不用
	 N'<DataSet><Record RowID = "10000000010004" CrtTimestamp = "2018-12-09" AgentCodeIn = "1000010020" RelatedAgentCodeIn = "1000010100" RollTypeCode = "MI" RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03" RecordState="U" /></DataSet>',
	 N'<DataSet><Record RowID = "10000000010004" CrtTimestamp = "2018-12-09" AgentCodeIn = "1000010020" RollTypeGroup = "MARKER" RollingAmt = "100000" CommCondition = "CHIP_CON" AdjComm = "50" ExpiryPeriod = "201902" RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03" RecordState="U" /></DataSet>',
	 '1000010020',10,0,'', @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg
*/
      @pXMLComm XML, 
	  @pXMLExt XML,  
	  @pXMLOthers XML,
	  @pXMLRelated XML,
	  @pXMLCondition XML,      
	  @pAgentCodeIn VARCHAR(14),
	  @pMainCompNo INT,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64),
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForComm TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
		    CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(10),
		    CommConditionCaptital VARCHAR(10), AdjCommCaptital NUMERIC(18,4), SharePointCaptital NUMERIC(18,4), NoSharePointCaptital NUMERIC(18,4), 
			CommConditionCash VARCHAR(10), AdjCommCash NUMERIC(18,4), SharePointCash NUMERIC(18,4), NoSharePointCash NUMERIC(18,4), 
			CommConditionChip VARCHAR(10), AdjCommChip NUMERIC(18,4), SharePointChip NUMERIC(18,4), NoSharePointChip NUMERIC(18,4), 
			RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7)
		)

		DECLARE @vDataSet_TemDataForExt TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), PointExpiryPeriod INT, PointDiscount DECIMAL(18,4), InstHavePoint VARCHAR(1), InstIncludeShareArchive VARCHAR(1), InstMthCommLocationGrp VARCHAR(200), CanBPlayMaxRatio VARCHAR(1), IsBPlaySecretPlay VARCHAR(1), BPlayMaxLimitMultiple NUMERIC(18,4), CreditDay INT, PenaltyRate NUMERIC(18,4), EnableAppsSetting VARCHAR(1), NotifyBeforeDueDate INT, EnableOverdueApproval VARCHAR(1), ConditionOverdueDay INT, ConditionOverAmout NUMERIC(18,4), ApproveRolling VARCHAR(1), ApproveWithdrawal VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)

		--DECLARE @vDataSet_TemDataForOthers TABLE(
		--	wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
		--	RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), UseDefaultSet VARCHAR(1), CallBeforeIOU VARCHAR(1), CreditAmt NUMERIC, CreditDay INT, ReceivePromoSMS VARCHAR(1), AllowChipInvoice VARCHAR(1), AllowWithdrawWin VARCHAR(1), NotifyRollingCash VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7),
		--	RecordState VARCHAR(1)
		--)

		DECLARE @vDataSet_TemDataForRelated TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RelatedAgentCodeIn VARCHAR(14), RollTypeCode VARCHAR(5), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)

		DECLARE @vDataSet_TemDataForCondition TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RollTypeGroup VARCHAR(10), RollingAmt NUMERIC(18,4), CommCondition VARCHAR(10), AdjComm NUMERIC(18,4), ExpiryPeriod VARCHAR(6), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForComm(
		    CompNo, CageCodeIn, AgentCodeIn, ProfileTranType, 
			CommConditionCaptital, AdjCommCaptital, SharePointCaptital, NoSharePointCaptital, 
			CommConditionCash, AdjCommCash, SharePointCash, NoSharePointCash, 
			CommConditionChip, AdjCommChip, SharePointChip, NoSharePointChip,
			RecStatus, UpdBy, UpdDT
		)
	    SELECT CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), ProfileTranType	 = T.tmp.value('@ProfileTranType', 'VARCHAR(10)'), 
		       CommConditionCaptital	 = T.tmp.value('@CommConditionCaptital', 'VARCHAR(10)'), AdjCommCaptital	 = T.tmp.value('@AdjCommCaptital', 'NUMERIC(18,4)'), SharePointCaptital	 = T.tmp.value('@SharePointCaptital', 'NUMERIC(18,4)'), NoSharePointCaptital	 = T.tmp.value('@NoSharePointCaptital', 'NUMERIC(18,4)'), 
			   CommConditionCash	 = T.tmp.value('@CommConditionCash', 'VARCHAR(10)'), AdjCommCash	 = T.tmp.value('@AdjCommCash', 'NUMERIC(18,4)'), SharePointCash	 = T.tmp.value('@SharePointCash', 'NUMERIC(18,4)'), NoSharePointCash	 = T.tmp.value('@NoSharePointCash', 'NUMERIC(18,4)'), 
			   CommConditionChip	 = T.tmp.value('@CommConditionChip', 'VARCHAR(10)'), AdjCommChip	 = T.tmp.value('@AdjCommChip', 'NUMERIC(18,4)'), SharePointChip	 = T.tmp.value('@SharePointChip', 'NUMERIC(18,4)'), NoSharePoint	 = T.tmp.value('@NoSharePointChip', 'NUMERIC(18,4)'), 
			   RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)')
	    FROM @pXMLComm.nodes('/DataSet/Record') T (tmp)

		INSERT INTO @vDataSet_TemDataForExt(
			RowID, CrtTimestamp, AgentCodeIn, PointExpiryPeriod, PointDiscount, InstHavePoint, InstIncludeShareArchive, InstMthCommLocationGrp, CanBPlayMaxRatio, IsBPlaySecretPlay, BPlayMaxLimitMultiple, CreditDay, PenaltyRate, EnableAppsSetting, NotifyBeforeDueDate, EnableOverdueApproval, ConditionOverdueDay, ConditionOverAmout, ApproveRolling, ApproveWithdrawal, RecStatus, UpdBy, UpdDT, 
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), PointExpiryPeriod	 = T.tmp.value('@PointExpiryPeriod', 'INT'), PointDiscount	 = T.tmp.value('@PointDiscount', 'DECIMAL(18,4)'), InstHavePoint	 = T.tmp.value('@InstHavePoint', 'VARCHAR(1)'), InstIncludeShareArchive	 = T.tmp.value('@InstIncludeShareArchive', 'VARCHAR(1)'), InstMthCommLocationGrp	 = T.tmp.value('@InstMthCommLocationGrp', 'VARCHAR(200)'), CanBPlayMaxRatio	 = T.tmp.value('@CanBPlayMaxRatio', 'VARCHAR(1)'), IsBPlaySecretPlay	 = T.tmp.value('@IsBPlaySecretPlay', 'VARCHAR(1)'), BPlayMaxLimitMultiple	 = T.tmp.value('@BPlayMaxLimitMultiple', 'NUMERIC(18,4)'), CreditDay	 = T.tmp.value('@CreditDay', 'INT'), PenaltyRate	 = T.tmp.value('@PenaltyRate', 'NUMERIC(18,4)'), EnableAppsSetting	 = T.tmp.value('@EnableAppsSetting', 'VARCHAR(1)'), NotifyBeforeDueDate	 = T.tmp.value('@NotifyBeforeDueDate', 'INT'), EnableOverdueApproval	 = T.tmp.value('@EnableOverdueApproval', 'VARCHAR(1)'), ConditionOverdueDay	 = T.tmp.value('@ConditionOverdueDay', 'INT'), ConditionOverAmout	 = T.tmp.value('@ConditionOverAmout', 'NUMERIC(18,4)'), ApproveRolling	 = T.tmp.value('@ApproveRolling', 'VARCHAR(1)'), ApproveWithdrawal	 = T.tmp.value('@ApproveWithdrawal', 'VARCHAR(1)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
			   RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXMLExt.nodes('/DataSet/Record') T (tmp)

		--INSERT INTO @vDataSet_TemDataForOthers(
		--	RowID, CrtTimestamp, AgentCodeIn, UseDefaultSet, CallBeforeIOU, CreditAmt, CreditDay, ReceivePromoSMS, AllowChipInvoice, AllowWithdrawWin, NotifyRollingCash, RecStatus, UpdBy, UpdDT, 
		--	RecordState 
		--)
	 --   SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), UseDefaultSet	 = T.tmp.value('@UseDefaultSet', 'VARCHAR(1)'), CallBeforeIOU	 = T.tmp.value('@CallBeforeIOU', 'VARCHAR(1)'), CreditAmt	 = T.tmp.value('@CreditAmt', 'NUMERIC'), CreditDay	 = T.tmp.value('@CreditDay', 'INT'), ReceivePromoSMS	 = T.tmp.value('@ReceivePromoSMS', 'VARCHAR(1)'), AllowChipInvoice	 = T.tmp.value('@AllowChipInvoice', 'VARCHAR(1)'), AllowWithdrawWin	 = T.tmp.value('@AllowWithdrawWin', 'VARCHAR(1)'), NotifyRollingCash	 = T.tmp.value('@NotifyRollingCash', 'VARCHAR(1)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'), 
		--	   RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	 --   FROM @pXMLOthers.nodes('/DataSet/Record') T (tmp)

		INSERT INTO @vDataSet_TemDataForRelated(
			RowID, CrtTimestamp, AgentCodeIn, RelatedAgentCodeIn, RollTypeCode, RecStatus, UpdBy, UpdDT, 
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), RelatedAgentCodeIn	 = T.tmp.value('@RelatedAgentCodeIn', 'VARCHAR(14)'), RollTypeCode	 = T.tmp.value('@RollTypeCode', 'VARCHAR(5)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'), 
			   RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXMLRelated.nodes('/DataSet/Record') T (tmp)

		INSERT INTO @vDataSet_TemDataForCondition(
			RowID, CrtTimestamp, AgentCodeIn, RollTypeGroup, RollingAmt, CommCondition, AdjComm, ExpiryPeriod, RecStatus, UpdBy, UpdDT,
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), RollTypeGroup	 = T.tmp.value('@RollTypeGroup', 'VARCHAR(10)'), RollingAmt	 = T.tmp.value('@RollingAmt', 'NUMERIC(18,4)'), CommCondition	 = T.tmp.value('@CommCondition', 'VARCHAR(10)'), AdjComm	 = T.tmp.value('@AdjComm', 'NUMERIC(18,4)'), ExpiryPeriod	 = T.tmp.value('@ExpiryPeriod', 'VARCHAR(6)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'), 
			   RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXMLCondition.nodes('/DataSet/Record') T (tmp)


        IF NOT EXISTS(SELECT 1 FROM [RollsMary].[dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A' AND wType = 'AGENT')
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_AGENT_NOT_FOUND'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForComm v LEFT JOIN rollsmary.dbo.mCompany m ON v.CompNo = m.wCompNo WHERE m.wCompNo IS NULL)
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_COMP_NOT_FOUND'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForComm WHERE ProfileTranType NOT IN('SELF','DOWN') OR CommConditionCaptital NOT IN ('SHARE_CON','CASH_CON','CHIP_CON') OR CommConditionCash NOT IN ('SHARE_CON','CASH_CON','CHIP_CON') OR CommConditionChip NOT IN ('SHARE_CON','CASH_CON','CHIP_CON'))
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_COMM_VALUE_INVALID'
			RETURN;
		END
		
		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForExt 
		    WHERE InstHavePoint NOT IN('Y','N') 
		       OR InstIncludeShareArchive NOT IN('Y','N')
			   OR CanBPlayMaxRatio NOT IN('Y','N') 
			   OR IsBPlaySecretPlay NOT IN('Y','N') 
			   OR EnableAppsSetting NOT IN('Y','N') 
			   )
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_EXT_VALUE_INVALID'
			RETURN;
		END

  --      IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForOthers 
		--    WHERE UseDefaultSet NOT IN('Y','N') 
		--       OR CallBeforeIOU NOT IN('Y','N')
		--	   OR ReceivePromoSMS NOT IN('Y','N') 
		--	   OR AllowChipInvoice NOT IN('Y','N') 
		--	   OR AllowWithdrawWin NOT IN('Y','N') 
  --             OR NotifyRollingCash NOT IN('Y','N')
		--	   )
		--BEGIN
		--    SET @pErrCode = 1001;
		--	SET @pErrMsg = N'ERR_OTHERS_VALUE_INVALID'
		--	RETURN;
		--END

		--IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForOthers n INNER JOIN [dbo].[AgentProfileOthers] o ON n.AgentCodeIn= o.AgentCodeIn AND o.RecStatus = 'A' WHERE n.RecordState = 'I')
		--BEGIN
		--    SET @pErrCode = 1002;
		--	SET @pErrMsg = N'ERR_OTHERS_RECORD_EXISTS'
		--	RETURN;
		--END

		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForRelated v LEFT JOIN [RollsMary].[dbo].[mAgent] m ON v.RelatedAgentCodeIn = m.wAgentCodeIn AND m.wStatus = 'A' AND m.wType = 'AGENT' WHERE m.wAgentCodeIn IS NULL)
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_RELATED_AGENT_NOT_FOUND'
			RETURN;
		END		
		
		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForRelated WHERE RollTypeCode NOT IN('MI','S'))
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_ROLLTYPECODE_INVALID'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM (
			SELECT RelatedAgentCodeIn,RollTypeCode FROM @vDataSet_TemDataForRelated WHERE RecordState = 'I'
			UNION ALL 
			SELECT RelatedAgentCodeIn,RollTypeCode FROM dbo.AgentProfileRollingRelated WHERE RecStatus = 'A' AND AgentCodeIn = @pAgentCodeIn AND RowID NOT IN (SELECT RowID FROM @vDataSet_TemDataForRelated WHERE RecordState ='D')
		) d GROUP BY RelatedAgentCodeIn,RollTypeCode HAVING COUNT(*) > 1)
		BEGIN
		    SET @pErrCode = 1002;
			SET @pErrMsg = N'ERR_RELATED_RECORD_DUPLICATION'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForRelated n LEFT JOIN [dbo].[AgentProfileRollingRelated] o ON n.RowID= o.RowID AND o.RecStatus = 'A' WHERE (n.RecordState = 'U' OR  n.RecordState = 'D')  AND o.RowID IS NULL)
		BEGIN
		    SET @pErrCode = 1002;
			SET @pErrMsg = N'ERR_RELATED_RECORD_NOT_EXISTS'
			RETURN;
		END
		
		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForCondition WHERE RollTypeGroup NOT IN('MARKER','CASH','CAPTITAL') OR CommCondition NOT IN ('CHIP_CON','CASH_CON','SHARE_CON'))
		BEGIN
		    SET @pErrCode = 1001;
			SET @pErrMsg = N'ERR_CONDITION_VALUE_INVALID'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForCondition n LEFT JOIN dbo.AgentProfileCommCondition o ON n.RowID= o.RowID AND o.RecStatus = 'A' WHERE  (n.RecordState = 'U' OR  n.RecordState = 'D') AND o.RowID IS NULL)
		BEGIN
		    SET @pErrCode = 1002;
			SET @pErrMsg = N'ERR_CONDITION_RECORD_NOT_EXISTS'
			RETURN;
		END

		IF EXISTS(SELECT 1 FROM (
			SELECT RollTypeGroup,RollingAmt FROM @vDataSet_TemDataForCondition WHERE RecordState = 'I'
			UNION ALL 
			SELECT RollTypeGroup,ToRollingAmt AS RollingAmt FROM [dbo].[AgentProfileCommCondition] WHERE RecStatus = 'A' AND AgentCodeIn = @pAgentCodeIn AND RowID NOT IN (SELECT RowID FROM @vDataSet_TemDataForCondition WHERE RecordState ='D')
		) d GROUP BY RollTypeGroup,RollingAmt HAVING COUNT(*) > 1)
		BEGIN
		    SET @pErrCode = 1002;
			SET @pErrMsg = N'ERR_CONDITION_DUPLICATION'
			RETURN;
		END	  
		      
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

		    DECLARE @sProcessXML  XML;	

            SELECT @sProcessXML =  (SELECT * FROM (
			       SELECT CompNo, CageCodeIn, AgentCodeIn = @pAgentCodeIn, ProfileTranType, RollTypeGroup = 'CAPTITAL', CommCondition = CommConditionCaptital, AdjComm = AdjCommCaptital, SharePoint = SharePointCaptital, NoSharePoint = NoSharePointCaptital, RecStatus, UpdBy, UpdDT  FROM @vDataSet_TemDataForComm 
				   UNION ALL 
				   SELECT CompNo, CageCodeIn, AgentCodeIn = @pAgentCodeIn, ProfileTranType, RollTypeGroup = 'CASH', CommCondition = CommConditionCash, AdjComm = AdjCommCash, SharePoint = SharePointCash, NoSharePoint = NoSharePointCash, RecStatus, UpdBy, UpdDT  FROM @vDataSet_TemDataForComm 
                   UNION ALL 
				   SELECT CompNo, CageCodeIn, AgentCodeIn = @pAgentCodeIn, ProfileTranType, RollTypeGroup = 'CHIP', CommCondition = CommConditionChip, AdjComm = AdjCommChip, SharePoint = SharePointChip, NoSharePoint = NoSharePointChip, RecStatus, UpdBy, UpdDT  FROM @vDataSet_TemDataForComm 
				   ) data FOR XML RAW('Record'),ROOT('DataSet'));
			EXEC [spa].[SetAgentProfileComm] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			SELECT @sProcessXML =  (SELECT o.RowID, n.CrtTimestamp, AgentCodeIn = @pAgentCodeIn, n.PointExpiryPeriod, n.PointDiscount, n.InstHavePoint, n.InstIncludeShareArchive, n.InstMthCommLocationGrp, n.CanBPlayMaxRatio, n.IsBPlaySecretPlay, n.BPlayMaxLimitMultiple, n.CreditDay, n.PenaltyRate, n.EnableAppsSetting,
			       NotifyBeforeDueDate = ISNULL(o.NotifyBeforeDueDate,0), EnableOverdueApproval = ISNULL(o.EnableOverdueApproval,'N'), ConditionOverdueDay = ISNULL(o.ConditionOverdueDay,0), ConditionOverAmout = ISNULL(o.ConditionOverAmout,0), ApproveRolling = ISNULL(o.ApproveRolling,'N'), ApproveWithdrawal = ISNULL(o.ApproveWithdrawal,'N'),
			        n.RecStatus, n.UpdBy, n.UpdDT,
			        CASE WHEN o.RowID IS NULL THEN 'I' ELSE 'U' END AS RecordState   FROM @vDataSet_TemDataForExt n
					LEFT JOIN [dbo].[AgentProfileExt] o ON o.AgentCodeIn = @pAgentCodeIn AND o.RecStatus = 'A'
		    FOR XML RAW('Record'),ROOT('DataSet'));
			EXEC [spa].[SetAgentProfileExt] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

			--SELECT @sProcessXML =  (SELECT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, UseDefaultSet, CallBeforeIOU, CreditAmt, CreditDay, ReceivePromoSMS, AllowChipInvoice, AllowWithdrawWin, NotifyRollingCash, RecStatus, UpdBy, UpdDT,
			--        RecordState  FROM @vDataSet_TemDataForOthers FOR XML RAW('Record'),ROOT('DataSet'));
			--EXEC [spa].[SetAgentProfileOthers] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
			
			SELECT @sProcessXML =  (SELECT DISTINCT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, RelatedAgentCodeIn, RollTypeCode, RecStatus, UpdBy, UpdDT,
			        RecordState  FROM @vDataSet_TemDataForRelated FOR XML RAW('Record'),ROOT('DataSet'));
			EXEC [spa].[SetAgentProfileRollingRelated] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
			
			;WITH cteAllConData AS (
			  SELECT (ROW_NUMBER() OVER (ORDER BY RollTypeGroup,ToRollingAmt)) AS RowNo ,* FROM ( 
			    SELECT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, RollTypeGroup, FromRollingAmt = 0.0, ToRollingAmt = RollingAmt, CommCondition, AdjComm, ExpiryPeriod, RecStatus, UpdBy, UpdDT, RecordState FROM @vDataSet_TemDataForCondition WHERE RecordState = 'I'
			  UNION ALL 
			    SELECT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, RollTypeGroup, FromRollingAmt = 0.0, ToRollingAmt, CommCondition, AdjComm, ExpiryPeriod, RecStatus, UpdBy, UpdDT, 'U' AS RecordState FROM [dbo].[AgentProfileCommCondition] WHERE RecStatus = 'A' AND AgentCodeIn = @pAgentCodeIn AND RowID NOT IN (SELECT RowID FROM @vDataSet_TemDataForCondition WHERE RecordState ='D')
			  ) d
			), cteInData AS (
				SELECT d1.RowID, d1.CrtTimestamp, AgentCodeIn = @pAgentCodeIn, d1.RollTypeGroup, 
					   FromRollingAmt = CASE WHEN (d2.RollTypeGroup IS NULL OR d1.RollTypeGroup <> d2.RollTypeGroup) THEN 0 ELSE d2.ToRollingAmt END, 
					   d1.ToRollingAmt, d1.CommCondition, 
					   d1.AdjComm, d1.ExpiryPeriod, d1.RecStatus, d1.UpdBy, d1.UpdDT, d1.RecordState
				FROM cteAllConData d1 
				LEFT JOIN cteAllConData d2  ON d1.RowNo = (d2.RowNo + 1)
				UNION ALL 
				SELECT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, RollTypeGroup, FromRollingAmt = 0.0, ToRollingAmt = RollingAmt, CommCondition, AdjComm, ExpiryPeriod, RecStatus, UpdBy, UpdDT, RecordState FROM @vDataSet_TemDataForCondition WHERE RecordState = 'D'
			)
			--SELECT * FROM cteInData
			SELECT @sProcessXML =  (SELECT * FROM cteInData FOR XML RAW('Record'),ROOT('DataSet'));

			--SELECT @sProcessXML =  (SELECT DISTINCT RowID, CrtTimestamp, AgentCodeIn = @pAgentCodeIn, RollTypeGroup, FromRollingAmt = 0, ToRollingAmt = RollingAmt, CommCondition, AdjComm, ExpiryPeriod, RecStatus, UpdBy, UpdDT,
			--        RecordState  FROM @vDataSet_TemDataForCondition FOR XML RAW('Record'),ROOT('DataSet'));
			EXEC [spa].[SetAgentProfileCommCondition] @sProcessXML, @pMainCompNo ,@pTestMode, @pNonceToken ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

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
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END
GO
