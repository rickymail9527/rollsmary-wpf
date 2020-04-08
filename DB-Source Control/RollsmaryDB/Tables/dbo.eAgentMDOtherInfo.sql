CREATE TABLE [dbo].[eAgentMDOtherInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wOtherComp] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOperateTopAmt] [numeric] (18, 4) NOT NULL,
[wOperateAvgAmt] [numeric] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollingMonthAmt] [numeric] (22, 4) NOT NULL,
[wDetailRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDetailValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL,
[wOutstandingAmt] [numeric] (18, 4) NOT NULL,
[wCreditDate] [date] NULL,
[wCreditDay] [int] NOT NULL,
[wCreditItem] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowBy] [bigint] NOT NULL,
[wOtherCasino] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eAgentMDOtherInfo_wCapitalAmt] DEFAULT ((0)),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eAgentMDOtherInfo_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eAgentMDOtherInfo_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDOtherInfo_wRemark] DEFAULT ('')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentMDOtherInfoLog] ON [dbo].[eAgentMDOtherInfo]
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
        	SELECT RowID FROM inserted 
            UNION
            (SELECT RowID FROM deleted 
			WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[eAgentMDOtherInfo] ADD CONSTRAINT [PK_eAgentMDOtherInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'月轉碼', 'SCHEMA', N'dbo', 'TABLE', N'eAgentMDOtherInfo', 'COLUMN', N'wRollingMonthAmt'
GO
