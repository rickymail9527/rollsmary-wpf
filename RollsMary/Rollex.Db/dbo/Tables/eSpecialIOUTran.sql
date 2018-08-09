CREATE TABLE [dbo].[eSpecialIOUTran] (
    [RowID]              BIGINT          NOT NULL,
    [wCompNo]            INT             CONSTRAINT [DF_eSpecialIOUTran_wCompNo] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    CONSTRAINT [DF_eSpecialIOUTran_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wDate]              DATE            NOT NULL,
    [wLoanDateTime]      DATETIME2 (7)   NULL,
    [wCurDateTime]       DATETIME2 (7)   CONSTRAINT [DF_eSpecialIOUTran_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wInputDateTime]     DATETIME2 (7)   NULL,
    [wCheckOutDateTime]  DATETIME2 (7)   NULL,
    [wShift]             CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wShift] DEFAULT ('') NOT NULL,
    [wCounter]           VARCHAR (2)     CONSTRAINT [DF_eSpecialIOUTran_wCounter] DEFAULT ('1') NOT NULL,
    [wType]              VARCHAR (50)    NOT NULL,
    [wTranType]          VARCHAR (50)    CONSTRAINT [DF_eSpecialIOUTran_wTranType] DEFAULT ('') NOT NULL,
    [wIOUType]           VARCHAR (50)    CONSTRAINT [DF_eSpecialIOUTran_wIOUType] DEFAULT ('') NULL,
    [wSite]              VARCHAR (15)    NULL,
    [wBetLocation]       NVARCHAR (50)   NULL,
    [wAgentCodeIn]       VARCHAR (14)    CONSTRAINT [DF_eSpecialIOUTran_wAgentCodeIn] DEFAULT ('') NOT NULL,
    [wAgentCodeInRoll]   VARCHAR (14)    CONSTRAINT [DF_eSpecialIOUTran_wAgentCodeInRoll] DEFAULT ('') NULL,
    [wAgentCodeInFroze]  VARCHAR (14)    NULL,
    [wAgentStaff]        NVARCHAR (100)  CONSTRAINT [DF_eSpecialIOUTran_wAgentStaff] DEFAULT ('') NULL,
    [wGuarantorCodeIn]   VARCHAR (14)    NULL,
    [wCustomerRid]       BIGINT          CONSTRAINT [DF_eSpecialIOUTran_wBorrower] DEFAULT ('') NULL,
    [wOrgDate]           DATETIME2 (7)   NULL,
    [wRefNo]             VARCHAR (50)    CONSTRAINT [DF_eSpecialIOUTran_wRefNo] DEFAULT ('') NULL,
    [wCurrCode]          VARCHAR (3)     CONSTRAINT [DF_eSpecialIOUTran_wCurrCode] DEFAULT ('') NULL,
    [wFxRate]            NUMERIC (12, 6) CONSTRAINT [DF_eSpecialIOUTran_wExchangeRate] DEFAULT ((0)) NULL,
    [wAmountForeign]     NUMERIC (18, 4) NULL,
    [wAmount]            NUMERIC (18, 4) NULL,
    [wCreditDay]         INT             CONSTRAINT [DF_eSpecialIOUTran_wCreditDay] DEFAULT ((0)) NOT NULL,
    [wPenaltyRate]       NUMERIC (18, 4) CONSTRAINT [DF_eSpecialIOUTran_wPenaltyRate] DEFAULT ((0)) NOT NULL,
    [wSysRemark]         NVARCHAR (1500) NULL,
    [wRemark]            NVARCHAR (1500) CONSTRAINT [DF_eSpecialIOUTran_wRemark] DEFAULT ('') NULL,
    [wChqCodeIn]         VARCHAR (14)    CONSTRAINT [DF_eSpecialIOUTran_wChqCodeIn] DEFAULT ('') NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wStatus] DEFAULT ('') NOT NULL,
    [wLastSettleDate]    DATE            NULL,
    [wTotSetAmt]         NUMERIC (18, 4) CONSTRAINT [DF_eSpecialIOUTran_wTotSetAmt] DEFAULT ((0)) NULL,
    [wReferRID]          VARCHAR (50)    CONSTRAINT [DF_eSpecialIOUTran_wReferRID] DEFAULT ('') NULL,
    [wLinkRefNo]         VARCHAR (50)    CONSTRAINT [DF_eSpecialIOUTran_wLinkRefNo] DEFAULT ('') NULL,
    [wPeriodCodeIn]      VARCHAR (14)    NULL,
    [wReturnType]        VARCHAR (10)    CONSTRAINT [DF_eSpecialIOUTran_wReturnType] DEFAULT ('') NULL,
    [wConditionType]     VARCHAR (10)    CONSTRAINT [DF_eSpecialIOUTran_wConditionType] DEFAULT ('') NULL,
    [wIsMthInterestIOU]  CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wIsMthInterestIOU] DEFAULT ('N') NULL,
    [wPenaltyRtnAmount]  NUMERIC (18, 4) CONSTRAINT [DF_eSpecialIOUTran_wPenaltyRtnAmount] DEFAULT ((0)) NULL,
    [wPenaltyRtnRid]     BIGINT          NULL,
    [wUpdBy]             BIGINT          NULL,
    [wUpdDt]             DATETIME2 (7)   CONSTRAINT [DF__eSpecialI__wUpdD__18227982] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wFrozeDt]           DATETIME2 (7)   NULL,
    [wAuthBy]            BIGINT          NULL,
    [wGroupTotal]        NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wGrou__2744C181] DEFAULT ((0)) NULL,
    [wGroupAllTotal]     NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wGrou__2838E5BA] DEFAULT ((0)) NULL,
    [wIsVoid]            CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wIsVoid] DEFAULT ('N') NULL,
    [wVoidRid]           BIGINT          NULL,
    [wSettleCompNo]      INT             NULL,
    [wBadDebt]           CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wBadDebt] DEFAULT ('N') NULL,
    [wOperateRefNo]      VARCHAR (20)    NULL,
    [wForeignRefNo]      VARCHAR (20)    NULL,
    [wForeignTourNo]     VARCHAR (20)    NULL,
    [wSettleCurrCode]    VARCHAR (3)     NULL,
    [wFxRateHKD]         NUMERIC (12, 6) NULL,
    [wAmountHKD]         NUMERIC (18, 4) CONSTRAINT [DF_eSpecialIOUTran_wAmount] DEFAULT ((0)) NULL,
    [wTotSetAmtHKD]      NUMERIC (18, 4) NULL,
    [wToken]             VARCHAR (40)    NULL,
    [wGuid]              VARCHAR (30)    NULL,
    [wRollSource]        VARCHAR (15)    CONSTRAINT [DF__eSpecialI__wIOUS__315A9DA5] DEFAULT ('') NULL,
    [wRateType]          CHAR (1)        CONSTRAINT [DF_eSpecialIOUTran_wRateType] DEFAULT ('D') NOT NULL,
    [wHoldStoreRate]     NUMERIC (12, 6) CONSTRAINT [DF__eSpecialI__wHold__2E49F227] DEFAULT ((0)) NOT NULL,
    [wMaxIOUHoldAmt]     NUMERIC (18, 4) CONSTRAINT [DF__eSpecialI__wMaxI__2F3E1660] DEFAULT ((0)) NOT NULL,
    [wCreditAgentCodeIn] VARCHAR (14)    CONSTRAINT [DF__eSpecialI__wCred__30323A99] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eSpeicalIOUTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);










































GO



GO



GO

GO



GO



GO

GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍結柴出M 時凍結金額', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialIOUTran', @level2type = N'COLUMN', @level2name = N'wMaxIOUHoldAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍卡出M 時凍卡匯率', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialIOUTran', @level2type = N'COLUMN', @level2name = N'wHoldStoreRate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'借貸來源', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSpecialIOUTran', @level2type = N'COLUMN', @level2name = N'wCreditAgentCodeIn';


GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran05]
    ON [dbo].[eSpecialIOUTran]([wGuid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran04]
    ON [dbo].[eSpecialIOUTran]([wStatus] ASC, [wTranType] ASC)
    INCLUDE([RowID], [wCompNo], [wCurDateTime], [wCheckOutDateTime], [wType], [wAgentCodeIn], [wRefNo], [wCurrCode], [wFxRate], [wAmount], [wCreditDay], [wPenaltyRate], [wLastSettleDate], [wTotSetAmt], [wIsVoid], [wBadDebt], [wAmountHKD], [wTotSetAmtHKD]);


GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran03]
    ON [dbo].[eSpecialIOUTran]([wTranType] ASC)
    INCLUDE([wCurDateTime], [wCheckOutDateTime], [wRefNo], [wCreditDay]);


GO
CREATE NONCLUSTERED INDEX [PI_eSpecialIOUTran02]
    ON [dbo].[eSpecialIOUTran]([wType] ASC, [wCheckOutDateTime] ASC, [wTranType] ASC)
    INCLUDE([RowID], [wAgentCodeIn], [wAgentCodeInRoll], [wStatus], [wTotSetAmt], [wAmount], [wCompNo], [wCreditDay], [wLastSettleDate], [wRefNo], [wSite]);


GO
CREATE NONCLUSTERED INDEX [PI_eSpeacialIOUTran_01]
    ON [dbo].[eSpecialIOUTran]([wAgentCodeIn] ASC)
    INCLUDE([RowID], [wCurDateTime], [wTranType], [wType]);


GO
CREATE TRIGGER [dbo].[treSpecialIOUTranStaging] ON [dbo].[eSpecialIOUTran]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	DECLARE @sContext_info varbinary(128)
	SET @sContext_info = CONTEXT_INFO()
	IF @sContext_info is null or (CAST(@sContext_info as varchar(128)) <> N'skipRecalAgentIOU' AND cast(@sContext_info as varchar(128)) <> 'skipTableLog') BEGIN
		DECLARE 
			@sActionType	CHAR(1) = '',
			@sAgentCodeIn	VARCHAR(MAX) = '',
            @sXML			XML,
            @sCompNo		INT,
            @sUpdBy			BIGINT
		
		IF EXISTS(SELECT 1 FROM inserted) BEGIN
			SET @sActionType = 'i';
		END
		
		IF EXISTS(SELECT 1 FROM deleted) BEGIN
			IF @sActionType = 'i' 
				SET @sActionType = 'u'
			ELSE
				SET @sActionType = 'd'
		END
		
		SELECT 
			@sAgentCodeIn = CONCAT(@sAgentCodeIn, wAgentCodeIn, ',')
		FROM (
			SELECT wAgentCodeIn FROM inserted GROUP BY wAgentCodeIn
			UNION
			SELECT wAgentCodeIn FROM deleted GROUP BY wAgentCodeIn
		) tmp GROUP BY wAgentCodeIn
		
		SELECT 
        	TOP 1
			@sCompNo = wCompNo,
            @sUpdBy = wUpdBy
		FROM (
			SELECT wCompNo, wUpdBy FROM inserted GROUP BY wCompNo, wUpdBy
			UNION
			SELECT wCompNo, wUpdBy FROM deleted GROUP BY wCompNo, wUpdBy
		) tmp
        
		SELECT @sXML=
			(SELECT 
				wCompNo = @sCompNo, wProcsType = 'RECAL_AGENTIOU', wSpName = 'util.RecalAgentIOU', 
                wSpParam = CONCAT('@pAgentCodeInCSV = ''', @sAgentCodeIn, ''''), wUpdBy = @sUpdBy
			FOR XML RAW('Record'), ROOT('DataSet'))
            
		--EXEC [spa].[SetQueProcs] 'RECAL_AGENTIOU', @sXML, 0, ''
		EXEC util.RecalAgentIOU @sAgentCodeIn
    END
END
GO
CREATE TRIGGER [dbo].[treSpecialIOUTranLog] ON [dbo].[eSpecialIOUTran]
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