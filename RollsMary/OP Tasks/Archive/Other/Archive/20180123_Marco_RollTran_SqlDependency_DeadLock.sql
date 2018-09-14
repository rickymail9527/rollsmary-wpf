/*
	電投離場:
	spa.ExecuteQueProcs > spa.SetTelebetRolling > spa.SetRolling > spa.SetRollTran

	電投月結Gen數:
	spa.ExecuteQueProcs > spa.SetTelebetRolling_Settlement > spa.SetRolling > spa.SetRollTran

	即出:
	spa.SetSettleInstantV2 > spa.eRollTranRecordInsertXML > spa.SetRollTran (INSERT)
	spa.SetSettleInstantV2 > spa.eRollTranRecordInsertXML > Update eRollTran Query (UPDATE)

	轉碼版面:
	spa.eRollTranRecordInsertXML_OP(*) > spa.SetRolling (INSERT)
	spa.eRollTranRecordInsertXML_OP(*) > Update eRollTran Query (UPDATE)

	轉碼版面(離場):
	spa.SetCounterRollingCheckOut(*) > spa.SetRollTran (UPDATE)

	轉碼管理:
	spa.SetProcessRollTranDtl_OP > spa.eRollTranRecordInsertXML_OP(*) (Insert)
	spa.SetProcessRollTranDtlUpd (*) > spa.SetRollTranRecordUpdate > SetRollTran (UPDATE)
*/

/*
	eRollTranRecordInsertXML_OP:
		----------------------------------------------------
		-- set sqlDependency Notice
		EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRowNo, @wUpdDt;
		----------------------------------------------------

	SetCounterRollingCheckOut:
		------------------------
		-- set sqlDependency Notice
		Declare @sRollTranRID_Notice bigint
		SET @sRollTranRID_Notice = ISNULL((SELECT TOP 1 RowID FROM eRollTran WITH (NOLOCK) WHERE wTranNo = @sRollTranTranNo), 0)
		EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
		------------------------
		
	SetProcessRollTranDtlUpd:		
		-----------------------------
		-- set sqlDependency Notice
		Declare @sRollTranRID_Notice bigint
		SET @sRollTranRID_Notice = ISNULL((SELECT TOP 1 RowID FROM @tbl), 0)
		EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
		-----------------------------		
*/

/*
	Update sp:
	spa.eRollTranRecordInsertXML_OP
	spa.SetCounterRollingCheckOut
	spa.SetProcessRollTranDtlUpd
*/

------------------------------------------------------------------------------------------------
/****** Object:  Table [dbo].[eSqlDependencyNotice]    Script Date: 1/2/2018 19:07:13 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[eSqlDependencyNotice](
	[RowID] [bigint] IDENTITY(1,1) NOT NULL,
	[wTableName] [varchar](50) NOT NULL,
	[wRefRID] [bigint] NOT NULL,
	[wUpdDt] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_eSqlDependencyNotice] PRIMARY KEY CLUSTERED 
(
	[wTableName] ASC,
	[wUpdDt] ASC,
	[RowID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
) ON [OLTP_DFG]
GO

------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [spa].[SetSqlDependencyNotice]    Script Date: 1/2/2018 15:56:26 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [spa].[SetSqlDependencyNotice]
(
	@pTableName		VARCHAR(50),
	@pRefRID		BIGINT,
	@pUpdDt			DATETIME2 
)
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SET @pUpdDt = ISNULL(@pUpdDt, dbo.fnUTC8Now())

		INSERT INTO dbo.eSqlDependencyNotice
			(wTableName, wRefRID, wUpdDt)
		SELECT @pTableName, @pRefRID, @pUpdDt
	END TRY
	BEGIN CATCH
	END CATCH		
END

------------------------------------------------------------------------------------------------
SELECT wLastestUpdateTime, * 
	-- UPDATE q set wStatus='A', wObserveCmd='SELECT wRefRID as RowID from [dbo].[eSqlDependencyNotice] m', wExtraCondition='And wTableName=''eRollTran'''
	FROM mQueryNotification q
	WHERE wTableName='eRollTran'
