CREATE TABLE [dbo].[CreditControlSolution]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_AgentCodeIn] DEFAULT (''),
[StartDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_StartDate] DEFAULT ([dbo].[fnUTC8Now]()),
[EndDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_EndDate] DEFAULT ([dbo].[fnUTC8Now]()),
[Solution] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_Solution] DEFAULT (''),
[Postpone] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_Postpone] DEFAULT ((0)),
[SolutionExpDate] [date] NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionExpDate] DEFAULT ([dbo].[fnUTC8Now]()),
[SolutionStatus] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_SolutionStatus] DEFAULT (''),
[TargetRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetRtnAmt] DEFAULT ((0)),
[TargetPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TargetPenaltyRtnAmt] DEFAULT ((0)),
[OverdueAmt] [numeric] (22, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_OverdueAmt] DEFAULT ((0)),
[RealRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealRtnAmt] DEFAULT ((0)),
[RealPenaltyRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_RealPenaltyRtnAmt] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_RecStatus] DEFAULT ('A'),
[ReturnType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlSolution_ReturnType] DEFAULT (''),
[TotalRtnAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlSolution_TotalRtnAmt] DEFAULT ((0)),
[CurrPeriod] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_CurrPeriod] DEFAULT ((0)),
[TotalPeriod] [int] NOT NULL CONSTRAINT [DF_CreditControlSolution_] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlSolution_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCreditControlSolution] ON [dbo].[CreditControlSolution]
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
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowId FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowId FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[CreditControlSolution] ADD CONSTRAINT [PK_CreditControlSolution] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlSolution_idx01] ON [dbo].[CreditControlSolution] ([AgentCodeIn]) INCLUDE ([CrtTimestamp], [RecStatus], [RowID])
GO
