SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollexPhotoToRollsDoc]

AS
BEGIN
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	--AgentPhoto
	CREATE TABLE #tmpAgentCopyLst(
		wRowNum BIGINT PRIMARY KEY DEFAULT 0,
		wAgentCodeIn varchar(14),
		wCopyed char(1) NOT NULL DEFAULT 'N'
	)

	INSERT INTO #tmpAgentCopyLst (wRowNum, wAgentCodeIn, wCopyed)
	SELECT ROW_NUMBER() OVER (ORDER BY map.RowID), map.wAgentCodeIn, mapcc.wCopyed FROM dbo.mAgentPhoto map (NOLOCK)
	LEFT JOIN dbo.mAgentPhotoCopyCheck mapcc ON mapcc.wAgentCodeIn = map.wAgentCodeIn

	--SELECT * FROM #tmpAgentCopyLst tacl
	DECLARE 
    	@sLoopStart BIGINT = 1,
        @sRecCnt	BIGINT = 0
	DECLARE @sAgentCodeIn varchar(14), @sCustomerRowID bigint, @sCopyed char(1)
    
    SELECT @sRecCnt = count(*) FROM #tmpAgentCopyLst

	WHILE(@sLoopStart <= @sRecCnt)
	BEGIN
		SELECT 
			@sAgentCodeIn = tacl.wAgentCodeIn, @sCopyed = tacl.wCopyed 
		FROM 
			#tmpAgentCopyLst tacl 
		WHERE 
			tacl.wRowNum = @sLoopStart
		
		IF ISNULL(@sCopyed,'') != 'Y'
		BEGIN
			EXEC spa.SetRollexPhotoToRollsDoc @sAgentCodeIn, 0, 'mAgentPhoto'
		END
        
        IF @sLoopStart % 100 = 0 BEGIN
        	Backup Log Rollsmary to Disk='c:\MountVol\TempDB\TranLogBackup\RollsmaryDoc_log.trn'
        END

		SET @sLoopStart = @sLoopStart +1
	END
	
	DROP TABLE #tmpAgentCopyLst
	----------------------------------------------------------------------------------------------------------------
	--CustomerPhoto
	CREATE TABLE #tmpCustomerCopyLst(
		wRowNum bigint PRIMARY KEY DEFAULT 0,
		wCustRowID bigint,
		wCopyed char(1) NOT NULL DEFAULT 'N'
	)

	INSERT INTO #tmpCustomerCopyLst
	SELECT ROW_NUMBER() OVER (ORDER BY RowID), mcp.wRefRid, mcpcc.wCopyed
	FROM dbo.mCustomerPhoto mcp (NOLOCK)
	LEFT JOIN dbo.mCustomerPhotoCopyCheck mcpcc ON mcpcc.wCustomerRowID = mcp.wRefRid

	--SELECT * FROM #tmpCustomerCopyLst tccl

	SET @sLoopStart = 1
    SELECT @sRecCnt = count(*) FROM #tmpCustomerCopyLst
	WHILE(@sLoopStart <= @sRecCnt)
	BEGIN
		SELECT 
			@sCustomerRowID = wCustRowID, @sCopyed = wCopyed 
		FROM 
			#tmpCustomerCopyLst 
		WHERE 
			wRowNum = @sLoopStart
		
		IF ISNULL(@sCopyed,'') != 'Y'
		BEGIN
			EXEC spa.SetRollexPhotoToRollsDoc '', @sCustomerRowID, 'mCustomerPhoto'
		END

        IF @sLoopStart % 100 = 0 BEGIN
        	Backup Log Rollsmary to Disk='c:\MountVol\TempDB\TranLogBackup\RollsmaryDoc_log.trn'
        END

		SET @sLoopStart = @sLoopStart +1
	END
	
	DROP TABLE #tmpCustomerCopyLst
END
GO
