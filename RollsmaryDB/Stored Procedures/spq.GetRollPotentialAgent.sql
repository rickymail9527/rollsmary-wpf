SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollPotentialAgent] (
	/*		
		exec spqGetRollPotentialAgent '', '','', '','N'
		exec spqGetRollPotentialAgent '', '','1000010244', 1000000000,'N'
		exec spqGetRollPotentialAgent '10', '','', null,'Y'
		exec spqGetRollPotentialAgent '10', '','', null,'N'
		此Function 有三個功能
		1.If @pTranNo<> '' and @pPotentialFollowUpBy <> ''
			會Update該潛質戶是否已有人跟進
		3.If @pCountOnly = 'Y'
			For 場面定期Run 此SP 檢查有沒有潛質客戶
		4.If @pCountOnly = 'N'
			For 場面顯示潛質客戶
	*/
	@pCompNo INT = 0,
	@pAgentCodeIn varchar(14) = '',
	@pTranNo varchar(14) = '',
	@pPotentialFollowUpBy BIGINT = NULL,
	@pCountOnly VARCHAR(1) = 'N'
	--@pIsPotentialAgent VARCHAR(1)=''   -- Show Y/N
	)
AS
BEGIN
	CREATE TABLE #sRtnLst (
		RowID BIGINT IDENTITY(1, 1) NOT NULL PRIMARY KEY,
		wCompNo INT,
		wCompCName NVARCHAR(30),
		wTranNo varchar(14),
		wAgentCodeIn varchar(14),
		wAgentCode NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
		wInDateTime DATETIME NULL,
		wAddInAmt NUMERIC(18, 4) DEFAULT 0,
		wRollingAmt NUMERIC(18, 4) DEFAULT 0,
		wIsPotentialAgent VARCHAR(1),
		wStatusDesc NVARCHAR(30),
		wPotentialFollowUpBy BIGINT NULL,
		wPotentialFollowUpDt DATETIME NULL,
		wPotentialFollowUpCName NVARCHAR(30),
		wActionStatus NVARCHAR(30),
		wHasFollowUp VARCHAR(1),
		wNotConfirmCnt INT
		);

	/*
		-- For EDMX
		Select 
			RowID,
			wCompNo, 			
			wCompCName,			
			wTranNo,			
			wAgentCodeIn,		
			wAgentCode,			
			wAgentCName,		
			wAgentCode_Display,	
			wInDateTime,
			wAddInAmt,			
			wRollingAmt,		
			wIsPotentialAgent,
			wStatusDesc,  
			wPotentialFollowUpBy,
			wPotentialFollowUpDt,
			wPotentialFollowUpCName,
			wActionStatus,
			wHasFollowUp,
			wNotConfirmCnt
		from #sRtnLst
		return 
		*/
	SET NOCOUNT ON
	SET XACT_ABORT ON

	BEGIN TRY
		--declare @sAddInMinRoll NUMERIC(18,4) 
		DECLARE @sStatus NVARCHAR(30)
		DECLARE @sTotalCnt INT
		DECLARE @sConfirmCnt INT

		--Select @sAddInMinRoll =cast(wValue as NUMERIC(18,4))  from mSysTable where wItemCode ='POTENTIAL_ADDIN_ROLL'
		-- default value
		--set @sAddInMinRoll=ISNULL (@sAddInMinRoll, 3000000)
		IF (
				isnull(@pTranNo, '') <> ''
				AND isnull(@pPotentialFollowUpBy, 0) <> 0
				)
		BEGIN
			SET @sStatus = 'FAIL'

			IF (
					SELECT count(*)
					FROM eRollTran
					WHERE wTranNo = @pTranNo
						AND isnull(wPotentialFollowUpBy, 0) = 0
					) > 0
			BEGIN
				BEGIN TRANSACTION

				UPDATE eRollTran
				SET
					--wIsPotentialAgent='Y', 
					wPotentialFollowUpBy = @pPotentialFollowUpBy,
					wPotentialFollowUpDt = getdate()
				WHERE wTranNo = @pTranNo

				COMMIT TRANSACTION

				SET @sStatus = 'OK'
			END
			ELSE
				SET @sStatus = 'Record Not Found'

			INSERT INTO #sRtnLst (
				wCompNo,
				wCompCName,
				wTranNo,
				wAgentCodeIn,
				wAgentCode,
				wAgentCName,
				wAgentCode_Display,
				wInDateTime,
				wAddInAmt,
				wRollingAmt,
				wIsPotentialAgent,
				wStatusDesc,
				wPotentialFollowUpBy,
				wPotentialFollowUpCName,
				wPotentialFollowUpDt,
				wActionStatus,
				wNotConfirmCnt,
				wHasFollowUp
				)
			SELECT wCompNo = 0,
				wCompCName = '',
				wTranNo = '',
				wAgentCodeIn = '',
				wAgentCode = '',
				wAgentCName = '',
				wAgentCode_Display = '',
				wInDateTime = NULL,
				wAddInAmt = 0,
				wRollingAmt = 0,
				wIsPotentialAgent = '',
				wStatusDesc = '',
				wPotentialFollowUpBy = 0,
				wPotentialFollowUpCName = '',
				wPotentialFollowUpDt = NULL,
				wActionStatus = @sStatus,
				wNotConfirmCnt = 0,
				wHasFollowUp = ''

			SELECT *
			FROM #sRtnLst

			RETURN 0
		END

		IF @pCountOnly = 'N'
		BEGIN
			INSERT INTO #sRtnLst (
				wCompNo,
				wCompCName,
				wTranNo,
				wAgentCodeIn,
				wAgentCode,
				wAgentCName,
				wAgentCode_Display,
				wInDateTime,
				wAddInAmt,
				wRollingAmt,
				wIsPotentialAgent,
				wStatusDesc,
				wPotentialFollowUpBy,
				wPotentialFollowUpCName,
				wPotentialFollowUpDt
				)
			SELECT h.wCompNo,
				c.wCName,
				h.wTranNo,
				h.wAgentCodeIn,
				m.wAgentCode,
				m.wCName,
				m.wAgentCode_Display,
				h.wInDateTime,
				wAddInAmt = sum((CASE WHEN d.wSetType = 'KEY' THEN d.wRolling ELSE 0 END
						)),
				wRolling = sum(d.wRolling),
				wIsPotentialAgent = max(isnull(h.wIsPotentialAgent, 'N')),
				wStatusDesc = '',
				wPotentialFollowUpBy = max(h.wPotentialFollowUpBy),
				wPotentialFollowUpCName = max(usr.wCName),
				wPotentialFollowUpDt = max(h.wPotentialFollowUpDt)
			FROM eRollTran h
			LEFT JOIN eRollTranDtl d
				ON h.wTranNo = d.wTranNo
			LEFT JOIN mAgent m
				ON m.wAgentCodeIn = h.wAgentCodeIn
			LEFT JOIN mCompany c
				ON c.wCompNo = d.wCompNo
			LEFT JOIN mUsr usr
				ON usr.RowID = h.wPotentialFollowUpBy
			WHERE h.wStatus = 'O'
				AND h.wIsPotentialAgent = 'Y'
				AND (
					@pCompNo = ''
					OR @pCompNo = h.wCompNo
					)
				AND (
					@pAgentCodeIn = ''
					OR @pAgentCodeIn = h.wAgentCodeIn
					)
				--and (@pIsPotentialAgent='' or @pIsPotentialAgent=isnull(h.wIsPotentialAgent,'N'))
				--and (m.wLineGrp in ('X', 'Z', 'E'))			
				AND ISNULL(h.wShowType, '') IN ('', 'BX', 'E')
			GROUP BY h.wTranNo,
				h.wCompNo,
				h.wInDateTime,
				h.wAgentCodeIn,
				m.wAgentCode,
				m.wCName,
				m.wAgentCode_Display,
				c.wCName

			UPDATE #sRtnLst
			SET wStatusDesc = (CASE WHEN isnull(wPotentialFollowUpBy, 0) <> 0 THEN N'已確認' ELSE N'未確認' END
					),
				wHasFollowUp = (CASE WHEN isnull(wPotentialFollowUpBy, 0) <> 0 THEN 'Y' ELSE 'N' END
					)

			--delete from #sRtnLst 
			--	where wAgentCodeIn Not in (
			--						select wAgentCodeIn from mAgent m where wLineGrp in ('X', 'Z', 'E') and wstatus='A' and wType='AGENT'
			--						and exists (Select * from eCreditTran where wAgentCodeIn =m.wAgentCodeIn and wStatus='O' 
			--									and wMthInterestAmt >0 
			--									and wCreditAmt=0 
			--									and wCapitalAmt=0
			--									and wCreditCapitalAmt=0
			--									and wMasterCasinoCreditAmt=0
			--									)
			--						)
			--delete from #sRtnLst where wAddInAmt < @sAddInMinRoll
			SELECT @sTotalCnt = count(*)
			FROM #sRtnLst

			SELECT @sConfirmCnt = count(*)
			FROM #sRtnLst
			WHERE isnull(wPotentialFollowUpBy, 0) <> 0

			UPDATE #sRtnLst
			SET wNotConfirmCnt = @sTotalCnt - @sConfirmCnt
		END
		ELSE
		BEGIN
			INSERT INTO #sRtnLst (
				wCompNo,
				wCompCName,
				wTranNo,
				wAgentCodeIn,
				wAgentCode,
				wAgentCName,
				wAgentCode_Display,
				wInDateTime,
				wAddInAmt,
				wRollingAmt,
				wIsPotentialAgent,
				wStatusDesc,
				wPotentialFollowUpBy,
				wPotentialFollowUpCName,
				wPotentialFollowUpDt
				)
			SELECT h.wCompNo,
				c.wCName,
				h.wTranNo,
				h.wAgentCodeIn,
				wAgentCode = '',
				wAgentCName = '',
				wAgentCode_Display = '',
				h.wInDateTime,
				wAddInAmt = 0,
				wRolling = 0,
				wIsPotentialAgent = max(isnull(h.wIsPotentialAgent, 'N')),
				wStatusDesc = '',
				wPotentialFollowUpBy = max(h.wPotentialFollowUpBy),
				wPotentialFollowUpCName = '',
				wPotentialFollowUpDt = max(h.wPotentialFollowUpDt)
			FROM eRollTran h
			LEFT JOIN mCompany c
				ON c.wCompNo = h.wCompNo
			WHERE h.wStatus = 'O'
				AND h.wIsPotentialAgent = 'Y'
				AND (
					@pCompNo = ''
					OR @pCompNo = h.wCompNo
					)
				AND (
					@pAgentCodeIn = ''
					OR @pAgentCodeIn = h.wAgentCodeIn
					)
				--and (@pIsPotentialAgent='' or @pIsPotentialAgent=isnull(h.wIsPotentialAgent,'N'))
				--and (m.wLineGrp in ('X', 'Z', 'E'))		
				AND ISNULL(h.wShowType, '') IN ('', 'BX', 'E')
			GROUP BY h.wTranNo,
				h.wCompNo,
				h.wInDateTime,
				h.wAgentCodeIn,
				c.wCName

			SELECT @sTotalCnt = count(*)
			FROM #sRtnLst

			SELECT @sConfirmCnt = count(*)
			FROM #sRtnLst
			WHERE isnull(wPotentialFollowUpBy, 0) <> 0

			UPDATE #sRtnLst
			SET wNotConfirmCnt = @sTotalCnt - @sConfirmCnt
		END

		-- Return Result
		SELECT *
		FROM #sRtnLst
		ORDER BY wCompNo,
			wTranNo

		RETURN 0
	END TRY

	BEGIN CATCH
		ErrorHandle:

		IF XACT_STATE() != 0
			AND @@trancount > 0
		BEGIN
			ROLLBACK TRANSACTION;
		END

		DECLARE @vLogInfo NVARCHAR(MAX),
			@sProc NVARCHAR(100)
		DECLARE @sRtnCodeLog INT;
		DECLARE @sErrMessageLog NVARCHAR(MAX)

		SET @vLogInfo = 'Update eRollTran===> TranNo:' + @pTranNo;

		SELECT @sProc = OBJECT_NAME(@@PROCID)

		SET @sErrMessageLog = ERROR_MESSAGE();

		EXEC spa.WriteErrorLog @pCompNo,
			@pCompNo,
			@sProc,
			@vLogInfo,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT

		RETURN - 1
	END CATCH
END


GO
