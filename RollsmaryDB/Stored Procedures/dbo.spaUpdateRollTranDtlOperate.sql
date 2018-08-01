SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



-- =============================================
-- Author:		Jay
-- Create date: 2014-02-12 09:40
-- Description:	修改轉碼卡與營運卡的綁定
-- =============================================
CREATE PROCEDURE [dbo].[spaUpdateRollTranDtlOperate] 
	/*
		select wRefNoOperate, wRefNoForeign, wRefNoBPlay, * from eRollTran where rowid In (3700020011)
		select * from eRollTranDtlBPlay where wTranNo='3700020011'
		select * from musr where wusrid='admin10'
		----
		Declare @pRtnCode INT = 0
		Declare @pErrMessage NVARCHAR(MAX) = ''
		EXEC spaUpdateRollTranDtlOperate	37, 37, 'xxxxxxx', '', '', 'BTA07093', 1000000124, 'N', @pRtnCode output, @pErrMessage output
		Select @pRtnCode, @pErrMessage
	*/
	@pMainCompNo			INT,
	@pCompNo				INT,
	@pRollTranTranNo		VARCHAR(14),
	@pOperateRefNo			VARCHAR(MAX),
	@pForeignRefNo			VARCHAR(MAX),
	@pBPlayRefNo			VARCHAR(MAX),
	@pUpdBy					BIGINT,
	@pSkipChecking			VARCHAR(1) = 'N',
    @pRtnCode 				INT = -1 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT
AS
BEGIN
	/* 	
		BPlayTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		BPlayTranDtl wBPlayStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	, 11 已結算	 
	*/	
	SET NOCOUNT ON;
    SET @pRtnCode = 0;
	SET @pErrMessage = '';

	DECLARE @pAgentCodeIn varchar(14)
	Declare @sProc nvarchar(50) = 'spaUpdateRollTranDtlOperate'
	SELECT @pAgentCodeIn = wAgentCodeIn FROM eRollTran WHERE RowID= @pRollTranTranNo
	DECLARE @pRollTranDtlRid bigint
	
	BEGIN TRY
		IF ISNULL(@pOperateRefNo, '') != '' OR @pSkipChecking = 'Y' BEGIN
    		DECLARE @sCntInvalidOperateRefNo INT = 0
			SELECT
        		@sCntInvalidOperateRefNo = COUNT(*)
			FROM
        		dbo.fnSplit(@pOperateRefNo, ',') refno
			LEFT JOIN
        		vwOperateTranDtl AS otd ON otd.wRefNo = refno.item 
						AND (otd.wStatusOperate <= 5 
								OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')
								-- 要補番綁已離場單, 如果係得一場, 結算左都 show 出來 (tempory 開番lee 果 condition at 20150809 marco)
								OR (otd.wLastSeqNo=1 AND otd.wStatusOperate='10') 
							)
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidOperateRefNo > 0 BEGIN
				set @pRtnCode = 5
				set @pErrMessage = N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
				--RETURN;
				raiserror (@pErrMessage, 11, 1)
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
        		vwForeignTranDtl AS otd ON otd.wRefNo = refno.item 
						AND (otd.wStatusForeign <= 5 
								OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
								-- 要補番綁已離場單, 如果係得一場, 結算左都 show 出來 (tempory 開番lee 果 condition at 20150809 marco)
								OR (otd.wLastSeqNo=1 AND otd.wStatusForeign='10') 
							)
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidForeignRefNo > 0 BEGIN
				set @pRtnCode = 5
				set @pErrMessage = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
				--RETURN;
				raiserror (@pErrMessage, 11, 1)				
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
				raiserror (@pErrMessage, 11, 1)		
				--RETURN;
			END
		
			DECLARE @sSiteLocation NVARCHAR(15)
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
				raiserror (@pErrMessage, 11, 1)		
				--RETURN;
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
        		vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item 
						AND (otd.wStatusBPlay <= 5 
								OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')
								-- 要補番綁已離場單, 如果係得一場, 結算左都 show 出來 (tempory 開番lee 果 condition at 20150809 marco)
								OR (otd.wLastSeqNo=1 AND otd.wStatusBPlay='10') 
							)
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidBPlayRefNo > 0 BEGIN
				set @pRtnCode = 5
				set @pErrMessage = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
				raiserror (@pErrMessage, 11, 1)		
				--RETURN;
			END

			--DECLARE @pAgentCodeIn varchar(14)
			--SELECT @pAgentCodeIn = wAgentCodeIn FROM eRollTran WHERE RowID= @pRollTranTranNo
		
			SELECT
        		@sCntInvalidBPlayRefNo = COUNT(*)
			FROM
        		dbo.fnSplit(@pBPlayRefNo, ',') refno
			INNER JOIN
        		vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item 
			WHERE			
				otd.wAgentCodeIn != (SELECT wAgentCodeIn FROM eRollTran WHERE RowID= @pRollTranTranNo)

			IF @sCntInvalidBPlayRefNo > 0 BEGIN
				set @pRtnCode = 5
				set @pErrMessage = N'Invalid BPlay Ref#. 該B數單不屬於此戶口'
				raiserror (@pErrMessage, 11, 1)		
				--RETURN;
			END
		
		END
	
		-- Start Process ----------------------------------------------------------------------------------------
		BEGIN TRAN	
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
					vwOperateTranDtl AS otd ON otd.wRefNo = refno.item 
							AND (otd.wStatusOperate <= 5 
									OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')
									-- 要補番綁已離場單, 如果係得一場, 結算左都 show 出來 (tempory 開番lee 果 condition at 20150809 marco)
									OR (otd.wLastSeqNo=1 AND otd.wStatusOperate='10')
							)
				INNER JOIN
					eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wOperateTranDtlRID = otd.RowID
			
				IF @sCntInvalidOperateRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
					--RETURN;
					raiserror (@pErrMessage, 11, 1)
				END

		
					DELETE eRollTranDtlOperate WHERE wTranNo = @pRollTranTranNo
	
					INSERT INTO 
						dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, -1, ot.wRefNo, otd.RowID, @pUpdBy, GETDATE()
					FROM 
						eOperateTran ot
					INNER JOIN
						(SELECT DISTINCT item FROM dbo.fnSplit(@pOperateRefNo, ',')) AS refNo ON ot.wRefNo = refNo.item
					INNER JOIN
						eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
					WHERE
						otd.wStatusOperate <= 5 
						OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')
						-- 要補番綁已離場單, 如果係得一場, 結算左都 show 出來 (tempory 開番lee 果 condition at 20150809 marco)
						OR (ot.wLastSeqNo=1 AND otd.wStatusOperate='10')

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
					vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND 
						(otd.wStatusForeign <= 5 
							OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
							OR (otd.wLastSeqNo=1 AND otd.wStatusForeign='10')
						)
				INNER JOIN
					eRollTranDtlForeign AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wForeignTranDtlRID = otd.RowID
			
				IF @sCntInvalidForeignRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Foreign Ref#. 海外編號已綁定過, 不允許重覆綁定'
					--RETURN;
					raiserror (@pErrMessage, 11, 1)
				END

					DELETE eRollTranDtlForeign WHERE wTranNo = @pRollTranTranNo
	
					INSERT INTO 
						dbo.eRollTranDtlForeign(wTranNo, wReferRID, wForeignTranRefNo,wForeignTourNo, wForeignTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, -1, ot.wRefNo,wForeignTourNo, otd.RowID, @pUpdBy, GETDATE()
					FROM 
						eForeignTran ot
					INNER JOIN
						(SELECT DISTINCT item FROM dbo.fnSplit(@pForeignRefNo, ',')) AS refNo ON ot.wRefNo = refNo.item
					INNER JOIN
						eForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
					WHERE
						otd.wStatusForeign <= 5 
							OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
							OR (ot.wLastSeqNo=1 AND otd.wStatusForeign='10')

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
					vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item 
												AND (otd.wStatusBPlay <= 5 
														OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')
														OR (otd.wLastSeqNo=1 AND otd.wStatusBPlay='10')
													)
				INNER JOIN
					eRollTranDtlBPlay AS rtdo ON rtdo.wTranNo != @pRollTranTranNo AND rtdo.wBPlayTranDtlRID = otd.RowID
			
				IF @sCntInvalidBPlayRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid BPlay Ref#. B數編號已綁定過, 不允許重覆綁定'
					--RETURN;
					raiserror (@pErrMessage, 11, 1)
				END
						
					DELETE eRollTranDtlBPlay WHERE wTranNo = @pRollTranTranNo

					set @pRollTranDtlRid = (SELECT Top 1 RowID FROM  dbo.eRollTranDtl ertd WHERE ertd.wTranNo = @pRollTranTranNo AND ertd.wSeqNo = 1)
	
					INSERT INTO 
						dbo.eRollTranDtlBPlay (wTranNo, wReferRID, wBPlayTranRefNo, wBPlayTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
						@pRollTranTranNo, @pRollTranDtlRid, ot.wRefNo, otd.RowID, @pUpdBy, GETDATE()
					FROM 
						eBPlayTran ot
					INNER JOIN
						(SELECT DISTINCT item FROM dbo.fnSplit(@pBPlayRefNo, ',')) AS refNo ON ot.wRefNo = refNo.item
					INNER JOIN
						eBPlayTranDtl otd ON ot.RowID = otd.wBPlayTranRID
					WHERE
						otd.wStatusBPlay <= 5 
							OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')
							OR (ot.wLastSeqNo=1 AND otd.wStatusBPlay='10')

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
					UPDATE eRollTran
					SET wRefNoBPlay = @pBPlayRefNo,
					wShowType = @pShowType
					WHERE wTranNo = @pRollTranTranNo	
				
				SET @ReCalRollTranBal = 'Y'	
			END

			--Delete BPlay
			IF (ISNULL(@pBPlayRefNo,'')='') BEGIN 
					print '1'
					DELETE eRollTranDtlBPlay WHERE wTranNo = @pRollTranTranNo

					UPDATE eRollTran
					SET wRefNoBPlay = '',
					wShowType = ''
					WHERE wTranNo = @pRollTranTranNo

					SET @ReCalRollTranBal = 'Y'	
			END 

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
				and
					wSeqNo = '1'

				exec [util].[spzRecalRollTranDailyAndMonthlyBal] @pFRollDateTime,@pCompNo, @pAgentCodeIn , 1

			END
		COMMIT TRAN
		set @pRtnCode = 0
		RETURN 0
	END TRY
	BEGIN CATCH
		If @@trancount <> 0 rollback tran
			
		set @pRtnCode = -1
		set @pErrMessage = ERROR_MESSAGE();
	
		--- Write Error Log
		declare @vLogInfo nvarchar(max), @vErrRowNo bigint
		set @vLogInfo = '<pMainCompNo:' + fns.ToString(@pMainCompNo) + '>'  + 
						'<pCompNo:' + fns.ToString(@pCompNo) + '>'  + 
						'<pRollTranTranNo:' + fns.ToString(@pRollTranTranNo) + '>'  + 
						'<pOperateRefNo:' + fns.ToString(Convert(varchar(2000), @pOperateRefNo)) +'>' +
						'<pForeignRefNo:' + fns.ToString(Convert(varchar(2000), @pForeignRefNo)) +'>' +
						'<pBPlayRefNo:' + fns.ToString(Convert(varchar(2000), @pBPlayRefNo)) +'>' +
						'<pSkipChecking:' + fns.ToString(@pSkipChecking) +'>'
		
		exec spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProc, @vLogInfo, @pRtnCode output--, @pErrMessage output
		raiserror (@pErrMessage, 11, 1)
		RETURN -1
	END CATCH
END




GO
