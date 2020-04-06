SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[eIOUPenaltyDtlProcess]
		@pIOUPenaltyDtl xml,
		@pActionType varchar(1), --D = Delete eIOUPenaltyDtl All Record  I = Insert or Update eIOUPenaltyDtl
		@pRtnCode int output
AS 
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  

    BEGIN TRY
	--wRecordState = Record Action Status ( 0 = Insert 1 = Update 2 = Delete )
		CREATE table #sIOUPenaltyDtl
		(
			RowID BIGINT, wPenaltyRID BIGINT, wYearMth varchar(6), 
			wDate DATETIME, wIOURid BIGINT, wCurrCode varchar(3),wFxRate NUMERIC(12,6),
			wBFRemain NUMERIC(18,4), wBFRemainHKD NUMERIC(18,4), 
			wRtnAmt NUMERIC(18,4),wRtnAmtHKD NUMERIC(18,4), wRtnDate DATETIME, wPenaltyDays INT, 
			wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4),wCurPenaltyHKD NUMERIC(18,4),
			wRemainAmt NUMERIC(18,4), wRemainAmtHKD NUMERIC(18,4), 
			wStatus VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME, wType VARCHAR(5),wRecordState INT
		);
		
		DECLARE @vDocHandle int
		DECLARE @pPenaltyRID bigint
		DECLARE @pStatus VARCHAR(5)
		EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pIOUPenaltyDtl	
		--INSERT INTO #sIOUPenaltyDtl
		SELECT * 
		INTO #tmpIOUPenaltyDtl
			From OPENXML (@vDocHandle, 'DataSet/Record', 1)
			with (
				RowID BIGINT, wPenaltyRID BIGINT, wYearMth varchar(6), 
			wDate DATETIME, wIOURid BIGINT,wCurrCode varchar(3),wFxRate NUMERIC(12,6),
			wBFRemain NUMERIC(18,4), wBFRemainHKD NUMERIC(18,4), 
			wRtnAmt NUMERIC(18,4), wRtnAmtHKD NUMERIC(18,4),wRtnDate DATETIME, wPenaltyDays INT, 
			wPenaltyRate NUMERIC(18,4), wCurPenalty NUMERIC(18,4), wCurPenaltyHKD NUMERIC(18,4), 
			wRemainAmt NUMERIC(18,4), wRemainAmtHKD NUMERIC(18,4),
			wStatus VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME, wType VARCHAR(5),wRecordState INT, wMType VARCHAR(10))		
		
		SELECT @pPenaltyRID= isnull(wPenaltyRID,-1),@pStatus=wStatus FROM #tmpIOUPenaltyDtl GROUP BY wPenaltyRID,wStatus
			
			--- Delete whole Penalty Detail (because Header Record Deleted)
			IF (@pPenaltyRID <>-1 and @pActionType='D') BEGIN
				DELETE eIOUPenaltyDtl WHERE wPenaltyRID=(SELECT Top 1(wPenaltyRID) FROM #tmpIOUPenaltyDtl) and wStatus='A'
			END
			
			-----------------------------
			----UPDATE wFxRate 
			Declare @sYearMth varchar(6)
			SET @sYearMth = convert(varchar(6), getdate(), 112);
	
			 ;With CurrPeriodSet as (
				Select * from dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '')			
			)
			UPDATE tIOUPenalty SET wFxRate = cps.wFxRate
			FROM 
			#tmpIOUPenaltyDtl tIOUPenalty
				inner join 
			CurrPeriodSet cps on tIOUPenalty.wCurrCode=cps.wCurr

			-----------------------------
			
			CREATE TABLE #tmpAgentFreezeRate(
				wAgentCodeIn varchar(14),
				wPenaltyRID BIGINT,
				wDate DATETIME,
				wFreezeRate numeric(12,6),
				wRecordState INT
			)

			--- New/Update/Delete
			If (@pActionType='I' and @pStatus='A') BEGIN
				---------------------
				--- New
				INSERT INTO eIOUPenaltyDtl
					( wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,wBFRemainHKD, wRtnAmt,wRtnAmtHKD, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,wCurPenaltyHKD, wRemainAmt,wRemainAmtHKD, wStatus, wUpdBy, wUpdDt, wType, wMType)
				SELECT wPenaltyRID, wYearMth, wDate, wIOURid,wCurrCode,wFxRate, wBFRemain,(wBFRemain * wFxRate), wRtnAmt,(wRtnAmt * wFxRate), wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty,(wCurPenalty * wFxRate), wRemainAmt,(wRemainAmt * wFxRate), wStatus, wUpdBy, wUpdDt, wType, wMType
					FROM #tmpIOUPenaltyDtl WHERE wRecordState=0
				
				---------------------
				--- Update
				
				UPDATE 
					EIPD 
				SET 
					 wDate=tIPD.wDate,  
					 wCurPenalty=tIPD.wCurPenalty, 
					 wCurPenaltyHKD=tIPD.wCurPenalty * EIPD.wFxRate, 
					 wUpdBy=tIPD.wUpdBy, 
					 wUpdDt=tIPD.wUpdDt
				FROM 
					eIOUPenaltyDtl as EIPD inner join #tmpIOUPenaltyDtl as tIPD on EIPD.RowID=tIPD.RowID and tIPD.wRecordState=1 
				WHERE EIPD.wPenaltyRID=	@pPenaltyRID

				--計算凍結agent 的凍結rate
				INSERT INTO #tmpAgentFreezeRate
				SELECT ectfd.wAgentCodeIn, tmp.wPenaltyRID, tmp.wDate, (ectfd.wFreezeAmtHKD - ectfd.wSettleAmtHKD) / (ei.wAmountHKD - tmp.wBFRemainHKD) 
				FROM #tmpIOUPenaltyDtl tmp
				INNER JOIN dbo.eIOUPenalty ei ON ei.RowID = eid.wPenaltyRID
				LEFT JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = tmp.wIOURid AND ectfd.wIOUType = tmp.wMType
				WHERE (tmp.wRecordState = 0 OR tmp.wRecordState=1) 
					AND wEndDate IS NULL

				--agent 凍結 後的餘數, 歸公司
				INSERT INTO #tmpAgentFreezeRate
				SELECT '1000000000', taf.wPenaltyRID, taf.wDate, 1 - sum(taf.wFreezeRate)
				FROM #tmpAgentFreezeRate taf
				GROUP BY taf.wPenaltyRID, taf.wDate

				DECLARE @sIOUPenaltyAgentDtlTranInsertXml		XML,
						@sIOUPenaltyAgentDtlTranUpdateXml		XML,
						@sNow datetime2(7) = GetDate()
				
				SELECT @sIOUPenaltyAgentDtlTranInsertXml = (
								SELECT -1, eid.RowID, null,af.wAgentCodeIn,@sNow,af.wFreezeRate,eid.wCurrCode,eid.wFxRate,eid.wCurPenalty * af.wFreezeRate, eid.wCurPenaltyHKD * af.wFreezeRate, '',eid.wUpdBy, eid.wUpdDt
								FROM #tmpAgentFreezeRate af 
								INNER JOIN dbo.eIOUPenaltyDtl eid
								ON eid.wPenaltyRID = af.wPenaltyRID AND eid.wDate = af.wDate
								WHERE wRecordState = 0 
								FOR XML RAW('Record'), ROOT('DataSet')
							)
				SELECT @sIOUPenaltyAgentDtlTranUpdateXml = (
								SELECT eia.RowID, eia.wPenaltyDtlRID, eia.wPenaltySettleRID, eia.wAgentCodeIn, eia.wCurDateTime, eia.wFreezeRate, 
								wCurrCode = eid.wCurrCode, wFxRate = eia.wFxRate, wAmount = eid.wCurPenalty * eia.wFreezeRate, wAmountHKD = eid.wCurPenaltyHKD * eia.wFreezeRate,
								eia.wType, wUpdBy = eid.wUpdBy, wUpdDt = eid.wUpdDt
								FROM eIOUPenaltyAgentDtlTran eia
								INNER JOIN dbo.eIOUPenaltyDtl eid ON eid.RowID = eia.wPenaltyDtlRID
								INNER JOIN #tmpAgentFreezeRate tar ON tar.wPenaltyRID = eid.wPenaltyRID AND tar.wDate = eid.wDate
								WHERE wRecordState = 1 
								FOR XML RAW('Record'), ROOT('DataSet')
								)
				DECLARE @sErrCode		INT = 0, @sRtnRowID		BIGINT = 0
				DECLARE	@sErrMsg		NVARCHAR(200)
				EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranInsertXml,'I',10,'','N',@sRtnRowID OUTPUT,@sErrCode OUTPUT,@sErrMsg OUTPUT;		
				EXEC [spa].[SetIOUPenaltyAgentDtlTran] @sIOUPenaltyAgentDtlTranUpdateXml,'U',10,'','N',@sRtnRowID OUTPUT,@sErrCode OUTPUT,@sErrMsg OUTPUT;
				---------------------
				--- Delete
				DELETE eIOUPenaltyDtl FROM eIOUPenaltyDtl EIPD INNER join #tmpIOUPenaltyDtl as tIPD on EIPD.RowID=tIPD.RowID and tIPD.wRecordState=2  and EIPD.wStatus='A'
				WHERE  EIPD.wPenaltyRID=@pPenaltyRID
			END
			
				EXEC sp_xml_removedocument @vDocHandle

			SELECT RowID, wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType,wRecordState, wMType FROM #tmpIOUPenaltyDtl
		Drop Table #sIOUPenaltyDtl
		set @pRtnCode = 0
		RETURN 0        
	END TRY

	BEGIN CATCH
		If @@trancount <> 0 rollback tran
		DECLARE @vLogInfo NVARCHAR(max)
		SET @vLogInfo = '<SessionInfo: >'	
						+ (SELECT * FROM #tmpIOUPenaltyDtl FOR XML AUTO)
	--	set @pRtnCode = -1
		EXEC spa.WriteErrorLog 10, 10, N'eIOUPenaltyDtl', @vLogInfo, @pRtnCode OUTPUT
		EXEC sp_xml_removedocument @vDocHandle
		SET @pRtnCode = -1
		SELECT RowID, wPenaltyRID, wYearMth, wDate, wIOURid, wBFRemain, wRtnAmt, wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wRemainAmt, wStatus, wUpdBy, wUpdDt, wType,wRecordState, wMType FROM #tmpIOUPenaltyDtl
		Drop Table #sIOUPenaltyDtl
		RETURN -1
	END CATCH
END




GO
