CREATE TABLE [dbo].[eSettleTranInstant] (
    [RowID]                      BIGINT          NOT NULL,
    [wCompNo]                    INT             NOT NULL,
    [wCageCodeIn]                VARCHAR (14)    NOT NULL,
    [wSettleTranNo]              VARCHAR (20)    NULL,
    [wYearMth]                   VARCHAR (6)     NULL,
    [wDate]                      DATE            NULL,
    [wCurDateTime]               DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wShift]                     CHAR (1)        NULL,
    [wSettleType]                VARCHAR (2)     NULL,
    [wAgentCodeIn]               VARCHAR (14)    NULL,
    [wCurrCode]                  VARCHAR (3)     NULL,
    [wC_Roll]                    NUMERIC (18, 4) NULL,
    [wC_Comm]                    NUMERIC (18, 4) NULL,
    [wC_Drink]                   NUMERIC (18, 4) NULL,
    [wS_Roll]                    NUMERIC (18, 4) NULL,
    [wS_Comm]                    NUMERIC (18, 4) NULL,
    [wS_Drink]                   NUMERIC (18, 4) NULL,
    [wI_Roll]                    NUMERIC (18, 4) NULL,
    [wI_Comm]                    NUMERIC (18, 4) NULL,
    [wI_Drink]                   NUMERIC (18, 4) NULL,
    [wCI_Roll]                   NUMERIC (18, 4) NULL,
    [wCI_Comm]                   NUMERIC (18, 4) NULL,
    [wCI_Drink]                  NUMERIC (18, 4) NULL,
    [wBFDrink]                   NUMERIC (18, 4) NULL,
    [wBFDrinkDeduct]             NUMERIC (18, 4) NULL,
    [wBFExp]                     NUMERIC (18, 4) NULL,
    [wBFExpDeduct]               NUMERIC (18, 4) NULL,
    [wPenalty]                   NUMERIC (18, 4) NULL,
    [wPenaltyDeduct]             NUMERIC (18, 4) NULL,
    [wCurTotComm]                NUMERIC (18, 4) NULL,
    [wCurTotDrink]               NUMERIC (18, 4) NULL,
    [wCurTotExp]                 NUMERIC (18, 4) NULL,
    [wCurTotExp_Card]            NUMERIC (18, 4) NULL,
    [wDrinkToNextMonth]          NUMERIC (18, 4) NULL,
    [wDrinkToCash]               NUMERIC (18, 4) NULL,
    [wDrinkRemain]               NUMERIC (18, 4) NULL,
    [wExpRemain]                 NUMERIC (18, 4) NULL,
    [wCommission]                NUMERIC (18, 4) NULL,
    [wCommissionCutoff]          NUMERIC (18, 4) NULL,
    [wSettleCurrCode]            VARCHAR (3)     NULL,
    [wSettleFxRate]              NUMERIC (12, 6) NULL,
    [wSettleCommissionCutoff]    NUMERIC (18, 4) NULL,
    [wStatus]                    CHAR (1)        NOT NULL,
    [wPaidCompNo]                INT             NULL,
    [wPaidDate]                  DATE            NULL,
    [wPaidShift]                 VARCHAR (50)    NULL,
    [wPaidBy]                    BIGINT          NULL,
    [wPaidDt]                    DATETIME2 (7)   NULL,
    [wUpdBy]                     BIGINT          NULL,
    [wUpdDt]                     DATETIME2 (7)   NULL,
    [wSettleLineGrp]             NVARCHAR (10)   NULL,
    [wCurTotDrinkRemain]         NUMERIC (18, 4) CONSTRAINT [DF__eSettleTr__wCurT__43244825] DEFAULT ((0)) NULL,
    [wToAgentCodeIn]             VARCHAR (14)    NULL,
    [wRemark]                    NVARCHAR (100)  NULL,
    [wRefSettleTranNo]           VARCHAR (50)    NULL,
    [wToExpCardCodeIn]           VARCHAR (14)    NULL,
    [wType]                      VARCHAR (50)    NULL,
    [wVoidCompNo]                INT             NULL,
    [wVoidDate]                  DATE            NULL,
    [wVoidDateTime]              DATETIME2 (7)   NULL,
    [wVoidUpdBy]                 BIGINT          NULL,
    [wVoidUpdDt]                 DATETIME2 (7)   NULL,
    [wVoidShift]                 CHAR (10)       NULL,
    [wReferRID]                  BIGINT          NULL,
    [wDeductExpOpt]              INT             NULL,
    [wToExpCard1CodeIn]          VARCHAR (14)    NULL,
    [wToExpCard2CodeIn]          VARCHAR (14)    NULL,
    [wToBFExpCardCodeIn]         VARCHAR (14)    NULL,
    [wToDiffCardCodeIn]          VARCHAR (14)    NULL,
    [wRefChipMoveTranNo]         VARCHAR (20)    NULL,
    [wFxRate]                    NUMERIC (12, 6) NULL,
    [wPaidAtMacau]               CHAR (1)        CONSTRAINT [DF_eSettleTranInstant_wPaidAtMacau] DEFAULT ('N') NULL,
    [wLocationGrp]               VARCHAR (15)    NULL,
    [wGlobalPointFxRateToLocal]  NUMERIC (12, 6) NULL,
    [wGlobalPoint_InHKD]         NUMERIC (18, 4) NULL,
    [wGlobalPoint_InForeignCurr] NUMERIC (18, 4) NULL,
    [wCommissionHKD]             NUMERIC (18, 4) NULL,
    [wCommissionCutoffHKD]       NUMERIC (18, 4) NULL,
    [wCustomerRid]               BIGINT          NULL,
    [wRemarkCancel]              NVARCHAR (100)  NULL,
    [wEliteMember]               VARCHAR (15)    NULL,
    [wToBPlayAgentCodeIn]        VARCHAR (14)    NULL,
    [wBPlayChipTranRid]          BIGINT          NULL,
    [wBPlaySettleRidLst]         VARCHAR (2000)  NULL,
    [wC_Roll_A_Play]             NUMERIC (18, 4) NULL,
    [wC_Comm_A_Play]             NUMERIC (18, 4) NULL,
    [wC_Roll_B_Play]             NUMERIC (18, 4) NULL,
    [wC_Comm_B_Play]             NUMERIC (18, 4) NULL,
    [wC_Roll_BX_Play]            NUMERIC (18, 4) NULL,
    [wC_Comm_BX_Play]            NUMERIC (18, 4) NULL,
    [wC_Roll_B_BX_Play]          NUMERIC (18, 4) NULL,
    [wC_Comm_B_BX_Play]          NUMERIC (18, 4) NULL,
    [wMI_Roll]                   NUMERIC (18, 4) NULL,
    [wMI_Drink]                  NUMERIC (18, 4) NULL,
    [wMI_Comm]                   NUMERIC (18, 4) NULL,
    [wMI_Roll_A_Play]            NUMERIC (18, 4) NULL,
    [wMI_Comm_A_Play]            NUMERIC (18, 4) NULL,
    [wMI_Roll_B_Play]            NUMERIC (18, 4) NULL,
    [wMI_Comm_B_Play]            NUMERIC (18, 4) NULL,
    [wMI_Roll_BX_Play]           NUMERIC (18, 4) NULL,
    [wMI_Comm_BX_Play]           NUMERIC (18, 4) NULL,
    [wMI_Roll_B_BX_Play]         NUMERIC (18, 4) NULL,
    [wMI_Comm_B_BX_Play]         NUMERIC (18, 4) NULL,
    [wAuthBy]                    BIGINT          NULL,
    [wVoidAuthBy]                BIGINT          NULL,
    CONSTRAINT [PK__eSettleTranInstant] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO



GO



GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstant02]
    ON [dbo].[eSettleTranInstant]([wSettleTranNo] ASC, [wAgentCodeIn] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eSettleTranInstant01]
    ON [dbo].[eSettleTranInstant]([wSettleTranNo] ASC);


GO
CREATE TRIGGER [dbo].[treSettleTranInstantLog] ON [dbo].[eSettleTranInstant]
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