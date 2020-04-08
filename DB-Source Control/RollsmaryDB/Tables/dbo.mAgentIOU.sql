CREATE TABLE [dbo].[mAgentIOU]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgentIOU__wComp__28E487DE] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wCageCodeIn] DEFAULT (''),
[wCurDateTime] [datetime2] NOT NULL,
[wCheckOutDateTime] [datetime2] NULL,
[wCurrCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mAgentIOU__wFxRa__29D8AC17] DEFAULT ((1)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wAmou__2ACCD050] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wAmou__2BC0F489] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wTotS__2CB518C2] DEFAULT ((0)),
[wTotSetAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wTotS__2DA93CFB] DEFAULT ((0)),
[wOutstanding] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wOuts__2E9D6134] DEFAULT ((0)),
[wOutstandingHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wOuts__2F91856D] DEFAULT ((0)),
[wMType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOverdue] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentIOU__wOver__3085A9A6] DEFAULT ('N'),
[wBadDebt] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentIOU__wBadD__3179CDDF] DEFAULT ('N'),
[wRefRID] [bigint] NOT NULL,
[wLastSettleDt] [datetime2] NULL,
[wCreditDay] [int] NOT NULL CONSTRAINT [DF_mAgentIOU_wCreditDay] DEFAULT ((0)),
[wPenaltyRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF__mAgentIOU__wPena__33621651] DEFAULT ((0)),
[wFreezeAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wFree__1D3DCB08] DEFAULT ((0)),
[wFreezeAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentIOU__wFree__6B3C5B20] DEFAULT ((0)),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wRollSource] DEFAULT (''),
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentIOU_wRateType] DEFAULT ('D'),
[wMaxIOUHoldAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentIOU_wMaxIOUHoldAmt] DEFAULT ((0)),
[wSourceCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mAgentIOU_wSourceCurrCode] DEFAULT ('HKD'),
[wSourceFxRate] [numeric] (12, 6) NULL CONSTRAINT [DF_mAgentIOU_wSourceFxRate] DEFAULT ((1))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentIOU_Label] ON [dbo].[mAgentIOU]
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
		@sCompNo = i.wCompNo
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
		-- SetAgentLabel_ROLLING (mAgentIOU pass 所有人)---------------------------------------------------------------------------------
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
			    'SETAGENTLABEL_ROLLING',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_ROLLING',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

			
			
			-- SetAgentLabel_CREDITOVER ---------------------------------------------------------------------------------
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

			 -- SetAgentLabel_CREDITOVER (eCreditTran只有一條)---------------------------------------------------------------------------------
			 IF (SELECT COUNT(1) FROM RollsMary.dbo.eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn ) = 1 BEGIN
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
			END
		END
		
	END
END
GO
ALTER TABLE [dbo].[mAgentIOU] ADD CONSTRAINT [PK__mAgentIO__CA826B38526D75D2] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wRefNo]) ON [PRIMARY]
GO
