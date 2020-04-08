CREATE TABLE [dbo].[eUsrChipTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eUsrChipT__wComp__7B945528] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipT__wCage__7C887961] DEFAULT (''),
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eUsrChipT__wCurD__7D7C9D9A] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipT__wShif__7E70C1D3] DEFAULT (''),
[wOrgDate] [datetime2] NOT NULL,
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipT__wCoun__7F64E60C] DEFAULT (''),
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipT__wTran__00590A45] DEFAULT (''),
[wUsrRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipT__wAgen__014D2E7E] DEFAULT (''),
[wDepositor] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipTran__wDepo__5BCD9859] DEFAULT (''),
[wCashChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eUsrChipT__wCash__033576F0] DEFAULT ((0)),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipTran__wType__627A95E8] DEFAULT ('B'),
[wSysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wSysRemark] DEFAULT (''),
[wRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eUsrChipTran__wRema__636EBA21] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wStatus] DEFAULT ('O'),
[wTotSetAmt_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eUsrChipTran_wTotSetAmt] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wPeriodCodeIn] DEFAULT (''),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wGuid] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eUsrChipTran_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eUsrChipTran__wUpdD__36DC0ACC] DEFAULT ([dbo].[fnUTC8Now]()),
[wGrpTotAmt_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eUsrChipTran__wGrpT__68336F3E] DEFAULT ((0)),
[wAuthBy] [bigint] NOT NULL CONSTRAINT [DF_eUsrChipTran_wAuthBy] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wCurrCode] DEFAULT (''),
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eUsrChipTran_wFxRate] DEFAULT ((1)),
[wLocGrpTotAmt_Cash] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eUsrChipTran_wLocGrpTotAmt_Cash] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eUsrChipTran_wLineGrp] DEFAULT (''),
[wActualAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eUsrChipTran_wActualAmount] DEFAULT ((0))
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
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
GO
ALTER TABLE [dbo].[eUsrChipTran] ADD CONSTRAINT [PK_eUsrChipTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
