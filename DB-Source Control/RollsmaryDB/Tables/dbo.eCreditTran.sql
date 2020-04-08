CREATE TABLE [dbo].[eCreditTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCreditTr__wCurD__443605EA] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditDay] [int] NOT NULL CONSTRAINT [DF__eCreditTr__wCred__37E53D9E] DEFAULT ((0)),
[wCreditAmt] [numeric] (18, 4) NOT NULL,
[wCapitalAmt] [numeric] (18, 4) NOT NULL,
[wMthInterestAmt] [numeric] (18, 4) NULL,
[wPercent] [numeric] (18, 4) NOT NULL,
[wGuarantorCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreateDate] [date] NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eCreditTr__wUpdD__452A2A23] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreditCapitalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCreditTr__wCred__06E47595] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditTr__wStat__17D9F76D] DEFAULT ('O'),
[wURemark] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMasterCasinoCreditAmt] [numeric] (18, 4) NULL,
[wCashLoanAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eCreditTr__wCash__11D7D0AB] DEFAULT ((0)),
[wCreditAmtYellow] [numeric] (18, 4) NULL CONSTRAINT [DF__eCreditTr__wCred__70CBE29B] DEFAULT ((0)),
[wCreditAmtForeign] [numeric] (18, 4) NULL CONSTRAINT [DF__eCreditTr__wCred__71C006D4] DEFAULT ((0)),
[wCreditYellow_Type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditTr__wCred__60D571F4] DEFAULT (NULL),
[wCreditForeign_Type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditTr__wCred__61C9962D] DEFAULT (NULL),
[wCreditAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCred__2630A1B7] DEFAULT ((0)),
[wCapitalAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCapi__2724C5F0] DEFAULT ((0)),
[wMthInterestAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wMthI__2818EA29] DEFAULT ((0)),
[wCreditCapitalAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCred__290D0E62] DEFAULT ((0)),
[wMasterCasinoCreditAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wMast__2A01329B] DEFAULT ((0)),
[wCashLoanAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCash__2AF556D4] DEFAULT ((0)),
[wCreditAmtYellowDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCred__2BE97B0D] DEFAULT ((0)),
[wCreditAmtForeignDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wCred__2CDD9F46] DEFAULT ((0)),
[wURemarkDiff] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditTr__wURem__2DD1C37F] DEFAULT (''),
[wCreditYellow_TypeDiff] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditTr__wCred__2EC5E7B8] DEFAULT (''),
[wCreditForeign_TypeDiff] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eCreditTr__wCred__2FBA0BF1] DEFAULT (''),
[wIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuthBy] [bigint] NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditTr__wLoca__30AE302A] DEFAULT ('mac01'),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCreditTr__wCurr__1394653D] DEFAULT ('HKD'),
[wExpiryDateTime] [datetime2] NULL,
[wForeignCapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wFore__3296789C] DEFAULT ((0)),
[wForeignCapitalAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCreditTr__wFore__338A9CD5] DEFAULT ((0)),
[wFxRate] [numeric] (12, 6) NULL,
[wShareDate] [date] NULL,
[wCreditExpiryDate] [date] NULL,
[wExtGrpCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTran_wExtGrpCreditAmt] DEFAULT ('0'),
[wExtGrpCreditAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTran_wExtGrpCreditAmtDiff] DEFAULT ('0'),
[wCentralCreditUpdBy] [bigint] NULL,
[wCentralCreditUpdDt] [datetime2] NULL,
[wCreditPresetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTran_wPresetAmt] DEFAULT ((0)),
[wPokerCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTran_wPokerCreditAmt] DEFAULT ((0)),
[wPokerCreditAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTran_wPokerCreditAmtDiff] DEFAULT ((0)),
[wPokerPropsCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [D_eCreditTran_wPokerPropsCreditAmt] DEFAULT ((0)),
[wPokerPropsUnlimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_eCreditTran_wPokerPropsUnlimit] DEFAULT ('N'),
[wPokerProsCreditAmtDiff] [numeric] (18, 4) NOT NULL CONSTRAINT [D_eCreditTran_wPokerProsCreditAmtDiff] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCreditTran_Label] ON [dbo].[eCreditTran]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wCompNo,
		@sUpdBy = ISNULL(i.wUpdBy,0 )
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
		--SetAgentLabel_CREDITOVER --------------------------------------------------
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
			    'SETAGENTLABEL_CREDITOVER',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_CREDITOVER',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )
		--SetAgentLabel_NEWCREDITEXPIRED --------------------------------------------------
			SET @sSpParam = ''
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
			    'SETAGENTLABEL_NEWCREDITEXPIRED',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_NEWCREDITEXPIRED',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )
			 --SetAgentLabel_CREDIT --------------------------------------------------
			SET @sSpParam = ''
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
			    'SETAGENTLABEL_CREDIT',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_CREDIT',            -- wSpName - varchar(50)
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

GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCreditTranLog] ON [dbo].[eCreditTran]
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
GO
ALTER TABLE [dbo].[eCreditTran] ADD CONSTRAINT [PK__eCreditTran__36F11965] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditTran01] ON [dbo].[eCreditTran] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eCreditTran02] ON [dbo].[eCreditTran] ([wCurDateTime], [wCapitalAmt]) INCLUDE ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N''''' OR 1 為通用 2 為獨立結算-即只有海外額可以扣減海外借單', 'SCHEMA', N'dbo', 'TABLE', N'eCreditTran', 'COLUMN', N'wCreditForeign_Type'
GO
EXEC sp_addextendedproperty N'MS_Description', N''''' OR 1 為通用 2 為獨立結算-即只有營運額可以扣減營運借單', 'SCHEMA', N'dbo', 'TABLE', N'eCreditTran', 'COLUMN', N'wCreditYellow_Type'
GO
EXEC sp_addextendedproperty N'MS_Description', N'外團額度 ', 'SCHEMA', N'dbo', 'TABLE', N'eCreditTran', 'COLUMN', N'wExtGrpCreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'LONGTERM/TEMP', 'SCHEMA', N'dbo', 'TABLE', N'eCreditTran', 'COLUMN', N'wType'
GO
