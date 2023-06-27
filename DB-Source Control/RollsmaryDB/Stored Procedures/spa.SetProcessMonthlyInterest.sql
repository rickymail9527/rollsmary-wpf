SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMonthlyInterest]
	/*
		版面: 月息派發管理 (Save)

	*/
	@pXML		    XML, --vwMonthlyInterest
	--LoginInfo--------------------------
	@pCageCodeIn    VARCHAR(14),
	@pCompNo        INT,
	@pInputDate		DATETIME,
	@pInputShift	VARCHAR(1) = '',
	@pPeriodCodeIn  NVARCHAR(14) = '',
	@pCounter		NVARCHAR(2) = '1',
	@pLineGrp	    NVARCHAR(10),
	--LoginInfo--------------------------

	@pIsMonthlySendInterest BIT,
	--@pNewLine	NVARCHAR(10),

	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pMainCageCodeIn VARCHAR(14),
	@pMainCounter	VARCHAR(2),
	@pNonceToken	VARCHAR(64), 
	@pRtnGuid		VARCHAR(30) = '' OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'vwMonthlyInterest', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sXMLStr				NVARCHAR(MAX),
		@sRtnRemark				NVARCHAR(2000),
		@sIsDeductBFExp			VARCHAR(1)		

	DECLARE
	--Lang------------------------------
	@lYear NVARCHAR(4) = N'年',
	@lMonth NVARCHAR(2) = N'月',
	@lCapitalM NVARCHAR(100) = N'月息單',
	@lPayment NVARCHAR(100) = N'派發',
	@lCreditTypeMonRate NVARCHAR(100) = N'月息',
	@lTenk NVARCHAR(100) = N'萬',
	@lInterestRate NVARCHAR(100) = N'利率',
	@lDeduct NVARCHAR(100) = N'扣取',
	@lPenalty NVARCHAR(100) = N'罰息',
	@lReal NVARCHAR(100) = N'實出',
	@lPoint NVARCHAR(100) = N'積分',
	@lCancel NVARCHAR(100) = N'取消'
	--@pNewLine	NVARCHAR(10) = CHAR(13) + CHAR(10)
	--Lang------------------------------	

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE  @rtn TABLE (
		RowID BIGINT,
		wTable VARCHAR(50),
		wInputRowID BIGINT,
		wCageTotal NUMERIC(18, 4),
		wGrpTotal NUMERIC(18, 4),
		wGrpAllTotal NUMERIC(18, 4)
		)
	--SELECT * FROM @rtn RETURN;

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec [spq].[GetCurrList] '', '', '', ''

	--------------------------------------------------------------------------

	Create table #sExpSummaryList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType VARCHAR(20),		-- BF_EXP, CUR_EXP, NEGPOINT_EXP, BPOINT_EXP
		wRecordRID bigint null,
		wCompNo int null,      
		wCageCodeIn VARCHAR(14) null,
        wAgentCodeIn varchar(14) ,  
		wAgentCode nvarchar(20) ,
		wCurrCode varchar(3) ,
		wFxRateLocalToHKD_Exp_OrgTran NUMERIC(12,6) default 0,
		wFxRateLocalToHKD_Exp NUMERIC(12,6) default 0,
        wExpirePeriod varchar(6),
		wExpShare_Org NUMERIC(18,4) default 0,
        wExpNonShare_Org NUMERIC(18,4) default 0,
		-----
        wExpShare NUMERIC(18,4) default 0,
        wExpNonShare NUMERIC(18,4) default 0,
        wExpShareSettle NUMERIC(18,4) default 0,
        wExpNonShareSettle NUMERIC(18,4) default 0,
		-----
        wExpShareRemain NUMERIC(18,4) default 0,
        wExpNonShareRemain NUMERIC(18,4) default 0,
		wExpShareRemain_Final NUMERIC(18,4) default 0,
        wExpNonShareRemain_Final NUMERIC(18,4) default 0,
        wDrinkGrp INT  null,
		wExpGroup varchar(10) , 
        wSubCard varchar(1) ,
        wFreeExp varchar(1) default 'N',
		wFxRateRMB NUMERIC(12,6) default 0,
		wFxRateHKD NUMERIC(12,6) default 0,
		wSettleCurrCode varchar(3) ,
		wSettleRID bigint,
		wExpTypeDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15)

		UNIQUE Clustered (wType, wAgentCodeIn, wRID)	
    );

	Create table #sSettleCurrList 
	(	
		wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
	);

	Create table #sSettleCurrPriorityList
	(
		wProcessName varchar(50),
		wType varchar(20),
		wLocationGrp_Source VARCHAR(15),
		wLocationGrp_Target VARCHAR(15),
		wCurrCode varchar(3),
		wPriority INT
	)

	Create table #sCurrList
    (	
		wTableType varchar(10) ,
		wCurr varchar(3) ,
		wCName nvarchar(20) ,
		wEName nvarchar(20) ,
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily NUMERIC(12,6) default 0,
		wGlobalPointFxRate NUMERIC(12,6) default 0,
		wToCurr varchar(3) 		
    );
	

	CREATE TABLE #sBFList 
	(
		wRowID								BIGINT,
		wCompNo								BIGINT,
		wCageCodeIn							VARCHAR(14),
		wAgentCodeIn						VARCHAR(14),
		wCurrCode							VARCHAR(3),
		wRefNo								VARCHAR(15),
		wLocationGrp						VARCHAR(15),
		wDrinkGrp							INT,
		wConfrimBFExpAmount_Point			NUMERIC(18,4) default 0,
		wConfrimBFExpAmount_Interest		NUMERIC(18,4) default 0,
		wConfrimBFExpCardAmount_Point		NUMERIC(18,4) default 0,		
		wConfrimBFExpCardAmount_Interest	NUMERIC(18,4) default 0
	)

	CREATE TABLE #sTmpMonthlyIntDtlSum (
		wAgentCodeIn			VARCHAR(14),
		wYearMth				VARCHAR(6),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wTranType				VARCHAR(20),
		wCurrCode				VARCHAR(3),
		wInterest				NUMERIC(18,4),
		wPoint					NUMERIC(18,4),
		wDeductAmt				NUMERIC(18,4),
		wSettleCurrCode			VARCHAR(3),
		wFxRate					NUMERIC(9,6),
		wRemark					NVARCHAR(200),
		wCurDateTime			DATETIME2(7),
		wRefNo					VARCHAR(15),
		wBFSettleRid			BIGINT,
		wDrinkGrp				INT,
		wProcessType			VARCHAR(20),
		wRelateKey				VARCHAR(30),
		wRelateBFRid			BIGINT
	)

	CREATE TABLE #sLoopExpDtl (
		wRowID				BIGINT,
		wRID				BIGINT,		
		wCurrCode			VARCHAR(3),
		wFxRate				NUMERIC(12,6),
		wExpShare			NUMERIC(18,4),
		wExpNonShare		NUMERIC(18,4),
		wDrinkGrp			INT
	)
	-------------------------------------------------------------------------

	DECLARE @tempEM TABLE
	(
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wShift CHAR(1), 
		wAgentCodeIn VARCHAR(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
		wCapitalTranRid BIGINT, wCustomerRid BIGINT, wCurrCode VARCHAR(3),wRefNo VARCHAR(15), wDepositDateTime DATETIME2, 
		wYearMth VARCHAR(6),wTtlRolling NUMERIC,wTtlCapitalAmount NUMERIC,wOrgPoint NUMERIC(18, 4),wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wIsPartialPoint CHAR(1),
		wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
		wTtlPenalty NUMERIC, wOrgChargePenalty numeric(18, 4),wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
		wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn VARCHAR(14), 
		wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus CHAR(1), wCrtBy BIGINT, 
		wUpdBy BIGINT, wUpdDt DATETIME2,wGuid VARCHAR(30),
		wBFExpAmount NUMERIC(18,4), wRealBFExpAmount NUMERIC(18,4), wChargeBFExpAmount NUMERIC(18,4), wConfrimBFExpAmount NUMERIC(18,4),
		wBFExpCardAmount NUMERIC(18,4),wRealBFExpCardAmount NUMERIC(18,4),wChargeBFExpCardAmount NUMERIC(18,4),wConfrimBFExpCardAmount NUMERIC(18,4)
	)

	DECLARE @tMonthlyInterest TABLE
	(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCounter VARCHAR(2),wShift char(1),wAgentCodeIn varchar(14),
	    wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	    wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	    wYearMth varchar(6),wOrgPoint NUMERIC(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	    wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	    wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	    wPenaltyID bigint,wRemark nvarchar(1000),wGuid VARCHAR(30),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	    wUpdDt datetime2(7),
		wBFExpAmount NUMERIC(18,4), wRealBFExpAmount NUMERIC(18,4), wChargeBFExpAmount NUMERIC(18,4), wConfrimBFExpAmount NUMERIC(18,4),
		wBFExpCardAmount NUMERIC(18,4),wRealBFExpCardAmount NUMERIC(18,4),wChargeBFExpCardAmount NUMERIC(18,4),wConfrimBFExpCardAmount NUMERIC(18,4)
	)


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  vwMonthlyInterest
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSetProcess
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wShift char(1),wAgentCodeIn varchar(14),
	                wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	                wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	                wYearMth varchar(6),wOrgPoint numeric(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	                wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	                wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	                wPenaltyID bigint,wRemark nvarchar(1000),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	                wUpdDt datetime2(7),wGuid VARCHAR(30),
					wBFExpAmount NUMERIC(18,4), wRealBFExpAmount NUMERIC(18,4), wChargeBFExpAmount NUMERIC(18,4), wConfrimBFExpAmount NUMERIC(18,4),
					wBFExpCardAmount NUMERIC(18,4),wRealBFExpCardAmount NUMERIC(18,4),wChargeBFExpCardAmount NUMERIC(18,4),wConfrimBFExpCardAmount NUMERIC(18,4)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	SELECT @sIsDeductBFExp = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_MONTHLYINTEREST_DEDUCTBFEXP'
	SET @sIsDeductBFExp = ISNULL(@sIsDeductBFExp, 'N')
	
	DECLARE @cRowNum bigint,@pRtnCode int,@pProcessXML XML,@pChipTranXML XML,@pIOUPenaltyXML XML,@cStatus nvarchar(1), @cYearMth VARCHAR(6);
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
  
		--Checking
  		IF ((SELECT COUNT(*) FROM #sDataSetProcess dsp
		INNER JOIN eMonthlyInterest mi 
		ON dsp.wRefNo = mi.wRefNo
		AND dsp.wYearMth = mi.wYearMth      
		WHERE (mi.wStatus = 'S' AND dsp.wStatus = 'S') 
		OR (mi.wStatus = 'P' AND dsp.wStatus = 'P') 
		OR (mi.wStatus = 'P' AND dsp.wStatus = 'A')
		OR (mi.wStatus = 'S' AND dsp.wStatus = 'P')) > 0)
		BEGIN
			SET @pErrCode = '444'
			SET @pErrMsg = N'月息不能重覆派發'
			RAISERROR (@pErrMsg, 16, 1);        
		END       

		IF	(SELECT COUNT(*) FROM #sDataSetProcess dsp) != 1
		BEGIN
			SET @pErrCode = '444'
			SET @pErrMsg = N'月息不能多於一條'
			RAISERROR (@pErrMsg, 16, 1);    
		END
		
		DECLARE cur1 CURSOR LOCAL FOR
		SELECT wRowNum
		FROM #sDataSetProcess
		OPEN cur1
		FETCH NEXT FROM cur1 INTO @cRowNum
		WHILE @@FETCH_STATUS = 0
		BEGIN	

			DELETE FROM @tempEM;
			SET @cStatus = NULL			
			
			DECLARE @guid VARCHAR(30) = dbo.fnGetGuid(@pCompNo, 'MTI');
			

			SET @pRtnGuid = @guid;

			IF (SELECT COUNT(*) FROM #sDataSetProcess WHERE wRowNum = @cRowNum AND wStatus = 'S') >  0 BEGIN 
				UPDATE #sDataSetProcess SET wGuid = @guid
				WHERE wRowNum = @cRowNum 
			END 

			SELECT @pProcessXML = 
				(SELECT 
					*
					FROM #sDataSetProcess WHERE wRowNum = @cRowNum
					FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO @tempEM
			EXEC [spa].[eMonthlyInterestProcess] @pProcessXML,@pRtnCode

			INSERT INTO @sReturnRowID
			SELECT RowID FROM @tempEM

			INSERT INTO @rtn
					( RowID,
					  wTable,
					  wInputRowID,
					  wCageTotal,
					  wGrpTotal,
					  wGrpAllTotal )
			SELECT
				te.RowID,
				'eMonthlyInterest',
				1,
				NULL,
				NULL,
				NULL
			FROM
				@tempEM AS te;
					  

			SELECT TOP 1 @cStatus = wStatus, @cYearMth = wYearMth FROM @tempEM

			DECLARE @sIsCFAgent CHAR(1) = 'N' -- OP#43415 [Mary] 更改利息類型 [不活躍]/[合資不活躍]/ [合資不達表] CF_INACTIVE,CF_NON_STANDARD

			SELECT @sIsCFAgent = CASE WHEN em.wStatus = 'A' THEN 'N' ELSE 'Y' END 
			FROM dbo.mAgent ma 
			INNER JOIN @tempEM em
			ON ma.wAgentCodeIn = em.wAgentCodeIn

			IF @sIsCFAgent = 'N'
			BEGIN
				IF EXISTS (SELECT 1 
				FROM dbo.mAgentIdentity mai
				INNER JOIN @tempEM em
				ON mai.wAgentCodeIn = em.wAgentCodeIn
				WHERE mai.wType IN ('CF_INACTIVE','CF_NON_STANDARD')
				AND mai.wValue = 'Y'
				)
				BEGIN
					SET @sIsCFAgent = 'Y'
				END
			END
						
			---------------------------------------------------------------------------------------------------------------------
			
			IF @cStatus IN ('S','T')
			BEGIN
				DECLARE @submitChipLstCount			int = 0
						,@sDebutAgentCodeIn			varchar(14)
						,@sDebutAgentCName			nvarchar(50)
						,@curDateTime				datetime= DATEADD(HOUR,8,GETUTCDATE())
						,@remark					nvarchar(2000)=''
						,@pUpdBy					BIGINT
						,@pAuthBy					BIGINT
						,@pUpdDt					DATETIME2   

				SELECT TOP 1 @sDebutAgentCodeIn = wValue FROM mSysTable WHERE wItemCode = 'MI_SYSDEBUCTACC';
				SELECT TOP 1 @sDebutAgentCName = wCName FROM mAgent WHERE wAgentCodeIn = @sDebutAgentCodeIn;
						
				--EMonthlyInterestModel To vwMonthlyInterest
				INSERT INTO @tMonthlyInterest(RowID,wAgentCodeIn,wCageCodeIn,wCounter,wCapitalAmount,wCapitalTranRid,wChargePenalty,wCompNo,wConfrimInterestAmount,wConfrimPenalty,wCrtBy,wCurDateTime,wPenaltyID,
					wCustomerRid,wDepositDateTime,wInterestAmount,wInterestDate,wPeriodCodeIn,wRealInterestAmount,wRealPenalty,wRefNo,wRemark,wShift,wStatus,wTtlPenalty,wUpdBy,wUpdDt,wAgentCName,wAgentCode_Display,
					wRate,wCurrCode,wYearMth,wTtlCapitalAmount,wTtlRolling,wPoint,wIsPartialPoint,wOrgInterestAmount,wConfrimPoint,wOrgPoint,wOrgChargePenalty,wGuid,wBFExpAmount,wRealBFExpAmount,wChargeBFExpAmount,
					wConfrimBFExpAmount,wBFExpCardAmount,wRealBFExpCardAmount,wChargeBFExpCardAmount,wConfrimBFExpCardAmount)
				SELECT TOP 1
					ISNULL(RowID, 0),
					wAgentCodeIn,
					wCageCodeIn,
					'1',
					ISNULL(wCapitalAmount, 0),
					ISNULL(wCapitalTranRid, 0),
					ISNULL(wChargePenalty, 0),
					wCompNo,
					ISNULL(wConfrimInterestAmount, 0),
					ISNULL(wConfrimPenalty, 0 ),
					ISNULL(wCrtBy, 0 ),
					ISNULL(wCurDateTime, CONVERT(DATETIME, '1900-1-1')),
					wPenaltyID,
					wCustomerRid,
					wDepositDateTime,
					ISNULL(wInterestAmount, 0),
					ISNULL(wInterestDate, CONVERT(DATETIME, '1900-1-1')),
					wPeriodCodeIn,
					ISNULL(wRealInterestAmount, 0),
					ISNULL(wRealPenalty, 0),
					wRefNo,
					wRemark = wRemark + CHAR(13) + CHAR(10)+'['+ SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '[wPenalty]' + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + ']',
					wShift,
					wStatus,
					ISNULL(wTtlPenalty, 0),
					ISNULL(wUpdBy, 0),
					ISNULL(wUpdDt, CONVERT(DATETIME, '1900-1-1')),
					wAgentCName,
					wAgentCode_Display,
					wRate,
					wCurrCode,
					wYearMth,
					wTtlCapitalAmount,
					wTtlRolling,
					wPoint,
					wIsPartialPoint,
					ISNULL(wOrgInterestAmount, 0),
					ISNULL(wConfrimPoint, 0),
					ISNULL(wOrgPoint,0),ISNULL(wOrgChargePenalty,0),wGuid,
					wBFExpAmount,
					wRealBFExpAmount,
					wChargeBFExpAmount,
					wConfrimBFExpAmount,
					wBFExpCardAmount,
					wRealBFExpCardAmount,
					wChargeBFExpCardAmount,
					wConfrimBFExpCardAmount
				FROM @tempEM t

				IF @cStatus = 'S'
				BEGIN
  
  					DECLARE @sCheckDate DATE
					DECLARE @sCheckFirstDate DATE

					SELECT @sCheckFirstDate = LEFT(emi.wYearMth, 4) + '-' + RIGHT(emi.wYearMth, 2) + '-01'
					, @sCheckDate =  DATEADD(DAY, - 1, DATEADD(MM,1,LEFT(emi.wYearMth, 4) + '-' + RIGHT(emi.wYearMth, 2) + '-01'))
					FROM @tMonthlyInterest emi 

					--Checking for Capital Amount and Interest Amount
					IF (SELECT COUNT(*) FROM @tMonthlyInterest emi
						INNER JOIN dbo.eCapitalTran ect 
						ON emi.wRefNo = ect.wRefNo
						AND ect.wTranType = 'CS'
						WHERE emi.wCapitalAmount != ect.wAmount
						--OR ROUND(emi.wCapitalAmount * (emi.wRate /100)  / 
						--CASE WHEN (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sCheckDate) + 1) > (DATEDIFF(DAY,@sCheckFirstDate ,@sCheckDate) + 1) 
						--THEN 1 ELSE (DATEDIFF(DAY,@sCheckFirstDate ,@sCheckDate) + 1)  * (DATEDIFF(DAY,CONVERT(DATE,ect.wOrgDate),@sCheckDate) + 1) END,0)  != emi.wOrgInterestAmount
						OR emi.wConfrimInterestAmount > emi.wInterestAmount
						OR emi.wAgentCodeIn != ect.wAgentCodeIn
					) > 0
					BEGIN
						SET @pErrCode = 666
						RAISERROR ('Monthly Interest data error', 16, 1);
					END
					---------------------------------------------------------------------------


					SELECT @sRtnRemark = wRemark FROM  @tMonthlyInterest            
				
					--Return Penalty-------------------------------------------------------------------------------------------------------------					
					IF (SELECT TOP 1 wConfrimPenalty FROM @tempEM) <> 0
					BEGIN

						SET @sXMLStr = '';
  
  						SELECT @sXMLStr = '<DataSet><Record 
						RowID="0" 
						wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '" 
						wCageCodeIn = "' + CAST(wCageCodeIn AS VARCHAR(14)) + '" 
						wCounter = "' + CAST(wCounter AS VARCHAR(2)) + '" 
						wCurrCode = "' + wCurrCode + '"
						wFxRate = "1"
						wPenaltyRtnAmount = "' + CAST(wConfrimPenalty AS VARCHAR(50)) + '"															
						wAgentCodeIn = "' + wAgentCodeIn + '"
						wCurDateTime = "' + CONVERT(VARCHAR, dbo.fnUTC8Now(), 21) + '"
						wDate ="' + CONVERT(VARCHAR, dbo.fnUTC8Now(), 21) + '"
						wDepositor = "' + mi.wAgentCName + '"
						wCustomerRid = "' + CONVERT(VARCHAR, wCustomerRid, 20) + '"
						wRemark = "' + '' + '"
						wSysRemark = "' + mi.wRemark + '"
						wDebutAgentCodeIn = "' + @sDebutAgentCodeIn + '"
						wMType = "IOU"
						wIOUType = "IOU"
						/>
						</DataSet>'
						,@pUpdBy = wUpdBy	
						,@pUpdDt = wUpdDt	
						FROM @tMonthlyInterest mi
						
						--SELECT @sXMLStr
						
						EXEC [spa].[SetPenaltyCentre] @sXMLStr, null, 'R', @pMainCompNo, @pMainCageCodeIn, @pMainCounter, 'N', @pUpdBy, @pAuthBy, @pUpdDt, @guid, 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnRemark OUTPUT

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
                    
					END

					-- OP#14550 月息戶口派息時自動扣除累欠消費
					IF (@sIsDeductBFExp = 'Y') BEGIN						
						DECLARE 
							@sStartRID						BIGINT,
							@sYear							VARCHAR(4),
							@sMonth							VARCHAR(2),
							@sLoopPointCommCount			INT = 0,
							@sLoopPointCommStart			INT = 0,
							@sLoopExpDtlCount				INT = 0,
							@sLoopExpDtlStart				INT = 0,
							@sCurDateTime					DATETIME2(7),
							@sDeductCardExpRatio			NUMERIC(12,6) = 0.8,
							@sPointCount					INT = 1,
							@sInterestCount					INT = 1,

							@sGExpRid						BIGINT,						
							@sGExpAgentCodeIn				VARCHAR(14),
							@sGExpCurrCode					VARCHAR(3),
							@sGExpRefNo						VARCHAR(15),
							@sGExpLocationGrp				VARCHAR(15),
							@sGExpDrinkGrp					INT,
							@sGExpConfrimBFExpAmount		NUMERIC(18,4),
							@sGExpConfrimBFExpCardAmount	NUMERIC(18,4),

							@sGExpRemain					NUMERIC(18,4),
							@sExpRid						BIGINT,
							@sExpShare						NUMERIC(18,4),
							@sExpNonShare					NUMERIC(18,4),
							@sDrinkNormalDeduct				NUMERIC(18,4),
							@sSettleFxRate					NUMERIC(12,6),
							@sSettleCurrCode				VARCHAR(3)


						SET @sYear = SUBSTRING(@cYearMth, 0, 5);
						SET @sMonth = SUBSTRING(@cYearMth, 5, 2);

						INSERT INTO #sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
						EXEC [spq].[GetMthEndCurrList] @cYearMth

						INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
						SELECT 
							sscl.wType,
							sscl.wCurrCode,
							sscl.wFxRate,
							sscl.wFxRateDivide,
							sscl.wFxRateDaily,
							sscl.wFxRateDivideDaily,
							sscl.wToCurrCode 
						FROM #sSettleCurrList sscl

						--- Create FxRate which Same Currency of From/To		
						;With cteCurr as (
							Select wCurr as wCurr, wCurr as wToCurr from #sCurrList Group by wCurr
						)
						INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)	
						Select '' as wTableType, c.wCurr, 1, 1, 1, 1, c.wToCurr
						From cteCurr c
						LEFT JOIN #sCurrList cu 
							ON cu.wCurr = c.wCurr 
							AND cu.wToCurr = c.wToCurr
						WHERE 
							cu.wCurr IS NULL
					
						UPDATE #sCurrList SET wFxRate = ISNULL(wFxRate, 1), wFxRateDivide = ISNULL(wFxRateDivide, 1)


						-- BF Expense (only have DrinkGrp=0), 當哂BFExp 無 Card Exp
						Insert into #sExpSummaryList 
								(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Exp_OrgTran, wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
								 wExpShareSettle, wExpNonShareSettle, wExpGroup, wSettleRID, wDrinkGrp, wExpTypeDeductPriority,wLocationGrp)
						Select 2, 'BF_EXP', e.RowID, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wCurrCode, e.wFxRate as wFxRateLocalToHKD_Exp_OrgTran, 
								isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) as wFxRateLocalToHKD_Exp,
								(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare_Org, 0 as wExpNonShare_Org,
								(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare, 0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 
								ISNULL(e.wExpGroup, '') as wExpGroup, 0 as wSettleRID, 0 as wDrinkGrp, null as wExpTypeDeductPriority, 
								CASE WHEN lc.wLocationGrp = 'philip01' THEN 'philip02' ELSE lc.wLocationGrp END
						From eBFTran e 
						INNER JOIN mSettlePeriod m 
							ON m.wPeriodCodeIn = e.wPeriodCodeIn
						INNER JOIN mSettlePeriod m2 
							ON m2.wPeriodCodeIn = e.wPeriodCodeIn_Process
						INNER JOIN dbo.mCompany lc 
							ON lc.wCompNo = e.wCompNo
						INNER JOIN #sCurrList cl 
							ON e.wCurrCode = cl.wCurr 
							AND wToCurr = 'HKD'
						INNER JOIN @tMonthlyInterest tmi
							ON tmi.wAgentCodeIn = e.wAgentCodeIn
						Where 
							(m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth <= @sMonth))
							AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth <= @sMonth))
							And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'

						-- Get Currency priority List
						INSERT INTO #sSettleCurrPriorityList
								( wProcessName ,
								  wType ,
								  wLocationGrp_Source ,
								  wLocationGrp_Target ,
								  wCurrCode ,
								  wPriority
								)
						SELECT mscps.wProcessName ,
							   mscps.wType ,
							   mscps.wLocationGrp_Source ,
							   mscps.wLocationGrp_Target ,
							   mscps.wCurrCode ,
							   mscps.wPriority 
						FROM dbo.mSettleCurrPrioritySet mscps
						WHERE mscps.wProcessName = 'MTH_END_SETTLE'		


						INSERT INTO #sBFList
								( wRowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wRefNo, wLocationGrp, wDrinkGrp,
									wConfrimBFExpAmount_Point, wConfrimBFExpAmount_Interest, wConfrimBFExpCardAmount_Point,
									wConfrimBFExpCardAmount_Interest )
						SELECT 
							ROW_NUMBER() OVER(ORDER BY mi.wRefNo), 
							mi.wCompNo,
							mi.wCageCodeIn,
							mi.wAgentCodeIn, 
							mi.wCurrCode, 
							mi.wRefNo, 
							mc.wLocationGrp, 
							mc.wDrinkGrp, 
							CASE WHEN mi.wConfrimBFExpAmount > (mi.wPoint - wConfrimBFExpCardAmount / @sDeductCardExpRatio) 
							THEN 
								(mi.wPoint - wConfrimBFExpCardAmount / @sDeductCardExpRatio) 
							ELSE 
								mi.wConfrimBFExpAmount 
							END, 

							CASE WHEN mi.wConfrimBFExpAmount > (mi.wPoint - wConfrimBFExpCardAmount / @sDeductCardExpRatio)  
							THEN 
								mi.wConfrimBFExpAmount - (mi.wPoint - wConfrimBFExpCardAmount / @sDeductCardExpRatio) 
							ELSE 
								0 
							END, 

							CASE WHEN mi.wConfrimBFExpCardAmount > (mi.wPoint * @sDeductCardExpRatio)
							THEN 
								mi.wPoint / @sDeductCardExpRatio - mi.wConfrimBFExpAmount 
							ELSE 
								mi.wConfrimBFExpCardAmount / @sDeductCardExpRatio
							END,						
							CASE WHEN mi.wConfrimBFExpCardAmount > (mi.wPoint * @sDeductCardExpRatio)
							THEN 
								mi.wConfrimBFExpCardAmount - (mi.wPoint * @sDeductCardExpRatio) 
							ELSE 0 END
						FROM @tMonthlyInterest mi
						INNER JOIN dbo.mCompany mc
							ON mc.wCompNo = mi.wCompNo

						BEGIN /* 本月月息積分 扣 前欠卡消費 */
							SELECT @sLoopPointCommCount = COUNT(*) FROM #sBFList
							SET @sLoopPointCommStart = 1
							WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
							BEGIN
								SELECT	
									@sGExpRid = wRowID,  
									@sGExpAgentCodeIn = wAgentCodeIn, 
									@sGExpCurrCode = wCurrCode,
									@sGExpRefNo = wRefNo,
									@sGExpLocationGrp = wLocationGrp, 
									@sGExpDrinkGrp = wDrinkGrp,
									@sGExpConfrimBFExpAmount = wConfrimBFExpAmount_Point,
									@sGExpConfrimBFExpCardAmount = wConfrimBFExpCardAmount_Point
								FROM #sBFList WHERE wRowID = @sLoopPointCommStart

								Set @sGExpRemain = @sGExpConfrimBFExpCardAmount;

								-----	
								TRUNCATE TABLE #sLoopExpDtl
								INSERT INTO #sLoopExpDtl(wRowID, wRID, wCurrCode, wFxRate, wExpShare, wExpNonShare, wDrinkGrp)
								SELECT ROW_NUMBER() OVER(ORDER BY ISNULL(sscpl.wPriority, 99), e.wRID), e.wRID, e.wCurrCode, ISNULL(scl.wFxRateDaily, 1) / ISNULL(scl.wFxRateDivideDaily, 1), (e.wExpShare - e.wExpShareSettle), 
										(e.wExpNonShare - e.wExpNonShareSettle), e.wDrinkGrp 
								From #sExpSummaryList e
								LEFT JOIN #sSettleCurrPriorityList sscpl
									ON sscpl.wType = 'POINT'
									AND sscpl.wLocationGrp_Target = @sGExpLocationGrp
									AND sscpl.wLocationGrp_Source = e.wLocationGrp
									AND sscpl.wCurrCode = e.wCurrCode
								LEFT JOIN #sCurrList scl
									ON scl.wCurr = @sGExpCurrCode
									AND scl.wToCurr = e.wCurrCode
								Where 
									e.wType='BF_EXP' 
									AND e.wFreeExp='N' 
									AND e.wExpGroup = 'UO' 
									AND e.wAgentCodeIn = @sGExpAgentCodeIn 
									AND e.wDrinkGrp = @sGExpDrinkGrp
									AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0 
								-----				
								SET @sLoopExpDtlStart = 1
								SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
								WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
								BEGIN				
									SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sSettleFxRate = wFxRate, @sSettleCurrCode = wCurrCode FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart							
									IF (@sGExpRemain = 0) BREAK;
									SET @sCurDateTime = dbo.fnUTC8Now();

									IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 0) 
									BEGIN
										SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpRemain END);
										UPDATE #sExpSummaryList SET wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct / @sDeductCardExpRatio Where wRID = @sExpRid;
								
										SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									END

									--IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 1) 
									--BEGIN
									--	SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpRemain END);
									--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
																
									--	SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									--END
									
									UPDATE #sBFList SET wConfrimBFExpCardAmount_Point = wConfrimBFExpCardAmount_Point - @sDrinkNormalDeduct / @sDeductCardExpRatio WHERE wRowID = @sLoopPointCommStart

									INSERT INTO #sTmpMonthlyIntDtlSum
												( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
													wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey, wRelateBFRid )
									SELECT 
										sesl.wAgentCodeIn, @cYearMth, sesl.wCompNo, sesl.wCageCodeIn, 'H_PointDeExp', sesl.wCurrCode, 0, 0, @sDrinkNormalDeduct,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'BF_EXP_CARD', 
										@sGExpRefNo + '_' + @cYearMth + '_P' + CAST(@sPointCount AS VARCHAR(3)), sesl.wRecordRID
									FROM #sExpSummaryList sesl
									WHERE sesl.wRID = @sExpRid

									INSERT INTO #sTmpMonthlyIntDtlSum
											( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
												wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey )
									SELECT 
										sbl.wAgentCodeIn, @cYearMth, sbl.wCompNo, sbl.wCageCodeIn, 'H_PointDeExp', sbl.wCurrCode, 0, @sDrinkNormalDeduct / @sDeductCardExpRatio, 0,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'CUR_POINT', @sGExpRefNo + '_' + @cYearMth + '_P' + CAST(@sPointCount AS VARCHAR(3))
									FROM #sBFList sbl
									WHERE sbl.wRowID = @sLoopPointCommStart

									SET @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
									SET @sPointCount = @sPointCount + 1;
								END;
		
								SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
							END;
						END

						BEGIN /* 本月月息 扣 前欠卡消費 */
							SELECT @sLoopPointCommCount = COUNT(*) FROM #sBFList
							SET @sLoopPointCommStart = 1
							WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
							BEGIN
								SELECT	
									@sGExpRid = wRowID,  
									@sGExpAgentCodeIn = wAgentCodeIn, 
									@sGExpCurrCode = wCurrCode,
									@sGExpRefNo = wRefNo,
									@sGExpLocationGrp = wLocationGrp, 
									@sGExpDrinkGrp = wDrinkGrp,
									@sGExpConfrimBFExpAmount = wConfrimBFExpAmount_Interest,
									@sGExpConfrimBFExpCardAmount = wConfrimBFExpCardAmount_Interest
								FROM #sBFList WHERE wRowID = @sLoopPointCommStart

								Set @sGExpRemain = @sGExpConfrimBFExpCardAmount;

								-----	
								TRUNCATE TABLE #sLoopExpDtl
								INSERT INTO #sLoopExpDtl(wRowID, wRID, wCurrCode, wFxRate, wExpShare, wExpNonShare, wDrinkGrp)
								SELECT ROW_NUMBER() OVER(ORDER BY ISNULL(sscpl.wPriority, 99), e.wRID), e.wRID, e.wCurrCode, ISNULL(scl.wFxRateDaily, 1) / ISNULL(scl.wFxRateDivideDaily, 1), (e.wExpShare - e.wExpShareSettle), 
										(e.wExpNonShare - e.wExpNonShareSettle), e.wDrinkGrp 
								From #sExpSummaryList e
								LEFT JOIN #sSettleCurrPriorityList sscpl
									ON sscpl.wType = 'COMM'
									AND sscpl.wLocationGrp_Target = @sGExpLocationGrp
									AND sscpl.wLocationGrp_Source = e.wLocationGrp
									AND sscpl.wCurrCode = e.wCurrCode
								LEFT JOIN #sCurrList scl
									ON scl.wCurr = @sGExpCurrCode
									AND scl.wToCurr = e.wCurrCode
								Where 
									e.wType='BF_EXP' 
									AND e.wFreeExp='N' 
									AND e.wExpGroup = 'UO' 
									AND e.wAgentCodeIn = @sGExpAgentCodeIn 
									AND e.wDrinkGrp = @sGExpDrinkGrp
									AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0 
								-----				
								SET @sLoopExpDtlStart = 1
								SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
								WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
								BEGIN				
									SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sSettleFxRate = wFxRate, @sSettleCurrCode = wCurrCode FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart							
									IF (@sGExpRemain = 0) BREAK;
									SET @sCurDateTime = dbo.fnUTC8Now();

									IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 0) 
									BEGIN
										SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpRemain END);
										UPDATE #sExpSummaryList SET wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
								
										SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									END
							
									--IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 1) 
									--BEGIN
									--	SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpRemain END);
									--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
																
									--	SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									--END

									UPDATE #sBFList SET wConfrimBFExpCardAmount_Interest = wConfrimBFExpCardAmount_Interest - @sDrinkNormalDeduct WHERE wRowID = @sLoopPointCommStart

									INSERT INTO #sTmpMonthlyIntDtlSum
												( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
													wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey, wRelateBFRid )
									SELECT 
										sesl.wAgentCodeIn, @cYearMth, sesl.wCompNo, sesl.wCageCodeIn, 'H_InterestDeExp', sesl.wCurrCode, 0, 0, @sDrinkNormalDeduct,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'BF_EXP_CARD', 
										@sGExpRefNo + '_' + @cYearMth + '_I' + CAST(@sInterestCount AS VARCHAR(3)), sesl.wRecordRID
									FROM #sExpSummaryList sesl
									WHERE sesl.wRID = @sExpRid

									INSERT INTO #sTmpMonthlyIntDtlSum
											( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
												wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey )
									SELECT 
										sbl.wAgentCodeIn, @cYearMth, sbl.wCompNo, sbl.wCageCodeIn, 'H_InterestDeExp', sbl.wCurrCode, @sDrinkNormalDeduct / @sSettleFxRate, 0, 0,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'CUR_INTEREST', @sGExpRefNo + '_' + @cYearMth + '_I' + CAST(@sInterestCount AS VARCHAR(3))
									FROM #sBFList sbl
									WHERE sbl.wRowID = @sLoopPointCommStart

									SET @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
									SET @sInterestCount = @sInterestCount + 1;
								END;
		
								SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
							END;
						END

						BEGIN /* 本月月息積分 扣 前欠消費 */
							SELECT @sLoopPointCommCount = COUNT(*) FROM #sBFList
							SET @sLoopPointCommStart = 1
							WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
							BEGIN
								SELECT	
									@sGExpRid = wRowID,  
									@sGExpAgentCodeIn = wAgentCodeIn, 
									@sGExpCurrCode = wCurrCode,
									@sGExpRefNo = wRefNo,
									@sGExpLocationGrp = wLocationGrp, 
									@sGExpDrinkGrp = wDrinkGrp,
									@sGExpConfrimBFExpAmount = wConfrimBFExpAmount_Point,
									@sGExpConfrimBFExpCardAmount = wConfrimBFExpCardAmount_Point
								FROM #sBFList WHERE wRowID = @sLoopPointCommStart

								Set @sGExpRemain = @sGExpConfrimBFExpAmount;

								-----	
								TRUNCATE TABLE #sLoopExpDtl
								INSERT INTO #sLoopExpDtl(wRowID, wRID, wCurrCode, wFxRate, wExpShare, wExpNonShare, wDrinkGrp)
								SELECT ROW_NUMBER() OVER(ORDER BY ISNULL(sscpl.wPriority, 99), e.wRID), e.wRID, e.wCurrCode, ISNULL(scl.wFxRateDaily, 1) / ISNULL(scl.wFxRateDivideDaily, 1), (e.wExpShare - e.wExpShareSettle), 
										(e.wExpNonShare - e.wExpNonShareSettle), e.wDrinkGrp 
								From #sExpSummaryList e
								LEFT JOIN #sSettleCurrPriorityList sscpl
									ON sscpl.wType = 'POINT'
									AND sscpl.wLocationGrp_Target = @sGExpLocationGrp
									AND sscpl.wLocationGrp_Source = e.wLocationGrp
									AND sscpl.wCurrCode = e.wCurrCode
								LEFT JOIN #sCurrList scl
									ON scl.wCurr = @sGExpCurrCode
									AND scl.wToCurr = e.wCurrCode
								Where 
									e.wType='BF_EXP' 
									AND e.wFreeExp='N' 
									AND e.wExpGroup != 'UO' 
									AND e.wAgentCodeIn = @sGExpAgentCodeIn 
									AND e.wDrinkGrp = @sGExpDrinkGrp
									AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0 
								-----				
								SET @sLoopExpDtlStart = 1
								SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
								WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
								BEGIN				
									SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sSettleFxRate = wFxRate, @sSettleCurrCode = wCurrCode FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart							
									IF (@sGExpRemain = 0) BREAK;
									SET @sCurDateTime = dbo.fnUTC8Now();

									IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 0) 
									BEGIN
										SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpRemain END);
										UPDATE #sExpSummaryList SET wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
								
										SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									END
							
									--IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 1) 
									--BEGIN
									--	SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpRemain END);
									--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
																
									--	SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									--END

									UPDATE #sBFList SET wConfrimBFExpAmount_Point = wConfrimBFExpAmount_Point - @sDrinkNormalDeduct WHERE wRowID = @sLoopPointCommStart

									INSERT INTO #sTmpMonthlyIntDtlSum
												( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
													wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey, wRelateBFRid )
									SELECT 
										sesl.wAgentCodeIn, @cYearMth, sesl.wCompNo, sesl.wCageCodeIn, 'H_PointDeExp', sesl.wCurrCode, 0, 0, @sDrinkNormalDeduct,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 
										'BF_EXP', @sGExpRefNo + '_' + @cYearMth + '_P' + CAST(@sPointCount AS VARCHAR(3)), sesl.wRecordRID
									FROM #sExpSummaryList sesl
									WHERE sesl.wRID = @sExpRid

									INSERT INTO #sTmpMonthlyIntDtlSum
											( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
												wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey )
									SELECT 
										sbl.wAgentCodeIn, @cYearMth, sbl.wCompNo, sbl.wCageCodeIn, 'H_PointDeExp', sbl.wCurrCode, 0, @sDrinkNormalDeduct / @sSettleFxRate, 0,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'CUR_POINT', @sGExpRefNo + '_' + @cYearMth + '_P' + CAST(@sPointCount AS VARCHAR(3))
									FROM #sBFList sbl
									WHERE sbl.wRowID = @sLoopPointCommStart

									SET @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
									SET @sPointCount = @sPointCount + 1;
								END;
		
								SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
							END;
						END

						BEGIN /* 本月月息 扣 前欠消費 */
							SELECT @sLoopPointCommCount = COUNT(*) FROM #sBFList
							SET @sLoopPointCommStart = 1
							WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
							BEGIN
								SELECT	
									@sGExpRid = wRowID,  
									@sGExpAgentCodeIn = wAgentCodeIn, 
									@sGExpCurrCode = wCurrCode,
									@sGExpRefNo = wRefNo,
									@sGExpLocationGrp = wLocationGrp, 
									@sGExpDrinkGrp = wDrinkGrp,
									@sGExpConfrimBFExpAmount = wConfrimBFExpAmount_Interest,
									@sGExpConfrimBFExpCardAmount = wConfrimBFExpCardAmount_Interest
								FROM #sBFList WHERE wRowID = @sLoopPointCommStart

								Set @sGExpRemain = @sGExpConfrimBFExpAmount;

								-----	
								TRUNCATE TABLE #sLoopExpDtl
								INSERT INTO #sLoopExpDtl(wRowID, wRID, wCurrCode, wFxRate, wExpShare, wExpNonShare, wDrinkGrp)
								SELECT ROW_NUMBER() OVER(ORDER BY ISNULL(sscpl.wPriority, 99), e.wRID), e.wRID, e.wCurrCode, ISNULL(scl.wFxRateDaily, 1) / ISNULL(scl.wFxRateDivideDaily, 1), (e.wExpShare - e.wExpShareSettle), 
										(e.wExpNonShare - e.wExpNonShareSettle), e.wDrinkGrp 
								From #sExpSummaryList e
								LEFT JOIN #sSettleCurrPriorityList sscpl
									ON sscpl.wType = 'COMM'
									AND sscpl.wLocationGrp_Target = @sGExpLocationGrp
									AND sscpl.wLocationGrp_Source = e.wLocationGrp
									AND sscpl.wCurrCode = e.wCurrCode
								LEFT JOIN #sCurrList scl
									ON scl.wCurr = @sGExpCurrCode
									AND scl.wToCurr = e.wCurrCode
								Where 
									e.wType='BF_EXP' 
									AND e.wFreeExp='N' 
									AND e.wExpGroup != 'UO' 
									AND e.wAgentCodeIn = @sGExpAgentCodeIn 
									AND e.wDrinkGrp = @sGExpDrinkGrp
									AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0 
								-----				
								SET @sLoopExpDtlStart = 1
								SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
								WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
								BEGIN				
									SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sSettleFxRate = wFxRate, @sSettleCurrCode = wCurrCode FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart		
	
									IF (@sGExpRemain = 0) BREAK;
									SET @sCurDateTime = dbo.fnUTC8Now();

									IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 0) 
									BEGIN
										SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpRemain END);
										UPDATE #sExpSummaryList SET wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
								
										SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									END
					
									--IF (@sGExpRemain > 0 And @sGExpDrinkGrp = 1) 
									--BEGIN
									--	SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpRemain END);
									--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
																
									--	SET @sGExpRemain = @sGExpRemain - @sDrinkNormalDeduct;
									--END

									UPDATE #sBFList SET wConfrimBFExpAmount_Interest = wConfrimBFExpAmount_Interest - @sDrinkNormalDeduct WHERE wRowID = @sLoopPointCommStart

									INSERT INTO #sTmpMonthlyIntDtlSum
												( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
													wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey, wRelateBFRid )
									SELECT 
										sesl.wAgentCodeIn, @cYearMth, sesl.wCompNo, sesl.wCageCodeIn, 'H_InterestDeExp', sesl.wCurrCode, 0, 0, @sDrinkNormalDeduct,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'BF_EXP', 
										@sGExpRefNo + '_' + @cYearMth + '_I' + CAST(@sInterestCount AS VARCHAR(3)), sesl.wRecordRID
									FROM #sExpSummaryList sesl
									WHERE sesl.wRID = @sExpRid

									INSERT INTO #sTmpMonthlyIntDtlSum
											( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
												wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey )
									SELECT 
										sbl.wAgentCodeIn, @cYearMth, sbl.wCompNo, sbl.wCageCodeIn, 'H_InterestDeExp', sbl.wCurrCode, @sDrinkNormalDeduct / @sSettleFxRate, 0, 0,
										@sSettleCurrCode, @sSettleFxRate, @cYearMth + N'月息', @sCurDateTime, @sGExpRefNo, 0, @sGExpDrinkGrp, 'CUR_INTEREST', @sGExpRefNo + '_' + @cYearMth + '_I' + CAST(@sInterestCount AS VARCHAR(3))
									FROM #sBFList sbl
									WHERE sbl.wRowID = @sLoopPointCommStart

									SET @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
									SET @sInterestCount = @sInterestCount + 1;
								END;
		
								SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
							END;
						END						

					END 
					------------------------------------------------------------------
  
					SET @sRtnRemark = REPLACE(@sRtnRemark,'[wPenalty]','');    
					UPDATE @tMonthlyInterest SET wRemark = @sRtnRemark    

					-- Transfer Interest				
					IF (SELECT TOP 1 wConfrimInterestAmount FROM @tempEM) <> 0 
					BEGIN

						SET @sXMLStr = '';

						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = mi.wCompNo 	
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wUpdBy	= mi.wUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= mi.wAgentCName
						,wCustomerRid = mi.wCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetProcessMonthlyInterest'	
						,wAgentCodeIn = @sDebutAgentCodeIn

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sDebutAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = mi.wCompNo
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wAmount = mi.wConfrimInterestAmount
						,wCurrCode = mi.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = mi.wCurrCode AND wToCurrCode = 'HKD')

						,wRemark = ''--wRemark 
						,wSysRemark = wRemark 

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = mi.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = mi.wCompNo
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wAmount = mi.wConfrimInterestAmount
						,wCurrCode = mi.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = mi.wCurrCode AND wToCurrCode = 'HKD')

						,wRemark = ''--wRemark 
						,wSysRemark = wRemark 

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModelDtl'), TYPE), 
							
						(SELECT 
						DtlID = '1'
						,wStoreType = 'WIN'
						,wMonthlyRowID = mi.RowID
						FROM @tMonthlyInterest mi
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = CASE WHEN @sIsCFAgent = 'Y' THEN 'STORE_C' ELSE 'STORE_C_N' END
						,wMonthlyRowID = mi.RowID
						FROM @tMonthlyInterest mi
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						--SELECT @sXMLStr
						PRINT 'Process';

						exec [spa].[SetTransferCentre] @sXMLStr,'N' ,'', 'N',@guid output,@pErrCode output,@pErrMsg OUTPUT

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;

                        EXEC spa.SetProcessUsrMonthlyInterest @guid, @pCompNo, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
                        
						-- Insert Return Table
						INSERT INTO @rtn
						SELECT ct.RowID, 'eChipTran',1, null, null, null  FROM dbo.eChipTran ct
						INNER JOIN @tMonthlyInterest mi
						ON ct.wAgentCodeIn = mi.wAgentCodeIn
						AND ct.wGuid = @guid
						AND ct.wTranType = 'CS'
					END
					ELSE
					BEGIN
						-- 零月息...都要GEN FOR SMS
						SET @sXMLStr = '';

						SET @sXMLStr = (
						SELECT -1 AS RowID
						,mi.wCompNo AS wCompNo
						,mi.wCageCodeIn AS wCageCodeIn
						,cs.wDate AS wDate
						,dbo.fnUTC8Now() AS wCurDateTime
						,cs.wShift AS wShift
						,dbo.fnUTC8Now() AS wOrgDate
						,'1' AS wCounter
						,'CS' AS wTranType
						,mi.wAgentCodeIn AS wAgentCodeIn
						,mi.wAgentCName AS wDepositor
						,'' AS wRefNo
						,mi.wCurrCode AS wChipCode
						,0 AS wCashChip
						,0 AS wNNChip
						,0 AS wCashChip_ToNew
						,0 AS wNNChip_ToNew
						,CASE WHEN @sIsCFAgent = 'Y' THEN 'WIN_C' ELSE 'WIN_C_N' END AS wStoreType
						,'B' AS wType
						--,mi.wRemark AS wRemark
						,'' AS wRemark
						,'O' AS wStatus
						,NULL AS wLastSettleDate
						,0 AS wTotSetAmt_Cash
						,0 AS wTotSetAmt_NN
						,sp.wPeriodCodeIn AS wPeriodCodeIn 
						,1 AS wPrtPage
						,1 AS wPrtRow
						,'' AS wLinkRefNo
						,@guid AS wGuid
						,@pUpdBy AS wUpdBy
						,@pUpdDt AS wUpdDt
						,0 AS wGrpTotAmt_Cash
						,'N' AS wIsInternal
						,'N' AS wIsInterest
						,'N' AS wInterestYearMth
						,@pAuthBy AS wAuthBy
						,'' AS wIOURefNo
						,mi.wCustomerRid AS wCustomerRid
						,mi.wCurrCode AS wCurrCode
						,1 AS wFxRate
						,'N' AS wIsTransfer
						,mi.wRemark AS wSysRemark
						,mi.RowID AS wMonthlyRowID 
																
						FROM @tMonthlyInterest mi
						INNER JOIN dbo.eCompShift cs
						ON mi.wCompNo = cs.wCompNo
						AND mi.wCageCodeIn = cs.wCageCodeIn
						AND cs.wComplete = 0
						INNER JOIN mSettlePeriod sp 
						ON sp.wCompNo = mi.wCompNo
						AND sp.wCageCodeIn = mi.wCageCodeIn
						AND cs.wDate between sp.wStartDate And sp.wEndDate
						FOR XML RAW('Record'), ROOT('DataSet') )

						DECLARE @sTmpChipRowID BIGINT 
						EXEC spa.SetChipTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sTmpChipRowID output,@pErrCode output,@pErrMsg output	

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
						
						INSERT INTO @rtn
						SELECT @sTmpChipRowID, 'eChipTran',1, null, null, null				                  
					END                  
				END
				ELSE
				BEGIN
					PRINT 'RollBack';
					-- RollBack
					SET @sXMLStr = '';
  
  					SELECT @guid = wGuid 
					,@pUpdBy = wUpdBy	
					,@pUpdDt = wUpdDt
					FROM @tMonthlyInterest mi

					EXEC spa.SetTransferCentreRollBack @pMainCompNo, @pMainCageCodeIn, @pMainCounter, 'MTHINT', '', @guid, 'N','Y',@pUpdBy,@pAuthBy,'','N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					--EXEC spa.SetProcessUsrMonthlyInterestRollBack @guid, @pCompNo, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT;

					--IF @pErrCode != 0
					--	BEGIN
					--		RAISERROR (@pErrMsg, 16, 1);
					--	END;    
                        
				END

				DECLARE @CustomerRid BIGINT,
						@cRowId BIGINT,
						@sRID BIGINT,
						@sUpdtBy BIGINT,
						@sCageCodeIn BIGINT = (SELECT TOP 1 wCageCodeIn FROM mCage WHERE wCompNo = 10),
						@sPeriodProcessCodeIn VARCHAR(14) = '10_' + dbo.fnGetNowPeriodYearMonth(10) + '_001',
						@sPeriodCodeIn NVARCHAR(14),
						@sDate DATETIME2,
						@sShift CHAR(1),
						@sAgentCodeIn VARCHAR(14),
						@sCurrCode VARCHAR(3),
						@sFxRate NUMERIC(12,6),
						@sAmount NUMERIC,
						@sExpireYearMth VARCHAR(6) = dbo.fnAddYearMth(dbo.fnGetNowPeriodYearMonth(10), 5)

				IF (SELECT TOP 1 wConfrimInterestAmount FROM @tempEM) <> 0 
				BEGIN					
					SELECT TOP 1  @sRowID = RowID FROM @tMonthlyInterest smi

					IF (
							SELECT COUNT(*)
							FROM @tMonthlyInterest smi
							WHERE ISNULL(wConfrimPoint, 0) != 0
								AND (
									wStatus = 'S'
									OR wStatus = 'T'
									)
							) > 0
					BEGIN

						SET @remark = REPLACE(@remark,'<wPenalty>','')
						SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList( (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi), 'HKD', dbo.fnGetNowPeriodYearMonth(10), '', '')), 0)
						
						
						-- ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi) AND wToCurrCode = 'HKD'),0)
						SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,
							@sCurrCode = wCurrCode,
							@sAmount = wConfrimPoint,
							@sUpdtBy = wUpdBy,
							@sPeriodCodeIn = '10_' + wYearMth + '_001'
						FROM @tMonthlyInterest smi

						SELECT TOP 1 @sDate = msp.wDate,
							@sShift = wShift
						FROM dbo.eCompShift msp
						WHERE wCompNo = 10
							AND DATEADD(HOUR, 8, GETUTCDATE()) BETWEEN msp.wStartDateTime AND CASE WHEN msp.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE msp.wEndDateTime END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'S'
								) > 0
						BEGIN
							EXEC spaGetRowID 10,
								'eBFTran',
								1,
								@sRID OUTPUT;

							INSERT INTO dbo.eBFTran (
								RowID,
								wCompNo,
								wCageCodeIn,
								wPeriodCodeIn,
								wDate,
								wShift,
								wCurDateTime,
								wTranNo,
								wAgentCodeIn,
								wFrAgentCodeIn,
								wCurrCode,
								wInAmt,
								wOutAmt,
								wExpirePeriod,
								wActionType,
								wItemGrp,
								wRemark,
								wTotSetAmt,
								wLastSettleDate,
								wStatus,
								wUpdBy,
								wUpdDt,
								wSettleTranNo,
								wPeriodCodeIn_Process,
								wBFRID,
								wSettleInstantTranNo,
								wFxRate,
								wInAmtHKD,
								wOutAmtHKD,
								wTotSetAmtHKD,
								wExpGroup,
								wPointType,
								wMonthlyInterestRID
								)
							VALUES (
								@sRID, -- RowID - bigint
								10, -- wCompNo - int
								@sCageCodeIn, -- wCageCodeIn - nvarchar
								@sPeriodProcessCodeIn, -- wPeriodCodeIn - nvarchar
								@sDate, -- wDate - datetime
								@sShift, -- wShift - nvarchar
								DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
								@sRID, -- wTranNo - nvarchar
								@sAgentCodeIn, -- wAgentCodeIn - nvarchar
								'', -- wFrAgentCodeIn - nvarchar
								@sCurrCode, -- wCurrCode - nvarchar
								@sAmount, -- /@sFxRate, -- wInAmt - numeric --Remark by OP#14297
								0, -- wOutAmt - numeric
								@sExpireYearMth, -- wExpirePeriod - nvarchar
								'', -- wActionType - nvarchar
								'DRINK', -- wItemGrp - nvarchar
								@remark, -- wRemark - nvarchar
								0, -- wTotSetAmt - numeric
								NULL, -- wLastSettleDate - datetime
								'O', -- wStatus - nvarchar
								@sUpdtBy, -- wUpdBy - bigint
								DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
								'', -- wSettleTranNo - nvarchar
								@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
								NULL, -- wBFRID - bigint
								'', -- wSettleInstantTranNo - nvarchar
								@sFxRate, -- wFxRate - numeric
								ISNULL(@sAmount, 0), -- wInAmtHKD - numeric
								0, -- wOutAmtHKD - numeric
								0, -- wTotSetAmtHKD - numeric
								NULL, -- wExpGroup - nvarchar,
								'MTHINT_POINT', -- wPointType - varchar
								@sRowID -- wMonthlyInterestRID - bigint
								)

								UPDATE eMonthlyInterest
								SET
									eMonthlyInterest.wPointID = @sRID -- bigint
								WHERE RowID = @sRowID
						END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'T'
								) > 0
						BEGIN
						DECLARE @sBointID BIGINT
						SELECT TOP 1 @sBointID = emi.wPointID FROM eMonthlyInterest emi WHERE emi.RowID = @sRowID
						DELETE FROM eBFTran
						WHERE RowID = @sBointID

						END
					END

					
				END
				
				IF (SELECT COUNT(*) FROM #sTmpMonthlyIntDtlSum stmids) > 0 
				BEGIN
					-- OP#14550 月息戶口派息時自動扣除累欠消費
					IF (@sIsDeductBFExp = 'Y') BEGIN
						SELECT TOP 1 @sRowID = RowID FROM @tMonthlyInterest smi

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'S'									
								) > 0
						BEGIN

							SET @remark = REPLACE(@remark,'<wPenalty>','')
							SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList( (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi), 'HKD', dbo.fnGetNowPeriodYearMonth(10), '', '')), 0)
						
												
							SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,
								@sCurrCode = wCurrCode,
								@sUpdtBy = wUpdBy,
								@sPeriodCodeIn = '10_' + wYearMth + '_001'
							FROM @tMonthlyInterest smi

							SELECT @sAmount = SUM(stmids.wPoint) FROM #sTmpMonthlyIntDtlSum stmids
							WHERE stmids.wPoint > 0

							SELECT TOP 1 @sDate = msp.wDate,
								@sShift = wShift
							FROM dbo.eCompShift msp
							WHERE wCompNo = 10
								AND DATEADD(HOUR, 8, GETUTCDATE()) BETWEEN msp.wStartDateTime AND CASE WHEN msp.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE msp.wEndDateTime END

							IF (
									SELECT COUNT(*)
									FROM @tMonthlyInterest smi
									WHERE wStatus = 'S'
									) > 0
							BEGIN
								EXEC spaGetRowID 10,
									'eBFTran',
									1,
									@sRID OUTPUT;

								INSERT INTO dbo.eBFTran (
									RowID,
									wCompNo,
									wCageCodeIn,
									wPeriodCodeIn,
									wDate,
									wShift,
									wCurDateTime,
									wTranNo,
									wAgentCodeIn,
									wFrAgentCodeIn,
									wCurrCode,
									wInAmt,
									wOutAmt,
									wExpirePeriod,
									wActionType,
									wItemGrp,
									wRemark,
									wTotSetAmt,
									wLastSettleDate,
									wStatus,
									wUpdBy,
									wUpdDt,
									wSettleTranNo,
									wPeriodCodeIn_Process,
									wBFRID,
									wSettleInstantTranNo,
									wFxRate,
									wInAmtHKD,
									wOutAmtHKD,
									wTotSetAmtHKD,
									wExpGroup,
									wPointType,
									wMonthlyInterestRID
									)
								VALUES (
									@sRID, -- RowID - bigint
									10, -- wCompNo - int
									@sCageCodeIn, -- wCageCodeIn - nvarchar
									@sPeriodProcessCodeIn, -- wPeriodCodeIn - nvarchar
									@sDate, -- wDate - datetime
									@sShift, -- wShift - nvarchar
									DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
									@sRID, -- wTranNo - nvarchar
									@sAgentCodeIn, -- wAgentCodeIn - nvarchar
									'', -- wFrAgentCodeIn - nvarchar
									@sCurrCode, -- wCurrCode - nvarchar
									@sAmount, -- /@sFxRate, -- wInAmt - numeric --Remark by OP#14297
									0, -- wOutAmt - numeric
									@sExpireYearMth, -- wExpirePeriod - nvarchar
									'', -- wActionType - nvarchar
									'DRINK', -- wItemGrp - nvarchar
									@remark, -- wRemark - nvarchar
									0, -- wTotSetAmt - numeric
									NULL, -- wLastSettleDate - datetime
									'O', -- wStatus - nvarchar
									@sUpdtBy, -- wUpdBy - bigint
									DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
									'', -- wSettleTranNo - nvarchar
									@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
									NULL, -- wBFRID - bigint
									'', -- wSettleInstantTranNo - nvarchar
									@sFxRate, -- wFxRate - numeric
									ISNULL(@sAmount, 0), -- wInAmtHKD - numeric
									0, -- wOutAmtHKD - numeric
									0, -- wTotSetAmtHKD - numeric
									NULL, -- wExpGroup - nvarchar,
									'MTHINT_POINT', -- wPointType - varchar
									@sRowID -- wMonthlyInterestRID - bigint
									)

									UPDATE eMonthlyInterest
									SET
										eMonthlyInterest.wPointID = @sRID -- bigint
									WHERE RowID = @sRowID
							END

							UPDATE stmids
							SET stmids.wRelateBFRid = @sRID
							FROM #sTmpMonthlyIntDtlSum stmids
							WHERE stmids.wPoint > 0

						
							Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BF_EXP' And wExpShareSettle >0;						
							EXEC spa.GetRowID_Mut @pMainCompNo, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
							SET @sStartRID = @sRID - (@sRecCount-1)	

							Update s set wSettleRID = s1.wRecRID
							From #sExpSummaryList s 
							inner Join 
							(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
								From #sExpSummaryList 
								Where wType='BF_EXP' And wExpShareSettle >0) as s1 on s1.wRID = s.wRID; 

							Update stmids set stmids.wBFSettleRid = sesl.wSettleRID
							From #sTmpMonthlyIntDtlSum stmids
							inner Join #sExpSummaryList sesl
								ON sesl.wRecordRID = stmids.wRelateBFRid

							Select @sRecCount = count(*)+1 From #sTmpMonthlyIntDtlSum Where wPoint > 0;						
							EXEC spa.GetRowID_Mut @pMainCompNo, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
							SET @sStartRID = @sRID - (@sRecCount-1)

							Update s set s.wBFSettleRid = s1.wRecRID
							From #sTmpMonthlyIntDtlSum s 
							inner Join 
							(Select e.wRelateKey, e.wProcessType, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wRelateKey))) as wRecRID
								From #sTmpMonthlyIntDtlSum e
								Where e.wPoint > 0) as s1 
								ON s1.wRelateKey = s.wRelateKey
								AND s1.wProcessType = s.wProcessType;


							INSERT INTO dbo.eBFTran
									( RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, wFrAgentCodeIn,
										wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, wTotSetAmt, wLastSettleDate,
										wStatus, wUpdBy, wUpdDt, wSettleTranNo, wPeriodCodeIn_Process, wBFRID, wSettleInstantTranNo, wFxRate,
										wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wGuid, wPointType, wMonthlyInterestRID, wIsTransfer )
							SELECT 
								sesl.wSettleRID, sesl.wCompNo, sesl.wCageCodeIn, @sPeriodProcessCodeIn, @sDate, @sShift, @sCurDateTime, sesl.wSettleRID, @sAgentCodeIn, '',
								@sCurrCode, 0, sesl.wExpShareSettle, '', 'ADJ', 'DRINK', '[' + @cYearMth + N'月息找前欠消息]', 0, NULL,
								'O', @sUpdtBy, @sCurDateTime, NULL, @sPeriodCodeIn, NULL, '', sesl.wFxRateLocalToHKD_Exp,
								0, 0, 0, NULL, NULL, NULL, NULL, 'N'
							FROM #sExpSummaryList sesl
							WHERE sesl.wSettleRID <> 0

							Select @sRecCount = count(*)+1 FROM #sTmpMonthlyIntDtlSum WHERE ISNULL(wRelateBFRid, 0) <> 0 AND wBFSettleRid <> 0					
							EXEC spa.GetRowID_Mut @pMainCompNo, 'eBFTranSettle',@sRecCount, @pReturnRID = @sRID output;
							SET @sStartRID = @sRID - (@sRecCount-1)

							INSERT INTO dbo.eBFTranSettle
									( RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wSettleInstantTranNo, wCurrCode,
										wFxRate, wAmountHKD, wGuid )
							SELECT 
								@sStartRID + (ROW_NUMBER() OVER (ORDER BY wBFSettleRid)), wCompNo, wCageCodeIn, wRelateBFRid, wBFSettleRid, SUM(wPoint + wDeductAmt), @sUpdtBy, @sCurDateTime, '', wSettleCurrCode,
								wFxRate, 0, NULL
							FROM #sTmpMonthlyIntDtlSum
							WHERE ISNULL(wRelateBFRid, 0) <> 0 AND wBFSettleRid <> 0
							GROUP BY
								wCompNo, wCageCodeIn, wRelateBFRid, wBFSettleRid, wSettleCurrCode, wFxRate


							;WITH cteSettle AS (
								SELECT 
									stmids.wRelateBFRid,
									SUM(stmids.wDeductAmt + stmids.wPoint) AS wSettleAmt
								FROM #sTmpMonthlyIntDtlSum stmids
								GROUP BY
									stmids.wRelateBFRid
							)
							UPDATE ebt
							SET 
								ebt.wTotSetAmt = ebt.wTotSetAmt + cs.wSettleAmt,
								ebt.wLastSettleDate = @sDate,
								ebt.wTotSetAmtHKD = (ebt.wTotSetAmt + cs.wSettleAmt) * wFxRate,
								ebt.wStatus = (CASE WHEN ebt.wTotSetAmt + cs.wSettleAmt = ebt.wInAmt THEN 'C' ELSE 'O' END)
							FROM dbo.eBFTran ebt
							INNER JOIN cteSettle cs
								ON ebt.RowID = cs.wRelateBFRid

							;WITH cteSettle AS (
								SELECT 
									stmids.wRelateBFRid,
									SUM(stmids.wDeductAmt + stmids.wPoint) AS wSettleAmt
								FROM #sTmpMonthlyIntDtlSum stmids
								GROUP BY
									stmids.wRelateBFRid
							)
							SELECT ebt.* FROM dbo.eBFTran ebt
							INNER JOIN cteSettle cs
								ON ebt.RowID = cs.wRelateBFRid
						END

						INSERT INTO dbo.eMonthlyIntDtlSum
								( wAgentCodeIn, wYearMth, wCompNo, wCageCodeIn, wTranType, wCurrCode, wInterest, wPoint, wDeductAmt,
									wSettleCurrCode, wFxRate, wRemark, wCurDateTime, wRefNo, wBFSettleRid, wDrinkGrp, wProcessType, wRelateKey )
						SELECT 
							stmids.wAgentCodeIn, stmids.wYearMth, stmids.wCompNo, stmids.wCageCodeIn, stmids.wTranType, stmids.wCurrCode,
								stmids.wInterest, stmids.wPoint, stmids.wDeductAmt, stmids.wSettleCurrCode, stmids.wFxRate, stmids.wRemark,
								stmids.wCurDateTime, stmids.wRefNo, stmids.wBFSettleRid, stmids.wDrinkGrp, stmids.wProcessType,
								stmids.wRelateKey 
						FROM #sTmpMonthlyIntDtlSum stmids
					END
				END
			END

			-- //continue to loop if the status is not 已派息
			FETCH NEXT FROM cur1 INTO @cRowNum
		END--end loop
		CLOSE cur1
		DEALLOCATE cur1


		--Update Back Status------------------------------------------------------------

		--UPDATE ioupp SET					
		--	wTotSettleAmt = (SELECT SUM(wAmount) FROM dbo.eIOUPenaltySettle WHERE wPenaltyRID = ioupp.RowID), --ioupp.wTotSettleAmt - ioup.wOutAmt,
		--	wTotSettleAmtHKD = (SELECT SUM(wAmountHKD) FROM dbo.eIOUPenaltySettle WHERE wPenaltyRID = ioupp.RowID), --(ioupp.wTotSettleAmt - ioup.wOutAmt) * ioupp.wFxRate,
		--	wLastSettleDate = null,
		--	wStatus = 'O'                    
		--FROM @tMonthlyInterest emi
		--INNER JOIN dbo.eIOUPenalty ioup
		--ON emi.wGuid = ioup.wGuid
		--INNER JOIN dbo.eIOUPenaltySettle ioups
		--ON ioup.RowID = ioups.wSettleRID
		--INNER JOIN dbo.eIOUPenalty ioupp
		--ON ioups.wPenaltyRID = ioupp.RowID
		--WHERE ioup.wOutAmt > 0 AND emi.wStatus = 'T'
		---------------------------------------------------------------------------------
		UPDATE esttr
		SET esttr.wNeedGen = 'Y'
		FROM dbo.eSettleTran_TryRun esttr
		WHERE esttr.wYearMth > @cYearMth
			AND esttr.wNeedGen <> 'Y'

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		SELECT
	        *
	    FROM
	        @rtn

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

		SET @pRtnGuid = '';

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

	IF object_id('tempdb..#sExpSummaryList') IS NOT NULL
		DROP TABLE #sExpSummaryList

	IF object_id('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	
	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate

	IF object_id('tempdb..#sSettleCurrPriorityList') IS NOT NULL
		DROP TABLE #sSettleCurrPriorityList

	IF object_id('tempdb..#sDataSetProcess') IS NOT NULL
		DROP TABLE #sDataSetProcess

	IF object_id('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF object_id('tempdb..#sBFList') IS NOT NULL
		DROP TABLE #sBFList

	IF object_id('tempdb..#sTmpMonthlyIntDtlSum') IS NOT NULL
		DROP TABLE #sTmpMonthlyIntDtlSum

	IF object_id('tempdb..#sLoopExpDtl') IS NOT NULL
		DROP TABLE #sLoopExpDtl
END		
GO
