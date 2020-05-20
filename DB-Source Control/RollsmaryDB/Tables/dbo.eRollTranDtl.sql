CREATE TABLE [dbo].[eRollTranDtl]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eRollTran__wComp__7CA612ED] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wCage__7D9A3726] DEFAULT (''),
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wTran__7E8E5B5F] DEFAULT (''),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF__eRollTran__wSeqN__7F827F98] DEFAULT ((1)),
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wShif__0076A3D1] DEFAULT (''),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eRollTran__wRoll__016AC80A] DEFAULT ([dbo].[fnUTC8Now]()),
[wCashType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wCash__025EEC43] DEFAULT (''),
[wRolling] [numeric] (22, 4) NOT NULL,
[wDailyBal] [numeric] (22, 4) NOT NULL,
[wMthBal] [numeric] (22, 4) NOT NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eRollTran__wRema__0353107C] DEFAULT (''),
[wSetType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eRollTran__wUpdD__044734B5] DEFAULT ([dbo].[fnUTC8Now]()),
[wPrtPage] [int] NULL CONSTRAINT [DF__eRollTran__wPrtP__053B58EE] DEFAULT ((0)),
[wPrtRow] [int] NULL CONSTRAINT [DF__eRollTran__wPrtR__062F7D27] DEFAULT ((0)),
[wRollTranBal] [numeric] (22, 4) NULL,
[wIOURefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleInstantTranNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCageDailyBal] [numeric] (22, 4) NULL,
[wCageMthBal] [numeric] (22, 4) NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wCurr__6FE114AC] DEFAULT ('HKD'),
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eRollTran__wFxRa__0817C599] DEFAULT ((1)),
[wIsMthInterestRoll] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsLocalCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthBy] [bigint] NULL,
[wFxRateChip] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__eRollTran__wFxRa__090BE9D2] DEFAULT ((1)),
[wRollingHKD] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__eRollTran__wRoll__0A000E0B] DEFAULT ((0)),
[wTelbSessionID] [varchar] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranDtl_wIOUSource] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wGuid__616A6ED1] DEFAULT (''),
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eRollTran__wArch__775B469E] DEFAULT ('N'),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranDtl_wSettleCurrCode] DEFAULT (''),
[wSettleInstantRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranDtl_wSettleInstantRefNo] DEFAULT (''),
[wPlaceUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eRollTranDtl_wPlaceUpdBy] DEFAULT ((0)),
[wSection] [int] NOT NULL CONSTRAINT [DF_eRollTranDtl_wSection] DEFAULT ('1')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRollTranDtl_Label] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()
	/*
	條件 : 直接授信+當天第一口轉碼
	*/
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000),
				@sToday			DATE = GETDATE(),
				@sRollTranDtlRowID  BIGINT;

		-- Insert statements for trigger here
		SELECT
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wCompNo,
		@sUpdBy = ISNULL(i.wUpdBy,0 ),
		@sRollTranDtlRowID = i.RowID
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
			IF (SELECT COUNT(1) FROM RollsMary.dbo.eRollTranDtl ertd
			INNER JOIN RollsMary.dbo.magent ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn			 
			WHERE ertd.wAgentCodeIn = @sAgentCodeIn AND ertd.RowID = @sRollTranDtlRowID AND ertd.wDate = @sToday AND ma.wIsDirectCreditAcc = 'Y' AND ma.wStatus = 'A') = 1 BEGIN
			SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
							',@pIsUpdate = ''Y''' +
							',@pErrCode=@pErrCode OUTPUT' + 
							',@pErrMsg=@pErrMsg OUTPUT' 
			
			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_ROLLING',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_ROLLING',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

			END
		END	
	END
END
GO
DISABLE TRIGGER [dbo].[treRollTranDtl_Label] ON [dbo].[eRollTranDtl]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treRollTranDtlLog] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = dbo.fnUTC8Now();
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) NOT IN (N'skipTableLog',N'skipLog') BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, null, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRollTranDtlStaging] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = dbo.fnUTC8Now();
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) NOT IN ( N'skipStaging',N'skipLog') BEGIN
		BEGIN TRY
        	-- In case header missing when delete records --------------
            IF EXISTS(SELECT 1 FROM deleted d LEFT JOIN eRollTran rt ON d.wTranNo = rt.wTranNo WHERE rt.RowID IS NULL) BEGIN
            	-- Use Recal 
                DECLARE @sRecalAgentCodeIn VARCHAR(14) = ''
                DECLARE @sRecalYearMth CHAR(6) = ''
                DECLARE @sRecalCompNo int = 0
                DECLARE @sRecalCageCodeIn VARCHAR(14) = ''
                DECLARE @sCntAgentCodeIn INT, @sCntYearMth INT, @sCntCompNo INT, @sCntCageCodeIn INT
                
				SELECT 
                	@sCntAgentCodeIn = COUNT(DISTINCT wAgentCodeIn),
                    @sCntYearMth = COUNT(DISTINCT CONCAT(wYear, wMonth)),
                    @sCntCompNo = COUNT(DISTINCT wCompNo),
                    @sCntCageCodeIn = COUNT(DISTINCT wCageCodeIn)
                FROM
    	        	deleted
                    
                IF @sCntAgentCodeIn = 1
                	SELECT @sRecalAgentCodeIn = wAgentCodeIn FROM deleted
                IF @sCntYearMth = 1
                	SELECT @sRecalYearMth = CONCAT(wYear, wMonth) FROM deleted
                IF @sCntCompNo = 1
                	SELECT @sRecalCompNo = wCompNo FROM deleted
                IF @sCntCageCodeIn = 1
                	SELECT @sRecalCageCodeIn = wCageCodeIn FROM deleted
                
				EXEC util.RecalAgentBalRollingMth 
					@pAgentCodeIn = @sRecalAgentCodeIn,
					@pYearMth = @sRecalYearMth,
					@pCompNo = @sRecalCompNo,
					@pCageCodeIn = @sRecalCageCodeIn,
					@pUpdate = 'Y',
					@pReturnDiffRecord = 'N'

                RETURN;
            END            
            -- END In case header missing when delete records --------------
        
			DECLARE	@sAgentBalRollingMth TABLE (
				wYearMth varchar(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode varchar(3),
				wRolling numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKey numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKeyHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosed numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosedHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettled numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wCageCodeIn VARCHAR(14)
			)
			
			DECLARE	@sAgentBalRollingMthSum TABLE (
				wYearMth varchar(6) NOT NULL,
				wAgentCodeIn varchar(14) NOT NULL,
				wCompNo int NOT NULL,
				wCurrCode varchar(3),
				wRolling numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKey numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingKeyHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosed numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingClosedHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettled numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlay numeric(22, 4) DEFAULT 0 NOT NULL,
				wRollingInstantSettledBPlayHKD numeric(22, 4) DEFAULT 0 NOT NULL,
				wCageCodeIn VARCHAR(14)
			)
			
			DECLARE 
				@sActionType		CHAR(1),
				@sRowID				BIGINT = 0,
				@sTranNo			VARCHAR(14),
				@sTotRollingAmt		DECIMAL(18, 4)
					
			IF EXISTS(SELECT * FROM inserted) BEGIN
				SET @sActionType = 'i';

				
				INSERT INTO @sAgentBalRollingMth 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rtdI.wCompNo,
					rtdI.wCurrCode,
					wRolling = ISNULL(SUM(rtdI.wRolling), 0),
					wRollingHKD = ISNULL(SUM(rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip), 0),
					wRollingKey = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingKeyHKD = ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingClosed = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingClosedHKD = ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettled = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledHKD = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingBPlay = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingBPlayHKD = ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettledBPlay = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledBPlayHKD = ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					rtdI.wCageCodeIn
				FROM
					inserted rtdI 
				LEFT JOIN
					eRollTran rt ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rtdI.wCompNo, rtdI.wCurrCode, rtdI.wCageCodeIn

				----------------------------------------
				--Start update Telebet point settle type OP#4626
				SELECT 
					@sTranNo = rtd.wTranNo,
					@sTotRollingAmt = SUM(rtd.wRolling)
				FROM
					inserted i
				INNER JOIN
					eRollTranDtl rtd WITH (NOLOCK) ON i.wTranNo = rtd.wTranNo
				GROUP BY
					rtd.wTranNo

				UPDATE ert
				SET ert.wPointSettleType = (CASE WHEN ert.wShowType = '' AND (ISNULL(ert.wTelbSessionID, 0) <> 0) AND ert.wIsSCGunner = 'Y' AND @sTotRollingAmt BETWEEN 0 AND 200000 THEN 'NONE' ELSE '' END)
				FROM dbo.eRollTran ert
				WHERE wTranNo = @sTranNo
			END
			
			IF EXISTS(SELECT * FROM deleted) BEGIN
				IF @sActionType = 'i'
					SET @sActionType = 'u'
				ELSE
					SET @sActionType = 'd'
					
				INSERT INTO @sAgentBalRollingMth 
					(wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, wRollingClosed, wRollingClosedHKD, 
					wRollingInstantSettled, wRollingInstantSettledHKD, wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
				SELECT
					CONCAT(rtdI.wYear, rtdI.wMonth),
					rtdI.wAgentCodeIn, 
					rt.wCompNo,
					rt.wCurrCode,
					wRolling = -1 * ISNULL(SUM(rtdI.wRolling), 0),
					wRollingHKD = -1 * ISNULL(SUM(rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip), 0),
					wRollingKey = -1 * ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingKeyHKD = -1 * ISNULL(SUM(CASE WHEN rtdI.wSetType = 'KEY' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingClosed = -1 * ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingClosedHKD = -1 * ISNULL(SUM(CASE WHEN rt.wStatus = 'C' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettled = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledHKD = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingBPlay = -1 * ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingBPlayHKD = -1 * ISNULL(SUM(CASE WHEN isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					wRollingInstantSettledBPlay = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling ELSE 0 END), 0),
					wRollingInstantSettledBPlayHKD = -1 * ISNULL(SUM(CASE WHEN ISNULL(rtdI.wSettleInstantTranNo, '') != '' AND isnull(rt.wShowType,'') IN ('B','BG','BE') THEN rtdI.wRolling * rtdI.wFxRate * rtdI.wFxRateChip ELSE 0 END), 0),
					rtdI.wCageCodeIn
				FROM
					deleted rtdI 
				LEFT JOIN
					eRollTran rt ON rtdI.wTranNo = rt.wTranNo
				GROUP BY
					rtdI.wAgentCodeIn, rtdI.wYear, rtdI.wMonth, rt.wCompNo, rt.wCurrCode, rtdI.wCageCodeIn
			END
			
			INSERT INTO
				@sAgentBalRollingMthSum 
				(wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				wRolling, wRollingHKD, wRollingKey, wRollingKeyHKD, 
                wRollingClosed, wRollingClosedHKD, wRollingInstantSettled, wRollingInstantSettledHKD, 
                wRollingBPlay, wRollingBPlayHKD, wRollingInstantSettledBPlay, wRollingInstantSettledBPlayHKD, wCageCodeIn)
			SELECT
				 wYearMth, wAgentCodeIn, wCompNo, wCurrCode,
				 SUM(ISNULL(wRolling, 0)), SUM(ISNULL(wRollingHKD, 0)), SUM(ISNULL(wRollingKey, 0)), SUM(ISNULL(wRollingKeyHKD, 0)), 
                 SUM(ISNULL(wRollingClosed, 0)), SUM(ISNULL(wRollingClosedHKD, 0)), SUM(ISNULL(wRollingInstantSettled, 0)), SUM(ISNULL(wRollingInstantSettledHKD, 0)), 
                 SUM(ISNULL(wRollingBPlay, 0)), SUM(ISNULL(wRollingBPlayHKD, 0)), SUM(ISNULL(wRollingInstantSettledBPlay, 0)), SUM(ISNULL(wRollingInstantSettledBPlayHKD, 0)), wCageCodeIn
			FROM
				@sAgentBalRollingMth
			GROUP BY
				wAgentCodeIn, wYearMth, wCompNo, wCurrCode, wCageCodeIn

			

			-- Ensure mAgentBalRollingMth has all records before update
			INSERT INTO
				mAgentBalRollingMth (wYearMth, wAgentCodeIn, wCompNo, wCurrCode, wCageCodeIn)
			SELECT
				tmp.wYearMth, tmp.wAgentCodeIn, tmp.wCompNo, tmp.wCurrCode, tmp.wCageCodeIn
			FROM
				@sAgentBalRollingMthSum tmp
			LEFT JOIN
				mAgentBalRollingMth abrm ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND abrm.wCageCodeIn = tmp.wCageCodeIn
			WHERE
				abrm.wYearMth IS NULL
				
			-- UPDATE mAgentBalRollingMth value
			IF EXISTS(
				SELECT 1 FROM @sAgentBalRollingMthSum 
				WHERE 
					wRolling != 0 OR wRollingHKD != 0 OR wRollingKey != 0 OR wRollingKeyHKD != 0 OR 
					wRollingClosed != 0 OR wRollingClosedHKD != 0 OR wRollingInstantSettled != 0 OR wRollingInstantSettledHKD != 0 OR 
					wRollingBPlay != 0 OR wRollingBPlayHKD != 0 OR wRollingInstantSettledBPlay != 0 OR wRollingInstantSettledBPlayHKD != 0) BEGIN
				UPDATE
					abrm
				SET
					wRolling = abrm.wRolling + tmp.wRolling, 
					wRollingHKD = abrm.wRollingHKD + tmp.wRollingHKD, 
					wRollingKey = abrm.wRollingKey + tmp.wRollingKey, 
					wRollingKeyHKD = abrm.wRollingKeyHKD + tmp.wRollingKeyHKD, 
					wRollingClosed = abrm.wRollingClosed + tmp.wRollingClosed, 
					wRollingClosedHKD = abrm.wRollingClosedHKD + tmp.wRollingClosedHKD,
					wRollingInstantSettled = abrm.wRollingInstantSettled + tmp.wRollingInstantSettled, 
					wRollingInstantSettledHKD = abrm.wRollingInstantSettledHKD + tmp.wRollingInstantSettledHKD, 
					wRollingBPlay = abrm.wRollingBPlay + tmp.wRollingBPlay, 
					wRollingBPlayHKD = abrm.wRollingBPlayHKD + tmp.wRollingBPlayHKD,
					wRollingInstantSettledBPlay = abrm.wRollingInstantSettledBPlay + tmp.wRollingInstantSettledBPlay, 
					wRollingInstantSettledBPlayHKD = abrm.wRollingInstantSettledBPlayHKD + tmp.wRollingInstantSettledBPlayHKD, 
					wUpdDT = @sNow
				FROM
					mAgentBalRollingMth abrm
				INNER JOIN
					@sAgentBalRollingMthSum tmp ON tmp.wYearMth = abrm.wYearMth AND tmp.wAgentCodeIn = abrm.wAgentCodeIn AND tmp.wCompNo = abrm.wCompNo AND tmp.wCurrCode = abrm.wCurrCode AND tmp.wCageCodeIn = abrm.wCageCodeIn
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
					@sProcedureName = 'treRollTranDtlStaging'
				
				-- Write Log
				EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
	END
END
GO
DISABLE TRIGGER [dbo].[treRollTranDtlStaging] ON [dbo].[eRollTranDtl]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treRollTranDtlTelebet] ON [dbo].[eRollTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or cast(@sContext_info as varchar(128)) NOT IN ( N'skipTelebet',N'skipLog') BEGIN
		BEGIN TRY
			DECLARE 
				@sActionType		CHAR(1),
				@sTranNo			VARCHAR(14),
				@sTotRollingAmt		DECIMAL(18, 4)
					
			IF EXISTS(SELECT * FROM inserted) BEGIN
				SET @sActionType = 'i';

				--Start update Telebet point settle type OP#4626
				SELECT 
					@sTranNo = rtd.wTranNo,
					@sTotRollingAmt = SUM(rtd.wRolling)
				FROM
					inserted i
				INNER JOIN
					eRollTranDtl rtd WITH (NOLOCK) ON i.wTranNo = rtd.wTranNo
				GROUP BY
					rtd.wTranNo

				UPDATE ert
				SET ert.wPointSettleType = (CASE WHEN ert.wShowType IN ('', 'E') AND (ISNULL(ert.wTelbSessionID, 0) <> 0) AND ert.wIsSCGunner = 'Y' AND @sTotRollingAmt BETWEEN 0 AND 200000 THEN 'NONE' ELSE '' END)
				FROM dbo.eRollTran ert
				WHERE wTranNo = @sTranNo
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
					@sProcedureName = 'treRollTranDtlTelebet'
				
				-- Write Log
				EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @sCatchErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
	END
END
GO
ALTER TABLE [dbo].[eRollTranDtl] ADD CONSTRAINT [eRollTranDtl_pk] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl15] ON [dbo].[eRollTranDtl] ([wAgentCodeIn]) INCLUDE ([RowID], [wCageCodeIn], [wCompNo], [wCurrCode], [wFxRateChip], [wMonth], [wRolling], [wSettleInstantTranNo], [wTranNo], [wYear]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl11] ON [dbo].[eRollTranDtl] ([wAgentCodeIn], [wSettleInstantTranNo]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl01] ON [dbo].[eRollTranDtl] ([wCompNo], [wDate]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl02] ON [dbo].[eRollTranDtl] ([wCompNo], [wPeriodCodeIn]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl09] ON [dbo].[eRollTranDtl] ([wCompNo], [wSetType], [wUpdDt]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl06] ON [dbo].[eRollTranDtl] ([wDate]) INCLUDE ([RowID], [wCompNo], [wFxRate], [wFxRateChip], [wTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl13] ON [dbo].[eRollTranDtl] ([wGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl07] ON [dbo].[eRollTranDtl] ([wIOURefNo]) INCLUDE ([wRolling]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl04] ON [dbo].[eRollTranDtl] ([wPeriodCodeIn]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [PI_eRollTranDtl05] ON [dbo].[eRollTranDtl] ([wTranNo]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl16] ON [dbo].[eRollTranDtl] ([wTranNo], [RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl14] ON [dbo].[eRollTranDtl] ([wYear], [wMonth], [wAgentCodeIn]) INCLUDE ([wCurrCode], [wRollDateTime], [wRolling], [wTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtl03] ON [dbo].[eRollTranDtl] ([wYear], [wMonth], [wDate]) INCLUDE ([wCompNo], [wTranNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE STATISTICS [_WA_Sys_00000024_7BB1EEB4] ON [dbo].[eRollTranDtl] ([wRollSource])
GO
