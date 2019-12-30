SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaIOUBonusWorkList]
	/*
	Declare @sRtn INT
	Declare @Err NVARCHAR(2000)
	exec [spaIOUBonusWorkList] @sRtn output,@Err output,'1000211287','1000010597',10,20,Null,Null,Null,'A',100,0,0,0,1000000124,''
	SELECT @sRtn
	SELECT @Err

	Declare @sRtn INT
	Declare @Err NVARCHAR(2000)
	exec [spaIOUBonusWorkList] @sRtn output,@Err output,'1000218019','1500011772',10,20,'1000010180','2013','03','I',100,0,33000000,0,1000000124,''
	SELECT @sRtn
	SELECT @Err

	Declare @sRtn INT
	Declare @Err NVARCHAR(2000)
	exec [spaIOUBonusWorkList] @sRtn output,@Err output,'1000218306','1000010209',10,20,'1000010209','2013','02','I',70,0,0,42000000,1000000124,''
	SELECT @sRtn
	SELECT @Err
	*/
    @pRtnCode			INT OUTPUT,
	@pErrMessage		NVARCHAR(2000) OUTPUT,
	@pRollTranNo		VARCHAR(14) = null,
	@pAgentCodeIn		varchar(14) = null,
	@pCurrCode			VARCHAR(5) = 'HKD',	
	@pFxRate			NUMERIC(12,6),
	@pCompNo			INT = null,
	@pDiffAmt			NUMERIC = null,
	@pHoldAgentCodeIn	varchar(14) = null,
	@pCompleteYear		VARCHAR(4) = null,
	@pCompleteMonth		VARCHAR(2) = null,
	@pStatus			VARCHAR(2) = null,
	@pPartialPercentage	NUMERIC(18,4) = null,
	@pShareRolling		NUMERIC(18,4) = null,
	@pIOURolling		NUMERIC(18,4) = null, 
	@pCIOURolling		NUMERIC(18,4) = null,
	@pUpdBy				BIGINT = null,
	@pLineGrp			NVARCHAR(10)

AS 
BEGIN

SET NOCOUNT ON 
SET XACT_ABORT ON  

BEGIN TRY
	
	DECLARE @rtn TABLE(
	RowID		BIGINT
	);
	SELECT * FROM @rtn
	DECLARE @sIOUBonusRowID					BIGINT,
			@sStatus						VARCHAR(2),
			@sLatestSettleYearMth			VARCHAR(6),
			@sMaxRollYearMth				VARCHAR(6),
			@sMaxRollDateTime				DATETIME,
			@sLastInstantSettleDateTime		DATETIME,
			@sRID BIGINT
	--GET EXIST eIOUBonus  wStatus and RowID	**-1 = NEW RECORD 
	IF (SELECT COUNT(*)	FROM eIOUBonus WHERE wRollTranNo=@pRollTranNo) > 0  BEGIN
	SELECT 
		@sStatus = wStatus,
		@sIOUBonusRowID =RowID
	FROM
		eIOUBonus
	WHERE
		wRollTranNo=@pRollTranNo
	ORDER BY 
		wUpdDt DESC
	END 
	ELSE BEGIN
		SET @sStatus=''
		SET @sIOUBonusRowID = -1
	END


	PRINT 'Start Checking'
	--CHECK Rolling period is already settled And Rolling period is already instant settled
	IF (@pStatus = 'C' or @pStatus = 'I' or @sStatus = 'I') BEGIN
		SELECT @sLatestSettleYearMth = MAX(wYearMth) FROM eSettleTran WHERE wSettleLineGrp = @pLineGrp 
		SELECT @sMaxRollYearMth	= MAX(wYear + wMonth) FROM eRollTranDtl WHERE wTranNo = @pRollTranNo and wShift!='4'
		IF @sLatestSettleYearMth >= @sMaxRollYearMth BEGIN
			SET @pRtnCode = -1;
			SET @pErrMessage = 'Deny to update, Rolling period is already settled.';
			GOTO finally;
		END 
	END
	IF  (@pStatus = 'I' or @sStatus = 'I') BEGIN
		SELECT @sMaxRollDateTime = MAX(wRollDateTime) FROM eRollTranDtl WHERE wTranNo = @pRollTranNo and wShift!='4'
		SELECT @sLastInstantSettleDateTime = ISNULL(MAX(wCurDateTime),'1753-01-01') FROM eSettleTranInstant WHERE wAgentCodeIn = @pAgentCodeIn
		IF @sMaxRollDateTime <= @sLastInstantSettleDateTime BEGIN
			SET @pRtnCode = -1;
			SET @pErrMessage = 'Deny to update, Rolling period is already instant settled.';
			GOTO finally;
		END 
	END 
	PRINT 'End Checking'
	--Perform transaction Insert
    BEGIN TRAN tranUpdate

	PRINT 'Start Update'

	DECLARE @sHoldDatetime		DATETIME = NULL,
			@sCompleteDatetime	DATETIME = NULL
	
	--Update eIOUBonus Field
    IF @pStatus = 'H' BEGIN
		SET @sHoldDatetime	= GETDATE()
		SET @pCompleteYear	= NULL
		SET @pCompleteMonth	= NULL
	END 
	ELSE IF (@pStatus = 'C' or @pStatus = 'I') BEGIN
		SET @sCompleteDatetime = GETDATE()
		IF @pStatus = 'I' BEGIN
			SET @pDiffAmt =NULL
		END 
	END
	ELSE IF @pStatus = 'P' BEGIN
		SET @pHoldAgentCodeIn	= NULL
		SET @pCompleteYear		= NULL
		SET @pCompleteMonth		= NULL
		SET @pPartialPercentage = NULL

	END
	ELSE IF @pStatus = 'A' BEGIN
		SET @pHoldAgentCodeIn	= NULL
		SET @pCompleteYear		= NULL
		SET @pCompleteMonth		= NULL
		SET @pShareRolling		= 0
		SET @pIOURolling		= 0
		SET @pCIOURolling		= 0
		SET @pPartialPercentage = NULL

	END
	PRINT 'Start Update Insert eIOUBonus'
	-- INSERT TO TABLE eIOUBonus
	IF @sIOUBonusRowID = -1 BEGIN
		INSERT INTO eIOUBonus(
			wRollTranNo,
			wCurrCode,
			wFxRate,
			wDiffAmt,
			wHoldAgentCodeIn,
			wHoldDatetime,
			wCompleteDatetime,
			wCompleteYear,
			wCompleteMonth,
			wStatus,
			wPartialPercentage,
			wShareRolling,
			wIOURolling,
			wCIOURolling,
			wUpdBy,
			wUpdDt
			)
		VALUES(
			@pRollTranNo,
			@pCurrCode,
			@pFxRate,
			@pDiffAmt,
			@pHoldAgentCodeIn,
			@sHoldDatetime,
			@sCompleteDatetime,
			@pCompleteYear,
			@pCompleteMonth,
			@pStatus,
			@pPartialPercentage,
			ISNULL(@pShareRolling,0),
			ISNULL(@pIOURolling,0),
			ISNULL(@pCIOURolling,0),
			@pUpdBy,
			GETDATE()
			)
	END
	ELSE BEGIN
		UPDATE eIOUBonus SET
			wRollTranNo			= @pRollTranNo,
			wDiffAmt			= @pDiffAmt,
			wHoldAgentCodeIn	= @pHoldAgentCodeIn,
			wHoldDatetime		= @sHoldDatetime,
			wCompleteDatetime	= @sCompleteDatetime,
			wCompleteYear		= @pCompleteYear,
			wCompleteMonth		= @pCompleteMonth,
			wStatus				= @pStatus,
			wPartialPercentage	= @pPartialPercentage,
			wShareRolling		= ISNULL(@pShareRolling,0),
			wIOURolling			= ISNULL(@pIOURolling,0),
			wCIOURolling		= ISNULL(@pCIOURolling,0),
			wUpdBy				= @pUpdBy,
			wUpdDt				= GETDATE()
		WHERE
			RowID = @sIOUBonusRowID
	END
	--GET IOUBonusRowID
	IF @sIOUBonusRowID = -1 BEGIN
		SELECT @sIOUBonusRowID = RowID FROM eIOUBonus WHERE wRollTranNo = @pRollTranNo
	END
	PRINT 'End Update eIOUBonus'

	--Get Min eRollTranDtl For Calc spzRecalRollTranDailyAndMonthlyBal
		DECLARE @pFRollDateTime	AS DATETIME,
				@pRtdCompNo		AS INT
		SELECT 
			@pFRollDateTime = wRollDateTime,
			@pRtdCompNo		= wCompNo
		FROM
			eRollTranDtl
		WHERE 
			wTranNo = @pRollTranNo
		and
			wSeqNo = '1'

	--UPDATE Roll Tran
	IF @pStatus = 'I' BEGIN
		DECLARE @sPercentage		NUMERIC(18,4) = CONVERT(NUMERIC(18,4),ISNULL(@pPartialPercentage,0)) / 100,
				@sCashRollingLeft	NUMERIC = 0,
				@sShareRollingLeft	NUMERIC = ISNULL(@pShareRolling,0),
				@sIouRollingLeft	NUMERIC = ISNULL(@pIOURolling,0),
				@sCiouRollingLeft	NUMERIC = ISNULL(@pCiouRolling,0)
		
		--鎖定現金部份
		SELECT 
			@sCashRollingLeft = CONVERT(BIGINT,SUM((wRollRatio) * @sPercentage)) / 10000 * 10000
		FROM 
			eRollTranDtl rtd
		inner join 
			eRollTranDtlRatio rtdr on rtd.RowID=rtdr.wReferRID
		WHERE 
			wTranNo = @pRollTranNo
		and 
			rtd.wShift != '4'
		and 
			rtdr.wRollTypeCode = 'C'
		GROUP BY 
			wTranNo
		
		-- Looping 當月轉碼
		DECLARE @sYear						VARCHAR(4),
				@sMonth						VARCHAR(2),
				@sCurollingYearMthLstCount	INT,
				@si							INT
		 ;WITH cteRollingYearMthLst AS(
    		SELECT 
				wYear,
				wMonth
			FROM 
				eRollTranDtl 
			WHERE 
				wTranNo = @pRollTranNo 
			and
				wShift != '4'
			GROUP BY 
				wYear,wMonth
			)
			SELECT 
				@sCurollingYearMthLstCount = COUNT(*)
			 FROM 
				cteRollingYearMthLst
		SET @si = 1
		PRINT 'Start cuRollingYearMthLst'
		DECLARE cuRollingYearMthLst CURSOR FORWARD_ONLY FOR
			SELECT 
				wYear,
				wMonth
			FROM 
				eRollTranDtl 
			WHERE 
				wTranNo = @pRollTranNo 
			and
				wShift != '4'
			GROUP BY 
				wYear,wMonth
			ORDER BY 
				wYear,wMonth
		
		OPEN cuRollingYearMthLst
		FETCH NEXT FROM cuRollingYearMthLst INTO @sYear,@sMonth
			WHILE (@@FETCH_STATUS = 0) BEGIN
				
				--Recal How much adjust to c
				DECLARE @srtdrC		NUMERIC(18,4),
						@srtdrS		NUMERIC(18,4),
						@srtdrI		NUMERIC(18,4),
						@srtdrCI	NUMERIC(18,4)
				SELECT 
					@srtdrC = (CASE WHEN rtdr.wRollTypeCode = 'C' THEN  CONVERT(BIGINT,SUM((rtdr.wRollRatio) * @sPercentage)) / 10000 * 10000 ELSE 0 END),
					@srtdrS = (CASE WHEN rtdr.wRollTypeCode = 'S' THEN  CONVERT(BIGINT,SUM((rtdr.wRollRatio) * @sPercentage)) / 10000 * 10000 ELSE 0 END),
					@srtdrI = (CASE WHEN rtdr.wRollTypeCode = 'I' THEN  CONVERT(BIGINT,SUM((rtdr.wRollRatio) * @sPercentage)) / 10000 * 10000 ELSE 0 END),
					@srtdrCI = (CASE WHEN rtdr.wRollTypeCode = 'CI' THEN  CONVERT(BIGINT,SUM((rtdr.wRollRatio) * @sPercentage)) / 10000 * 10000 ELSE 0 END)
				FROM 
					eRollTranDtl rtd
				inner join 
					eRollTranDtlRatio rtdr on rtd.RowID = rtdr.wReferRID
				WHERE 
					rtd.wTranNo = @pRollTranNo
				and
					rtd.wShift != '4'
				and
					rtd.wYear = @sYear
				and 
					rtd.wMonth = @sMonth
				GROUP BY 
					rtdr.wRollTypeCode
				
				IF @si = @sCurollingYearMthLstCount BEGIN
					SET @srtdrC		=	CONVERT(NUMERIC(18,4),@sCashRollingLeft)
					SET @srtdrS		=	CONVERT(NUMERIC(18,4),@sShareRollingLeft)
					SET @srtdrI		=	CONVERT(NUMERIC(18,4),@sIouRollingLeft)
					SET @srtdrCI	=	CONVERT(NUMERIC(18,4),@sCiouRollingLeft)
				END 
				ELSE BEGIN
					SET @sCashRollingLeft	=	@sCashRollingLeft - CONVERT(NUMERIC,@srtdrC)
					SET @sShareRollingLeft	=	@sShareRollingLeft - CONVERT(NUMERIC,@srtdrS)
					SET @sIouRollingLeft	=	@sIouRollingLeft - CONVERT(NUMERIC,@srtdrI)
					SET @sCiouRollingLeft	=	@sCiouRollingLeft - CONVERT(NUMERIC,@srtdrCI)
				END
				DECLARE		@sRollTranDtlNewRowID		BIGINT,
							@sRollTranDtlCancelRowID	BIGINT,
							@sRollTranDtlNewRolling		NUMERIC(18,4)
				--IF HAVE RECORD IN eRollingTranDtl UPDATE ELSE INSERT
				--CHECK eRollTranDtl HAVE REOCRD 
				DECLARE @scteLoopingRollTranDtlCount INT
				SELECT
					@scteLoopingRollTranDtlCount = COUNT(*)
				FROM
					eRollTranDtl
				WHERE 
					wTranNo = @pRollTranNo
				and 
					wShift = '4'
				and
					wYear = @sYear
				and
					wMonth = @sMonth

			-- LOGING ----------------------------------------------
            IF ISNULL(@srtdrC + @srtdrS + @srtdrI + @srtdrCI, 0) = 0 AND @pStatus = 'I' BEGIN
				DECLARE @sRecipients VARCHAR(MAX) = ''
				DECLARE @sSubject NVARCHAR(100)
				DECLARE @sMessage NVARCHAR(MAX)
				BEGIN TRY
					SELECT @sRecipients = 'jay@alliance.hk'
					IF @sRecipients != '' BEGIN
						Set @sSubject = N'月結貸款配置, 轉C轉碼為0'
						Set @sMessage = (SELECT top 1 pRollTranNo = @pRollTranNo, pAgentCodeIn = @pAgentCodeIn, pCurrCode = @pCurrCode, pFxRate = @pFxRate, pCompNo = @pCompNo,
                        		pDiffAmt = @pDiffAmt, pHoldAgentCodeIn = @pHoldAgentCodeIn, pCompleteYear = @pCompleteYear,
                                pCompleteMonth = @pCompleteMonth, pStatus = @pStatus, pPartialPercentage = @pPartialPercentage,
                                pShareRolling = @pShareRolling, pIOURolling = @pIOURolling, pCIOURolling = @pCIOURolling,
                                pUpdBy = @pUpdBy, pLineGrp = @pLineGrp FROM mSysTable AS inputParam FOR XML AUTO)
                                
						EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
							@subject = @sSubject,
							@body = @sMessage,
							@body_format = 'TEXT';
					END
				END TRY
				BEGIN CATCH    
				END CATCH
            END
            --------------------------------------------------------

				--UPDATE RECORD eRollingTranDtl
				PRINT 'Start Update eRollingTranDtl'
				IF @scteLoopingRollTranDtlCount > 0 BEGIN

					--GET @sRollTranDtlCancelRowID
					SELECT 
						@sRollTranDtlCancelRowID = RowID
					FROM
						eRollTranDtl rtdorg 
					WHERE 
						rtdorg.wTranNo = @pRollTranNo
					and 
						rtdorg.wShift = '4'
					and
						rtdorg.wYear = @sYear
					and
						rtdorg.wMonth = @sMonth
					and 
						rtdorg.wSeqNo = (	SELECT 
												MIN(wSeqNo) 
											FROM 
												eRollTranDtl 
											WHERE 
												wTranNo = @pRollTranNo
											and 
												wShift = '4'
											and
												wYear = @sYear
											and
												wMonth = @sMonth
											)
					
					--UPDATE CANCEL eRollingTranDtl
					UPDATE rtd SET
						rtd.wRollDateTime = GETDATE(),
						rtd.wRolling = (@srtdrC + @srtdrS + @srtdrI + @srtdrCI) * -1,
						rtd.wUpdBy = @pUpdBy,
						rtd.wUpdDt = GETDATE()
					FROM
						eRollTranDtl rtd
					inner join 
						eRollTranDtl rtdorg on rtd.RowID = rtdorg.RowID
					WHERE 
						rtdorg.wTranNo = @pRollTranNo
					and 
						rtdorg.wShift = '4'
					and
						rtdorg.wYear = @sYear
					and
						rtdorg.wMonth = @sMonth
					and 
						rtdorg.wSeqNo = (	SELECT 
												MIN(wSeqNo) 
											FROM 
												eRollTranDtl 
											WHERE 
												wTranNo = @pRollTranNo
											and 
												wShift = '4'
											and
												wYear = @sYear
											and
												wMonth = @sMonth
											)
					
					--GET @sRollTranDtlNewRowID and @sRollTranDtlNewRolling
					SELECT 
						@sRollTranDtlNewRowID	= RowID,
						@sRollTranDtlNewRolling	= wRolling 
					FROM
						eRollTranDtl rtdorg 
					WHERE 
						rtdorg.wTranNo = @pRollTranNo
					and 
						rtdorg.wShift = '4'
					and
						rtdorg.wYear = @sYear
					and
						rtdorg.wMonth = @sMonth
					and 
						rtdorg.wSeqNo = (	SELECT 
												MIN(wSeqNo) 
											FROM 
												eRollTranDtl 
											WHERE 
												wTranNo = @pRollTranNo
											and 
												wShift = '4'
											and
												wYear = @sYear
											and
												wMonth = @sMonth
											and 
												wSeqNo != (	SELECT 
																MIN(wSeqNo) 
															FROM 
																eRollTranDtl 
															WHERE 
																wTranNo = @pRollTranNo
															and 
																wShift = '4'
															and
																wYear = @sYear
															and
																wMonth = @sMonth
																)
											)

					--UPDATE NEW eRollingTranDtl
					UPDATE rtd SET
						rtd.wRollDateTime = DATEADD(second,1,GETDATE()),
						rtd.wRolling = (@srtdrC + @srtdrS + @srtdrI + @srtdrCI),
						rtd.wUpdBy = @pUpdBy,
						rtd.wUpdDt = GETDATE()
					FROM
						eRollTranDtl rtd
					inner join 
						eRollTranDtl rtdorg on rtd.RowID = rtdorg.RowID
					WHERE 
						rtdorg.wTranNo = @pRollTranNo
					and 
						rtdorg.wShift = '4'
					and
						rtdorg.wYear = @sYear
					and
						rtdorg.wMonth = @sMonth
					and 
						rtdorg.wSeqNo = (	SELECT 
												MIN(wSeqNo) 
											FROM 
												eRollTranDtl 
											WHERE 
												wTranNo = @pRollTranNo
											and 
												wShift = '4'
											and
												wYear = @sYear
											and
												wMonth = @sMonth
											and 
												wSeqNo != (	SELECT 
																MIN(wSeqNo) 
															FROM 
																eRollTranDtl 
															WHERE 
																wTranNo = @pRollTranNo
															and 
																wShift = '4'
															and
																wYear = @sYear
															and
																wMonth = @sMonth
																)
											)

				END 
				--INSERT RECORD eRollingTranDtl
				ELSE BEGIN
					DECLARE @sLastRowCageCodeIn				VARCHAR(14),
							@sLastRowCashType				VARCHAR(5),
							@sLastRowCompNo					INT,
							@sLastRowDate					DATE,
							@sLastRowAgentCodeIn			varchar(14),
							@sLastRowSeq					INT,
							@sPeriodLastRowPeriodCodeIn		VARCHAR(14)
					--GET Last Row
					SELECT  TOP 1 
						@sLastRowCageCodeIn		= wCageCodeIn,
						@sLastRowCashType		= wCashType,
						@sLastRowCompNo			= wCompNo,
						@sLastRowDate			= wDate, 
						@sLastRowAgentCodeIn	= wAgentCodeIn,
						@sLastRowSeq			= wSeqNo
					FROM 
						eRollTranDtl	
					WHERE 
						wTranNo = @pRollTranNo 
					ORDER BY 
						wSeqNo DESC 
					-- GET PeriodLastRow
					SELECT TOP 1 
						@sPeriodLastRowPeriodCodeIn	= wPeriodCodeIn
					FROM 
						eRollTranDtl
					WHERE 
						wTranNo = @pRollTranNo
					and 
						wYear = @sYear
					and 
						wMonth = @sMonth
					ORDER BY 
						wSeqNo DESC 
					
					EXEC spaGetRowID @pCompNo, 'eRollTranDtl', 1, @rtn = @sRID output;
					SET @sRollTranDtlCancelRowID = @sRID 
					-- INSERT Cancel eRollingTranDtl
					INSERT INTO eRollTranDtl(
							RowID,
							wCageCodeIn,
							wCurrCode,
							wFxRate,
                            wCashType,
                            wCompNo,
                            wDailyBal,
                            wMthBal,
							wCageDailyBal,
                            wCageMthBal,
                            wDate,
                            wPeriodCodeIn,
                            wYear,
                            wMonth,
                            wAgentCodeIn,
                            wPrtPage,
                            wPrtRow,
                            wRemark,
                            wRollDateTime,
                            wRolling,
                            wSeqNo,
                            wSetType,
                            wShift,
                            wTranNo,
                            wUpdBy,
                            wUpdDt
						)VALUES(
							@sRID,
							@sLastRowCageCodeIn,
							@pCurrCode,
							@pFxRate,
							@sLastRowCashType,
							@sLastRowCompNo,
							0,
							0,
							0,
							0,
							@sLastRowDate,
							@sPeriodLastRowPeriodCodeIn,
							dbo.fnGetPeriodCodeInYearMth(@sPeriodLastRowPeriodCodeIn,'Y','N'),
							dbo.fnGetPeriodCodeInYearMth(@sPeriodLastRowPeriodCodeIn,'N','Y'),
							@sLastRowAgentCodeIn,
							0,
							0,
							'ADJUST TO C',
							GETDATE(),
							(@srtdrC + @srtdrS + @srtdrI + @srtdrCI) * -1,
							@sLastRowSeq + 1,
							'KEY',
							'4',
							@pRollTranNo,
							@pUpdBy,
							GETDATE()
						)
					--INSERT New eRollingTranDtl
					EXEC spaGetRowID @pCompNo, 'eRollTranDtl', 1, @rtn = @sRID output;
					SET @sRollTranDtlNewRowID = @sRID
					INSERT INTO eRollTranDtl(
							RowID,
							wCageCodeIn,
							wCurrCode,
							wFxRate,
                            wCashType,
                            wCompNo,
                            wDailyBal,
                            wMthBal,
							wCageDailyBal,
                            wCageMthBal,
                            wDate,
                            wPeriodCodeIn,
                            wYear,
                            wMonth,
                            wAgentCodeIn,
                            wPrtPage,
                            wPrtRow,
                            wRemark,
                            wRollDateTime,
                            wRolling,
                            wSeqNo,
                            wSetType,
                            wShift,
                            wTranNo,
                            wUpdBy,
                            wUpdDt
						)VALUES(
							@sRID,
							@sLastRowCageCodeIn,
							@pCurrCode,
							@pFxRate,
							@sLastRowCashType,
							@sLastRowCompNo,
							0,
							0,
							0,
							0,
							@sLastRowDate,
							@sPeriodLastRowPeriodCodeIn,
							dbo.fnGetPeriodCodeInYearMth(@sPeriodLastRowPeriodCodeIn,'Y','N'),
							dbo.fnGetPeriodCodeInYearMth(@sPeriodLastRowPeriodCodeIn,'N','Y'),
							@sLastRowAgentCodeIn,
							0,
							0,
							'ADJUST TO C',
							GETDATE(),
							(@srtdrC + @srtdrS + @srtdrI + @srtdrCI) ,
							@sLastRowSeq + 2,
							'KEY',
							'4',
							@pRollTranNo,
							@pUpdBy,
							GETDATE()
						)

					
				END 
				PRINT 'End Update eRollingTranDtl'
					--GET @sRollTranDtlNewRowID and @sRollTranDtlNewRolling
					SELECT 	@sRollTranDtlNewRolling	= wRolling FROM eRollTranDtl WHERE RowID = @sRollTranDtlNewRowID
					PRINT 'Start Update eRollTranDtlRatio'
					--Cancel Cash Ratio
					-- IF Not eRollTranDtlRatio Insert ELSE UPDATE
					IF ((SELECT TOP 1 COUNT(*) FROM eRollTranDtlRatio WHERE wReferRID = @sRollTranDtlCancelRowID and wRollTypeCode = 'C') > 0) BEGIN
						UPDATE rtdr SET
							rtdr.wRollRatio = @srtdrC * -1,
							rtdr.wUpdBy = @pUpdBy,
							rtdr.wUpdDt = GETDATE()
						FROM 
							eRollTranDtlRatio rtdr
						WHERE 
							 wReferRID = @sRollTranDtlCancelRowID 
						and 
							wRollTypeCode = 'C'

					END 
					ELSE BEGIN
						EXEC spaGetRowID @pCompNo, 'eRollTranDtlRatio', 1, @rtn = @sRID output;
						INSERT INTO eRollTranDtlRatio(
									RowID,
									wReferRID,
									wRollTypeCode,
									wRollInput,
									wRatio,
									wRollRatio,
									wUpdBy,
									wUpdDt
									)VALUES(
									@sRID,
									@sRollTranDtlCancelRowID,
									'C',
									0,
									0,
									@srtdrC * -1,
									@pUpdBy,
									GETDATE()
									)

					END 

					--Cancel Capital Ratio 
					-- IF Not eRollTranDtlRatio Insert ELSE UPDATE
					IF ((SELECT TOP 1 COUNT(*) FROM eRollTranDtlRatio WHERE wReferRID = @sRollTranDtlCancelRowID and wRollTypeCode = 'S') > 0) BEGIN
						UPDATE rtdr SET
							rtdr.wRollRatio = @srtdrS * -1,
							rtdr.wUpdBy = @pUpdBy,
							rtdr.wUpdDt = GETDATE()
						FROM 
							eRollTranDtlRatio rtdr
						WHERE 
							 wReferRID = @sRollTranDtlCancelRowID 
						and 
							wRollTypeCode = 'S'

					END 
					ELSE BEGIN
						EXEC spaGetRowID @pCompNo, 'eRollTranDtlRatio', 1, @rtn = @sRID output;
						INSERT INTO eRollTranDtlRatio(
									RowID,
									wReferRID,
									wRollTypeCode,
									wRollInput,
									wRatio,
									wRollRatio,
									wUpdBy,
									wUpdDt
									)VALUES(
									@sRID,
									@sRollTranDtlCancelRowID,
									'S',
									0,
									0,
									@srtdrS * -1,
									@pUpdBy,
									GETDATE()
									)

					END 

					--Cancel IOU Ratio 
					-- IF Not eRollTranDtlRatio Insert ELSE UPDATE
					IF ((SELECT TOP 1 COUNT(*) FROM eRollTranDtlRatio WHERE wReferRID = @sRollTranDtlCancelRowID and wRollTypeCode = 'I') > 0) BEGIN
						UPDATE rtdr SET
							rtdr.wRollRatio = @srtdrI * -1,
							rtdr.wUpdBy = @pUpdBy,
							rtdr.wUpdDt = GETDATE()
						FROM 
							eRollTranDtlRatio rtdr
						WHERE 
							 wReferRID = @sRollTranDtlCancelRowID 
						and 
							wRollTypeCode = 'I'

					END 
					ELSE BEGIN
						EXEC spaGetRowID @pCompNo, 'eRollTranDtlRatio', 1, @rtn = @sRID output;
						INSERT INTO eRollTranDtlRatio(
									RowID,
									wReferRID,
									wRollTypeCode,
									wRollInput,
									wRatio,
									wRollRatio,
									wUpdBy,
									wUpdDt
									)VALUES(
									@sRID,
									@sRollTranDtlCancelRowID,
									'I',
									0,
									0,
									@srtdrI * -1,
									@pUpdBy,
									GETDATE()
									)

					END 

					--Cancel CIOU Ratio 
					-- IF Not eRollTranDtlRatio Insert ELSE UPDATE
					IF ((SELECT TOP 1 COUNT(*) FROM eRollTranDtlRatio WHERE wReferRID = @sRollTranDtlCancelRowID and wRollTypeCode = 'CI') > 0) BEGIN
						UPDATE rtdr SET
							rtdr.wRollRatio = @srtdrCI * -1,
							rtdr.wUpdBy = @pUpdBy,
							rtdr.wUpdDt = GETDATE()
						FROM 
							eRollTranDtlRatio rtdr
						WHERE 
							 wReferRID = @sRollTranDtlCancelRowID 
						and 
							wRollTypeCode = 'CI'

					END 
					ELSE BEGIN
						EXEC spaGetRowID @pCompNo, 'eRollTranDtlRatio', 1, @rtn = @sRID output;
						INSERT INTO eRollTranDtlRatio(
									RowID,
									wReferRID,
									wRollTypeCode,
									wRollInput,
									wRatio,
									wRollRatio,
									wUpdBy,
									wUpdDt
									)VALUES(
									@sRID,
									@sRollTranDtlCancelRowID,
									'CI',
									0,
									0,
									@srtdrCI * -1,
									@pUpdBy,
									GETDATE()
									)

					END 

					--New Cash Ratio
					-- IF Not eRollTranDtlRatio Insert ELSE UPDATE
					IF ((SELECT TOP 1 COUNT(*) FROM eRollTranDtlRatio WHERE wReferRID = @sRollTranDtlNewRowID and wRollTypeCode = 'C') > 0) BEGIN
						UPDATE rtdr SET
							rtdr.wRollRatio = @sRollTranDtlNewRolling,
							rtdr.wUpdBy = @pUpdBy,
							rtdr.wUpdDt = GETDATE()
						FROM 
							eRollTranDtlRatio rtdr
						WHERE 
							 wReferRID = @sRollTranDtlNewRowID 
						and 
							wRollTypeCode = 'C'

					END 
					ELSE BEGIN
						EXEC spaGetRowID @pCompNo, 'eRollTranDtlRatio', 1, @rtn = @sRID output;
						INSERT INTO eRollTranDtlRatio(
									RowID,
									wReferRID,
									wRollTypeCode,
									wRollInput,
									wRatio,
									wRollRatio,
									wUpdBy,
									wUpdDt
									)VALUES(
									@sRID,
									@sRollTranDtlNewRowID,
									'C',
									0,
									0,
									@sRollTranDtlNewRolling,
									@pUpdBy,
									GETDATE()
									)
					END 
				PRINT 'End Update eRollTranDtlRatio'
			SET @si = @si + 1
			FETCH NEXT FROM cuRollingYearMthLst INTO @sYear,@sMonth
			END
		CLOSE cuRollingYearMthLst
		DEALLOCATE cuRollingYearMthLst
		
		PRINT 'End cuRollingYearMthLst'	
	END 
	ELSE BEGIN
		PRINT 'Start Update eRollTranDtl'
		--UPDATE eRollTranDtl
		UPDATE eRollTranDtl SET 
			wRolling = 0,
			wUpdBy = @pUpdBy,
			wUpdDt = GETDATE()
		WHERE 
			wTranNo = @pRollTranNo
		and	
			wShift = '4'
		PRINT 'End Update eRollTranDtl'
		PRINT 'Start Update eRollTranDtlRatio'
		-- UPDATE eRollTranDtlRatio
		UPDATE rtdr SET 
			rtdr.wRollRatio = 0
		FROM
			eRollTranDtlRatio rtdr
		inner join 
			eRollTranDtl rtd on rtdr.wReferRID = rtd.RowID
		WHERE 
			rtd.wTranNo = @pRollTranNo 
		and 
			rtd.wShift = '4'
		and 
			rtdr.wRollRatio != 0
		PRINT 'End Update eRollTranDtlRatio'
	END

	----------------------------------------------------------------------------------------------------------------------

	--2018-08-29 OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
	DECLARE @sRollTranDtlIOURatioXML XML

	DECLARE @sTempRollTranNo TABLE(
		wTranNo VARCHAR(14)
	)

	--需要有IOU單的轉碼才需要計算
	INSERT INTO @sTempRollTranNo (wTranNo)
	SELECT ertdi.wTranNo
	FROM dbo.eRollTranDtlIOU ertdi WITH(NOLOCK)
	WHERE ertdi.wTranNo = @pRollTranNo
	GROUP BY ertdi.wTranNo

	IF EXISTS(SELECT 1 FROM @sTempRollTranNo)
	BEGIN
		--插入新的記錄
		SELECT @sRollTranDtlIOURatioXML = (SELECT wTranNo
											FROM @sTempRollTranNo
											FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = @sRollTranDtlIOURatioXML, -- xml
			@pRollTranDtlRIDXML = NULL,
			@pMainCompNo = @pCompNo, -- int
			@pErrCode = @pRtnCode OUTPUT, -- int
			@pErrMsg = @pErrMessage OUTPUT -- nvarchar(200)

		IF @pRtnCode <> 0
		BEGIN
			RAISERROR (@pErrMessage, 11, 1)
		END
	END

	----------------------------------------------------------------------------------------------------------------------

	------
	PRINT @pFRollDateTime
	PRINT @pRtdCompNo
	EXEC util.spzRecalRollTranDailyAndMonthlyBal @pFRollDateTime, @pRtdCompNo, @pAgentCodeIn, 1
	-------------------------------------
        SELECT @pRtnCode = 0, @pErrMessage = '';
      
		COMMIT TRAN tranUpdate
    END TRY
    BEGIN CATCH
		WHILE @@trancount <> 0 BEGIN
        	ROLLBACK TRAN
        END

		DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
        DECLARE @sRtnCodeLog INT;
        DECLARE @sErrMessageLog NVARCHAR(MAX)
		--SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
    	SELECT @sProc = OBJECT_NAME(@@PROCID)
		SET @pRtnCode = -1
        SET @pErrMessage = 'UNHANDLED_EXCEPTION';
		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProc, '', @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
		SELECT	-1 AS RowID
    END CATCH    
finally:
	WHILE @@trancount <> 0 BEGIN
       	ROLLBACK TRAN
	END
	  SELECT @sIOUBonusRowID AS RowID
END




GO
