SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Sync_Update_AgentActivies_CRM_LocationGrp]
	/*
		這個sp是用於update eAgentActivies wLocationGrp

		EXEC  [util].[Sync_Update_AgentActivies_CRM_LocationGrp]
	*/
AS
BEGIN
	DECLARE @sBeginTranCount INT = 0,
			@sActivitiesXMLStr  NVARCHAR(MAX),
			@sErrCode INT,
			@sErrMsg NVARCHAR(MAX)

	CREATE TABLE #sTempAgentActivies(
		RowID BIGINT,
		wLocationGrp VARCHAR(15),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wCreateSrc NVARCHAR(100),
		wNewLocationGrp VARCHAR(15) --更新后的LocationGrp
	)

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		PRINT 'START'
		PRINT (SYSDATETIME())
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--SET @pFromDateTime = ISNULL(@pFromDateTime,'2017-08-31') --如果開始時間傳NULL,默認從 2017-08-31開始
		ALTER TABLE [dbo].[eAgentActivities] DISABLE TRIGGER ALL

		--begin sync data
		PRINT('Begin insert to temp table from CRM')

		INSERT INTO #sTempAgentActivies(RowID, wLocationGrp, wTableName, wTableRid, wCreateSrc, wNewLocationGrp)
		SELECT aa.RowID, aa.wLocationGrp, aa.wTableName, aa.wTableRid, aa.wCreateSrc, NULL
		FROM dbo.eAgentActivities aa WITH(NOLOCK)
		WHERE aa.wFromType = 'CRM'

		PRINT('End insert to temp table from CRM')

		PRINT('Start update wLocationGrp to eAgentActivies')

		UPDATE taa
		SET taa.wNewLocationGrp =  IIF(ISNULL(region.wTitle,'') = '','mac01',region.wTitle) --如果地區沒Mapping到，直接用mac01
		FROM #sTempAgentActivies taa
		LEFT JOIN CRM.dbo.eBooking b WITH(NOLOCK) ON b.RowID = taa.wTableRid AND taa.wCreateSrc = 'SetApiLogProcessCRMAgentActivities_ROOM'
		LEFT JOIN CRM.dbo.eBookingRoom br ON br.wBookingRid = b.RowID
		LEFT JOIN CRM.dbo.eBookingHotel bh WITH(NOLOCK) ON bh.RowID = br.wHotelBookingRid
		LEFT JOIN dbo.mLookUp region WITH(NOLOCK) ON region.wCode = bh.wRegion AND region.wType = 'CRM_REGION_MAP' --酒店預定分地區  
		WHERE taa.wCreateSrc = 'SetApiLogProcessCRMAgentActivities_ROOM'

		UPDATE taa
		SET taa.wNewLocationGrp =  IIF(ISNULL(c.wLocationGrp,'') = '','mac01',c.wLocationGrp)
		FROM #sTempAgentActivies taa
		INNER JOIN CRM.dbo.eGift gf WITH(NOLOCK) ON gf.RowID = taa.wTableRid AND taa.wTableName = 'eGift' --eGift要單獨處理
		LEFT JOIN dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = gf.wCompNo

		UPDATE taa
		SET taa.wNewLocationGrp = IIF(ISNULL(c.wLocationGrp,'') = '','mac01',c.wLocationGrp)
		FROM #sTempAgentActivies taa
		INNER JOIN CRM.dbo.eComplaint AS ec WITH(NOLOCK) ON ec.RowID = taa.wTableRid AND taa.wTableName = 'eComplaint' --eGift要單獨處理
		LEFT JOIN dbo.mCompany c WITH(NOLOCK) ON c.wCompNo = ec.wComplainCompNo

		UPDATE taa
		SET taa.wNewLocationGrp = 'mac01'
		FROM #sTempAgentActivies taa
		WHERE wTableName NOT IN ('eGift','eComplaint') AND  taa.wCreateSrc <> 'SetApiLogProcessCRMAgentActivities_ROOM'--eGift要單獨處理

		--相同wLocationGrp的不需要處理
		DELETE 
		FROM #sTempAgentActivies
		WHERE wLocationGrp = wNewLocationGrp

		SELECT 'TempAgentActivies',*
		FROM #sTempAgentActivies

		UPDATE aa
		SET aa.wLocationGrp = taa.wNewLocationGrp
		FROM dbo.eAgentActivities aa
		INNER JOIN #sTempAgentActivies taa ON taa.RowID = aa.RowID

		SELECT COUNT(1) AS wUpdCnt
		FROM #sTempAgentActivies

		PRINT('End update wLocationGrp to eAgentActivies')

		ALTER TABLE [dbo].[eAgentActivities] ENABLE TRIGGER ALL

		PRINT('END')
		PRINT(sysDateTime());
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
	DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)		


        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError

	END CATCH

	IF OBJECT_ID('tempdb..#sTempAgentActivies') IS NOT NULL 
			DROP TABLE #sTempAgentActivies
END
GO
