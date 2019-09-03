SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_eMDContactNotes_To_eMDContactNotesHist]
/*
	Remark: OP#19742 Sync Data
	        Report: MD戶口接觸綜合報表 - 記錄編號 & 編輯次數 
	exec [util].[Sync_eMDContactNotes_To_eMDContactNotesHist]
*/
AS
BEGIN
	DECLARE
		   @sThisTableName	VARCHAR(50) = 'eMDContactNotesHist',
		   @sRowID BIGINT = 0,
		   @sRecCount INT = 0,
		   @sStartRID BIGINT,
		   @sRuningIndex INT = 1;




	SELECT 
		  CAST(0 AS BIGINT) AS RowID,
		   wRowNum = ROW_NUMBER() OVER (ORDER BY mn.RowID),
		   mn.RowID AS wMDContactNotesRid,
		   mn.wCompNo,
		   mn.wRollTranNo,
		   1 AS wSeqNo,
		   mn.wAgentType,
		   mn.wFieldIdentity,
		   mn.wAuthIdentity,
		   mn.wContactRemark,
		   mn.wOnSiteContactBy,
		   mn.wOnSiteRemark,
		   mn.wIsValid,
		   mn.wFollowBy,
		   mn.wFollowDt,
		   mn.wUpdBy,
		   mn.wUpdDt,
		   mn.wMDAgentType,
		   mn.wOnSiteContactDt,
		   mn.wFollowInputType,
		   mn.wOnSiteContactInputType,
		   mn.wIsValidGPS
		INTO #MDContactNotesHist
			FROM dbo.eMDContactNotes AS mn LEFT JOIN
				 dbo.eMDContactNotesHist AS mnh ON mn.RowID = mnh.wMDContactNotesRid
			WHERE mnh.wMDContactNotesRid IS NULL

	--BEGIN TRAN
	SELECT @sRecCount = COUNT(1) FROM #MDContactNotesHist;
	--SELECT @sRecCount , @sRuningIndex
	--WHILE @sRuningIndex <= @sRecCount
	--BEGIN
	--	EXEC spa.GetRowID 10, @sThisTableName, @sRowID OUTPUT;
	--	UPDATE #MDContactNotesHist SET RowID = @sRowID  WHERE wRowNum = @sRuningIndex;

	--	SET @sRuningIndex = @sRuningIndex + 1
	--END


	   EXEC spa.GetRowID_MutV2
		  @pCompNo = 10,   -- int
		  @pTableName = @sThisTableName, -- varchar(50)
		  @pRecNum = @sRecCount,	    -- bigint
		  @pReturnRID = @sRowID OUTPUT; -- bigint

	   SET @sStartRID = @sRowID - (@sRecCount);


	   UPDATE #MDContactNotesHist SET RowID = @sStartRID + wRowNum;

	--SET IDENTITY_INSERT dbo.eMDContactNotesHist OFF;

	INSERT INTO dbo.eMDContactNotesHist ( RowID,
									  wMDContactNotesRid,
									  wCompNo,
									  wRollTranNo,
									  wSeqNo,
									  wAgentType,
									  wFieldIdentity,
									  wAuthIdentity,
									  wContactRemark,
									  wOnSiteContactBy,
									  wOnSiteRemark,
									  wIsValid,
									  wFollowBy,
									  wFollowDt,
									  wUpdBy,
									  wUpdDt,
									  wMDAgentType,
									  wOnSiteContactDt,
									  wFollowInputType,
		                              wOnSiteContactInputType,
		                              wIsValidGPS
									   )
	SELECT RowID ,
		   wMDContactNotesRid,
		   wCompNo,
		   wRollTranNo,
		   wSeqNo,
		   wAgentType,
		   wFieldIdentity,
		   wAuthIdentity,
		   wContactRemark,
		   wOnSiteContactBy,
		   wOnSiteRemark,
		   wIsValid,
		   wFollowBy,
		   wFollowDt,
		   wUpdBy,
		   wUpdDt,
		   wMDAgentType,
		   wOnSiteContactDt,
		   wFollowInputType,
		   wOnSiteContactInputType,
		   wIsValidGPS
		FROM #MDContactNotesHist --WHERE RowID > 0

	--SET IDENTITY_INSERT dbo.eMDContactNotesHist ON;


	SELECT CAST( 0 AS BIGINT) AS RowID,
	 wRowNum = ROW_NUMBER() OVER (ORDER BY mnh.RowID),
	 mnh.RowID AS wMDContactNotesHistRid, wCategory, wOption, wValue
	INTO #MDContactNotesDtlHist
		FROM dbo.eMDContactNotesDtl AS mnd INNER JOIN
			  #MDContactNotesHist AS mnh ON mnd.wMDContactNotesRid = mnh.wMDContactNotesRid 

	SET @sThisTableName = 'eMDContactNotesDtlHist'
	SET @sRuningIndex = 1

	SELECT @sRecCount = COUNT(1) FROM #MDContactNotesDtlHist

	--WHILE @sRuningIndex <= @sRecCount
	--BEGIN
	--	EXEC spa.GetRowID 10, @sThisTableName, @sRowID OUTPUT;
	--	UPDATE #MDContactNotesDtlHist SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	--	SET @sRuningIndex = @sRuningIndex + 1
	--END
	 EXEC spa.GetRowID_MutV2
		  @pCompNo = 10,   -- int
		  @pTableName = @sThisTableName, -- varchar(50)
		  @pRecNum = @sRecCount,	    -- bigint
		  @pReturnRID = @sRowID OUTPUT; -- bigint

	   SET @sStartRID = @sRowID - (@sRecCount);


	--SET IDENTITY_INSERT dbo.eMDContactNotesDtlHist OFF
	INSERT INTO dbo.eMDContactNotesDtlHist ( RowID,
										 wMDContactNotesHistRid,
										 wCategory,
										 wOption,
										 wValue )
	SELECT RowID = @sStartRID + h.wRowNum,
		   h.wMDContactNotesHistRid,
		   h.wCategory,
		   h.wOption,
		   h.wValue
		FROM #MDContactNotesDtlHist AS h

	--SET IDENTITY_INSERT dbo.eMDContactNotesDtlHist ON;
	-- COMMIT

	IF OBJECT_ID('tempdb..#MDContactNotesHist') IS NOT NULL
		DROP TABLE #MDContactNotesHist
	IF OBJECT_ID('tempdb..#MDContactNotesDtlHist') IS NOT NULL
		DROP TABLE #MDContactNotesDtlHist;

END

GO
