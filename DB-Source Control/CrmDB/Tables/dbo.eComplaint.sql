CREATE TABLE [dbo].[eComplaint]
(
[RowID] [bigint] NOT NULL,
[wTranDt] [datetime2] NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplainantName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wPersonRid] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wPersonRid] DEFAULT ((-1)),
[wComplainantNickname] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[wComplainantTitle] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplainantTel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChannel] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceivedBy] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wReceiveStaffNo] DEFAULT ((-1)),
[wReceivedDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wReceiveDeptCd] DEFAULT (''),
[wReceivedLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wReceiveLocation] DEFAULT (''),
[wComplainBy] [bigint] NOT NULL CONSTRAINT [DF_eComplaint_wComplainStaffNo] DEFAULT ((-1)),
[wComplainDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wReceiveDeptCd1] DEFAULT (''),
[wComplainLocation] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wReceiveLocation1] DEFAULT (''),
[wComplainCompNo] [int] NOT NULL CONSTRAINT [DF_eComplaint_wComplainCompNo] DEFAULT ((-1)),
[wContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wComplaintStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wCancelRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eComplaint_wCancelRemark] DEFAULT (''),
[wIntroduction] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[wDealDt] [datetime2] NOT NULL
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treComplaint_Label] ON [dbo].[eComplaint]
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
				@sCageCodeIn    VARCHAR(14) = '',
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT @sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wComplainCompNo,
		@sUpdBy = i.wUpdBy
		FROM Inserted i

		IF @sAgentCodeIn <> '' BEGIN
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
			    'SETAGENTLABEL_COMPLAINT',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_COMPLAINT',            -- wSpName - varchar(50)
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
ALTER TABLE [dbo].[eComplaint] ADD CONSTRAINT [PK_eComplaint] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eComplaint_] ON [dbo].[eComplaint] ([wAgentCodeIn], [wStatus])
GO
