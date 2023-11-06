CREATE TABLE [dbo].[mAgentLossRecover]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[w90DaysLost] [int] NOT NULL,
[w180DaysLost] [int] NOT NULL,
[wRecovery] [int] NOT NULL,
[wLastRollDate] [date] NULL,
[wDaysPassAfterLastRoll] [int] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_mAgentLossRecover_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentLossRecover_Label] ON [dbo].[mAgentLossRecover]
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
		@sCompNo = ma.wCompNo
		FROM Inserted i
		INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = i.wAgentCodeIn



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
			    'SETAGENTLABEL_MD',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_MD',            -- wSpName - varchar(50)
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
ALTER TABLE [dbo].[mAgentLossRecover] ADD CONSTRAINT [PK_mAgentLossRecover] PRIMARY KEY CLUSTERED ([wAgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [PI_mAgentLossRecover_01] ON [dbo].[mAgentLossRecover] ([wRecovery])
GO
