CREATE TABLE [dbo].[eIOUTran] (
    [RowID]                     BIGINT          NOT NULL,
    [wCompNo]                   INT             CONSTRAINT [DF__eIOUTran__wCompN__1E256B9B] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]               VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wCage__47C9CD08] DEFAULT ('') NOT NULL,
    [wDate]                     DATE            NOT NULL,
    [wCurDateTime]              DATETIME2 (7)   CONSTRAINT [DF__eIOUTran__wCurDa__69678A99] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]                    CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wShif__4AA639B3] DEFAULT ('') NOT NULL,
    [wCounter]                  VARCHAR (2)     CONSTRAINT [DF__tmp_ms_xx__wCoun__4B9A5DEC] DEFAULT ('1') NOT NULL,
    [wTranType]                 VARCHAR (5)     CONSTRAINT [DF__tmp_ms_xx__wTran__4C8E8225] DEFAULT ('') NOT NULL,
    [wIOUType]                  VARCHAR (10)    CONSTRAINT [DF__tmp_ms_xx__wIOUT__4D82A65E] DEFAULT ('') NULL,
    [wAgentCodeIn]              VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wAgen__4E76CA97] DEFAULT ('') NOT NULL,
    [wAgentCodeInRoll]          VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wAgen__4F6AEED0] DEFAULT ('') NULL,
    [wAgentStaff]               NVARCHAR (100)  CONSTRAINT [DF__eIOUTran__wAgent__25C68D63] DEFAULT ('') NULL,
    [wBorrower]                 NVARCHAR (100)  CONSTRAINT [DF__eIOUTran__wBorro__26BAB19C] DEFAULT ('') NOT NULL,
    [wOrgDate]                  DATETIME2 (7)   NULL,
    [wRefNo]                    VARCHAR (15)    CONSTRAINT [DF__tmp_ms_xx__wRefN__533B7FB4] DEFAULT ('') NULL,
    [wCurrCode]                 VARCHAR (3)     CONSTRAINT [DF__tmp_ms_xx__wCurr__542FA3ED] DEFAULT ('') NOT NULL,
    [wAmount]                   NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__wAmoun__69FBBC1F] DEFAULT ((0)) NULL,
    [wAmount_ToNew]             NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__wAmoun__50928685] DEFAULT ((0)) NULL,
    [wCreditDay]                INT             CONSTRAINT [DF__eIOUTran__wCredi__2B7F66B9] DEFAULT ((0)) NOT NULL,
    [wPenaltyRate]              NUMERIC (18, 4) CONSTRAINT [DF_eIOUTran_wPenaltyRate] DEFAULT ((0)) NULL,
    [wRemark]                   NVARCHAR (1500) CONSTRAINT [DF__eIOUTran__wRemar__2D67AF2B] DEFAULT ('') NULL,
    [wGuarantorCodeIn]          VARCHAR (14)    NULL,
    [wChqCodeIn]                VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wChqC__59E87D43] DEFAULT ('') NULL,
    [wStatus]                   CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wStat__5ADCA17C] DEFAULT ('') NOT NULL,
    [wLastSettleDate]           DATE            NULL,
    [wTotSetAmt]                NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__wTotSe__6EC0713C] DEFAULT ((0)) NULL,
    [wReferRID]                 VARCHAR (15)    CONSTRAINT [DF__tmp_ms_xx__wRefe__5DB90E27] DEFAULT ('') NULL,
    [wLinkRefNo]                VARCHAR (15)    CONSTRAINT [DF__tmp_ms_xx__wLink__5EAD3260] DEFAULT ('') NULL,
    [wPeriodCodeIn]             VARCHAR (14)    NULL,
    [wUpdBy]                    BIGINT          NULL,
    [wUpdDt]                    DATETIME2 (7)   CONSTRAINT [DF__eIOUTran__wUpdDt__6A5BAED2] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wReturnType]               VARCHAR (10)    CONSTRAINT [DF__eIOUTran__wRetur__33208881] DEFAULT ('') NULL,
    [wAuthBy]                   BIGINT          NULL,
    [wConditionType]            VARCHAR (10)    CONSTRAINT [DF__eIOUTran__wCondi__3414ACBA] DEFAULT ('') NULL,
    [wIsMthInterestIOU]         VARCHAR (1)     NULL,
    [wAgentCodeInFroze]         VARCHAR (14)    NULL,
    [wFrozeDt]                  DATETIME2 (7)   NULL,
    [wPenaltyRtnAmount]         NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__wPenal__350B32F8] DEFAULT ((0)) NULL,
    [wPenaltyRtnRid]            BIGINT          NULL,
    [wCustomerRid]              BIGINT          NULL,
    [wVoidRid]                  BIGINT          NULL,
    [wIsVoid]                   CHAR (1)        CONSTRAINT [DF__eIOUTran__wIsVoi__35FCF52C] DEFAULT ('N') NULL,
    [wCageTotal]                NUMERIC (18, 4) CONSTRAINT [DF_eIOUTran_wCageTotal] DEFAULT ((0)) NULL,
    [wGroupTotal]               NUMERIC (18, 4) CONSTRAINT [DF_eIOUTran_wGroupTotal] DEFAULT ((0)) NULL,
    [wGroupAllTotal]            NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__wGroup__5D64086C] DEFAULT ((0)) NULL,
    [wEliteCodeIn]              VARCHAR (14)    NULL,
    [wSettleCompNo]             INT             NULL,
    [wSPIOURefNo]               VARCHAR (15)    NULL,
    [wBadDebt]                  VARCHAR (1)     CONSTRAINT [DF__eIOUTran__wBadDe__39CD8610] DEFAULT ('N') NULL,
    [wFxRate]                   NUMERIC (12, 6) NULL,
    [wAmountHKD]                NUMERIC (18, 4) NULL,
    [wAmount_ToNewHKD]          NUMERIC (18, 4) NULL,
    [wTotSetAmtHKD]             NUMERIC (18, 4) NULL,
    [wPenaltyRtnAmountHKD]      NUMERIC (18, 4) NULL,
    [wToken]                    VARCHAR (40)    NULL,
    [wIOUContractNo]            NVARCHAR (50)   NULL,
    [wIOUContractNoAgentCodeIn] VARCHAR (14)    NULL,
    [wCashIOUContractNo]        NVARCHAR (50)   NULL,
    [wSettleInstantTranNo]      VARCHAR (14)    NULL,
    [wCheckOutDateTime]         DATETIME2 (7)   NULL,
    [wBPlayRefNo]               VARCHAR (20)    NULL,
    [wFBPlayRefNo]              VARCHAR (20)    NULL,
    [wTelbSessionID]            VARCHAR (35)    NULL,
    [wSysRemark]                NVARCHAR (1500) NULL,
    [wGuid]                     VARCHAR (30)    NULL,
    [wRollSource]               VARCHAR (15)    CONSTRAINT [DF__eIOUTran__wIOUSo__3066796C] DEFAULT ('') NULL,
    [wRateType]                 CHAR (1)        CONSTRAINT [DF__eIOUTran__wRateT__236C7101] DEFAULT ('D') NOT NULL,
    [wTelebetRid]               BIGINT          NULL,
    [wTelebetSessionID]         BIGINT          NULL,
    [wHoldStoreRate]            NUMERIC (12, 6) CONSTRAINT [DF__eIOUTran__wHoldS__2C61A9B5] DEFAULT ((0)) NOT NULL,
    [wMaxIOUHoldAmt]            NUMERIC (18, 4) CONSTRAINT [DF__eIOUTran__field1__2D55CDEE] DEFAULT ((0)) NOT NULL,
    [wCreditAgentCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eIOUTran__wCredi__31265ED2] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eIOUTran__FFEE74515D9B57CE] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);


















































GO





GO



GO





GO



GO





GO





GO





GO





GO

GO

GO

GO



GO



GO



GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍結柴出M 時凍結金額', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUTran', @level2type = N'COLUMN', @level2name = N'wMaxIOUHoldAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'凍卡出M 時凍卡匯率', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUTran', @level2type = N'COLUMN', @level2name = N'wHoldStoreRate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'借貸來源', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eIOUTran', @level2type = N'COLUMN', @level2name = N'wCreditAgentCodeIn';


GO
CREATE NONCLUSTERED INDEX [PI_TranRefNo]
    ON [dbo].[eIOUTran]([wRefNo] ASC, [wAgentCodeIn] ASC, [wTranType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran09]
    ON [dbo].[eIOUTran]([wGuid] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran08]
    ON [dbo].[eIOUTran]([wStatus] ASC, [wTranType] ASC)
    INCLUDE([RowID], [wCompNo], [wCurDateTime], [wIOUType], [wCreditDay], [wPenaltyRate], [wFxRate], [wAmountHKD], [wAgentCodeIn], [wRefNo], [wCurrCode], [wAmount], [wTotSetAmtHKD], [wCheckOutDateTime], [wLastSettleDate], [wTotSetAmt], [wIsVoid], [wBadDebt]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran07]
    ON [dbo].[eIOUTran]([wTranType] ASC)
    INCLUDE([wCurDateTime], [wRefNo], [wCreditDay], [wCheckOutDateTime]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran06]
    ON [dbo].[eIOUTran]([wTranType] ASC)
    INCLUDE([wCurDateTime], [wAgentCodeIn], [wRefNo], [wIsVoid]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran05]
    ON [dbo].[eIOUTran]([wTranType] ASC)
    INCLUDE([wRefNo], [wAmount], [wTotSetAmt]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran04]
    ON [dbo].[eIOUTran]([wAgentCodeIn] ASC, [wCurDateTime] ASC, [wRefNo] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran03]
    ON [dbo].[eIOUTran]([wAgentCodeIn] ASC, [wTranType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran02]
    ON [dbo].[eIOUTran]([wCompNo] ASC, [wStatus] ASC);


GO



GO
CREATE NONCLUSTERED INDEX [PI_IOUTran_MarkerListTran2_2]
    ON [dbo].[eIOUTran]([wTranType] ASC, [wStatus] ASC, [wLastSettleDate] ASC)
    INCLUDE([wAgentCodeIn], [wCompNo], [wCurDateTime], [wIOUType], [wRefNo]);


GO
CREATE NONCLUSTERED INDEX [PI_IOUTran_MarkerListTran2]
    ON [dbo].[eIOUTran]([wCurDateTime] ASC, [wTranType] ASC)
    INCLUDE([wAgentCodeIn], [wIOUType], [wRefNo]);


GO
CREATE NONCLUSTERED INDEX [eIOUTran_idx]
    ON [dbo].[eIOUTran]([wAgentCodeIn] ASC);


GO
CREATE TRIGGER [dbo].[treIOUTranStaging] ON [dbo].[eIOUTran]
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
        IF ISNULL(@sAgentCodeIn, '') != '' BEGIN
			EXEC util.RecalAgentIOU @sAgentCodeIn
        END
    END

END
GO
CREATE TRIGGER [dbo].[treIOUTranLog] ON dbo.eIOUTran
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE NONCLUSTERED INDEX [PI_IOUTran10]
    ON [dbo].[eIOUTran]([wBPlayRefNo] ASC)
    INCLUDE([wIOUType], [wStatus], [wTranType])
    ON [PRIMARY];

