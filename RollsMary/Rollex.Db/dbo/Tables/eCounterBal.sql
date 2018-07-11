CREATE TABLE [dbo].[eCounterBal] (
    [RowID]             BIGINT          NOT NULL,
    [wCompNo]           INT             CONSTRAINT [DF__eCounterB__wComp__01D345B0] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]       VARCHAR (14)    CONSTRAINT [DF__eCounterB__wCage__02C769E9] DEFAULT ('') NOT NULL,
    [wTranNo]           VARCHAR (14)    CONSTRAINT [DF__eCounterB__wTran__03BB8E22] DEFAULT ('') NOT NULL,
    [wDate]             DATE            NOT NULL,
    [wCurDateTime]      DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]            CHAR (1)        CONSTRAINT [DF__eCounterB__wShif__0697FACD] DEFAULT ('') NOT NULL,
    [wCounter]          VARCHAR (2)     CONSTRAINT [DF__eCounterB__wCoun__078C1F06] DEFAULT ('') NOT NULL,
    [wCompCapital]      NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wComp__232D4536] DEFAULT ((0)) NULL,
    [wCompCapital_Lend] NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wComp__2421696F] DEFAULT ((0)) NULL,
    [wNNChip_Cur]       NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wNNCh__28E61E8C] DEFAULT ((0)) NULL,
    [wNNChip_Safes]     NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wNNCh__29DA42C5] DEFAULT ((0)) NULL,
    [wNNChip_BF]        NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wNNCh__26FDD61A] DEFAULT ((0)) NULL,
    [wNNChip_Buy]       NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wNNCh__27F1FA53] DEFAULT ((0)) NULL,
    [wCChip_Cur]        NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCChi__2050D88B] DEFAULT ((0)) NULL,
    [wCChip_Safes]      NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCChi__2144FCC4] DEFAULT ((0)) NULL,
    [wCChip_BF]         NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCChi__1F5CB452] DEFAULT ((0)) NULL,
    [wCash]             NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCash__1E689019] DEFAULT ((0)) NULL,
    [wCheque]           NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCheq__223920FD] DEFAULT ((0)) NULL,
    [wRolling_Cur]      NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wRoll__2ACE66FE] DEFAULT ((0)) NULL,
    [wIOU]              NUMERIC (18, 4) CONSTRAINT [DF__eCounterBa__wIOU__2609B1E1] DEFAULT ((0)) NULL,
    [wStoreChip_CC]     NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wStor__2CB6AF70] DEFAULT ((0)) NULL,
    [wStoreChip_NN]     NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wStor__2F931C1B] DEFAULT ((0)) NULL,
    [wStoreChip_Lend]   NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wStor__2DAAD3A9] DEFAULT ((0)) NULL,
    [wRollingBalAmt]    NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wRoll__2BC28B37] DEFAULT ((0)) NULL,
    [wCounterBalAmt]    NUMERIC (18, 4) CONSTRAINT [DF__eCounterB__wCoun__25158DA8] DEFAULT ((0)) NULL,
    [wLineGrp]          NVARCHAR (10)   CONSTRAINT [DF__eCounterB__wLine__1E3DA790] DEFAULT ('') NULL,
    [wLastUpdateTime]   DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]            BIGINT          NULL,
    [wUpdDt]            DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wPeriodCodeIn]     VARCHAR (14)    CONSTRAINT [DF__eCounterB__wPeri__1D498357] DEFAULT ('') NULL,
    [wCurrCode]         VARCHAR (3)     NULL,
    [wFxRate]           NUMERIC (12, 6) NULL,
    [wShowType]         VARCHAR (3)     NULL,
    [wChipCode]         VARCHAR (10)    NULL,
    [wCounterChipCode]  VARCHAR (10)    NULL,
    CONSTRAINT [PK__eCounterBal__00DF2177] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE),
    CONSTRAINT [UQ__eCounter__BAE2054D7057CB5D] UNIQUE NONCLUSTERED ([wCompNo] ASC, [wCageCodeIn] ASC, [wShift] ASC, [wDate] ASC, [wLineGrp] ASC, [wCurrCode] ASC, [wShowType] ASC, [wChipCode] ASC, [wCounterChipCode] ASC)
);
























GO



GO



GO



GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp4]
    ON [dbo].[eCounterBal]([wCompNo] ASC, [wCageCodeIn] ASC, [wTranNo] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp2]
    ON [dbo].[eCounterBal]([wCompNo] ASC, [wCageCodeIn] ASC, [wLineGrp] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [idx_eCounterBal_Grp1]
    ON [dbo].[eCounterBal]([wCompNo] ASC, [wCageCodeIn] ASC, [wDate] ASC, [wShift] ASC, [wLineGrp] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE TRIGGER [dbo].[treCounterBalLog] ON [dbo].[eCounterBal]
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
        	SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, '', wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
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