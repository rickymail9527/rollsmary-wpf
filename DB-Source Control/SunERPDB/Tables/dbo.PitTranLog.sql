CREATE TABLE [dbo].[PitTranLog]
(
[RowID] [bigint] NOT NULL,
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranLog_PitTranRID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitTranLog_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_CageCodeIn] DEFAULT (' '),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Step] [int] NOT NULL CONSTRAINT [DF_PitTranLog_Step] DEFAULT ((0)),
[OperationType] [varchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[PitAuthType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TableRID] [bigint] NULL,
[SeatType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SeatID] [int] NULL,
[SeatStatus] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CapitalRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[LeaveRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[WinLoss] [numeric] (18, 4) NULL,
[RollingAmt] [numeric] (18, 4) NULL,
[TableAmt] [numeric] (18, 4) NULL,
[TmpTableAmt] [numeric] (18, 4) NULL,
[TableUpAmt] [numeric] (18, 4) NULL,
[AuthName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[FromFollowBy] [bigint] NULL,
[ToFollowBy] [bigint] NULL,
[OperateType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SMSRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[FollowBy] [bigint] NULL CONSTRAINT [DF_PitTranLog_FollowBy] DEFAULT ((0)),
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL,
[StartDT] [datetime2] NULL,
[EndDT] [datetime2] NULL,
[PitStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_PitStatus] DEFAULT ('A'),
[CustNickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_CustNickName] DEFAULT (''),
[CapitalAmt] [numeric] (18, 4) NULL,
[ChangeSeatType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustBirthDate] [date] NULL,
[CustType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_CustType] DEFAULT (''),
[CustReferRID] [bigint] NULL CONSTRAINT [DF_PitTranLog_CustReferRID] DEFAULT ((0)),
[MemberClubCode] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_MemberClubCode] DEFAULT (''),
[CustRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_CustRemark] DEFAULT (''),
[ID] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_ID] DEFAULT (''),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_Nationality] DEFAULT (''),
[ProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_ProvinceCode] DEFAULT (''),
[CityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_CityCode] DEFAULT (''),
[CountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_CountyCode] DEFAULT (''),
[CustomerRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_CustomerRemark] DEFAULT (''),
[AdmissionID] [bigint] NOT NULL CONSTRAINT [DF_PitTranLog_AdmissionID] DEFAULT ((0)),
[IsNextShiftCheckIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_IsNextShiftCheckIn] DEFAULT ('N'),
[IsNextShiftCheckOut] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_IsNextShiftCheckOut] DEFAULT ('N'),
[PitDate] [date] NULL CONSTRAINT [DF_PitTranLog_PitDate] DEFAULT ([dbo].[fnUTC8Now]()),
[CheckoutPitDate] [date] NULL,
[Contact] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_Contact] DEFAULT (''),
[SPName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_PitTranLog_SPName] DEFAULT (''),
[InputType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_InputType] DEFAULT (''),
[PitTranRollPitDate] [date] NULL,
[WinLossOld] [numeric] (18, 4) NULL,
[TableAmtOld] [numeric] (18, 4) NULL,
[PitRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranLog_PitRemark] DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePitTranLog] ON [dbo].[PitTranLog]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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
        	SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, CompNo, CageCodeIn, AgentCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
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
ALTER TABLE [dbo].[PitTranLog] ADD CONSTRAINT [PK_dbo.PitTranLog] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_PitTranLog_01] ON [dbo].[PitTranLog] ([PitTranRID], [OperationType])
GO
