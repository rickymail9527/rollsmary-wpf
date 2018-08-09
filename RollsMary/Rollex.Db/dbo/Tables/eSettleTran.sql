CREATE TABLE [dbo].[eSettleTran] (
    [RowID]                         BIGINT          NOT NULL,
    [wCompNo]                       INT             NOT NULL,
    [wCageCodeIn]                   VARCHAR (14)    NOT NULL,
    [wSettleTranNo]                 VARCHAR (14)    NULL,
    [wYearMth]                      VARCHAR (6)     NULL,
    [wDate]                         DATE            NULL,
    [wCurDateTime]                  DATETIME2 (7)   CONSTRAINT [DF__eSettleTr__wCurD__09D45A2B] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]                        CHAR (1)        NULL,
    [wSettleType]                   VARCHAR (1)     NULL,
    [wAgentCodeIn]                  VARCHAR (14)    NULL,
    [wCurrCode]                     VARCHAR (3)     NULL,
    [wC_Roll]                       NUMERIC (18, 4) NULL,
    [wC_Comm]                       NUMERIC (18, 4) NULL,
    [wC_Drink]                      NUMERIC (18, 4) NULL,
    [wS_Roll]                       NUMERIC (18, 4) NULL,
    [wS_Comm]                       NUMERIC (18, 4) NULL,
    [wS_Drink]                      NUMERIC (18, 4) NULL,
    [wI_Roll]                       NUMERIC (18, 4) NULL,
    [wI_Comm]                       NUMERIC (18, 4) NULL,
    [wI_Drink]                      NUMERIC (18, 4) NULL,
    [wCI_Roll]                      NUMERIC (18, 4) NULL,
    [wCI_Comm]                      NUMERIC (18, 4) NULL,
    [wCI_Drink]                     NUMERIC (18, 4) NULL,
    [wBFDrink]                      NUMERIC (18, 4) NULL,
    [wBFDrinkDeduct]                NUMERIC (18, 4) NULL,
    [wBFExp]                        NUMERIC (18, 4) NULL,
    [wBFExpDeduct]                  NUMERIC (18, 4) NULL,
    [wPenalty]                      NUMERIC (18, 4) NULL,
    [wPenaltyDeduct]                NUMERIC (18, 4) NULL,
    [wCurTotComm]                   NUMERIC (18, 4) NULL,
    [wCurTotDrink]                  NUMERIC (18, 4) NULL,
    [wCurTotExp]                    NUMERIC (18, 4) NULL,
    [wCurTotExp_Card]               NUMERIC (18, 4) NULL,
    [wDrinkToNextMonth]             NUMERIC (18, 4) NULL,
    [wDrinkToCash]                  NUMERIC (18, 4) NULL,
    [wDrinkRemain]                  NUMERIC (18, 4) NULL,
    [wExpRemain]                    NUMERIC (18, 4) NULL,
    [wCommission]                   NUMERIC (18, 4) NULL,
    [wCommissionCutoff]             NUMERIC (18, 4) NULL,
    [wStatus]                       CHAR (1)        NOT NULL,
    [wPaidCompNo]                   INT             NULL,
    [wPaidDate]                     DATE            NULL,
    [wPaidShift]                    VARCHAR (1)     NULL,
    [wPaidBy]                       BIGINT          NULL,
    [wPaidDt]                       DATETIME2 (7)   NULL,
    [wUpdBy]                        BIGINT          NULL,
    [wUpdDt]                        DATETIME2 (7)   CONSTRAINT [DF__eSettleTr__wUpdD__0AC87E64] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wSettleLineGrp]                NVARCHAR (10)   NULL,
    [wCurTotDrinkRemain]            NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__3B39D8F1] DEFAULT ((0)) NULL,
    [wRecBy]                        NVARCHAR (50)   NULL,
    [wRemark]                       NVARCHAR (500)  NULL,
    [wRemarkCancel]                 NVARCHAR (500)  NULL,
    [wDrinkToCashRate]              NUMERIC (18, 4) NULL,
    [wLocationGrp]                  VARCHAR (15)    NULL,
    [wCurTotExp_Org]                NUMERIC (18, 4) NULL,
    [wCurTotExp_CardOrg]            NUMERIC (18, 4) NULL,
    [wCurTotExpFxRate]              NUMERIC (12, 6) NULL,
    [wGlobalPoint_InHKD]            NUMERIC (18, 4) NULL,
    [wGlobalPointUse_InHKD]         NUMERIC (18, 4) NULL,
    [wGlobalPointUse_InForeignCurr] NUMERIC (18, 4) NULL,
    [wGlobalPointFxRateToLocal]     NUMERIC (12, 6) NULL,
    [wCommissionCutoffHKD]          NUMERIC (18, 4) NULL,
    [wCentralUpdBy]                 BIGINT          NULL,
    [wAuthBy]                       BIGINT          NULL,
    [wIVRAuthBy]                    VARCHAR (14)    NULL,
    [wIVRAuthDt]                    DATETIME2 (7)   NULL,
    [wExpRemainFinal_Normal]        NUMERIC (18, 4) NULL,
    [wExpRemainFinal_Card]          NUMERIC (18, 4) NULL,
    [wCustomerRid]                  BIGINT          NULL,
    [wGuid]                         VARCHAR (30)    NULL,
    [wGuidSettle]                   VARCHAR (30)    NULL,
    [wGuidSettleVoid]               VARCHAR (30)    NULL,
    [wBFExpRemain]                  NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Normal]      NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wBFExpRemainFinal_Card]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wMI_Roll]                      NUMERIC (18, 4) NULL,
    [wMI_Comm]                      NUMERIC (18, 4) NULL,
    [wMI_Drink]                     NUMERIC (18, 4) NULL,
    [wSettleCageCodeIn]             VARCHAR (14)    CONSTRAINT [DF_eSettleTran_wSettleCageCodeIn] DEFAULT ('') NOT NULL,
    [wPaidCageCodeIn]               VARCHAR (14)    NULL,
    CONSTRAINT [PK__eSettleTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);
































GO



GO

GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran04]
    ON [dbo].[eSettleTran]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran03]
    ON [dbo].[eSettleTran]([wStatus] ASC, [wYearMth] ASC)
    INCLUDE([wAgentCodeIn], [wCommissionCutoffHKD], [wCompNo], [wCurrCode], [wLocationGrp], [wPaidCompNo], [wRecBy], [wSettleTranNo]);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran02]
    ON [dbo].[eSettleTran]([wStatus] ASC, [wCurDateTime] ASC)
    INCLUDE([wAgentCodeIn], [wCommissionCutoff], [wCurrCode]);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran01]
    ON [dbo].[eSettleTran]([wSettleLineGrp] ASC, [wYearMth] ASC, [wLocationGrp] ASC);


GO
CREATE TRIGGER [dbo].[treSettleTranLog] ON [dbo].[eSettleTran]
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
			@sAuthBy			BIGINT,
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
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, wAuthBy FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, wAuthBy FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sAuthBy
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sAuthBy
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran06]
    ON [dbo].[eSettleTran]([wSettleTranNo] ASC, [wAgentCodeIn] ASC, [wGuid] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTran05]
    ON [dbo].[eSettleTran]([wYearMth] ASC, [wAgentCodeIn] ASC, [wStatus] ASC)
    ON [PRIMARY];

