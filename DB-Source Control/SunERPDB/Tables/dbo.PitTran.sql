CREATE TABLE [dbo].[PitTran]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitTran_RowID] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitTran_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitTran_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[PitDate] [date] NOT NULL CONSTRAINT [DF_PitTran_Date] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_Year] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_Month] DEFAULT (''),
[CheckInDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTran_CheckInDT] DEFAULT ([dbo].[fnUTC8Now]()),
[CheckOutPitDate] [date] NULL,
[CheckOutDT] [datetime2] NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_AgentCodeIn] DEFAULT (''),
[PitAuthType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_PitAuthType] DEFAULT (''),
[AgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_AgentType] DEFAULT (''),
[MDAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_MDAgentType] DEFAULT (''),
[RollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_RollTranNo] DEFAULT (''),
[RollTranSection] [int] NOT NULL CONSTRAINT [DF_PitTran_RollTranSection] DEFAULT ((0)),
[AgentStaffName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_PitTran_AgentStaffName] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_CurrCode] DEFAULT (''),
[ChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_ChipCode] DEFAULT (''),
[PlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_PlayType] DEFAULT (''),
[FxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_PitTran_FxRate] DEFAULT ((0)),
[OperateType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_OperateType] DEFAULT (''),
[RouteUsrID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_RouteUsrID] DEFAULT (''),
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_Remark] DEFAULT (''),
[SMSRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_SMSRemark] DEFAULT (''),
[AdmissionID] [bigint] NOT NULL CONSTRAINT [DF_PitTran_AdmissionID] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_Status] DEFAULT ('A'),
[IsNextShiftCheckIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_IsNextShiftCheckIn] DEFAULT ('N'),
[IsNextShiftCheckOut] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_IsNextShiftCheckOut] DEFAULT ('N'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTran_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTran_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[IsEnableContact] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_IsEnableContact] DEFAULT ('N'),
[ContactType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_ContactType] DEFAULT (''),
[IsAnonymous] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_IsAnonymous] DEFAULT ('N'),
[AnonymousName] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_AnonymousName] DEFAULT (''),
[MemberClubCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_MemberClubCode] DEFAULT (''),
[MemberCodeID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTran_MemberCodeID] DEFAULT (''),
[PitRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('')
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePitTran] ON [dbo].[PitTran]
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
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePitTran_Label] ON [dbo].[PitTran]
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
				@sCompNo        VARCHAR(5) = '',
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT 
		@sAgentCodeIn = i.AgentCodeIn,
		@sCompNo = CAST(i.CompNo AS VARCHAR(5)),
		@sUpdBy = i.UpdBy
		FROM Inserted i		
		

		IF @sAgentCodeIn <> '' AND @sCompNo <> '' BEGIN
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
			    'SETAGENTLABEL_PITTRAN',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_PITTRAN',            -- wSpName - varchar(50)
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
ALTER TABLE [dbo].[PitTran] ADD CONSTRAINT [PK_PitTran] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx02] ON [dbo].[PitTran] ([AdmissionID])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx05] ON [dbo].[PitTran] ([AgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx06] ON [dbo].[PitTran] ([CompNo], [CageCodeIn]) INCLUDE ([CheckInDT], [CheckOutDT], [RecStatus], [RowID])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx01] ON [dbo].[PitTran] ([CompNo], [CageCodeIn], [CheckInDT], [AgentCodeIn]) INCLUDE ([RowID])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx04] ON [dbo].[PitTran] ([PitDate]) INCLUDE ([CageCodeIn], [CompNo], [RecStatus])
GO
CREATE NONCLUSTERED INDEX [PitTran_idx03] ON [dbo].[PitTran] ([RollTranNo])
GO
