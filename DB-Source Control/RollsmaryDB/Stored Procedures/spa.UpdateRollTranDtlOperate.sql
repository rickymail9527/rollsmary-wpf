SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		Jay
-- CREATE date: 2014-02-12 09:40
-- Description:	修改轉碼卡與營運卡的綁定
-- =============================================
CREATE PROCEDURE [spa].[UpdateRollTranDtlOperate]
	/*
	  版面:轉碼-->帳房轉碼-->左邊List的修改,轉碼-->轉碼管理-->左邊List的修改
	  Remark:為RollsMary的sp:UpdateRollTranDtlOperate獲取有關RollsMary_Operate的數據
	*/ 
	@pMainCompNo			INT,
	@pCompNo				INT,
	@pRollTranTranNo		varchar(14),
    @pCardCode				VARCHAR(5),
	@pOperateRefNo			VARCHAR(MAX),
	@pForeignRefNo			VARCHAR(MAX),
	@pBPlayRefNo			VARCHAR(MAX),
	@pTableCheckOutAmt		NUMERIC(18,4) = 0,
	@pTips					NUMERIC(18,4) = 0,
	@pWinLoss				NUMERIC(18,4) = 0,
	@pUpdBy					BIGINT,
	@pSkipChecking			VARCHAR(1) = 'N',
	@pXML					XML,--這個是從RollsMary_Operate中獲取到的數據
    @pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
    SET @pRtnCode = 0;
	SET @pErrMessage = '';

	DECLARE @pAgentCodeIn varchar(14), @sBPlayRefNo_ForChk varchar(200), @pRollTranDtlRID BIGINT

	SELECT @pAgentCodeIn = wAgentCodeIn, @sBPlayRefNo_ForChk = wRefNoBPlay	FROM eRollTran	WHERE RowID = @pRollTranTranNo



	SELECT TOP 1 @pRollTranDtlRID = ROWID FROM dbo.eRollTranDtl WHERE wTranNo = @pRollTranTranNo ORDER BY wSeqNo desc

	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();


	DECLARE @OperateTranDtl TABLE
	(
		wRowNum BIGINT,
		RowID   BIGINT,
		wRefNo  VARCHAR(20)
	)

	IF ISNULL(@sOpNewDbFlow,'') = 'Y'
	BEGIN
		DECLARE @sDocHandle	INT

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
		INSERT INTO @OperateTranDtl(wRowNum,RowID,wRefNo)
		SELECT
			wRowNum, RowID, wRefNo
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wRowNum BIGINT,
			RowID  BIGINT,
			wRefNo  VARCHAR(20)
		)
	END
	ELSE
	BEGIN
		INSERT INTO @OperateTranDtl
		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY refno.item), wRowID = vwOtd.RowID, wRefNo = refno.item
		FROM
        	dbo.fnSplit(@pOperateRefNo, ',') refno
        LEFT JOIN
		(
			SELECT ot.wRefNo, otd.RowID, otd.wStatusOperate, otd.wStatusPlace
			FROM eOperateTran ot
			INNER JOIN eOperateTranDtl otd on ot.RowID = otd.wOperateTranRID
		) AS vwOtd ON vwOtd.wRefNo = refno.item AND (vwOtd.wStatusOperate <= 5 OR (vwOtd.wStatusOperate = '6' AND vwOtd.wStatusPlace = '1'))
	END

	-- Operate Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@pOperateRefNo, '') != '' OR @pSkipChecking = 'Y' BEGIN
    	DECLARE @sCntInvalidOperateRefNo INT = 0
        SELECT
        	@sCntInvalidOperateRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pOperateRefNo, ',') refno
        LEFT JOIN
        	@OperateTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidOperateRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
			--raiserror (@pErrMessage, 11, 1)
		END
	END

	-- Foreign Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@pForeignRefNo, '') != '' BEGIN
    	DECLARE @sCntInvalidForeignRefNo INT = 0
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pForeignRefNo, ',') refno
        LEFT JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END
	
		SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pForeignRefNo, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item 
        WHERE
			
			otd.wAgentCodeIn != @pAgentCodeIn

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 該海外單不屬於此戶口'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END
		
		DECLARE @sSiteLocation VARCHAR(50)
		SELECT @sSiteLocation = UPPER(wLocation) FROM mCompany WHERE wCompNo = @pCompNo 
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pForeignRefNo, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
        	
			otd.wLocation !=@sSiteLocation

			Print @sCntInvalidForeignRefNo
		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 該海外單不屬於此地區'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END
	END

	-- BPlay Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@pBPlayRefNo, '') != '' BEGIN
    	DECLARE @sCntInvalidBPlayRefNo INT = 0
        SELECT
        	@sCntInvalidBPlayRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pBPlayRefNo, ',') refno
        LEFT JOIN
        	vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay <= 5 OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidBPlayRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END

		--DECLARE @pAgentCodeIn varchar(18)
		--SELECT @pAgentCodeIn = wAgentCodeIn FROM eRollTran WHERE RowID= @pRollTranTranNo
		
		SELECT
        	@sCntInvalidBPlayRefNo = COUNT(*)
        FROM
        	dbo.fnSplit(@pBPlayRefNo, ',') refno
        INNER JOIN
        	vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item 
        WHERE			
			otd.wAgentCodeIn != @pAgentCodeIn

		IF @sCntInvalidBPlayRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid BPlay Ref#. 該B數單不屬於此戶口'
			select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
			RETURN;
		END
		
	END

	-- Start BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------
	IF ((SELECT mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo) <> 'mac01') AND @pBPlayRefNo <> '' AND @pOperateRefNo <> ''
			AND @pAgentCodeIn NOT IN (SELECT mac.wValue FROM dbo.mAgentCategory mac WHERE mac.wType = 'SPECIAL_OPERATE_BPLAY_ACC')
	BEGIN
		SET @pRtnCode = 5
		SET @pErrMessage = N'海外廳不能同時進行B數及營運。'
		RAISERROR (@pErrMessage, 11, 1)
		RETURN;
	END 

	-- END BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------

	BEGIN TRAN	

			--Update eRollTran
			UPDATE ert SET 
			ert.wTableCheckOutAmt = @pTableCheckOutAmt,
			ert.wTips = @pTips,
			ert.wWinLoss = @pWinLoss
			FROM dbo.eRollTran ert
			WHERE RowID = @pRollTranTranNo
			AND (ert.wTableCheckOutAmt != @pTableCheckOutAmt
			OR ert.wTips != @pTips
			OR ert.wWinLoss != @pWinLoss)
			
			--------------------------------------------------------------------------------------------------


			--Update Operate
			-- Check Any Changes
			DECLARE @sOriginalOperateRefNo		AS	VARCHAR(MAX) = ''
			Select @sOriginalOperateRefNo = Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1)
			From(Select distinct ST2.wTranNo, 
				   (Select ST1.wOperateTranRefNo + ',' AS [text()]
					From (SELECT DISTINCT wTranNo, wOperateTranRefNo FROM dbo.eRollTranDtlOperate) ST1
					Where ST1.wTranNo = ST2.wTranNo
					ORDER BY ST1.wTranNo
				For XML PATH ('')) [wOperateRefNo]
			From 
				dbo.eRollTranDtlOperate ST2) Main where wTranNo = @pRollTranTranNo
	
			IF @sOriginalOperateRefNo != @pOperateRefNo and ISNULL(@pOperateRefNo,'')!='' BEGIN
				-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
				SELECT
					@sCntInvalidOperateRefNo = COUNT(*)
				FROM
					dbo.fnSplit(@pOperateRefNo, ',') refno
				INNER JOIN
					@OperateTranDtl AS otd ON otd.wRefNo = refno.item --AND (otd.wStatusOperate <= 5 OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
					eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wOperateTranDtlRID = otd.RowID
			
				IF @sCntInvalidOperateRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
					select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
					ROLLBACK TRAN; --回滾
					RETURN;
					--raiserror (@pErrMessage, 11, 1)
				END

		
					DELETE eRollTranDtlOperate WHERE wTranNo = @pRollTranTranNo
	
					INSERT INTO 
						dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, @pRollTranDtlRID , otd.wRefNo, otd.RowID, @pUpdBy, dbo.fnUTC8Now()
					FROM 
						@OperateTranDtl otd

					--Update eRollTran
					UPDATE eRollTran
					SET wRefNoOperate = @pOperateRefNo
					WHERE wTranNo = @pRollTranTranNo
		
			END

			--Delete Operate
			IF (ISNULL(@pOperateRefNo,'')='') BEGIN 
					print '1'
					DELETE eRollTranDtlOperate WHERE wTranNo = @pRollTranTranNo

					UPDATE eRollTran
					SET wRefNoOperate = ''
					WHERE wTranNo = @pRollTranTranNo
			END 


			--Udate Foreign
			-- Check Any Changes
			DECLARE @sOriginalForeignRefNo		AS	VARCHAR(MAX) = ''
			Select @sOriginalForeignRefNo = Left(Main.[wForeignRefNo],Len(Main.[wForeignRefNo])-1)
			From(Select distinct ST2.wTranNo, 
				   (Select ST1.wForeignTranRefNo + ',' AS [text()]
					From (SELECT DISTINCT wTranNo, wForeignTranRefNo FROM dbo.eRollTranDtlForeign) ST1
					Where ST1.wTranNo = ST2.wTranNo
					ORDER BY ST1.wTranNo
				For XML PATH ('')) [wForeignRefNo]
			From 
				dbo.eRollTranDtlForeign ST2) Main where wTranNo = @pRollTranTranNo
	
			IF @sOriginalForeignRefNo != @pForeignRefNo and ISNULL(@pForeignRefNo,'')!='' BEGIN
				-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
				SELECT
					@sCntInvalidForeignRefNo = COUNT(*)
				FROM
					dbo.fnSplit(@pForeignRefNo, ',') refno
				INNER JOIN
					vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
					eRollTranDtlForeign AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wForeignTranDtlRID = otd.RowID
			
				IF @sCntInvalidForeignRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Foreign Ref#. 海外編號已綁定過, 不允許重覆綁定'
					select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
					ROLLBACK TRAN; --回滾
					RETURN;
					--raiserror (@pErrMessage, 11, 1)
				END

					DELETE eRollTranDtlForeign WHERE wTranNo = @pRollTranTranNo
	
					INSERT INTO 
						dbo.eRollTranDtlForeign(wTranNo, wReferRID, wForeignTranRefNo,wForeignTourNo, wForeignTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, @pRollTranDtlRID , ot.wRefNo,wForeignTourNo, otd.RowID, @pUpdBy, dbo.fnUTC8Now()
					FROM 
						eForeignTran ot
					INNER JOIN
						(SELECT DISTINCT item FROM dbo.fnSplit(@pForeignRefNo, ',')) AS refNo ON ot.wRefNo = refNo.item
					INNER JOIN
						eForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
					WHERE
						otd.wStatusForeign <= 5 OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')

					--Update eRollTran
					UPDATE eRollTran
					SET wRefNoForeign = @pForeignRefNo
					WHERE wTranNo = @pRollTranTranNo

			END
			--Delete Foreign
			IF (ISNULL(@pForeignRefNo,'')='') BEGIN 
					DELETE eRollTranDtlForeign WHERE wTranNo = @pRollTranTranNo

					UPDATE eRollTran
					SET wRefNoForeign = ''
					WHERE wTranNo = @pRollTranTranNo
			END 

			--Update Operate
			-- Check Any Changes
			DECLARE @sOriginalBPlayRefNo		AS	VARCHAR(MAX) = ''
			Select @sOriginalBPlayRefNo = Left(Main.[wBPlayRefNo],Len(Main.[wBPlayRefNo])-1)
			From(Select distinct ST2.wTranNo, 
				   (Select ST1.wBPlayTranRefNo + ',' AS [text()]
					From (SELECT DISTINCT wTranNo, wBPlayTranRefNo FROM dbo.eRollTranDtlBPlay) ST1
					Where ST1.wTranNo = ST2.wTranNo
					ORDER BY ST1.wTranNo
				For XML PATH ('')) [wBPlayRefNo]
			From 
				dbo.eRollTranDtlBPlay ST2) Main where wTranNo = @pRollTranTranNo
	
			DECLARE @ReCalRollTranBal Char(1) = 'N'

			IF @sOriginalBPlayRefNo != @pBPlayRefNo and ISNULL(@pBPlayRefNo,'')!='' BEGIN
				-- CHECK BPlay: 同一場次不能綁多於一張Rolling卡
				SELECT
					@sCntInvalidBPlayRefNo = COUNT(*)
				FROM
					dbo.fnSplit(@pBPlayRefNo, ',') refno
				INNER JOIN
					vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay <= 5 OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
					eRollTranDtlBPlay AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wBPlayTranDtlRID = otd.RowID
			
				IF @sCntInvalidBPlayRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid BPlay Ref#. B數編號已綁定過, 不允許重覆綁定'
					select @pRtnCode AS wReturnCode, @pErrMessage AS wErrMessage
					ROLLBACK TRAN; --回滾
					RETURN;
					--raiserror (@pErrMessage, 11, 1)
				END
						
					DELETE eRollTranDtlBPlay WHERE wTranNo = @pRollTranTranNo
	
					INSERT INTO 
						dbo.eRollTranDtlBPlay (wTranNo, wReferRID, wBPlayTranRefNo, wBPlayTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, @pRollTranDtlRID, ot.wRefNo, otd.RowID, @pUpdBy, dbo.fnUTC8Now()
					FROM 
						eBPlayTran ot
					INNER JOIN
						(SELECT DISTINCT item FROM dbo.fnSplit(@pBPlayRefNo, ',')) AS refNo ON ot.wRefNo = refNo.item
					INNER JOIN
						eBPlayTranDtl otd ON ot.RowID = otd.wBPlayTranRID
					WHERE
						otd.wStatusBPlay <= 5 OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')

					DECLARE @pShowType Varchar(3)
				
					--B = B數
					--BX = 偷食
					SET @pShowType =  
					CASE WHEN (
					SELECT isnull(SUM(wRatio+wShareRatio),0) 
					FROM eBPlayTranAgent bta 
					INNER JOIN eBPLayTran bt 
					ON bt.RowID = bta.wBPlayTranRID
					WHERE bt.wRefNo IN (SELECT item FROM dbo.fnSplit(@pBPlayRefNo, ','))
					AND bta.wAgentCodeIn = @pAgentCodeIn) > 0 
					THEN 'B' ELSE 'BX' END
					

					--Update eRollTran
					UPDATE r
					SET wRefNoBPlay = @pBPlayRefNo,
					wShowType = CASE WHEN r.wShowType = 'BG' THEN r.wShowType ELSE @pShowType END
					FROM eRollTran r
					WHERE wTranNo = @pRollTranTranNo	
				
				SET @ReCalRollTranBal = 'Y'	
			END

			--Delete BPlay
			IF (ISNULL(@pBPlayRefNo,'')='') BEGIN 
					print '1'
					DELETE eRollTranDtlBPlay WHERE wTranNo = @pRollTranTranNo

					UPDATE r
					SET wRefNoBPlay = '',
					wShowType = CASE WHEN r.wShowType IN ('BG', 'E', 'BE') THEN r.wShowType ELSE '' END
					FROM eRollTran r
					WHERE wTranNo = @pRollTranTranNo

					SET @ReCalRollTranBal = 'Y'	
			END 

			-- UPDATE CardCode ------------------------------------------------------------------
			/* No need check now
            IF EXISTS(SELECT 1 FROM eRollTran WHERE wTranNo = @pRollTranTranNo AND (
                	(wRefNoBPlay != '' AND @pCardCode NOT LIKE '%X%') OR
                    (wRefNoBPlay = '' AND @pCardCode LIKE '%X%') OR
                    (wCurrCode = 'CNY' AND @pCardCode NOT LIKE '%R%') OR
                    (wCurrCode != 'CNY' AND @pCardCode LIKE '%R%')
	            )) BEGIN
				SET @pRtnCode = 6
				SET @pErrMessage = N'卡號不正確, 如人民幣轉碼, 卡號必需有 R, 如B數轉碼, 必需有 X'
                ROLLBACK;
				RETURN;
            END 
            ELSE BEGIN
	            UPDATE eRollTran SET wCardCode = @pCardCode WHERE wTranNo = @pRollTranTranNo
            END			
			*/

			--Recal eRollTranDtl Bal
			IF (@ReCalRollTranBal = 'Y') BEGIN

				DECLARE @pFRollDateTime	AS DATETIME,
				@pRtdCompNo		AS INT

				SELECT 
					@pFRollDateTime = wRollDateTime
				FROM
					eRollTranDtl
				WHERE 
					wTranNo = @pRollTranTranNo
				AND
					wSeqNo = '1'

				EXEC [util].[spzRecalRollTranDailyAndMonthlyBal] @pFRollDateTime, @pCompNo, @pAgentCodeIn , 1

			END


		-- 轉碼 是否 B數 有變動時
		DECLARE 
			@dSyncUrl nvarchar(3000), 
			@RowID bigint, 
			@AgentCodeIn varchar(14), 
			@AgentLineGrp nvarchar(10),
			@vXML XML,
			@pActionType char(1);

		if @sBPlayRefNo_ForChk = '' or @pBPlayRefNo != '' begin
			set @pActionType = 'D';
		end
		else if @sBPlayRefNo_ForChk != '' or @pBPlayRefNo = '' begin
			set @pActionType = 'I';
		end
			

		if isnull(@pActionType, '') != '' begin
        	SELECT TOP 1 @AgentCodeIn = wAgentCodeIn FROM eRollTran rt WHERE wTranNo = @pRollTranTranNo
			SELECT TOP 1 @AgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @AgentCodeIn;        
			SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @AgentLineGrp;
            
            -- Sync eRollTran
			IF @dSyncUrl IS NOT NULL
				BEGIN
				SELECT @vXML=
					(SELECT @pMainCompNo		AS pCompMainNo,
							'eRollTran'			AS pTableName,
							@pRollTranTranNo	AS pRowId,
							'U'					AS pActionType,
							@AgentLineGrp		AS pAgentLineGrp,
							'DEFAULT'			AS pSyncType,
							0					AS pIsPostNow
					FOR XML RAW('Record'), ROOT('DataSet'))
				EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
			END
            
            -- Sync eRollTranDtl
			declare cuSynToVLine cursor for 
				select RowID from eRollTranDtl WHERE wTranNo = @pRollTranTranNo
			open cuSynToVLine
			fetch next from cuSynToVLine into @RowID
			while @@FETCH_STATUS = 0 begin

				set @AgentLineGrp = ISNULL(@AgentLineGrp, '')

					IF @dSyncUrl IS NOT NULL
						BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'eRollTranDtl'			AS pTableName,
									@RowID				AS pRowId,
									@pActionType		AS pActionType,
									@AgentLineGrp		AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))
						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
					END

			fetch next from cuSynToVLine into @RowID
			end
			close cuSynToVLine
			deallocate cuSynToVLine

			IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
		end

		COMMIT TRAN

END
GO
