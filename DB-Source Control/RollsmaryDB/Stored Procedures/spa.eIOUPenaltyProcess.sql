SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[eIOUPenaltyProcess]
	@pRowCompNo int,
    @pIOUPenalty xml,
	@pMode varchar(1),	-- A- Add, U- Update, D- Delete
	@pIsCageProcess varchar(1) = 'Y',	-- Y - Cage
	@pSessionInfo nvarchar(255),
	@pIsReturnUpdatedData	VARCHAR(1) = 'Y',
	@pGuid VARCHAR(30),
    @pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
    @pPenaltyRID	BIGINT = 0 OUTPUT
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  
    
	-- Keep the Last Trancount
    DECLARE @sBeginTranCount			INT
	SET @sBeginTranCount = @@trancount
    
    BEGIN TRY
		--- Temp Table
		--Create table #sIOUPenalty
		--(
		--	RowID BIGINT, wCompNo INT, wCageCodeIn NVARCHAR(10), wDate DATETIME, wShift NCHAR(1), wCurDateTime DATETIME, wPeriodCodeIn NVARCHAR(20), wTranNo NVARCHAR(15), 
		--	wAgentCodeIn varchar(18),wCurrCode NVARCHAR(5),wFxRate NUMERIC(18,4), wInAmt NUMERIC(18,4), wOutAmt NUMERIC(18,4), wSettleTranNo NVARCHAR(15), wTotSettleAmt NUMERIC(18,4), wItemType NVARCHAR(15), wRemark NVARCHAR(500), wUpdBy BIGINT, 
		--	wUpdDt DATETIME, wRefNo NVARCHAR(15), wIOURid BIGINT, wCreateDate DATETIME, wAmount NUMERIC(18,4), wCreditDays INT, wPenaltyStartDate DATETIME, wBFRemain NUMERIC(18,4), wRtnAmt NUMERIC(18,4), 
		--	wRtnDate DATETIME, wPenaltyDays INT, wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wRemainAmt NUMERIC(18,4), wDisable_Permanent SMALLINT, wDisable_Current SMALLINT, wStatus NVARCHAR(10), 
		--	wActionType NVARCHAR(10), wLastSettleDate DATETIME, wPenaltyRID BIGINT, wSystem NVARCHAR(1), wYearMth VARCHAR(6), wLastGenDate DATETIME, wMType VARCHAR(10), wSettleType VARCHAR(10)
		--);
	

		--- Declare
		DECLARE @SpecCompNo INT = '' -- 特別處理還罰息COMPNO
		declare @vProc varchar(50) = 'spa.eIOUPenaltyInsert'
		declare @wRecordState varchar(10)
		declare @sRID bigint, @sNewSettleAmt NUMERIC(18,4), @sNewSettleAmtHKD NUMERIC(18,4), @wActionType nvarchar(10), @wIOURid bigint, @wRefNo varchar(15)
		declare @sOutstandAmt NUMERIC(18,4), @sOutstandAmtHKD NUMERIC(18,4), @wAgentCodeIn varchar(14), @wPenaltyRID BIGINT, @wLastSettleDate datetime
		declare @wCompNo int, @wCageCodeIn varchar(14), @wUpdBy bigint, @wUpdDt datetime, @wMType varchar(10), @wSettleType varchar(10)
		declare @sPrevSettleAmt NUMERIC(18,4), @sPrevSettleAmtHKD NUMERIC(18,4), @sVoidPenaltyRtnRid bigint
		declare @sDefaultMainCompNo int					
		DECLARE @sDefaultMainCageCodeIn VARCHAR(14)
		declare @vDocHandle int
		declare @wCurrCode VARCHAR(3),@wFxRate NUMERIC(12,6)		
		declare @sLocationGrp varchar(15)
		DECLARE @wGuid VARCHAR(30),@wSettleCurrCode VARCHAR(3)
		
		DECLARE @sLoopCount INT,@sLoopStart INT ,@sLoopCompNo INT,@sLoopCurrCode VARCHAR(3),@sLoopFxRate NUMERIC(12,6),@sLoopFxRateHKD NUMERIC(12,6),@sLoopPenalty NUMERIC(18,4),	@sLoopPenltyRID BIGINT,
				@sLoopLocationGrp AS VARCHAR(15),@sLoopPenaltyRID BIGINT
		DECLARE @sConfrimPenalty AS NUMERIC(18,4),@sOrgConfrimPenalty AS NUMERIC(18,4)
		DECLARE @sToCurrFxRate NUMERIC(12,6)	
		DECLARE @sPenaltyRemark NVARCHAR(MAX) = '<wPenalty>'
		SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(@pRowCompNo, '')

		SELECT @sDefaultMainCageCodeIn = wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo AND mc.wCageCode = '001'

		DECLARE @sMsg NVARCHAR(200) = ''
		SELECT * INTO #sChipUpdate FROM dbo.eChipTran WHERE 1 = 0
		DECLARE @sRowID AS BIGINT,@sXMLStr	NVARCHAR(MAX)
		-----------------------------------------------------------------------------------------------------------
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pIOUPenalty	
		SELECT * INTO #tmpIOUPenaltyOrg
			From OPENXML (@vDocHandle, 'DataSet/Record', 1)
			with (
				RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATETIME, wShift CHAR(1), wCurDateTime DATETIME, wPeriodCodeIn VARCHAR(14), wTranNo VARCHAR(15), 
				wAgentCodeIn varchar(14),wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wInAmt NUMERIC(18,4), wOutAmt NUMERIC(18,4), wSettleTranNo VARCHAR(15), wTotSettleAmt NUMERIC(18,4), wItemType NVARCHAR(15), wRemark NVARCHAR(500), wUpdBy BIGINT, 
				wUpdDt DATETIME, wRefNo VARCHAR(15), wIOURid BIGINT, wCreateDate DATETIME, wAmount NUMERIC(18,4), wCreditDays INT, wPenaltyStartDate DATETIME, wBFRemain NUMERIC(18,4), wRtnAmt NUMERIC(18,4), 
				wRtnDate DATETIME, wPenaltyDays INT, wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wRemainAmt NUMERIC(18,4), wDisable_Permanent SMALLINT, wDisable_Current SMALLINT, wStatus VARCHAR(10), 
				wActionType VARCHAR(10), wLastSettleDate DATETIME, wPenaltyRID BIGINT, wSystem VARCHAR(1), wYearMth VARCHAR(6), wLastGenDate DATETIME, wMType VARCHAR(10), wSettleType VARCHAR(10),
				wInAmtHKD NUMERIC(18,4), wOutAmtHKD NUMERIC(18,4),wGuid VARCHAR(30),wSettleCurrCode VARCHAR(3))		
--select * from #tmpIOUPenalty;return;

		-- Get RowID
		
			
		
		CREATE TABLE #tmpIOUPenaltyLoop
		(
				RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATETIME, wShift CHAR(1), wCurDateTime DATETIME, wPeriodCodeIn VARCHAR(14), wTranNo VARCHAR(15), 
				wAgentCodeIn varchar(14),wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wInAmt NUMERIC(18,4), wOutAmt NUMERIC(18,4), wSettleTranNo VARCHAR(15), wTotSettleAmt NUMERIC(18,4), wItemType NVARCHAR(15), wRemark NVARCHAR(500), wUpdBy BIGINT, 
				wUpdDt DATETIME, wRefNo VARCHAR(15), wIOURid BIGINT, wCreateDate DATETIME, wAmount NUMERIC(18,4), wCreditDays INT, wPenaltyStartDate DATETIME, wBFRemain NUMERIC(18,4), wRtnAmt NUMERIC(18,4), 
				wRtnDate DATETIME, wPenaltyDays INT, wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wRemainAmt NUMERIC(18,4), wDisable_Permanent SMALLINT, wDisable_Current SMALLINT, wStatus VARCHAR(10), 
				wActionType VARCHAR(10), wLastSettleDate DATETIME, wPenaltyRID BIGINT, wSystem VARCHAR(1), wYearMth VARCHAR(6), wLastGenDate DATETIME, wMType VARCHAR(10), wSettleType VARCHAR(10),
				wInAmtHKD NUMERIC(18,4), wOutAmtHKD NUMERIC(18,4),wGuid VARCHAR(30),wSettleCurrCode VARCHAR(3)
		)


		CREATE TABLE #tmpIOUPenalty
		(
				wRowID BIGINT,RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATETIME, wShift CHAR(1), wCurDateTime DATETIME, wPeriodCodeIn VARCHAR(14), wTranNo VARCHAR(15), 
				wAgentCodeIn varchar(14),wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wInAmt NUMERIC(18,4), wOutAmt NUMERIC(18,4), wSettleTranNo VARCHAR(15), wTotSettleAmt NUMERIC(18,4), wItemType NVARCHAR(15), wRemark NVARCHAR(500), wUpdBy BIGINT, 
				wUpdDt DATETIME, wRefNo VARCHAR(15), wIOURid BIGINT, wCreateDate DATETIME, wAmount NUMERIC(18,4), wCreditDays INT, wPenaltyStartDate DATETIME, wBFRemain NUMERIC(18,4), wRtnAmt NUMERIC(18,4), 
				wRtnDate DATETIME, wPenaltyDays INT, wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wRemainAmt NUMERIC(18,4), wDisable_Permanent SMALLINT, wDisable_Current SMALLINT, wStatus VARCHAR(10), 
				wActionType VARCHAR(10), wLastSettleDate DATETIME, wPenaltyRID BIGINT, wSystem VARCHAR(1), wYearMth VARCHAR(6), wLastGenDate DATETIME, wMType VARCHAR(10), wSettleType VARCHAR(10),
				wInAmtHKD NUMERIC(18,4), wOutAmtHKD NUMERIC(18,4),wGuid VARCHAR(30),wSettleCurrCode VARCHAR(3)
		)
		----------------------------------------------------------------------------
		--Get Update Currency and Amount
		Declare @sYearMth varchar(6)
		SET @sYearMth = convert(varchar(6), getdate(), 112);
	
		--- New Penalty
		;With CurrPeriodSet as (
			SELECT * FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())
		)
		UPDATE tIOUPenalty SET wFxRate = cps.wFxRate 
			FROM 
				#tmpIOUPenaltyOrg tIOUPenalty
			inner join 
				CurrPeriodSet cps on tIOUPenalty.wCurrCode=cps.wCurr
			WHERE wInAmt > 0 or wOutAmt = 0

		--- Settle Type (ADJ)
		UPDATE t SET wFxRate = p.wFxRate 
			FROM 
				#tmpIOUPenaltyOrg t
			inner join 
				eIOUPenalty p on p.RowID = t.wPenaltyRID
			WHERE t.wPenaltyRID is not null

		--- if fxRate is null or 0
		Update t SET wFxRate = 1 FROM #tmpIOUPenaltyOrg t Where isnull(t.wFxRate, 0) In (0,1)
		----------------------------------------------------------------------------		
		
		-----------------------------------------------------------------------------------------------------------
		--- Handle Settle Tran Header (eIOUPenalty)
		Declare @sLogAddDateTime datetime, @sLogAddDateTimeLastSec datetime, @sLogRtnCode int, @sLogErrMsg nvarchar(2000)
		Declare @sContentOld nvarchar(max), @sContentNew nvarchar(max), @sOperation nvarchar(5)
		--- Process for different Mode
		SET @sPrevSettleAmt = 0;
		SET @sPrevSettleAmtHKD = 0;
		SET @sLogAddDateTime = GETDATE();
		SET @sLogAddDateTimeLastSec = DateAdd(s, -1, @sLogAddDateTime);
		
		
		
		Select @wGuid = wGuid, @wAgentCodeIn = wAgentCodeIn ,@sNewSettleAmt = wOutAmt,@wCurrCode = wCurrCode,@wMType =wMType From #tmpIOUPenaltyOrg
        
		-- Void Penalty
		SET @sVoidPenaltyRtnRid = -1;
		IF (@pIsCageProcess = 'Y' And @sNewSettleAmt<0 And @pMode = 'A') BEGIN
			SET @sVoidPenaltyRtnRid = isnull((Select wPenaltyRID From #tmpIOUPenaltyOrg),-1);
			---
			
			Update #tmpIOUPenaltyOrg Set wPenaltyRID = null;
			SET @wPenaltyRID = null;
		END
		 
			IF (ISNULL(@wGuid,'') = '') BEGIN

				Insert into #tmpIOUPenaltyLoop
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
						wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
						wRefNo, wIOURid, 
						wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
						wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
						wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode)
				Select RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn,  wCurrCode, wFxRate,
						wInAmt,wInAmt * ISNULL(wFxRate,1), wOutAmt,wOutAmt * ISNULL(wFxRate,1), wSettleTranNo, wTotSettleAmt, 
						wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, wIOURid, 
						wCreateDate, wAmount ,  wCreditDays, wPenaltyStartDate, wBFRemain , 
						 wRtnAmt ,  wRtnDate, wPenaltyDays, 
						wPenaltyRate, wCurPenalty , wRemainAmt , wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
						wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode
					From #tmpIOUPenaltyOrg
				END 
				ELSE BEGIN
					IF @sVoidPenaltyRtnRid = -1 BEGIN
						SELECT ROW_NUMBER() OVER(ORDER BY (CASE	WHEN mc.wLocationGrp='mac01' THEN 1 
								WHEN mc.wLocationGrp='philip02' OR mc.wLocationGrp ='philip01' THEN 2 ELSE 3 END),
								mc.wLocationGrp) AS wRowID, ip.wAgentCodeIn,ip.wCompNo,wLocationGrp,ip.wCurrCode,
							ISNULL(sum(ip.wCurPenalty), 0) - isnull(sum(ip.wTotSettleAmt), 0) AS wPenalty,cl.wFxRate,ip.wFxRate AS wFxRateToHKD
						INTO #tmpPenalty
						FROM eIOUPenalty ip
						LEFT JOIN mCompany mc
							ON ip.wCompNo = mc.wCompNo
						INNER join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= ip.wCurrCode AND   wToCurr = @wCurrCode
						WHERE ip.wActionType = ''
							AND ip.wDisable_Current = 0
							AND ip.wDisable_Permanent = 0
							AND wMType=@wMType
							AND wAgentCodeIn = @wAgentCodeIn
						GROUP BY ip.wAgentCodeIn,ip.wCompNo,wLocationGrp,ip.wCurrCode,cl.wFxRate,ip.wFxRate
						HAVING (isnull(SUM(ip.wCurPenalty), 0) - isnull(SUM(ip.wTotSettleAmt), 0)) <> 0
				
					SELECT @sConfrimPenalty = ISNULL(wOutAmt,0) FROM #tmpIOUPenaltyOrg 
					
				
					SELECT @sLoopCount =  COUNT(*) FROM #tmpPenalty
					SET @sLoopStart = 1
					
				--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
					WHILE @sLoopStart <= @sLoopCount AND @sLoopCount != 0
					BEGIN

						SELECT @sLoopCompNo = wCompNo, @sLoopCurrCode = wCurrCode, @sLoopFxRate = wFxRate, @sLoopPenalty = wPenalty,@sLoopFxRateHKD = wFxRateToHKD FROM #tmpPenalty WHERE wRowID = @sLoopStart

						SET @sOrgConfrimPenalty = @sConfrimPenalty
							IF @sConfrimPenalty <= 0 BREAK;
								SET @sConfrimPenalty = @sConfrimPenalty - @sLoopPenalty * @sLoopFxRate
							IF (@sConfrimPenalty > 0) BEGIN
								--print @sLoopPenalty
								
								 INSERT INTO #tmpIOUPenaltyLoop
								 (RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
									wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
									wRefNo, wIOURid, 
									wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
									wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
									wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode)
								SELECT RowID, @pRowCompNo , cast(@pRowCompNo as varchar(2))+ '00000001' , wDate , wShift , wCurDateTime , wPeriodCodeIn , wTranNo, 
								wAgentCodeIn ,@sLoopCurrCode ,@sLoopFxRateHKD , wInAmt , wInAmtHKD ,@sLoopPenalty , @sLoopPenalty * @sLoopFxRateHKD , wSettleTranNo, wTotSettleAmt, wItemType , 
								wRemark,wUpdBy,wUpdDt, wRefNo, wIOURid , wCreateDate , wAmount , wCreditDays , wPenaltyStartDate , wBFRemain , wRtnAmt , 
								wRtnDate , wPenaltyDays , wPenaltyRate , wCurPenalty , wRemainAmt , wDisable_Permanent , wDisable_Current , wStatus , 
								wActionType , wLastSettleDate , wPenaltyRID , wSystem , wYearMth , wLastGenDate , wMType , wSettleType ,
								wGuid ,wSettleCurrCode
								FROM #tmpIOUPenaltyOrg
								SELECT @sToCurrFxRate = wFxRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl WHERE wCurr =  @sLoopCurrCode AND wToCurr =@wSettleCurrCode 
								UPDATE　 #tmpIOUPenaltyLoop SET wRemark = 
										REPLACE(wRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT(@sLoopPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50)) ELSE '' END + '<wPenalty>' )
								SET @sPenaltyRemark =REPLACE(@sPenaltyRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT(@sLoopPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50)) ELSE '' END + '<wPenalty>' )
							END
							ELSE IF (@sConfrimPenalty <= 0) begin
								
  
								SET @SpecCompNo = CASE WHEN @sLoopCurrCode = 'HKD' OR @sLoopCurrCode = 'CNY' THEN @pRowCompNo ELSE @sLoopCompNo END 
                                
								 INSERT INTO #tmpIOUPenaltyLoop
								(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
									wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
									wRefNo, wIOURid, 
									wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
									wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
									wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode)
								SELECT RowID, @SpecCompNo , cast(@SpecCompNo as varchar(2))+ '00000001' , wDate , wShift , wCurDateTime , wPeriodCodeIn , wTranNo, 
								wAgentCodeIn ,@sLoopCurrCode ,@sLoopFxRateHKD , wInAmt ,wInAmtHKD ,  (@sOrgConfrimPenalty / @sLoopFxRate),
								(@sOrgConfrimPenalty / @sLoopFxRate) * @sLoopFxRateHKD ,
								wSettleTranNo, wTotSettleAmt , wItemType , wRemark , wUpdBy, 
								wUpdDt, wRefNo, wIOURid , wCreateDate , wAmount , wCreditDays , wPenaltyStartDate , wBFRemain , wRtnAmt , 
								wRtnDate , wPenaltyDays , wPenaltyRate , wCurPenalty , wRemainAmt , wDisable_Permanent , wDisable_Current , wStatus , 
								wActionType , wLastSettleDate , wPenaltyRID , wSystem , wYearMth , wLastGenDate , wMType , wSettleType ,
								wGuid,wSettleCurrCode
								 FROM #tmpIOUPenaltyOrg p

								SELECT @sToCurrFxRate = wFxRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl WHERE wCurr =  @sLoopCurrCode AND wToCurr =@wSettleCurrCode 
								UPDATE　 #tmpIOUPenaltyLoop SET wRemark = 
										REPLACE(wRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT((@sOrgConfrimPenalty / @sLoopFxRate) / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50)) ELSE '' END + '<wPenalty>' )
								SET @sPenaltyRemark =REPLACE(@sPenaltyRemark,'<wPenalty>', N' 扣減' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT((@sOrgConfrimPenalty / @sLoopFxRate) / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50))  ELSE '' END + '<wPenalty>' )
						END
                                
						SET  @sLoopStart =  @sLoopStart + 1;
					END;
					UPDATE　 #tmpIOUPenaltyLoop SET wRemark = REPLACE(wRemark,'<wPenalty>','' )
					SET @sPenaltyRemark = REPLACE(@sPenaltyRemark,'<wPenalty>','' )
				END
				ELSE BEGIN
					SELECT ROW_NUMBER() OVER(ORDER BY (wAgentCodeIn)) AS wRowID, ip.wAgentCodeIn,ip.wCompNo,wLocationGrp,ip.wCurrCode,
							ISNULL(wOutAmt, 0) * -1 AS wPenalty,cl.wFxRate,ip.wFxRate AS wFxRateToHKD,wPenaltyRID 
						INTO #tmpPenaltyCancel
						FROM eIOUPenalty ip
						LEFT JOIN mCompany mc
							ON ip.wCompNo = mc.wCompNo
						INNER join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= ip.wCurrCode AND   wToCurr = @wCurrCode
						WHERE wGuid = @wGuid
						
					
				
					SELECT @sLoopCount =  COUNT(*) FROM #tmpPenaltyCancel
					SET @sLoopStart = 1
			
				--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
					WHILE @sLoopStart <= @sLoopCount AND @sLoopCount != 0
					BEGIN
						SELECT @sLoopCompNo = wCompNo, @sLoopCurrCode = wCurrCode, @sLoopFxRate = wFxRate, @sLoopPenalty = wPenalty,@sLoopFxRateHKD = wFxRateToHKD ,@sLoopPenaltyRID = wPenaltyRID FROM #tmpPenaltyCancel WHERE wRowID = @sLoopStart
							
								SET @SpecCompNo = CASE WHEN @sLoopCurrCode = 'HKD' OR @sLoopCurrCode = 'CNY' THEN @pRowCompNo ELSE @sLoopCompNo END

								 INSERT INTO #tmpIOUPenaltyLoop
								 (RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
									wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
									wRefNo, wIOURid, 
									wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
									wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
									wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode)
								SELECT RowID, @SpecCompNo , cast(@SpecCompNo as varchar(2))+ '00000001' , wDate , wShift , wCurDateTime , wPeriodCodeIn , wTranNo, 
								wAgentCodeIn ,@sLoopCurrCode ,@sLoopFxRateHKD , wInAmt ,  wInAmtHKD,@sLoopPenalty , @sLoopPenalty * @sLoopFxRateHKD , wSettleTranNo, wTotSettleAmt , wItemType 
								, wRemark, wUpdBy, wUpdDt, wRefNo, wIOURid , wCreateDate , wAmount , wCreditDays , wPenaltyStartDate , wBFRemain , wRtnAmt , 
								wRtnDate , wPenaltyDays , wPenaltyRate , wCurPenalty , wRemainAmt , wDisable_Permanent , wDisable_Current , wStatus , 
								wActionType , wLastSettleDate , @sLoopPenaltyRID , wSystem , wYearMth , wLastGenDate , wMType , wSettleType ,
								wGuid,wSettleCurrCode
								 FROM #tmpIOUPenaltyOrg
								
							SELECT @sToCurrFxRate = wFxRate FROM dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl WHERE wCurr =  @sLoopCurrCode AND wToCurr =@wSettleCurrCode 
								UPDATE　 #tmpIOUPenaltyLoop SET wRemark = 
										REPLACE(wRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N'罸息 ' +  CONVERT(NVARCHAR,FORMAT(@sLoopPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50))  ELSE '' END + '<wPenalty>' )
								SET @sPenaltyRemark =REPLACE(@sPenaltyRemark,'<wPenalty>', N'扣減 ' + @sLoopCurrCode + N' 罸息' +  CONVERT(NVARCHAR,FORMAT(@sLoopPenalty / 10000,'#,##0.####')) +N'萬' + 
											CASE WHEN @sLoopCurrCode != @wSettleCurrCode THEN N' 兌' + @wSettleCurrCode +  N'匯率:' + CAST( @sToCurrFxRate AS VARCHAR(50)) ELSE '' END + '<wPenalty>' )
                                
						SET  @sLoopStart =  @sLoopStart + 1;
					END;
						UPDATE　 #tmpIOUPenaltyLoop SET wRemark = REPLACE(wRemark,'<wPenalty>','' )
						SET @sPenaltyRemark = REPLACE(@sPenaltyRemark,'<wPenalty>','' )
				END
					
				END
			
				
		-----------------------------------------------------------------------------------------------------------
		
-- Select @wActionType, @sNewSettleAmt, @sRiD;return;
		--- Insert Transaction
		IF @sBeginTranCount = 0
    		BEGIN transaction penalty;
	    ELSE
    		SAVE transaction penalty;
			-- check condition
			--IF (@pMode ='U' And @sNewSettleAmt = 0) begin
			--	SET @pMode = 'D' -- e.g. if change amount from 100 to 0
			--END
			--ELSE IF (@pMode = 'U' And @sPrevSettleAmt = 0) begin
			--	SET @pMode = 'A' -- e.g. if change amount from 0 to 100
			--END
			INSERT INTO 
			#tmpIOUPenalty	--
			(wRowID,RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
			wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
			wRefNo, wIOURid, 
			wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
			wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
			wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode)

			SELECT ROW_NUMBER() OVER(ORDER BY (wAgentCodeIn)) AS wRowID,RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
				wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt,
				wRefNo, wIOURid, 
				wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
				wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
				wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid,wSettleCurrCode
		
			FROM  #tmpIOUPenaltyLoop
 				

			SELECT @sLoopCount =  COUNT(*) FROM #tmpIOUPenalty
			SET @sLoopStart = 1
			
			--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
			WHILE @sLoopStart <= @sLoopCount AND @sLoopCount != 0
			BEGIN
				--- Checking (Add or Update)
			Select @sRID = RowID, @wCompNo = wCompNo, @wCageCodeIn = wCageCodeIn, @wAgentCodeIn = wAgentCodeIn, @wCurrCode = wCurrCode,@wPenaltyRID = wPenaltyRID, @wActionType = wActionType, 
			   @wIOURid = wIOURid, @wRefNo = wRefNo, @wLastSettleDate = wDate, @sNewSettleAmt = wOutAmt, @sNewSettleAmtHKD = wOutAmtHKD, 
			   @wUpdBy = wUpdBy, @wUpdDt = wUpdDt, @wMType =wMType,@wGuid = wGuid,@wSettleCurrCode = wSettleCurrCode
			From #tmpIOUPenalty  WHERE wRowID = @sLoopStart
			Set @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo=@wCompNo)
			-- Void Penalty
			SET @sVoidPenaltyRtnRid = -1;
			IF (@pIsCageProcess = 'Y' And @sNewSettleAmt<0 And @pMode = 'A') BEGIN
				SET @sVoidPenaltyRtnRid = isnull((Select wPenaltyRID From #tmpIOUPenalty  WHERE wRowID = @sLoopStart),-1);
				---
				Update #tmpIOUPenalty Set wPenaltyRID = NULL  WHERE wRowID = @sLoopStart;
				SET @wPenaltyRID = null;
			END
			IF (@pMode = 'A') begin			
			--- Get RowId for mAgent
					IF @sRID = 0 begin
						exec dbo.spaGetRowID @pRowCompNo, 'eIOUPenalty', 1, @sRID output	
						IF (isnull(@wRefNo, '') <> '') BEGIN	
							if @wMType='IOU'		
								SET @wIOURid = (Select RowID From eIOUTran Where wRefNo = @wRefNo And wTranType In ('IO','SO','CIO','PO'))
							else
								SET @wIOURid = (Select RowID From eSpecialIOUTran Where wRefNo = @wRefNo And wTranType In ('IO','SO','CIO') and wType=@wMType )
						END
						Update p Set RowID = @sRID, wTranNo = Convert(nvarchar(15), @sRID), wIOURid = @wIOURid,
									 wRemark = (CASE 
												WHEN p.wSettleType = 'INT' THEN p.wRemark
												WHEN @pIsCageProcess = 'Y' THEN 
													(CASE WHEN wOutAmt <0 THEN '[Void] ' ELSE '' END) + 
													isnull(m.wAgentCode,'') + ' ' + isnull(m.wCName,'') + N', 單號: ' + p.wRefNo + 											
													N', 歸還M息: ' + cast(((isnull(wOutAmt, 0) * (CASE WHEN wOutAmt <0 THEN -1 ELSE 1 END)) / 10000) as nvarchar(20)) + N'萬'
												ELSE p.wRemark END)
							From #tmpIOUPenalty p 
							Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn	
							 WHERE wRowID = @sLoopStart
					END
					---
					SET @sOperation = 'i';
					SET @sContentNew = (Select * from #tmpIOUPenaltyOrg FOR XML AUTO)
				END
				ELSE IF (@pMode = 'U') begin			
					--- Get Previous Settle Amt
					SET @sPrevSettleAmt = isnull((Select wOutAmt from eIOUPenalty Where RowID = @sRID), 0);
					SET @sPrevSettleAmtHKD = isnull((Select wOutAmtHKD from eIOUPenalty Where RowID = @sRID), 0);
					---
					SET @sOperation = 'u';
					SET @sContentOld = (Select * from eIOUPenalty Where RowID = @sRID FOR XML AUTO)
					SET @sContentNew = (Select * from #tmpIOUPenaltyOrg FOR XML AUTO)
					Update p Set wRemark = (CASE WHEN @pIsCageProcess = 'Y' THEN 
												isnull(m.wAgentCode,'') + ' ' + isnull(m.wCName,'') + N', 單號: ' + p.wRefNo + 										
												N', 歸還M息: ' + cast((isnull(wOutAmt, 0) / 10000) as nvarchar(20)) + N'萬'										
											ELSE p.wRemark END)
						From #tmpIOUPenalty p 
						Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn
				END
				ELSE IF (@pMode = 'D') begin
					-- Get the Delete Record base on RowID
					--Delete from #tmpIOUPenalty
					--Insert into #tmpIOUPenalty
					--	Select RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, 
		   --                    wInAmt, wOutAmt, wSettleTranNo, wTotSettleAmt, wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, wIOURid, 
		   --                    wCreateDate, wAmount, wCreditDays, wPenaltyStartDate, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, 
		   --                    wPenaltyRate, wCurPenalty, wRemainAmt, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
		   --                    wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate
					--	From eIOUPenalty Where RowID = @sRID
					---
					SET @sOperation = 'd';
					SET @sContentOld = (Select * from eIOUPenalty Where RowID = @sRID FOR XML AUTO)
					SET @sPrevSettleAmt = isnull((Select wOutAmt from #tmpIOUPenalty WHERE wRowID = @sLoopStart), 0);
					SET @sPrevSettleAmtHKD = isnull((Select wOutAmtHKD from #tmpIOUPenalty WHERE wRowID = @sLoopStart), 0);
				END
				----
				Select @sRID = RowID, @wCompNo = wCompNo, @wCageCodeIn = wCageCodeIn, @wAgentCodeIn = wAgentCodeIn, @wPenaltyRID = wPenaltyRID, @wActionType = wActionType, 
					   @wIOURid = wIOURid, @wRefNo = wRefNo, @wLastSettleDate = wDate, @sNewSettleAmt = wOutAmt, @sNewSettleAmtHKD = wOutAmtHKD,
					   @wUpdBy = wUpdBy, @wUpdDt = wUpdDt, @wMType =wMType 
					From #tmpIOUPenalty  WHERE wRowID = @sLoopStart
			if (@pMode = 'A' Or @pMode = 'U') begin	
				--- Check IOURid exist or not
				if (@pIsCageProcess = 'Y' And @wIOURid = null) begin
					set @pRtnCode = 1
					set @pErrMessage = 'IOURid must be input'
					raiserror (@pErrMessage, 11, 1)
				end

				--- Check Settle Amount >= Outstanding Amount (For Settlement)
				if (@wActionType = 'ADJ') begin
					Select @sOutstandAmt = SUM(ISNULL(wInAmt,0)-ISNULL(wTotSettleAmt,0)), @sOutstandAmtHKD = Sum(ISNULL(wInAmtHKD,0)-ISNULL(wTotSettleAmtHKD,0))  
						From eIOUPenalty 
						Where wAgentCodeIn = @wAgentCodeIn And wActionType='' and (@wIOURid is null Or wIOURid=@wIOURid) and wMType=@wMType and wCurrCode = @wCurrCode
							and wDisable_Current = 0 and wDisable_Permanent =0
	--Select @wIOURid, isnull(@sOutstandAmt,0), @sPrevSettleAmt, @sNewSettleAmt

					IF (isnull(@sOutstandAmt,0) + @sPrevSettleAmt - @sNewSettleAmt) <0  Or (isnull(@sOutstandAmtHKD,0) + @sPrevSettleAmtHKD - @sNewSettleAmtHKD) <0 begin
						set @pRtnCode = 2
						set @pErrMessage = 'Settle Amount greater than Oustanding Amount: ' + CAST(@wIOURid AS VARCHAR(20)) + ',' +
						'AGENTCODEIN: ' + @wAgentCodeIn + ', ' +
						'MTYPE: ' + @wMType + ', ' +
						'CURRCODE: ' + @wCurrCode + ', ' +
						'OUT: ' + CAST(isnull(@sOutstandAmt,0) AS VARCHAR(100)) + ', ' +
						'PRESET: ' + CAST(@sPrevSettleAmt AS VARCHAR(100)) + ', ' +
						'NEWSET: ' + CAST(@sNewSettleAmt AS VARCHAR(100)) + ', ' +
						'HKD OUT: ' + CAST(isnull(@sOutstandAmtHKD,0) AS VARCHAR(100)) + ', ' +
						'HKD PRESET: ' + CAST(@sPrevSettleAmtHKD AS VARCHAR(100)) + ', ' +
						'HKD NEWSET: ' + CAST(@sNewSettleAmtHKD AS VARCHAR(100))

						raiserror (@pErrMessage, 11, 1)
					end
				end
			end

			if (@pMode = 'A') begin		
				Insert into eIOUPenalty
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode,wFxRate,
						wInAmt,wInAmtHKD, wOutAmt,wOutAmtHKD, wSettleTranNo, wTotSettleAmt,wTotSettleAmtHKD, wItemType, wRemark, wUpdBy, wUpdDt,
						wRefNo, wIOURid, 
						wCreateDate, wAmount,wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, 
						wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
						wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,wGuid)
				Select RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn,  wCurrCode, wFxRate,
						wInAmt,wInAmt * ISNULL(wFxRate,1), wOutAmt,wOutAmt * ISNULL(wFxRate,1), wSettleTranNo, wTotSettleAmt,wTotSettleAmt * ISNULL(wFxRate,1), 
						wItemType, wRemark, wUpdBy, wUpdDt, wRefNo, wIOURid, 
						wCreateDate, wAmount , wAmount * ISNULL(wFxRate,1), wCreditDays, wPenaltyStartDate, wBFRemain , 
						wBFRemain * ISNULL(wFxRate,1), wRtnAmt , wRtnAmt * ISNULL(wFxRate,1), wRtnDate, wPenaltyDays, 
						wPenaltyRate, wCurPenalty ,wCurPenalty * ISNULL(wFxRate,1) , wRemainAmt ,  wRemainAmt * ISNULL(wFxRate,1), wDisable_Permanent, wDisable_Current, wStatus, wActionType, 
						wLastSettleDate, wPenaltyRID, wSystem, wYearMth, wLastGenDate, wMType, wSettleType,ISNULL(@pGuid,wGuid)
					From #tmpIOUPenalty  WHERE wRowID = @sLoopStart
			end	
			else if (@pMode = 'U') begin
--SELECT * FROM #tmpIOUPenalty
				Update e Set						
						wInAmt = tp.wInAmt, wOutAmt = tp.wOutAmt, 
						wInAmtHKD = (tp.wInAmt * e.wFxRate), wOutAmtHKD = (tp.wOutAmt * e.wFxRate),
						wRemark = tp.wRemark, wUpdBy = tp.wUpdBy, wUpdDt = tp.wUpdDt, 
						wDisable_Permanent = tp.wDisable_Permanent, wDisable_Current = tp.wDisable_Current
					From eIOUPenalty e 
						inner join #tmpIOUPenalty tp on tp.RowID = e.RowID
					Where e.RowID = @sRID
			end
			else if (@pMode = 'D') begin				
				Delete From eIOUPenalty Where RowID = @sRID
			end
			
			--- Add eTableLog
			exec spa.WriteTableLog @pRowCompNo, @wCageCodeIn, @wAgentCodeIn, @sRID, N'eIOUPenaltyProcess', @sContentOld, @sContentNew, @sOperation, @wUpdBy, @sLogAddDateTime, 
								   @sLogRtnCode output, @sLogErrMsg output

			--- Handle Settlement Detail (For Settlement)
			if (@wActionType = 'ADJ' And isnull(@sRID,0) != 0) begin

				IF (@sPrevSettleAmt <> @sNewSettleAmt Or @pMode = 'D') BEGIN
					
					/*** Settlement Detail Tran ***/
					-------------------------------------------------------------------------
					Declare @sSettleAmt NUMERIC(18,4), @sSettleRemainAmt NUMERIC(18,4), @cuRid bigint, @cuOutstandAmt NUMERIC(18,4), @cuSettleAmt NUMERIC(18,4), @sSettleRID bigint
					--- Delete the Original Settlement
					if (@pMode = 'U' Or @pMode = 'D') begin
						--- Handle Related Penalty Tran Header base on Settlement (eIOUPenalty)
						;With TmpSettle as (
							Select wPenaltyRID, Sum(wAmount) as wSettleAmt from eIOUPenaltySettle Where wSettleRID = @sRID and wMType=@wMType Group by wPenaltyRID
						)
						,TmpLastSettleDate as (
							Select pr.wPenaltyRID, max(pr.wSettleDate) as wLastSettleDate from vwIOUPenaltyRtn pr
								inner join TmpSettle s on s.wPenaltyRID = pr.wPenaltyRID And pr.wSettleRID != @sRID and pr.wMType=@wMType 
								Group by pr.wPenaltyRID
						)
						Update p Set wTotSettleAmt = wTotSettleAmt - s.wSettleAmt,
									 wTotSettleAmtHKD = (wTotSettleAmt - s.wSettleAmt) * wFxRate,
									 wLastSettleDate = lsd.wLastSettleDate,
									 wStatus = (CASE WHEN round(wInAmt - (wTotSettleAmt - s.wSettleAmt),0)=0 THEN 'C' ELSE 'O' END)
							From eIOUPenalty p
							inner join TmpSettle s on s.wPenaltyRID = p.RowID
							Left Join TmpLastSettleDate lsd on lsd.wPenaltyRID = p.RowID

						--- Delete eIOUPenaltySettle Tran
						Delete From eIOUPenaltySettle Where wSettleRID = @sRID
					end
					-------------------------------------------------------------------------
					--- Add or Update the New Settlement							
					if (@pMode = 'A' Or @pMode = 'U') begin
						Set @sSettleRemainAmt = @sNewSettleAmt;	 -- Assign Settle amount
						Set @sSettleAmt = 0;
						IF (@sVoidPenaltyRtnRid = -1) BEGIN	  -- Not Void
							DECLARE pen_cursor CURSOR FOR
								Select q.RowID, round(q.wInAmt - q.wTotSettleAmt, 0) as wOutstandAmt
									From eIOUPenalty q
										Left Join mCompany c on c.wCompNo=q.wCompNo
									--Where q.wAgentCodeIn = @wAgentCodeIn And q.wInAmt > 0 And round(q.wInAmt - q.wTotSettleAmt,0) > 0 
									--	  And q.wDisable_Permanent = 0 And q.wDisable_Current = 0
									--	  And (@wPenaltyRID is null Or q.RowID = @wPenaltyRID)
									--	  And (@wIOURid is null Or q.wIOURid = @wIOURid)
									--	  And q.wMType=@wMType 
									--	  And c.wLocationGrp=@sLocationGrp
								Where q.wAgentCodeIn = @wAgentCodeIn And q.wInAmt > 0 And round(q.wInAmt - q.wTotSettleAmt,0) > 0 
										  And q.wDisable_Permanent = 0 And q.wDisable_Current = 0
										  And ((@wPenaltyRID is NULL AND c.wLocationGrp=@sLocationGrp) Or q.RowID = @wPenaltyRID)
										  And ((@wIOURid is NULL AND c.wLocationGrp=@sLocationGrp) Or q.wIOURid = @wIOURid)
										  And q.wMType=@wMType 
										  AND q.wCurrCode = @wCurrCode
									Order By q.wDate
							OPEN pen_cursor;
							FETCH NEXT FROM pen_cursor INTO @cuRid, @cuOutstandAmt
							WHILE @@FETCH_STATUS = 0
							BEGIN
								if (@sSettleRemainAmt <> 0) begin
									-- Update Header
									SET @sSettleAmt = (CASE WHEN Round(@cuOutstandAmt - @sSettleRemainAmt, 0) > 0 THEN @sSettleRemainAmt ELSE @cuOutstandAmt END)
									SET @sSettleRemainAmt = @sSettleRemainAmt - @sSettleAmt;
									Update eIOUPenalty Set wTotSettleAmt = wTotSettleAmt + @sSettleAmt, wLastSettleDate = @wLastSettleDate, 
															wTotSettleAmtHKD = (wTotSettleAmt + @sSettleAmt) * wFxRate,
															wStatus = (CASE WHEN round(wInAmt - wTotSettleAmt - @sSettleAmt,0) =0 THEN 'C' ELSE 'O' END)
											Where RowID = @cuRid
									-- Add Settle Detail
									EXEC spaGetRowID @wCompNo, 'eIOUPenaltySettle', 1, @rtn = @sSettleRID output;									
									Insert into eIOUPenaltySettle
											(RowID, wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID,wCurrCode,wFxRate, wAmount,wAmountHKD, wType, wUpdBy, wUpdDt, wMType)
										Select @sSettleRID, wCompNo, wCageCodeIn, @cuRid, @sRID,wCurrCode,wFxRate, @sSettleAmt,@sSettleAmt * wFxRate, 'ADJ', wUpdBy, wUpdDt, wMType
											From #tmpIOUPenalty  WHERE wRowID = @sLoopStart
								end
								FETCH NEXT FROM pen_cursor INTO @cuRid, @cuOutstandAmt
							END;
							CLOSE pen_cursor;
							DEALLOCATE pen_cursor;
						END
						ELSE BEGIN
							DECLARE pen_cursor CURSOR FOR
								Select pd.wPenaltyRID, pd.wAmount From eIOUPenaltySettle pd Where pd.wSettleRID= @sVoidPenaltyRtnRid and pd.wMType=@wMType 
							OPEN pen_cursor;
							FETCH NEXT FROM pen_cursor INTO @cuRid, @cuSettleAmt
							WHILE @@FETCH_STATUS = 0
							BEGIN
								-- Update Header								
								Update eIOUPenalty Set wTotSettleAmt = wTotSettleAmt - @cuSettleAmt, wLastSettleDate = @wLastSettleDate, 
														wTotSettleAmtHKD = (wTotSettleAmt - @cuSettleAmt) * wFxRate,
														wStatus = (CASE WHEN round(wInAmt - wTotSettleAmt - @cuSettleAmt,0) =0 THEN 'C' ELSE 'O' END)
										Where RowID = @cuRid and wMType=@wMType 
								-- Add Settle Detail
								EXEC spaGetRowID @wCompNo, 'eIOUPenaltySettle', 1, @rtn = @sSettleRID output;
								Insert into eIOUPenaltySettle
										(RowID,wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID,wCurrCode,wFxRate, wAmount,wAmountHKD, wType, wUpdBy, wUpdDt, wMType)
									Select @sSettleRID,   wCompNo, wCageCodeIn, @cuRid, @sRID,wCurrCode,wFxRate, @cuSettleAmt * -1 , (@cuSettleAmt * -1 ) * wFxRate, 'ADJ', wUpdBy, wUpdDt, wMType
										From #tmpIOUPenalty  WHERE wRowID = @sLoopStart
								--
								FETCH NEXT FROM pen_cursor INTO @cuRid, @cuSettleAmt
							END;
							CLOSE pen_cursor;
							DEALLOCATE pen_cursor;

							
						END
					end
				
					/*** 存卡 (戶口[過期M],名[過期M息咭]) ***/
					-------------------------------------------------------------------------					
					IF (@pIsCageProcess = 'Y') BEGIN
						Declare @sIOUPenaltyeCardCodeIn nvarchar(18), @sIOUPenaltyeCardCode nvarchar(20), @sChipB_RID bigint
						Declare @sAddDate datetime, @sAddShift varchar(1), @sPeriodCodeIn as varchar(14)
						SELECT @sIOUPenaltyeCardCodeIn = s.wValue
							From mSysTable s Where wItemCode = 'IOUPENALTY_CHIPB'
						
						--------------------------------                            
	                    -- 營運- 要按日期加到不同的存卡
    	                IF @wMType = 'Y' BEGIN
        	            	SET @sIOUPenaltyeCardCodeIn = @sIOUPenaltyeCardCodeIn;
                            DECLARE @sSIOUCheckOutDateTime DATETIME2
                            
                            SELECT @sSIOUCheckOutDateTime = wCheckOutDatetime FROM eSpecialIOUTran WHERE RowID = @wIOURid
                            
                            -- 營運卡
                            IF @sSIOUCheckOutDateTime IS NULL OR @sSIOUCheckOutDateTime >= '20140301' BEGIN                            	
								SELECT @sIOUPenaltyeCardCodeIn = wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB01'
                            END
                            -- 太股3388
                            ELSE IF @sSIOUCheckOutDateTime BETWEEN '20131201' AND '20140228' BEGIN                            	
								SELECT @sIOUPenaltyeCardCodeIn = wValue FROM mSysTable WHERE wItemCode = 'IOU_Y_CHIPB02'
                            END
                            -- 華1
                            ELSE
								SELECT @sIOUPenaltyeCardCodeIn = wValue from mSysTable where wItemCode = 'IOUPENALTY_F_CHIPB'
            	        END

						--------------------------------
						-- 海外 (use 華1 card only)
    	                IF @wMType = 'F' BEGIN
                            -- 華1
							SELECT @sIOUPenaltyeCardCodeIn = wValue from mSysTable where wItemCode = 'IOUPENALTY_F_CHIPB'                  	
            	        END

						--------------------------------
						--現金M
						IF @wMType = 'CH' BEGIN
                            -- 基金公司利息
							SELECT @sIOUPenaltyeCardCodeIn = wValue from mSysTable where wItemCode = 'IOUPENALTY_CH_CHIPB'                  	
            	        END


						SELECT @sIOUPenaltyeCardCode = m.wCName
							From mAgent m Where m.wAgentCodeIn = @sIOUPenaltyeCardCodeIn;

						--------------------------------
						Select top 1 @sAddDate = wDate, @sAddShift = wShift 
							From eCompShift where wCompNo = @wCompNo And @sLogAddDateTime Between wStartDateTime And isnull(wEndDateTime, GetDate())
							Order by wDate desc, wShift desc
						Select top 1 @sPeriodCodeIn = wPeriodCodeIn 
							From mSettlePeriod Where wCompNo = @sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And @sAddDate between wStartDate And wEndDate
							Order by wYear desc, wMonth desc
						------
						IF (isnull(@sIOUPenaltyeCardCodeIn, '') = '') BEGIN
							set @pRtnCode = 3
							set @pErrMessage = N'過期M息咭不存在'
							raiserror (@pErrMessage, 11, 1)
						END
						-------------------------------------------------------------------------
						--- Delete the Original Settlement
						IF (@pMode = 'U' 
						--handle in TransferCentre RollBack
						--Or (@pMode = 'D' And @sPrevSettleAmt <>0)
						) BEGIN
							--EXEC spaGetRowID @wCompNo, 'eChipTran', 1, @rtn = @sChipB_RID output;
							--Insert into eChipTran
							--		(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
							--			wAgentCodeIn ,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
							--			wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
							--			wPrtPage, wPrtRow, wLinkRefNo, wGuid, wGuidType, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
							--			wInterestYearMth, wAuthBy, wIOURefNo, wIsTransfer)
							--	Select @sChipB_RID, p.wCompNo, p.wCageCodeIn, @sAddDate, @sLogAddDateTimeLastSec, @sAddShift, @sLogAddDateTimeLastSec, '1', 'CR',
							--		   --@sIOUPenaltyeCardCodeIn,p.wCurrCode,p.wFxRate, @sIOUPenaltyeCardCode, '', 'HKD', @sPrevSettleAmt,
							--		    @sIOUPenaltyeCardCodeIn,CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wCurrCode ELSE p.wSettleCurrCode END,
							--		   CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wFxRate ELSE  cl2.wFxRate END,
							--		    @sIOUPenaltyeCardCode, '', 'HKD',CASE WHEN ISNULL(p.wGuid,'') = '' THEN  @sPrevSettleAmt ELSE @sPrevSettleAmt * cl.wFxRate END ,
							--		    0, 0, 0,
							--		   'STORE_C', 'B', (N'[取消] '+ m.wAgentCode + ' ' + m.wCName + N', 單號: ' + p.wRefNo + 
							--					N', 歸還M息: ' + dbo.FormatNumber((isnull(@sPrevSettleAmt, 0) / 10000), DEFAULT, 0) + N'萬') as wRemark,
							--		   'O', null, 0 as wTotSetAmt_Cash, 0 as wTotSetAmt_NN, @sPeriodCodeIn, 0 as wPrtPage, 0 as wPrtRow, null as wLinkRefNo, 
							--		   Convert(nvarchar(17), @sRID) as wGuid, 'IOUPENALTY', p.wUpdBy, @sLogAddDateTimeLastSec, 0, 'N', 'N', '' as wInterestYearMth, null, null, 'N'
							--	From #tmpIOUPenalty p
							--		Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn		
							--		LEFT join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= p.wCurrCode AND   cl.wToCurr = ISNULL(wSettleCurrCode,'HKD')
							--		LEFT join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl2 ON cl2.wCurr= ISNULL(wSettleCurrCode,'HKD') AND   cl2.wToCurr = 'HKD'		
							--	 WHERE wRowID = @sLoopStart
								DELETE FROM #sChipUpdate

								INSERT INTO #sChipUpdate
									( rowID,wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
										wAgentCodeIn ,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
										wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
										wPrtPage, wPrtRow, wLinkRefNo, wGuid, wGuidType, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
										wInterestYearMth, wAuthBy, wIOURefNo, wIsTransfer,wLocTotAmt_Win,wTotAmt_Store,wGrpTotAmt_Store,wLocTotAmt_Store,wTotAmt_Win,wGrpTotAmt_Win)
								Select  0,p.wCompNo, p.wCageCodeIn, @sAddDate, @sLogAddDateTimeLastSec, @sAddShift, @sLogAddDateTimeLastSec, '1', 'CR',
									   --@sIOUPenaltyeCardCodeIn,p.wCurrCode,p.wFxRate, @sIOUPenaltyeCardCode, '', 'HKD', @sPrevSettleAmt,
									    @sIOUPenaltyeCardCodeIn,
										p.wCurrCode, --CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wCurrCode ELSE p.wSettleCurrCode END,
									    p.wFxRate, --CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wFxRate ELSE  cl2.wFxRate END,
									    @sIOUPenaltyeCardCode, '', 'HKD',CASE WHEN ISNULL(p.wGuid,'') = '' THEN  @sPrevSettleAmt ELSE @sPrevSettleAmt / cl2.wFxRate END ,
									    0, 0, 0,
									   'STORE_C', 'B', (N'[取消] '+ m.wAgentCode + ' ' + m.wCName + N', 單號: ' + p.wRefNo + 
												N', 歸還M息: ' + dbo.FormatNumber((isnull(@sPrevSettleAmt, 0) / 10000), DEFAULT, 0) + N'萬') as wRemark,
									   'O', null, 0 as wTotSetAmt_Cash, 0 as wTotSetAmt_NN, @sPeriodCodeIn, 0 as wPrtPage, 0 as wPrtRow, null as wLinkRefNo, 
									   Convert(nvarchar(17), @sRID) as wGuid, 'IOUPENALTY', p.wUpdBy, @sLogAddDateTimeLastSec, 0, 'N', 'N', '' as wInterestYearMth, null, null, 'N',0,0,0,0,0,0
								From #tmpIOUPenalty p
									Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn		
									LEFT join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= p.wCurrCode AND   cl.wToCurr = ISNULL(wSettleCurrCode,'HKD')
									LEFT join dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl2 ON cl2.wCurr= ISNULL(wSettleCurrCode,'HKD') AND   cl2.wToCurr = 'HKD'		
								 WHERE wRowID = @sLoopStart

								 SELECT @sXMLStr = (SELECT * 
								FROM #sChipUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));

								--------------------EXEC UPDATE CHIP TRAN--------------------------
								EXEC spa.SetChipTran @sXMLStr,'I',@pRowCompNo,'','N',@sRowID OUTPUT,@pRtnCode OUTPUT,@pErrMessage OUTPUT


						END
						-------------------------------------------------------------------------
						--- Add Settle Amt to Internal 存卡 (For Cage Process Only), 
						--- if @sNewSettleAmt < 0 then void				
						IF ((@pMode = 'A' OR @pMode = 'U') AND @sNewSettleAmt <> 0) BEGIN
							--EXEC spaGetRowID @wCompNo, 'eChipTran', 1, @rtn = @sChipB_RID output;
							--Insert into eChipTran
							--		(RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
							--			wAgentCodeIn ,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
							--			wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
							--			wPrtPage, wPrtRow, wLinkRefNo, wGuid, wGuidType, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
							--			wInterestYearMth, wAuthBy, wIOURefNo, wIsTransfer)
							--	Select @sChipB_RID, p.wCompNo, p.wCageCodeIn, @sAddDate, @sLogAddDateTime, @sAddShift, @sLogAddDateTime, '1', 
							--		   (CASE WHEN @sNewSettleAmt < 0 THEN 'CR' ELSE 'CS' END),
							--		   --@sIOUPenaltyeCardCodeIn,p.wCurrCode,p.wFxRate, @sIOUPenaltyeCardCode, '', 'HKD', @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END), 0, 0, 0,
							--		    @sIOUPenaltyeCardCodeIn,CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wCurrCode ELSE p.wSettleCurrCode END,
							--		    CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wFxRate ELSE  cl2.wFxRate END, 
							--			@sIOUPenaltyeCardCode, '', 'HKD',
							--			CASE WHEN ISNULL(p.wGuid,'') = '' THEN   @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END) ELSE ( @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END)) * cl.wFxRate END
							--			, 0, 0, 0,
							--		   'STORE_C', 'B', 
							--		   (CASE WHEN p.wSettleType = 'INT' THEN p.wRemark 
							--				 ELSE ((CASE WHEN @sNewSettleAmt < 0 THEN '[Void] ' ELSE '' END) + 
							--					m.wAgentCode + ' ' + m.wCName + N', 單號: ' + p.wRefNo + 
							--					N', 歸還M息: ' + dbo.FormatNumber(((isnull(@sNewSettleAmt, 0) * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END)) / 10000), DEFAULT, 0) + N'萬')
							--			END) as wRemark,
							--		   'O', null, 0 as wTotSetAmt_Cash, 0 as wTotSetAmt_NN, @sPeriodCodeIn, 0 as wPrtPage, 0 as wPrtRow, null as wLinkRefNo, 
							--		   Convert(nvarchar(17), @sRID) as wGuid, 'IOUPENALTY', p.wUpdBy, @sLogAddDateTime, 0, 'N', 'N', '' as wInterestYearMth, null, null, 'N'
							--	From #tmpIOUPenalty p
							--		Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn		
							--		LEFT JOIN dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= p.wCurrCode AND   cl.wToCurr = ISNULL(wSettleCurrCode,'HKD')
							--		LEFT JOIN dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl2 ON cl2.wCurr= ISNULL(wSettleCurrCode,'HKD') AND   cl2.wToCurr = 'HKD'				
							--	 WHERE wRowID = @sLoopStart

								DELETE FROM #sChipUpdate
								INSERT INTO #sChipUpdate
									(rowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, 
										wAgentCodeIn ,wCurrCode,wFxRate, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, 
										wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, 
										wPrtPage, wPrtRow, wLinkRefNo, wGuid, wGuidType, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, 
										wInterestYearMth, wAuthBy, wIOURefNo, wIsTransfer,wLocTotAmt_Win,wTotAmt_Store,wGrpTotAmt_Store,wLocTotAmt_Store,wTotAmt_Win,wGrpTotAmt_Win)
								SELECT 0, p.wCompNo, p.wCageCodeIn, @sAddDate, @sLogAddDateTime, @sAddShift, @sLogAddDateTime, '1', 
									   (CASE WHEN @sNewSettleAmt < 0 THEN 'CR' ELSE 'CS' END),
									   --@sIOUPenaltyeCardCodeIn,p.wCurrCode,p.wFxRate, @sIOUPenaltyeCardCode, '', 'HKD', @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END), 0, 0, 0,
									    @sIOUPenaltyeCardCodeIn, 
										p.wCurrCode, -- CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wCurrCode ELSE p.wSettleCurrCode END,
									    p.wFxRate, --CASE WHEN ISNULL(p.wGuid,'') = '' THEN  p.wFxRate ELSE  cl2.wFxRate END, 
										@sIOUPenaltyeCardCode, '', 'HKD',
										CASE WHEN ISNULL(p.wGuid,'') = '' THEN   @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END) ELSE ( @sNewSettleAmt * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END)) / cl2.wFxRate END
										, 0, 0, 0,
									   'STORE_C', 'B', 
									   (CASE WHEN p.wSettleType = 'INT' THEN p.wRemark 
											 ELSE ((CASE WHEN @sNewSettleAmt < 0 THEN '[Void] ' ELSE '' END) + 
												m.wAgentCode + ' ' + m.wCName + N', 單號: ' + p.wRefNo + 
												N', 歸還M息: ' + dbo.FormatNumber(((isnull(@sNewSettleAmt, 0) * (CASE WHEN @sNewSettleAmt < 0 THEN -1 ELSE 1 END)) / 10000), DEFAULT, 0) + N'萬')
										END) as wRemark,
									   'O', null, 0 as wTotSetAmt_Cash, 0 as wTotSetAmt_NN, @sPeriodCodeIn, 0 as wPrtPage, 0 as wPrtRow, null as wLinkRefNo, 
									   ISNULL(@pGuid,Convert(nvarchar(17), @sRID)) as wGuid, 'IOUPENALTY', p.wUpdBy, @sLogAddDateTime, 0, 'N', 'N', '' as wInterestYearMth, null, null, 'N',0,0,0,0,0,0
								From #tmpIOUPenalty p
									Left Join mAgent m on m.wAgentCodeIn = p.wAgentCodeIn		
									LEFT JOIN dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl ON cl.wCurr= p.wCurrCode AND   cl.wToCurr = ISNULL(wSettleCurrCode,'HKD')
									LEFT JOIN dbo.fnGetCurrListByDate('','', dbo.fnUTC8Now()) cl2 ON cl2.wCurr= ISNULL(wSettleCurrCode,'HKD') AND   cl2.wToCurr = 'HKD'				
								 WHERE wRowID = @sLoopStart
								 

								SELECT @sXMLStr = (SELECT * 
								FROM #sChipUpdate
								FOR XML RAW('Record'), ROOT('DataSet'));

								--------------------EXEC UPDATE CHIP TRAN--------------------------
								EXEC spa.SetChipTran @sXMLStr,'I',@pRowCompNo,'','N',@sRowID output,@pRtnCode output,@pErrMessage output
						END 
					END
				END
			END
		SET  @sLoopStart =  @sLoopStart + 1;
		END;            
		IF (@sBeginTranCount = 0)
			COMMIT

		/************************************************/
		/* RESULT */
		
		if (@pMode = 'A' Or @pMode = 'U') begin
			IF (@pIsReturnUpdatedData = 'Y') BEGIN
				Select a.RowID, a.wCompNo, a.wCageCodeIn, a.wDate, a.wShift, a.wCurDateTime, a.wPeriodCodeIn, a.wTranNo, a.wAgentCodeIn,a.wCurrCode,wFxRate, a.wInAmt,a.wInAmtHKD, 
					   a.wOutAmt,wOutAmtHKD, a.wSettleTranNo, a.wTotSettleAmt,a.wTotSettleAmtHKD, a.wItemType, a.wRemark, a.wUpdBy, a.wUpdDt, a.wRefNo, a.wIOURid, a.wCreateDate, 
					   a.wAmount,a.wAmountHKD, a.wCreditDays, a.wPenaltyStartDate, a.wBFRemain,a.wBFRemainHKD, a.wRtnAmt,a.wRtnAmtHKD, a.wRtnDate, a.wPenaltyDays, a.wPenaltyRate, a.wCurPenalty, 
					   a.wCurPenaltyHKD,a.wRemainAmt,a.wRemainAmtHKD, a.wDisable_Permanent, a.wDisable_Current, a.wStatus, a.wActionType, a.wLastSettleDate, a.wPenaltyRID, a.wSystem, 
					   a.wYearMth, a.wLastGenDate,@sPenaltyRemark AS wPenaltyRemark
				FROM [dbo].[eIOUPenalty] as a 
				where RowID = @sRID
			END 
            SET @pPenaltyRID = @sRID
			
		end
		else BEGIN
			IF (@pIsReturnUpdatedData = 'Y') BEGIN
		
				Select a.RowID, a.wCompNo, a.wCageCodeIn, a.wDate, a.wShift, a.wCurDateTime, a.wPeriodCodeIn, a.wTranNo, a.wAgentCodeIn, a.wCurrCode,a.wFxRate,a.wInAmt,
	 
					   a.wOutAmt, a.wSettleTranNo, a.wTotSettleAmt, a.wItemType, a.wRemark, a.wUpdBy, a.wUpdDt, a.wRefNo, a.wIOURid, a.wCreateDate, 
					   a.wAmount, a.wCreditDays, a.wPenaltyStartDate, a.wBFRemain, a.wRtnAmt, a.wRtnDate, a.wPenaltyDays, a.wPenaltyRate, a.wCurPenalty
					   , a.wRemainAmt, a.wDisable_Permanent, a.wDisable_Current, a.wStatus, a.wActionType, a.wLastSettleDate, a.wPenaltyRID, a.wSystem, 
					   a.wYearMth, a.wLastGenDate,@sPenaltyRemark AS wPenaltyRemark
				--Select a.RowID, a.wCompNo, a.wCageCodeIn, a.wDate, a.wShift, a.wCurDateTime, a.wPeriodCodeIn, a.wTranNo, a.wAgentCodeIn, a.wInAmt, 
				--	   a.wOutAmt, a.wSettleTranNo, a.wTotSettleAmt, a.wItemType, a.wRemark, a.wUpdBy, a.wUpdDt, a.wRefNo, a.wIOURid, a.wCreateDate, 
				--	   a.wAmount, a.wCreditDays, a.wPenaltyStartDate, a.wBFRemain, a.wRtnAmt, a.wRtnDate, a.wPenaltyDays, a.wPenaltyRate, a.wCurPenalty, 
				--	   a.wRemainAmt, a.wDisable_Permanent, a.wDisable_Current, a.wStatus, a.wActionType, a.wLastSettleDate, a.wPenaltyRID, a.wSystem, 
				--	   a.wYearMth, a.wLastGenDate
				FROM #tmpIOUPenalty a
            END
            SELECT @pPenaltyRID = RowID FROM #tmpIOUPenalty
		end
		
		----------------------------------------------------
		set @pRtnCode = 0
		set @pErrMessage = 'OK'

		IF (ISNULL(@wGuid,'')!='') BEGIN
			SET @pErrMessage= @sPenaltyRemark
		END 
		EXEC sp_xml_removedocument @vDocHandle
		--Drop Table #sIOUPenalty
		RETURN 0
	END TRY

	BEGIN CATCH
		DECLARE @error int, @message nvarchar(4000), @xstate int;
		SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
    
		IF @xstate = -1 BEGIN
			IF @sBeginTranCount = 0
				ROLLBACK;
			ELSE
				SET @message = @message +@sMsg
				RAISERROR (@message , 11, 1)
		END

		IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
			ROLLBACK
		END
		IF @xstate = 1 AND @sBeginTranCount > 0
			ROLLBACK TRANSACTION chipMovement;

		declare 
    	@vLogInfo 			nvarchar(max),
    	@vApiRtnCode		INT,
        @vApiLogRtnErrMsg	NVARCHAR(MAX)

		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'	
						+ CAST(@pIOUPenalty AS NVARCHAR(MAX))
		set @pRtnCode = -1
        SELECT @message
		exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @vApiRtnCode output, @vApiLogRtnErrMsg output
		EXEC sp_xml_removedocument @vDocHandle
		RETURN -1
	END CATCH
END


GO
