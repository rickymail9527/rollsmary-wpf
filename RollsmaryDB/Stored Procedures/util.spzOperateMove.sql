SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzOperateMove]
(
	/*
		Declare @pResult int
		exec util.spzOperateMove 'Y', 'N', @pResult
		Select @pResult
	*/
	@pNeedCopy varchar(1) = 'N',				-- Y/N
	@pNeedClear varchar(1) = 'N',				-- Y/N
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	declare @pDbNameOrg varchar(128), @pDBNameBak varchar(128), @sSql nvarchar(max), @sMessage nvarchar(max)
	SET @pDbNameOrg = 'Rollex';
	SET @pDBNameBak = 'Rollex_OPBk';
	--------------------------------------------------------------------------------------------
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info	
	--------------------------------------------------------------------------------------------
	IF (@pNeedCopy = 'Y') BEGIN	
		--- CREATE DB
		BEGIN TRY
			if not exists(SELECT database_id FROM master.sys.databases Where name= @pDBNameBak) begin						
					--SELECT @sSql = 'CREATE DATABASE ' + @pDBName + 
					--			   ' ON (NAME = ' + @pDBName + '_Data, FILENAME = ''C:\Test\' + @pDBName + '.mdf'')' +
					--			   ' LOG ON (NAME = ' + @pDBName + '_Log, FILENAME = ''C:\Test\' + @pDBName + '.mdf'')'
				SELECT @sSql = 'CREATE DATABASE ' + @pDBNameBak
				EXEC(@sSql)
			end		
			SET @pRtn = 0
		END TRY
		BEGIN CATCH
			SET @pRtn = -1
			SET @sMessage = 'Database create error: ' + isnull(ERROR_MESSAGE(),'')
			raiserror (@sMessage, 11, 1)
			return;
		END CATCH
		
		--- CREATE TABLE
		BEGIN TRY	
			if exists(SELECT database_id FROM master.sys.databases Where name= @pDBNameBak) begin
				------------------------
				--- CREATE mOperataComp
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.mOperateComp') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.mOperateComp';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.mOperateComp(
								[RowID] [bigint] NOT NULL,
								[wCName] [nvarchar](50) NOT NULL,
								[wStatus] [varchar](5) NOT NULL,
								[wCreateDateTime] [datetime2](7) NOT NULL,
								[wRemark] [nvarchar](1000) NULL,
								[wTerminatedDateTime] [datetime2](7) NULL,
								[wMain] [bit] NOT NULL,
								[wCompGrp] [varchar](15) NULL,
								[wCompGrpMain] [bit] NULL,
								[wCommRate] [numeric](18, 4) NOT NULL,
								[wUpdBy] [bigint] NULL,
								[wUpdDt] [datetime2](7) NOT NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE mOperataCompDtl
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.mOperateCompDtl') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.mOperateCompDtl';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.mOperateCompDtl(
								[RowID] [bigint] NOT NULL,
								[wOperateCompRID] [bigint] NOT NULL,
								[wCurDateTime] [datetime2](7) NULL,
								[wAgentCodeIn] [varchar](14) NULL,
								[wCName] [nvarchar](50) NOT NULL,
								[wTelSMS] [varchar](200) NULL,
								[wRemark] [nvarchar](1000) NULL,
								[wShare] [numeric](18, 4) NULL,
								[wStatus] [varchar](5) NOT NULL,
								[wCreateDateTime] [datetime2](7) NULL,
								[wTerminatedDateTime] [datetime2](7) NULL,
								[wIsSMSShowAgent] [varchar](1) NULL,
								[wIsSMSShowAllRatio] [varchar](1) NULL,
								[wIsManagement] [varchar](1) NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime2](0) NOT NULL,
								[wUseAppNotify] [varchar](1) NOT NULL,
								[wSendSMS] [varchar](1) NOT NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				------------------------
				--- CREATE eOperateTran
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTran') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTran';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTran(
								[RowID] [bigint] NOT NULL,
								[wCompNo] [int] NOT NULL,
								[wCageCodeIn] [varchar](14) NOT NULL,
								[wCurDateTime] [datetime2](7) NOT NULL,
								[wDate] [datetime2](7) NOT NULL,
								[wShift] [char](1) NOT NULL,
								[wPeriodCodeIn] [varchar](14) NOT NULL,
								[wRefNo] [varchar](15) NULL,
								[wSPIOURefNo] [varchar](15) NULL,
								[wIntroducer] [varchar](14) NULL,
								[wAgentCodeIn] [varchar](14) NOT NULL,
								[wCustomerRID] [bigint] NULL,
								[wCompCommRate] [numeric](18, 4) NULL,
								[wStatus] [varchar](1) NOT NULL,
								[wStatusSMS] [varchar](2) NOT NULL,
								[wMutiplyPercentage] [numeric](18, 4) NOT NULL,
								[wCapitalHKD] [numeric](18, 4) NULL,
								[wRollingHKD] [numeric](18, 4) NULL,
								[wWinLossHKD] [numeric](18, 4) NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime2](7) NOT NULL,
								[wStartDate] [datetime2](7) NULL,
								[wEndDate] [datetime2](7) NULL,
								[wLastSeqNo] [int] NULL,
								[wCustCName] [nvarchar](50) NULL,
								[wIsMainIntroduce] [varchar](1) NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)
			
				--- CREATE eOperateTranComp
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranComp') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranComp';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranComp(
								[RowID] [bigint] NOT NULL,
								[wOperateTranRID] [bigint] NOT NULL,
								[wOperateCompRID] [bigint] NOT NULL,
								[wRatio] [numeric](18, 4) NOT NULL,
								[wCommRate] [numeric](18, 4) NOT NULL,
								[wUpdBy] [bigint] NULL,
								[wUpdDt] [datetime2](7) NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eOperateTranDtl
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranDtl') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranDtl';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranDtl(
								[RowID] [bigint] NOT NULL,
								[wOperateTranRID] [bigint] NOT NULL,
								[wSeqNo] [int] NOT NULL,
								[wCompNo] [int] NOT NULL,
								[wCageCodeIn] [varchar](14) NOT NULL,
								[wCurDateTime] [datetime2](7) NOT NULL,
								[wDate] [datetime2](7) NOT NULL,
								[wShift] [varchar](1) NOT NULL,
								[wGunterID] [varchar](30) NULL,
								[wPeriodCodeIn] [varchar](14) NOT NULL,
								[wGameSite] [varchar](30) NOT NULL,
								[wGameSiteTax] [numeric](18, 4) NOT NULL,
								[wAgentCodeIn] [varchar](14) NOT NULL,
								[wIntroducer] [varchar](14) NOT NULL,
								[wRollTranNo] [varchar](14) NOT NULL,
								[wMutiplyPercentage] [numeric](18, 4) NOT NULL,
								[wCommType] [varchar](5) NOT NULL,
								[wCommRate] [numeric](18, 4) NOT NULL,
								[wTableName] [nvarchar](50) NOT NULL,
								[wPlayType] [varchar](10) NOT NULL,
								[wRemark] [nvarchar](1000) NOT NULL,
								[wStatusPlace] [varchar](5) NOT NULL,
								[wStatusOperate] [varchar](5) NOT NULL,
								[wStatusSMS] [varchar](5) NOT NULL,
								[wCapital] [numeric](18, 4) NOT NULL,
								[wCapitalTemp] [numeric](18, 4) NULL,
								[wCapitalTempSMS] [numeric](18, 4) NULL,
								[wCapitalCurrCode] [varchar](3) NOT NULL,
								[wCapitalFxRate] [numeric](12,6) NOT NULL,
								[wCapitalFxRateDiv] [numeric](12,6) NULL,
								[wCustAmount] [numeric](18, 4) NULL,
								[wCustCurrCode] [varchar](3) NOT NULL,
								[wCustFxRate] [numeric](12,6) NOT NULL,
								[wCustFxRateDiv] [numeric](12,6) NULL,
								[wAmount] [numeric](18, 4) NOT NULL,
								[wCapitalToCompFxRate] [numeric](12,6) NULL,
								[wCapitalToCompFxRateDiv] [numeric](12,6) NULL,
								[wCustToCompFxRate] [numeric](12,6) NULL,
								[wCustToCompFxRateDiv] [numeric](12,6) NULL,
								[wRolling] [numeric](18, 4) NOT NULL,
								[wWinLoss] [numeric](18, 4) NOT NULL,
								[wSendAgentSMS] [varchar](1) NOT NULL,
								[wOpenBalance] [numeric](18, 4) NULL,
								[wOpenBalanceRemark] [nvarchar](500) NULL,
								[wStartBy] [bigint] NULL,
								[wEndBy] [bigint] NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime2](7) NOT NULL,
								[wGunterLogin] [varchar](30) NULL,
								[wGunterPassword] [varchar](30) NULL,
								[wExternalAgentCodeName] [nvarchar](100) NULL,
								[wFollowStaff] [nvarchar](100) NULL,
								[wCapitalTempRemark] [nvarchar](100) NULL,
								[wMainDailySeqNo] [int] NULL,
								[wOnTableCapitalAmt] [numeric](18, 4) NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eOperateTranDtlPhoto
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranDtlPhoto') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranDtlPhoto';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranDtlPhoto(
								[RowID] [bigint] NOT NULL,
								[wOperateTranDtlRID] [bigint] NOT NULL,
								[wSeqNo] [int] NOT NULL,
								[wPhoto] [varbinary](max) NULL,
								[wStatus] [varchar](1) NOT NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime2](7) NOT NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eOperateTranIOU
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranIOU') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranIOU';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranIOU(
								[RowID] [bigint] NOT NULL,
								[wOperateTranDtlRID] [bigint] NOT NULL,
								[wSPIOURID] [bigint] NULL,
								[wSPIOURefNo] [varchar](15) NULL,
								[wIOURID] [bigint] NOT NULL,
								[wIOUType] [varchar](10) NOT NULL,
								[wIOURefNo] [varchar](15) NOT NULL,
								[wUpdBy] [bigint] NULL,
								[wUpdDt] [datetime2](7) NULL,
							PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eOperateTranSettle
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranSettle') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranSettle';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranSettle(
								[RowID] [bigint] NOT NULL,
								[wOperateTranRID] [bigint] NULL,
								[wCompNo] [int] NULL,
								[wCurDateTime] [datetime2](7) NULL,
								[wDate] [datetime2](7) NULL,
								[wShift] [varchar](1) NULL,
								[wOperateCompRID] [bigint] NULL,
								[wOperateCompDtlRID] [bigint] NULL,
								[wAgentCodeIn] [varchar](14) NULL,
								[wShare] [numeric](18, 4) NOT NULL,
								[wCommRate] [numeric](18, 4) NOT NULL,
								[wRatio] [numeric](18, 4) NULL,
								[wCapitalCurrCode] [varchar](3) NULL,
								[wCapitalCommission] [numeric](18, 4) NULL,
								[wCapitalRealWinLoss] [numeric](18, 4) NULL,
								[wCustCurrCode] [varchar](3) NULL,
								[wCustCommission] [numeric](18, 4) NULL,
								[wCustRealWinLoss] [numeric](18, 4) NULL,
								[wCommissionHKD] [numeric](18, 4) NULL,
								[wRealWinLossHKD] [numeric](18, 4) NULL,
								[wRealWinLossDiffHKD] [numeric](18, 4) NULL,
								[wCommissionDiffHKD] [numeric](18, 4) NULL,
								[wExchangeDiffHKD] [numeric](18, 4) NULL,
								[wSettleDateTime] [datetime2](7) NULL,
								[wType] [varchar](15) NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime2](7) NOT NULL,
							 PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eOperateTranSMS
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eOperateTranSMS') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eOperateTranSMS';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eOperateTranSMS(
								[RowID] [bigint] NOT NULL,
								[wDate] [datetime] NULL,
								[wSMSType] [varchar](20) NULL,
								[wRecType] [varchar](5) NULL,
								[wAgentCodeIn] [varchar](14) NULL,
								[wOperateTranRID] [bigint] NULL,
								[wOperateTranDtlRID] [bigint] NULL,
								[wSMSRID] [bigint] NULL,
								[wMessage] [nvarchar](4000) NOT NULL,
								[wSendDateTime] [datetime] NULL,
								[wStatus] [varchar](1) NULL,
								[wUpdBy] [bigint] NOT NULL,
								[wUpdDt] [datetime] NOT NULL,
								[wNeedNotSend] [varchar](1) NULL,
							 PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				------------------------
				--- CREATE eSMS
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eSMS') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eSMS';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eSMS(
								[RowID] [bigint] NOT NULL,
								[wCompNo] [int] NOT NULL,
								[wCageCodeIn] [varchar](14) NULL,
								[wDate] [datetime] NOT NULL,
								[wCurDateTime] [datetime] NOT NULL,
								[wShift] [varchar](1) NOT NULL,
								[wSendGrp] [varchar](1000) NOT NULL,
								[wMessage] [nvarchar](4000) NOT NULL,
								[wSendDateTime] [datetime] NULL,
								[wType] [varchar](50) NULL,
								[wLineGrp] [nvarchar](10) NULL,
								[wStatus] [varchar](2) NULL,
								[wUpdBy] [bigint] NULL,
								[wUpdDt] [datetime] NULL,
								[wRelatedAgentCodeIn] [varchar](1000) NULL,
								[wRoomId] [smallint] NULL,
								[wIsSentUpLvl] [varchar](2) NULL,
								[wBatchNo] [varchar](20) NULL,
								[wAgentLevel] [smallint] NULL,
								[wReferRid] [bigint] NULL,
								[wActionDt] [datetime2](7) NULL,
							 PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)
				
				--- CREATE eSMS
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eSMSDtl') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eSMSDtl';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eSMSDtl(
								[RowID] [bigint] NOT NULL,
								[wRefRowID] [bigint] NOT NULL,
								[wAgentCodeIn] [varchar](14) NULL,
								[wTel] [varchar](500) NOT NULL,
								[wSendDateTime] [datetime] NULL,
								[wStatus] [varchar](2) NULL,
								[wTranID] [varchar](1000) NULL,
								[wReportDateTime] [datetime] NULL,
								[wDoneDateTime] [datetime] NULL,
								[wLang] [varchar](5) NULL,
								[wSeqNo] [varchar](20) NULL,
								[wAppsID] [varchar](50) NULL,
								[wAppsStatus] [varchar](1) NULL,
								[wAppReadStatus] [varchar](1) NULL,
								[wSendSMS] [varchar](1) NULL,
							 PRIMARY KEY CLUSTERED 
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

				--- CREATE eSMS
				IF EXISTS (SELECT * FROM Rollex_OPBk.sys.objects WHERE object_id = OBJECT_ID(N'' + @pDBNameBak + '.dbo.eSMSMessage') AND type in (N'U')) BEGIN					
					SET @sSql = 'DROP TABLE ' + @pDBNameBak + '.dbo.eSMSMessage';
					EXEC(@sSql);
				END
				SET @sSql = 'CREATE TABLE ' + @pDBNameBak + '.dbo.eSMSMessage(
								[RowID] [bigint] NOT NULL,
								[wRefRowID] [bigint] NOT NULL,
								[wLang] [varchar](5) NULL,
								[wMessage] [nvarchar](4000) NOT NULL,
							PRIMARY KEY CLUSTERED  
							(
								[RowID] ASC
							)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
							) ON [PRIMARY]'
				EXEC (@sSql)

			end		
			---
			SET @pRtn = 0
		END TRY
		BEGIN CATCH
			SET @pRtn = -1
			SET @sMessage = 'Table create error: ' + isnull(ERROR_MESSAGE(),'')
			raiserror (@sMessage, 11, 1)
			return;
		END CATCH
		
		--- Move
		BEGIN TRY	
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.mOperateComp
							Select * from ' +@pDbNameOrg + '.dbo.mOperateComp'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.mOperateCompDtl
							Select * from ' +@pDbNameOrg + '.dbo.mOperateCompDtl'
			EXEC (@sSql)
			------------------------
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTran 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTran'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranComp 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranComp'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranDtl 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranDtl'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranDtlPhoto 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranDtlPhoto'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranIOU 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranIOU'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranSettle 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranSettle'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eOperateTranSMS 
							Select * from ' +@pDbNameOrg + '.dbo.eOperateTranSMS'
			EXEC (@sSql)
			------------------------
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eSMS 
							Select * from ' +@pDbNameOrg + '.dbo.eSMS Where wType like ''%operate%'''
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eSMSDtl 
							Select * from ' +@pDbNameOrg + '.dbo.eSMSDtl 
							Where wRefRowID In (select RowID from eSMS Where wType like ''%operate%'')'
			EXEC (@sSql)
			---
			SET @sSql = 'Insert into ' + @pDBNameBak + '.dbo.eSMSMessage 
							Select * from ' +@pDbNameOrg + '.dbo.eSMSMessage
							Where wRefRowID In (select RowID from eSMS Where wType like ''%operate%'')'
			EXEC (@sSql)			
			------------------------
			SET @pRtn = 0
		END TRY
		BEGIN CATCH
			SET @pRtn = -1
			SET @sMessage = 'Data move error: ' + isnull(ERROR_MESSAGE(),'')
			raiserror (@sMessage, 11, 1)
			return;
		END CATCH
	END

	--------------------------------------------------------------------------------------------
	--- Process Clear	
	IF (@pNeedClear = 'Y') BEGIN	
		--- Apps
		BEGIN TRY	
			-- Remove all RollexOperate apps login passwords 
			Update mAgent set wOperateAppsPwd = null, wOperateAppsDeviceID=null where isnull(wOperateAppsPwd,'') != ''

			-- Delete all token of RollexOperate
			Delete From zToken WHERE wParam = 'OperateDS_TOKEN'

			-- Update Registration info to status "T"
			Delete From eAppsRegistrationInfo
		END TRY
		BEGIN CATCH
			SET @pRtn = -1
			SET @sMessage = 'Clear Apps Data error: ' + isnull(ERROR_MESSAGE(),'')
			raiserror (@sMessage, 11, 1)
			return;
		END CATCH

		--- Program
		BEGIN TRY	
			-- Menu /Role
			Delete From mProg 
				Where wProgCd = 'GrpOperate' Or wParentCd In ('GrpOperate', 'eOperateCompLst', 'ePopupOperateCompDtl', 'eOperateTranLst')
			Delete From mRoleProg
				Where wProgCd In ('GrpOperate', 'eOperateCompLst', 'ePopupOperateCompDtl', 'eOperateTranLst')

			-- Data
			Delete from mOperateComp
			Delete from mOperateCompDtl
			---
			Delete from eOperateTran
			Delete from eOperateTranComp
			Delete from eOperateTranDtl
			Delete from eOperateTranDtlPhoto
			Delete from eOperateTranIOU
			Delete from eOperateTranSettle
			Delete from eOperateTranSMS
			---
			Delete from eSMSMessage
				Where wRefRowID In (select RowID from eSMS Where wType like '%operate%')
			Delete from eSMSDtl
				Where wRefRowID In (select RowID from eSMS Where wType like '%operate%')
			Delete from eSMS 
				Where wType like '%operate%'
			---
		END TRY
		BEGIN CATCH
			SET @pRtn = -1
			SET @sMessage = 'Clear Program Data error: ' + isnull(ERROR_MESSAGE(),'')
			raiserror (@sMessage, 11, 1)
			return;
		END CATCH	
	END
	SET @pRtn = 0
	SET @sMessage = 'Success'
END





GO
