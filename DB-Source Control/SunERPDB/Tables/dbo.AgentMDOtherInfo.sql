CREATE TABLE [dbo].[AgentMDOtherInfo]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[Category] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Seq] [int] NOT NULL,
[StartDateTime] [datetime2] NULL,
[EndDateTime] [datetime2] NULL,
[OtherComp] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OperateTopAmt] [numeric] (18, 4) NOT NULL,
[OperateAvgAmt] [numeric] (18, 4) NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RollingMonthAmt] [numeric] (22, 4) NOT NULL,
[DetailRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DetailValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CreditAmt] [numeric] (18, 4) NOT NULL,
[OutstandingAmt] [numeric] (18, 4) NOT NULL,
[CreditDate] [date] NULL,
[CreditDay] [int] NOT NULL,
[CreditItem] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FollowBy] [bigint] NOT NULL,
[OtherCasino] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentMDOtherInfo_CapitalAmt] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentMDOtherInfo_UpdBy] DEFAULT ((0)),
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF_AgentMDOtherInfo_UpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[Remark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDOtherInfo_Remark] DEFAULT (''),
[GamblingType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDOtherInfo_GamblingType] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trAgentMDOtherInfoLog] ON [dbo].[AgentMDOtherInfo]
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
ALTER TABLE [dbo].[AgentMDOtherInfo] ADD CONSTRAINT [PK_AgentMDOtherInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'月轉碼', 'SCHEMA', N'dbo', 'TABLE', N'AgentMDOtherInfo', 'COLUMN', N'RollingMonthAmt'
GO
