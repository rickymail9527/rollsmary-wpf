SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SupportTools_ChangeTelbCustomerLine_v1]
(
	/*
		電投戶口轉線SP
		2019-04-25 Support tools log 經手人
		Sample: 
			DECLARE	@return_value int, @pRtn int, @pErrMessage nvarchar(2000)
			EXEC	@return_value = [test].[SupportTools_ChangeTelbCustomerLine_v1]
					@pAgentCodeIn = '1000010180',		
					@pAgentCode =	'',
					@pWithDnLine = 'Y',
					@pPreview = 'Y',
					@pUpdBy = 1000001432,
					@pRtn = @pRtn OUTPUT,
					@pErrMessage = @pErrMessage OUTPUT
			---
			SELECT	@pRtn as N'@pRtn',
					@pErrMessage as N'@pErrMessage'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pAgentCode NVARCHAR(20),				-- Agent Code (eg. 001組 897, VA3330)
	@pWithDnLine varchar(1)='Y',			-- Include DownLine (Y/N)
	@pPreview varchar(20)='Y',				-- Preview (Y-View, N-Update db, BPREVIEW-Batch Preview)
	@pUpdBy BIGINT, 	
	@pRtn int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON 

	Create table #sCustomerList
    (
		wRid bigint,
		wAgentCodeIn varchar(14),
		wOldTelbCustomerID varchar(30),
		wOldTelbCustomerNumID varchar(30),
		wNewTelbCustomerID varchar(30),
		wNewTelbCustomerNumID varchar(30),
		wIsCustomerTelebetLogUpdate CHAR(1),
		wStatus	char(1),
		wAgentLevel int,
		wSort1 nvarchar(20),
		wSort2 nvarchar(20),
		wSort3 nvarchar(20)
    );
	---------------------------------------------------------------------------------------
	Declare @sBeginTranCount INT = 0
	Declare @sAgentCodeIn varchar(14), @sAgentCode_Old nvarchar(20), @sTelbAgentCode_Org nvarchar(20)
	SET @sBeginTranCount = @@trancount;

	IF (@pAgentCodeIn != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode_Old=wAgentCode_Old 
		FROM mAgent WHERE wType='AGENT' AND wStatus In ('A', 'I') AND wAgentCodeIn=@pAgentCodeIn
	END
	ELSE BEGIN
		IF (@pAgentCode != '') BEGIN	
			SELECT @sAgentCodeIn=wAgentCodeIn, @sAgentCode_Old=wAgentCode_Old 
			From mAgent Where wType='AGENT' AND  (wAgentCode=@pAgentCode Or wAgentCode_src=@pAgentCode or wAgentCode_Old=@pAgentCode) And wType='AGENT' And wStatus In ('A', 'I')	
		END
	END
	----------------------------------------------------------------------------------------------
	---- Checking
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	if (@sAgentCodeIn = '' OR　(Select count(*) From mAgent Where wAgentCodeIn=@sAgentCodeIn And wType='AGENT' And wStatus IN ('A', 'I')) != 1) begin		
		set @pRtn = 1
		set @pErrMessage = 'Agent Not Found by AgentCodeIn : ' + @sAgentCodeIn
		goto spExit;
	END
    
	IF(@pUpdBy != '') BEGIN
		IF (SELECT COUNT(1) FROM dbo.mUsr mu
		WHERE mu.RowID = @pUpdBy ) <> 1 BEGIN
			SET @pRtn = 4
			SET @pErrMessage = 'No related user found'
			RAISERROR(@pErrMessage, 11, 1)
		END
	END
	----------------------------------------------------------------------------------------------
	---- Get Agent List
	Select a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Display, a.wAgentCode_Src, a.wAgentLevel, a.wSort1, a.wSort2, a.wSort3, a.wStatus
	INTO #sChgTelb_mAgentLevel
	From mAgentLevel v
		inner join mAgent a On a.wAgentCodeIn=v.wAgentCodeIn
	Where wExpireYearMth='' And v.wLvlAgentCodeIn=@sAgentCodeIn
			And (@pWithDnLine ='Y' Or (@pWithDnLine='N' And v.wAgentCodeIn=@sAgentCodeIn))
	Order by a.wAgentLevel

	--select * from mAgentLevel;

	---- Get TelbCustomer Update Check List
	;With cteCustomerTelebetlogCount AS (
		Select wAgentCodeIn, Count(*) as wCount 
		from mcustomertelebetlog 
		where wAgentCodeIn In (Select wAgentCodeIn From #sChgTelb_mAgentLevel)
		Group by wAgentCodeIn
	)
	,cteTelebetTranCount AS (
		Select wAgentCodeIn, Count(*) as wCount 
		from eTelebetTran 
		where wAgentCodeIn In (Select wAgentCodeIn From #sChgTelb_mAgentLevel)
		Group by wAgentCodeIn
	)
	,cteTelbCustomerDuplicateList AS (
		Select av.wAgentCodeIn, 
				ISNULL(STUFF((SELECT ',  ' + Substring(c.wTelbCustomerID, CHARINDEX('-', c.wTelbCustomerID)+1, 10) 
					from mCustomer c
					where c.wIsTelbet = 'Y' And c.wAgentCodeIn=av.wAgentCodeIn
					group by Substring(c.wTelbCustomerID, CHARINDEX('-', c.wTelbCustomerID)+1, 10) having count(*)> 1
				FOR XML PATH('')), 1, 2, ''), '') as wDuplicateList
		From #sChgTelb_mAgentLevel av
	)
	,cteTelbCustomerDuplicateCount AS (
		Select cd.*, 'Y' as wIsDuplicate
		From cteTelbCustomerDuplicateList cd
		Where wDuplicateList !=''
	)
	,cteTelbCustomer as (
		Select Distinct av.wAgentCodeIn, (Convert(varchar(8), getdate(), 112) + ': ' + substring(c.wTelbCustomerID, 0, CHARINDEX('-', c.wTelbCustomerID)) + ' -> ' + av.wAgentCode_Old) as wChangeDesc,
				substring(c.wTelbCustomerID, 0, CHARINDEX('-', c.wTelbCustomerID)) as wAgentCode_New				
		from mCustomer c
		inner join #sChgTelb_mAgentLevel av on c.wAgentCodeIn=av.wAgentCodeIn
		where c.wIsTelbet = 'Y'
	)
	Select av.wAgentCodeIn, av.wAgentCode_Old, tb.wAgentCode_New, ISNULL(tb.wChangeDesc, '') as wChangeDesc, 
			ISNULL(tgcount.wCount, 0) as wCustomerTelebetlogCount, ISNULL(ttcount.wCount, 0) as wTelebetTranCount, ISNULL(tbdupCount.wDuplicateList, '') as wTelbCustomerID_No_DuplicateList,
			av.wAgentLevel, av.wSort1, av.wSort2, av.wSort3
	INTO #sChgTelb_UpdateCheckList
	From #sChgTelb_mAgentLevel av
	Left Join cteTelbCustomer tb On av.wAgentCodeIn=tb.wAgentCodeIn
	Left Join cteCustomerTelebetlogCount tgcount on av.wAgentCodeIn = tgcount.wAgentCodeIn
	Left Join cteTelebetTranCount ttcount on av.wAgentCodeIn = ttcount.wAgentCodeIn
	Left Join cteTelbCustomerDuplicateCount tbdupCount on av.wAgentCodeIn = tbdupCount.wAgentCodeIn
	--SELECT * FROM #sChgTelb_UpdateCheckList;
	----
	IF (Select count(*) From #sChgTelb_UpdateCheckList Where wTelbCustomerID_No_DuplicateList != '') > 0 BEGIN
		
		Select wAgentCodeIn, wAgentLevel, wAgentCode_Old, wAgentCode_New, wChangeDesc, wCustomerTelebetlogCount, wTelebetTranCount, wTelbCustomerID_No_DuplicateList 
		from #sChgTelb_UpdateCheckList 
		Where wTelbCustomerID_No_DuplicateList != ''
		Order by wAgentLevel, wSort1, wSort2, wSort3

		set @pRtn = 2
		set @pErrMessage = N'同Agent 有 相同 wTelbCustomerID No (Duplicate)'
		goto spExit;
	END

	----------------------------------------------------------------------------------------------
	---- Insert Agent related customer with new id,num id
	INSERT INTO #sCustomerList
	(
		wRid,
		wAgentCodeIn,
		wOldTelbCustomerID,
		wNewTelbCustomerID,
		wOldTelbCustomerNumID,
		wNewTelbCustomerNumID,
		wIsCustomerTelebetLogUpdate,
		wStatus,
		wAgentLevel,
		wSort1,
		wSort2,
		wSort3
	)
	SELECT DISTINCT
		mc.RowID,
		mc.wAgentCodeIn,
		mc.wTelbCustomerID as wOldTelbCustomerID,
		ma.wAgentCode_Old + '-' + SUBSTRING(mc.wTelbCustomerID,charindex('-',mc.wTelbCustomerID)+1,LEN(mc.wTelbCustomerID)) as wNewTelbCustomerID,
	    mc.wTelbCustomerNumID as wOldTelbCustomerNumID,
		ma.wAgentCode_Src + REPLACE(SUBSTRING(mc.wTelbCustomerID,charindex('-',mc.wTelbCustomerID)+1,LEN(mc.wTelbCustomerID)),'-','') as wNewTelbCustomerNumID,
		CASE WHEN ISNULL(mctl.RowID,0) = 0 THEN 'N' ELSE 'Y' END AS wIsCustomerTelebetLogUpdate,
		mc.wStatus,
		ma.wAgentLevel,
		ma.wSort1,
		ma.wSort2,
		ma.wSort3
	FROM #sChgTelb_mAgentLevel ma
	INNER JOIN mCustomer mc ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN dbo.mCustomerTelebetLog mctl ON mctl.wCustomerID = mc.wTelbCustomerID
	WHERE mc.wIsTelbet = 'Y'
	--AND (mc.wTelbCustomerID <> ma.wAgentCode_Old + '-' + SUBSTRING(mc.wTelbCustomerID,charindex('-',mc.wTelbCustomerID)+1,LEN(mc.wTelbCustomerID))
	--	OR mc.wTelbCustomerNumID <> ma.wAgentCode_Src + REPLACE(SUBSTRING(mc.wTelbCustomerID,charindex('-',mc.wTelbCustomerID)+1,LEN(mc.wTelbCustomerID)),'-',''))
	--SELECT * FROM #sCustomerList;

	----------------------------------------------------------------------------------------------
	-- Check if the change target is duplicate
	SELECT cl.wRid,
			   cl.wAgentCodeIn,
			   cl.wOldTelbCustomerID,
			   cl.wOldTelbCustomerNumID,
			   cl.wNewTelbCustomerID,
			   cl.wNewTelbCustomerNumID,
			   cl.wStatus,
			   --'Duplicated To mCustomer RowID: ' + CONVERT(VARCHAR(14),mc1.RowID) AS Remark,
			   mc1.RowID AS 'Duplicated RowID- wTelbCustomerID ',
			   mc2.RowID AS 'Duplicated RowID- wTelbCustomerNumID'
	INTO #sChgTelb_UpdateCheckList_Dup
	FROM #sCustomerList cl
		LEFT JOIN mCustomer mc1 ON mc1.wTelbCustomerID = cl.wNewTelbCustomerID And mc1.RowID != cl.wRid
		LEFT JOIN mCustomer mc2 ON mc2.wTelbCustomerNumID = cl.wNewTelbCustomerNumID And mc2.RowID != cl.wRid
	Where mc1.RowID is not null or mc2.RowID is not null
	Order by wAgentCodeIn

	

	if (SELECT count(*) FROM #sChgTelb_UpdateCheckList_Dup) > 0 begin
		set @pRtn = 3
		set @pErrMessage = '新 Telebet Customer ID / Telebet Customer Num ID, 同 Current record 有 Duplicate'
		--raiserror (@pErrMessage, 11, 1);
		
		SELECT * FROM #sChgTelb_UpdateCheckList_Dup
		goto spExit;
	end

	----------------------------------------------------------------------------------------------
	--- New Setting	
	IF (@pPreview = 'BPREVIEW') BEGIN
		PRINT @pAgentCodeIn
	END
	ELSE IF (@pPreview = 'Y')
	BEGIN
	--	Select t.wAgentCodeIn, t.wAgentLevel, t.wAgentCode_Old, t.wAgentCode_New, t.wChangeDesc, t.wCustomerTelebetlogCount, t.wTelebetTranCount, t.wTelbCustomerID_No_DuplicateList 
	--	from #sChgTelb_UpdateCheckList t
	--	Where t.wChangeDesc != '' AND t.wAgentCode_Old != t.wAgentCode_New
	--	Order by t.wAgentLevel, wSort1, wSort2, wSort3

		Select wRid, wAgentCodeIn, wOldTelbCustomerID, wOldTelbCustomerNumID, wNewTelbCustomerID, wNewTelbCustomerNumID, wIsCustomerTelebetLogUpdate, wStatus
		from #sCustomerList
		Order by wAgentLevel, wSort1, wSort2, wSort3, wRid
	END
	
	IF (@pPreview = 'Y') BEGIN
		SET @pRtn = 0;
		SET @pErrMessage = '';
	END
	ELSE IF (@pPreview = 'BPREVIEW') BEGIN
		SELECT @pErrMessage = (SELECT STUFF((SELECT N',' + t.wChangeDesc
								FROM #sChgTelb_UpdateCheckList t 
								Where wChangeDesc != ''	AND t.wAgentCode_Old != t.wAgentCode_New	
								Order by wAgentLevel, wSort1, wSort2, wSort3
								FOR XML PATH, TYPE).value(N'.[1]',N'nvarchar(max)'), 1, 1, N''));
		IF (isnull(@pErrMessage,'') ='') BEGIN
			SET @pRtn = 0;
		END
		ELSE BEGIN
			SET @pRtn = -9;
		END
	END
	-- Process
	ELSE IF (@pPreview = 'N') BEGIN	-- update
		BEGIN TRY
			-- Try to make the transaction scope as small as possible to reduce locking	
			IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
			END

			--Update mCustomer
			UPDATE mc
			SET
				mc.wTelbCustomerID = cl.wNewTelbCustomerID,
				mc.wTelbCustomerNumID = cl.wNewTelbCustomerNumID
			FROM dbo.mCustomer AS mc
			INNER JOIN #sCustomerList cl ON cl.wRid = mc.RowID
			WHERE mc.wTelbCustomerID <> cl.wNewTelbCustomerID Or 
					mc.wTelbCustomerNumID <> cl.wNewTelbCustomerNumID

			--Update mCustomerTelebetLog
			UPDATE mctl
			SET
				mctl.wCustomerID = cl.wNewTelbCustomerID
			FROM dbo.mCustomerTelebetLog AS mctl
			INNER JOIN #sCustomerList cl ON cl.wRid = mctl.wCustomerRid
			Where mctl.wCustomerID <> cl.wNewTelbCustomerID
			/*
			--Return Updated Record
			select 'mCustomer', wTelbCustomerID, wTelbCustomerNumID, * 
			from mCustomer c WITH (NOLOCK)
			inner join #sChgTelb_mAgentLevel av on c.wAgentCodeIn=av.wAgentCodeIn
			where c.wIsTelbet = 'Y'
			order by av.wAgentLevel, av.wSort1, av.wSort2, av.wSort3, c.wTelbCustomerID
			---
			select 'mcustomertelebetlog', wCustomerID, * 
			from mcustomertelebetlog cg WITH (NOLOCK)
			inner join #sChgTelb_mAgentLevel av on cg.wAgentCodeIn=av.wAgentCodeIn
			order by av.wAgentLevel, av.wSort1, av.wSort2, av.wSort3, cg.wCustomerID
			*/


			--2019-04-25 Support tools log 經手人
			----call sp util.SupportToolsLog
			DECLARE	@pErrCode	INT = 0 ,@pErrMsg	NVARCHAR(200) ;
			DECLARE @sDataXmlNew xml,@sDataXmlOrg xml;
			DECLARE @sCompNo int,@sCageCodeIn varchar(14),@sAgentCode_Display nvarchar(20),@sNewAgentCode nvarchar(20),@sOrgAgentCode nvarchar(20);
			SELECT @sAgentCode_Display = wAgentCode_Display,@sCompNo = wCompNo,@sCageCodeIn = wCageCodeIn FROM mAgent where wAgentCodeIn = @sAgentCodeIn;
			SELECT top 1 @sNewAgentCode = substring(c.wNewTelbCustomerID, 0, CHARINDEX('-', c.wNewTelbCustomerID)),
					@sOrgAgentCode = substring(c.wOldTelbCustomerID, 0, CHARINDEX('-', c.wOldTelbCustomerID)) from #sCustomerList c
			SELECT @sDataXmlNew = (SELECT @sAgentCodeIn as wAgentCodeIn,@sAgentCode_Display AS wAgentCode_Display,@sNewAgentCode AS wNewAgentCode,@sCompNo AS wCompNo,@sCageCodeIn AS wCageCodeIn FOR XML RAW('Record'), ROOT('DataSet'));
			SELECT @sDataXmlOrg = (SELECT @sOrgAgentCode AS wOrgAgentCode FOR XML RAW('Record'), ROOT('DataSet'))
			DECLARE @sCustomerNewXML  xml, @sCustomerOrgXML  xml;
			SELECT @sCustomerNewXML = (SELECT wRid AS RowID, wNewTelbCustomerID FROM #sCustomerList FOR XML RAW('Record'), ROOT('DataSet'))
			SELECT @sCustomerOrgXML = (SELECT wRid AS RowID,wOldTelbCustomerID AS wOrgTelbCustomerID FROM #sCustomerList FOR XML RAW('Record'), ROOT('DataSet'))
			EXEC [spa].[WriteSupportToolsLog] 'CHANGE_TELBCUSTOMER_LINE','mCustomer',@pUpdBy,@sDataXmlNew,@sDataXmlOrg,@sCustomerNewXML,@sCustomerOrgXML,@pErrCode OUTPUT,@pErrMsg OUTPUT
			SELECT @sDataXmlNew,@sDataXmlOrg,@sCustomerNewXML,@sCustomerOrgXML

			Select wRid, wAgentCodeIn, wOldTelbCustomerID, wOldTelbCustomerNumID, wNewTelbCustomerID, wNewTelbCustomerNumID, wIsCustomerTelebetLogUpdate, wStatus
			from #sCustomerList
			Order by wAgentLevel, wSort1, wSort2, wSort3, wRid

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				COMMIT
			END

			SET @pRtn = 0;
			SET @pErrMessage = '';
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

			IF ISNULL(@pRtn, 0) = 0 BEGIN
				SET @pRtn = 999;
			END
			SET @pRtn = CONCAT(@pRtn, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

			IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END
		END CATCH
	END

spExit:
	IF OBJECT_ID('tempdb..#sCustomerList') IS NOT NULL
		DROP TABLE #sCustomerList
	IF OBJECT_ID('tempdb..#sChgTelb_mAgentLevel') IS NOT NULL
		DROP TABLE #sChgTelb_mAgentLevel
	IF OBJECT_ID('tempdb..#sChgTelb_UpdateCheckList') IS NOT NULL
		DROP TABLE #sChgTelb_UpdateCheckList
	IF OBJECT_ID('tempdb..#sChgTelb_UpdateCheckList_Dup') IS NOT NULL
		DROP TABLE #sChgTelb_UpdateCheckList_Dup

	--Select @pRtn, @pErrMessage
END


GO
