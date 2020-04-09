CREATE TABLE [dbo].[mAgentCard]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NULL CONSTRAINT [DF__mAgentCar__wComp__0837C12A] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMainCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCardNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCar__wCard__092BE563] DEFAULT (''),
[wCName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBirthDay] [date] NULL,
[wIdNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShowIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0A20099C] DEFAULT ('N'),
[wShowIOU_DnLv] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0B142DD5] DEFAULT ('N'),
[wShowDeposit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0C08520E] DEFAULT ('N'),
[wShowDepositCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0CFC7647] DEFAULT ('N'),
[wShowRoll] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0DF09A80] DEFAULT ('N'),
[wShowRoll_DnLv] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0EE4BEB9] DEFAULT ('N'),
[wShowExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__0FD8E2F2] DEFAULT ('N'),
[wShowComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__10CD072B] DEFAULT ('N'),
[wShowDrink] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wShow__11C12B64] DEFAULT ('N'),
[wCardPass] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wCard__12B54F9D] DEFAULT (''),
[wCreditType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wCred__13A973D6] DEFAULT (''),
[wCreditAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__mAgentCar__wCred__149D980F] DEFAULT ((0)),
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wRema__1591BC48] DEFAULT (''),
[wType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentCar__wType__1685E081] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wStat__177A04BA] DEFAULT ('A'),
[wExpireDate] [date] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgentCar__wUpdD__186E28F3] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsReceive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgentCar__wIsRe__19624D2C] DEFAULT ('Y'),
[wCardGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentCard_wCardType] DEFAULT ('UO')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmAgentCardLog] ON [dbo].[mAgentCard]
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
            	RowID, wCompNo, NULL, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, NULL, wAgentCodeIn, wUpdBy, wUpdDt, 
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
ALTER TABLE [dbo].[mAgentCard] ADD CONSTRAINT [PK_mAgentCard] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [missing_index_155270_155269_mAgentCard] ON [dbo].[mAgentCard] ([wAgentCodeIn], [wType], [wStatus]) INCLUDE ([wCardNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgentCard01] ON [dbo].[mAgentCard] ([wCardCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
