CREATE TABLE [dbo].[eOperateTranDtl] (
    [RowID]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateTranRID]         BIGINT          NOT NULL,
    [wSeqNo]                  INT             CONSTRAINT [DF__eOperateT__wSeqN__729E511D] DEFAULT ((0)) NOT NULL,
    [wCompNo]                 INT             NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    NOT NULL,
    [wCurDateTime]            DATETIME2 (7)   CONSTRAINT [DF__eOperateT__wCurD__5CD6CB2B] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]                   DATE            NOT NULL,
    [wShift]                  CHAR (1)        NOT NULL,
    [wGunterID]               VARCHAR (30)    NULL,
    [wPeriodCodeIn]           VARCHAR (14)    NULL,
    [wGameSite]               VARCHAR (30)    NOT NULL,
    [wGameSiteTax]            NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wGame__73927556] DEFAULT ((0)) NOT NULL,
    [wAgentCodeIn]            VARCHAR (14)    NOT NULL,
    [wIntroducer]             VARCHAR (14)    NOT NULL,
    [wRollTranNo]             VARCHAR (14)    NOT NULL,
    [wMutiplyPercentage]      NUMERIC (18, 4) NOT NULL,
    [wCommType]               VARCHAR (5)     NOT NULL,
    [wCommRate]               NUMERIC (18, 4) NOT NULL,
    [wTableName]              NVARCHAR (50)   CONSTRAINT [DF__eOperateT__wTabl__7486998F] DEFAULT ('') NOT NULL,
    [wPlayType]               VARCHAR (10)    NOT NULL,
    [wRemark]                 NVARCHAR (1000) NOT NULL,
    [wStatusPlace]            VARCHAR (5)     CONSTRAINT [DF__eOperateT__wStat__757ABDC8] DEFAULT ('') NOT NULL,
    [wStatusOperate]          VARCHAR (5)     CONSTRAINT [DF__eOperateT__wStat__766EE201] DEFAULT ('') NOT NULL,
    [wStatusSMS]              VARCHAR (5)     CONSTRAINT [DF__eOperateT__wStat__7763063A] DEFAULT ('0') NOT NULL,
    [wCapital]                NUMERIC (18, 4) NOT NULL,
    [wCapitalTemp]            NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wCapi__78572A73] DEFAULT ((0)) NULL,
    [wCapitalTempSMS]         NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wCapi__794B4EAC] DEFAULT ((0)) NULL,
    [wCapitalCurrCode]        VARCHAR (3)     NOT NULL,
    [wCapitalFxRate]          NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCapi__7A3F72E5] DEFAULT ((1)) NOT NULL,
    [wCapitalFxRateDiv]       NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCapi__16DC7CEA] DEFAULT ((0)) NULL,
    [wCustAmount]             NUMERIC (18, 4) NULL,
    [wCustCurrCode]           VARCHAR (3)     CONSTRAINT [DF__eOperateT__wCust__7B33971E] DEFAULT ('') NOT NULL,
    [wCustFxRate]             NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCust__098281CC] DEFAULT ((1)) NOT NULL,
    [wCustFxRateDiv]          NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCust__15E858B1] DEFAULT ((0)) NULL,
    [wAmount]                 NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wAmou__7D1BDF90] DEFAULT ((0)) NOT NULL,
    [wCapitalToCompFxRate]    NUMERIC (12, 6) CONSTRAINT [DF_eOperateTranDtl_wCapitalToCompFxRate] DEFAULT ((1)) NULL,
    [wCapitalToCompFxRateDiv] NUMERIC (12, 6) CONSTRAINT [DF_eOperateTranDtl_wCapitalToCompFxRateDiv] DEFAULT ((1)) NULL,
    [wCustToCompFxRate]       NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCust__55CDD39C] DEFAULT ((1)) NULL,
    [wCustToCompFxRateDiv]    NUMERIC (12, 6) CONSTRAINT [DF__eOperateT__wCust__56C1F7D5] DEFAULT ((1)) NULL,
    [wRolling]                NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wRoll__7E1003C9] DEFAULT ((0)) NOT NULL,
    [wWinLoss]                NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wWinL__7F042802] DEFAULT ((0)) NOT NULL,
    [wSendAgentSMS]           CHAR (1)        CONSTRAINT [DF__eOperateT__wSend__7FF84C3B] DEFAULT ('N') NOT NULL,
    [wOpenBalance]            NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wOpen__00EC7074] DEFAULT ((0)) NULL,
    [wStartBy]                BIGINT          NULL,
    [wEndBy]                  BIGINT          NULL,
    [wUpdBy]                  BIGINT          NOT NULL,
    [wUpdDt]                  DATETIME2 (7)   CONSTRAINT [DF__eOperateT__wUpdD__5DCAEF64] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wOpenBalanceRemark]      NVARCHAR (500)  CONSTRAINT [DF__eOperateT__wOpen__0F3B5B22] DEFAULT ('') NULL,
    [wGunterLogin]            VARCHAR (30)    CONSTRAINT [DF__eOperateT__wGunt__1217C7CD] DEFAULT ('') NULL,
    [wGunterPassword]         VARCHAR (30)    CONSTRAINT [DF__eOperateT__wGunt__130BEC06] DEFAULT ('') NULL,
    [wExternalAgentCodeName]  NVARCHAR (100)  CONSTRAINT [DF__eOperateT__wExte__1400103F] DEFAULT ('') NULL,
    [wFollowStaff]            NVARCHAR (100)  CONSTRAINT [DF__eOperateT__wFoll__14F43478] DEFAULT ('') NULL,
    [wCapitalTempRemark]      NVARCHAR (100)  CONSTRAINT [DF__eOperateT__wCapi__18C4C55C] DEFAULT ('') NULL,
    [wMainDailySeqNo]         INT             CONSTRAINT [DF__eOperateT__wMain__46217BB8] DEFAULT ((0)) NULL,
    [wOnTableCapitalAmt]      NUMERIC (18, 4) NULL,
    [wCustBetRemark]          NVARCHAR (500)  NULL,
    [wCapitalTempSMSStr]      VARCHAR (100)   NULL,
    [wInDateTime]             DATETIME2 (7)   NULL,
    [wOutDateTime]            DATETIME2 (7)   NULL,
    [wAuthBy]                 BIGINT          NULL,
    [wSettleCurrCode]         VARCHAR (3)     CONSTRAINT [DF_eOperateTranDtl_wSettleCurrCode] DEFAULT ('HKD') NOT NULL,
    [wLastSectionNo]          INT             CONSTRAINT [DF_eOperateTranDtl_wLastSectionNo] DEFAULT ((0)) NOT NULL,
    [wLastSectionRolling]     NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wLast__5DEAEAF5] DEFAULT ((0)) NOT NULL,
    [wLastSectionWinLoss]     NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wLast__5EDF0F2E] DEFAULT ((0)) NOT NULL,
    [wLastRolling]            NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wLast__5FD33367] DEFAULT ((0)) NOT NULL,
    [wLastWinLoss]            NUMERIC (18, 4) CONSTRAINT [DF__eOperateT__wLast__60C757A0] DEFAULT ((0)) NOT NULL,
    [wTotCapitalTempSMS]      NUMERIC (18, 4) NULL,
    [wExtRemark]              NVARCHAR (1000) NULL,
    [wIntroduceRemark]        NVARCHAR (1000) NULL,
    CONSTRAINT [eOperateTranDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO

CREATE TRIGGER [dbo].[treOperateTranDtlLog] ON [dbo].[eOperateTranDtl]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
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
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END