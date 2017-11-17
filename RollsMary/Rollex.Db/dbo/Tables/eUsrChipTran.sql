CREATE TABLE [dbo].[eUsrChipTran] (
    [RowID]              BIGINT          NOT NULL,
    [wCompNo]            INT             CONSTRAINT [DF__eUsrChipTran__wComp__5614BF03] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    CONSTRAINT [DF__eUsrChipTran__wCage__37D1C5B3] DEFAULT ('') NOT NULL,
    [wDate]              DATE            NOT NULL,
    [wCurDateTime]       DATETIME2 (7)   CONSTRAINT [DF__eUsrChipTran__wCurD__35E7E693] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]             CHAR (1)        CONSTRAINT [DF__eUsrChipTran__wShif__57FD0775] DEFAULT ('') NOT NULL,
    [wOrgDate]           DATETIME2 (7)   NOT NULL,
    [wCounter]           VARCHAR (2)     CONSTRAINT [DF__eUsrChipTran__wCoun__58F12BAE] DEFAULT ('') NOT NULL,
    [wTranType]          VARCHAR (2)     CONSTRAINT [DF__eUsrChipTran__wTran__59E54FE7] DEFAULT ('') NOT NULL,
    [wUsrRid]            BIGINT          NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)    CONSTRAINT [DF__eUsrChipTran__wAgen__5AD97420] DEFAULT ('') NOT NULL,
    [wDepositor]         NVARCHAR (50)   CONSTRAINT [DF__eUsrChipTran__wDepo__5BCD9859] DEFAULT ('') NOT NULL,
    [wCashChip]          NUMERIC (18, 4) CONSTRAINT [DF__eUsrChipTran__wCash__5DB5E0CB] DEFAULT ((0)) NOT NULL,
    [wType]              CHAR (1)        CONSTRAINT [DF__eUsrChipTran__wType__627A95E8] DEFAULT ('B') NOT NULL,
    [wSysRemark]         NVARCHAR (1500) CONSTRAINT [DF_eUsrChipTran_wSysRemark] DEFAULT ('') NOT NULL,
    [wRemark]            NVARCHAR (1500) CONSTRAINT [DF__eUsrChipTran__wRema__636EBA21] DEFAULT ('') NOT NULL,
    [wStatus]            CHAR (1)        CONSTRAINT [DF_eUsrChipTran_wStatus] DEFAULT ('O') NOT NULL,
    [wTotSetAmt_Cash]    NUMERIC (18, 4) CONSTRAINT [DF_eUsrChipTran_wTotSetAmt] DEFAULT ((0)) NOT NULL,
    [wPeriodCodeIn]      VARCHAR (14)    CONSTRAINT [DF_eUsrChipTran_wPeriodCodeIn] DEFAULT ('') NOT NULL,
    [wGuid]              VARCHAR (30)    CONSTRAINT [DF_eUsrChipTran_wGuid] DEFAULT ('') NOT NULL,
    [wUpdBy]             BIGINT          CONSTRAINT [DF_eUsrChipTran_wUpdBy] DEFAULT ((0)) NOT NULL,
    [wUpdDt]             DATETIME2 (7)   CONSTRAINT [DF__eUsrChipTran__wUpdD__36DC0ACC] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wGrpTotAmt_Cash]    NUMERIC (18, 4) CONSTRAINT [DF__eUsrChipTran__wGrpT__68336F3E] DEFAULT ((0)) NOT NULL,
    [wAuthBy]            BIGINT          CONSTRAINT [DF_eUsrChipTran_wAuthBy] DEFAULT ((0)) NOT NULL,
    [wCurrCode]          VARCHAR (3)     CONSTRAINT [DF_eUsrChipTran_wCurrCode] DEFAULT ('') NOT NULL,
    [wFxRate]            NUMERIC (12, 6) CONSTRAINT [DF_eUsrChipTran_wFxRate] DEFAULT ((1)) NOT NULL,
    [wLocGrpTotAmt_Cash] NUMERIC (18, 4) CONSTRAINT [DF_eUsrChipTran_wLocGrpTotAmt_Cash] DEFAULT ((0)) NOT NULL,
    [wLineGrp]           NVARCHAR (10)   CONSTRAINT [DF_eUsrChipTran_wLineGrp] DEFAULT ('') NOT NULL,
    [wActualAmount]      NUMERIC (18, 4) CONSTRAINT [DF_eUsrChipTran_wActualAmount] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK__eUsrChipTra__FFEE7450815EAF5F] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY]
) ON [PRIMARY];






GO
CREATE TRIGGER [dbo].[treUsrChipTranLog] ON [dbo].[eUsrChipTran]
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