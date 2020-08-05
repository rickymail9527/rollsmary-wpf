SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [util].[spaRemoveDupCustomer]
(
	/*
		Declare @sRtn bigint
		exec [util].[spaRemoveDupCustomer] 'CUST', @sRtn output
		Select @sRtn
		---

		Declare @sRtn bigint
		exec [util].[spaRemoveDupCustomer] 'TRAN', @sRtn output
		Select @sRtn
		----
		select * from test.mCustomerDup Order by wAgentCodeIn, wGroup, wCustCName, wIsNew

		--2020-07-09,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
	*/
	@pMode AS VARCHAR(5),  -- 'CUST' - find duplicate and terminate, 'TRAN' - update all transaction from duplicate terminate customer to currenct Active Customer
    @prtn AS BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----------------------------------------------------------------------------------------
	CREATE Table #sRealCustomer
	(
		wIsNew			varchar(1),
		wCustomerRid	BIGINT,
		wRealCustRid	BIGINT,
		wAgentCodeIn varchar(14),
		wGroup			VARCHAR(10),
		wCustCName		NVARCHAR(40),
		wIDCopy			VARBINARY(MAX),
		wIDCopyDt		DATETIME2(7),
		wPassport		VARBINARY(MAX),
		wPassportDt		DATETIME2(7),
		wPhoto			VARBINARY(MAX),
		wPhotoDt		DATETIME2(7),
		wAppForm		VARBINARY(MAX),
		wAppFormDt		DATETIME2(7),
		wIDNo			VARCHAR(30),
		wLikeRemark		NVARCHAR(200),
		wFeatureRemark	NVARCHAR(200),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME2(7)
	) 
	CREATE CLUSTERED INDEX IDX_Real1 ON #sRealCustomer (wCustomerRid)

	CREATE Table #sDupCustomer
	(
		wIsNew			varchar(1),
		wCustomerRid	BIGINT,
		wRealCustRid	BIGINT,
		wAgentCodeIn varchar(14),
		wGroup			VARCHAR(10),
		wCustCName		NVARCHAR(40),
		wIDCopy			VARBINARY(MAX),
		wIDCopyDt		DATETIME2(7),
		wPassport		VARBINARY(MAX),
		wPassportDt		DATETIME2(7),
		wPhoto			VARBINARY(MAX),
		wPhotoDt		DATETIME2(7),
		wAppForm		VARBINARY(MAX),
		wAppFormDt		DATETIME2(7),
		wIDNo			VARCHAR(30),
		wLikeRemark		NVARCHAR(200),
		wFeatureRemark	NVARCHAR(200),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME2(7)
	)
	CREATE CLUSTERED INDEX IDX_Dup1 ON #sDupCustomer (wCustomerRid)
	----------------------------------------------
	IF (@pMode = '' Or @pMode Not In ('CUST','TRAN')) BEGIN
		RaisError('pMode must input or not match', 10, 1);  
	END
	IF (@pMode = 'CUST') BEGIN
		IF (Select count(*) From test.mCustomerDup Where wIsNew='Y' And wIsUpdated='Y') >0 BEGIN
			RaisError('Customer Record Already Updated', 10, 1);  
		END
	END
	IF (@pMode = 'TRAN') BEGIN
		IF (Select count(*) From test.mCustomerDup)=0 BEGIN
			RaisError('No Record Found', 10, 1);  
		END
		IF (Select count(*) From test.mCustomerDup Where wIsNew='N' And wIsUpdated='Y') >0 BEGIN
			RaisError('Transaction Record Already Updated', 10, 1);  
		END
	END
	----------------------------------------------
	DECLARE @sDupStartDate DATETIME2(7) = '2013-01-01'

	IF (@pMode = 'CUST') BEGIN	
		/***** Not Include TelBet Customer *****/
		-- list of real Customers
		INSERT INTO #sRealCustomer (wIsNew, wCustomerRid, wRealCustRid, wAgentCodeIn, wGroup, wCustCName)
			select 'Y', wCustomerRid = MIN(RowID), wRealCustRid=MIN(RowID), wAgentCodeIn, ISNULL(wGroup,''), ISNULL(wCustCName,'') from mCustomer 
			where wStatus = 'A' And isnull(wIsTelBet,'') IN ('','N') And isnull(wTelbCustomerID,'')=''
			group by wAgentCodeIn, wGroup, wCustCName having count(*)>1
			order by wAgentCodeIn, wGroup, wCustCName
			/* Check wIsTelBet='Y'
				select 'Y', wCustomerRid = MIN(RowID), wRealCustRid=MIN(RowID), wAgentCodeIn, ISNULL(wGroup,''), ISNULL(wCustCName,''), isnull(wTelbCustomerID,'') from mCustomer 
					where wStatus = 'A' And isnull(wIsTelBet,'')='Y' And isnull(wTelbCustomerID,'')!=''
					group by wAgentCodeIn, wGroup, wCustCName, isnull(wTelbCustomerID,'') having count(*)>1
					order by wAgentCodeIn, wGroup, wCustCName, isnull(wTelbCustomerID,'')
			*/
		--2020-07-09 JIRA#SUNERP-1516  Rollex舊版去掉mCustomerPhoto改爲Rollsmary_Doc.dbo.eDocument
		SELECT DISTINCT wRefRID AS  CustomerID
		INTO #sCustomerList
		FROM  RollsMary_Doc.dbo.eDocument ed
		WHERE ed.wRefTable = 'mCustomer' 
				AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') 
				AND ed.wStatus = 'A'

		;WITH cteDocList AS (
		SELECT ed.RowID, mc.RowID AS CustomerID, ed.wRefRID,ed.wType, ed.wFileData,ed.wUpdDt,ed.wUpdBy,
			RANK() OVER(PARTITION BY mc.RowID , ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
		FROM #sCustomerList AS sal
		INNER JOIN RollsMary.dbo.mCustomer AS mc ON mc.RowID = sal.CustomerID
		INNER JOIN RollsMary_Doc.dbo.eDocument AS ed ON ed.wRefRID = mc.RowID
		WHERE ed.wRefTable = 'mCustomer' 
				AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') AND ed.wSizeType = 'M'
				AND ed.wStatus = 'A'
		)	

	    SELECT RowID,CustomerID, wRefRID, wType, wFileData, wUpdDt,wUpdBy
		INTO #sDocument
		FROM cteDocList d
		WHERE d.DocRank = 1;--取最新的一條出來

		;WITH cteUpd AS ( --取Customer所有類型最新的日期
			SELECT ed.RowID, ed.CustomerID, ed.wUpdDt, ed.wUpdBy, RANK() OVER(PARTITION BY ed.CustomerID  ORDER BY ed.wUpdDt DESC,ed.RowID) AS UpdRank 
				FROM #sDocument ed
			
		),cteLastUpd AS (
			SELECT u.RowID, u.CustomerID, u.wUpdDt, u.wUpdBy
			FROM cteUpd u
			WHERE u.UpdRank = 1 --取Customer所有類型最新的日期
		),
		cteDocList AS (
			SELECT ISNULL(u.RowID, mc.RowID) AS RowID,u.CustomerID, cp.wFileData AS wPhoto, id.wFileData AS wIDCopy, pp.wFileData  AS wPassport, af.wFileData AS wAppForm, 
				cp.wUpdDt AS wPhotoDt, id.wUpdDt AS wIDCopyDt, pp.wUpdDt AS wPassportDt, af.wUpdDt AS wAppFormDt, u.wUpdDt, u.wUpdBy
				FROM #sCustomerList sal
				INNER JOIN dbo.mCustomer AS mc  ON mc.RowID = sal.CustomerID
				LEFT JOIN #sDocument cp ON cp.wType = 'PHOTO' AND cp.CustomerID = sal.CustomerID --上面查詢#sDocument已經保證一個Agent一個wType 只取最新的一條出來
				LEFT JOIN #sDocument id ON id.wType = 'ID' AND  id.CustomerID = sal.CustomerID
				LEFT JOIN #sDocument pp ON pp.wType = 'PASSPORT' AND  pp.CustomerID = sal.CustomerID
				LEFT JOIN #sDocument af ON af.wType = 'APPLICATION' AND  af.CustomerID = sal.CustomerID
				LEFT JOIN cteLastUpd u ON u.CustomerID = sal.CustomerID
		)
		SELECT d.RowID, d.CustomerID AS wRefRid, d.wPhoto, d.wIDCopy, d.wPassport, d.wAppForm,d.wUpdBy, d.wUpdDt,d.wPhotoDt, d.wIDCopyDt,d. wPassportDt, d.wAppFormDt, NULL AS wImportRid
		INTO #sCustomerPhoto
		FROM  cteDocList d;

		-- list of duplicate customers
		INSERT INTO #sDupCustomer
			SELECT 'N', c.RowID, r.wCustomerRid AS wRealCustRid, c.wAgentCodeIn, ISNULL(c.wGroup,''), ISNULL(c.wCustCName, ''),
				cp.wIDCopy, cp.wIDCopyDt, cp.wPassport, cp.wPassportDt, cp.wPhoto, cp.wPhotoDt, cp.wAppForm, cp.wAppFormDt, 
				c.wIDNo, c.wLikeRemark, c.wFeatureRemark, c.wUpdBy, ISNULL(c.wUpdDt, CONVERT(datetime2(7), '1990-1-1'))
				--NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, c.wIDNo, c.wLikeRemark, c.wFeatureRemark, c.wUpdBy, ISNULL(c.wUpdDt, CONVERT(datetime2(7), '1990-1-1'))
			FROM mCustomer c 
			INNER JOIN #sRealCustomer r ON c.wAgentCodeIn = r.wAgentCodeIn AND ISNULL(c.wGroup,'') = ISNULL(r.wGroup, '') AND ISNULL(c.wCustCName,'') = ISNULL(r.wCustCName,'')
			LEFT join #sCustomerPhoto cp on cp.wRefRid=c.RowID
			WHERE c.wStatus = 'A' And isnull(wIsTelBet,'') IN ('','N') And isnull(wTelbCustomerID,'')=''
				--AND c.wUpdDt >= @sDupStartDate

		-- Assign most update Photo to RealCustomer
		UPDATE #sRealCustomer SET wIDCopy = cp.wIDCopy,
								 wIDCopyDt = cp.wIDCopyDt
							FROM 
								(SELECT dr.wAgentCodeIn, dr.wGroup, dr.wCustCName, dr.wIDCopy, dr.wIDCopyDt, 
										ROW_NUMBER() OVER (PARTITION BY dr.wAgentCodeIn, dr.wGroup, dr.wCustCName ORDER BY dr.wIDCopyDt DESC) RN  
									FROM 
									(Select dp.wAgentCodeIn, dp.wGroup, dp.wCustCName, dp.wIDCopy, dp.wIDCopyDt From #sDupCustomer dp) dr
								) cp
								WHERE #sRealCustomer.wAgentCodeIn = cp.wAgentCodeIn And #sRealCustomer.wGroup = cp.wGroup And #sRealCustomer.wCustCName = cp.wCustCName AND RN = 1

		UPDATE #sRealCustomer SET wPhoto = cp.wPhoto,
								wPhotoDt = cp.wPhotoDt
							FROM 
								(SELECT dr.wAgentCodeIn, dr.wGroup, dr.wCustCName, dr.wPhoto, dr.wPhotoDt, 
										ROW_NUMBER() OVER (PARTITION BY dr.wAgentCodeIn, dr.wGroup, dr.wCustCName ORDER BY dr.wPhotoDt DESC) RN  
									FROM 
									(Select dp.wAgentCodeIn, dp.wGroup, dp.wCustCName, dp.wPhoto, dp.wPhotoDt From #sDupCustomer dp) dr
								) cp
								WHERE #sRealCustomer.wAgentCodeIn = cp.wAgentCodeIn And #sRealCustomer.wGroup = cp.wGroup And #sRealCustomer.wCustCName = cp.wCustCName AND RN = 1

		UPDATE #sRealCustomer SET wPassport = cp.wPassport,
								wPassportDt = cp.wPassportDt
							FROM 
								(SELECT dr.wAgentCodeIn, dr.wGroup, dr.wCustCName, dr.wPassport, dr.wPassportDt, 
										ROW_NUMBER() OVER (PARTITION BY dr.wAgentCodeIn, dr.wGroup, dr.wCustCName ORDER BY dr.wPassportDt DESC) RN  
									FROM 
									(Select dp.wAgentCodeIn, dp.wGroup, dp.wCustCName, dp.wPassport, dp.wPassportDt From #sDupCustomer dp) dr
								) cp
								WHERE #sRealCustomer.wAgentCodeIn = cp.wAgentCodeIn And #sRealCustomer.wGroup = cp.wGroup And #sRealCustomer.wCustCName = cp.wCustCName AND RN = 1

		UPDATE #sRealCustomer SET wAppForm = cp.wAppForm,
								wAppFormDt = cp.wAppFormDt
							FROM 
								(SELECT dr.wAgentCodeIn, dr.wGroup, dr.wCustCName, dr.wAppForm, dr.wAppFormDt, 
										ROW_NUMBER() OVER (PARTITION BY dr.wAgentCodeIn, dr.wGroup, dr.wCustCName ORDER BY dr.wAppFormDt DESC) RN  
									FROM 
									(Select dp.wAgentCodeIn, dp.wGroup, dp.wCustCName, dp.wAppForm, dp.wAppFormDt From #sDupCustomer dp) dr
								) cp
								WHERE #sRealCustomer.wAgentCodeIn = cp.wAgentCodeIn And #sRealCustomer.wGroup = cp.wGroup And #sRealCustomer.wCustCName = cp.wCustCName AND RN = 1

		--update wIDNo, wFeatureRemark, wLikeRemark
		;With cteRem AS
		(
			SELECT * FROM
				(SELECT wRealCustRid, wFeatureRemark, wIDNo, wLikeRemark, wUpdDt, wUpdBy, ROW_NUMBER() OVER (PARTITION BY wRealCustRid ORDER BY wUpdDt DESC) RN FROM #sDupCustomer) dup 
			WHERE RN = 1
		)
		UPDATE c
			SET wIDNo = CASE WHEN r.wUpdDt > ISNULL(c.wUpdDt, CONVERT(datetime2(7), '1990-1-1')) AND ISNULL(r.wIDNo, '') <> '' THEN r.wIDNo ELSE c.wIDNo END,
				wFeatureRemark = CASE WHEN r.wUpdDt > ISNULL(c.wUpdDt, CONVERT(datetime2(7), '1990-1-1')) AND ISNULL(r.wFeatureRemark, '') <> '' THEN r.wFeatureRemark ELSE c.wFeatureRemark END,
				wLikeRemark = CASE WHEN r.wUpdDt > ISNULL(c.wUpdDt, CONVERT(datetime2(7), '1990-1-1')) AND ISNULL(r.wLikeRemark, '') <> '' THEN r.wLikeRemark ELSE c.wLikeRemark END,
				wUpdDt = r.wUpdDt,
				wUpdBy = r.wUpdBy
		--SELECT GETDATE() AS DateTimeNow, 'Remark',*
		FROM #sRealCustomer AS c
		INNER JOIN cteRem AS r 
				ON c.wCustomerRid = r.wRealCustRid

		----------------------
		BEGIN TRY
			BEGIN TRAN
			-- Insert to temp Table and update Customer to terminate base on temp table result
			-- Truncate Table test.mCustomerDup
			Insert into test.mCustomerDup
				Select  wIsNew, wCustomerRid, wRealCustRid, wAgentCodeIn, wGroup, wCustCName, 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wIDCopy ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wIDCopyDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPassport ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPassportDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPhoto ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPhotoDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wAppForm ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wAppFormDt ELSE NULL END),
						--wIDCopy, wIDCopyDt, wPassport, wPassportDt, wPhoto, wPhotoDt, wAppForm, wAppFormDt,
						wIDNo, wLikeRemark, wFeatureRemark, wUpdBy, wUpdDt, 'N'
					 from #sRealCustomer
				Union all
				Select  wIsNew, wCustomerRid, wRealCustRid, wAgentCodeIn, wGroup, wCustCName, 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wIDCopy ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wIDCopyDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPassport ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPassportDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPhoto ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wPhotoDt ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wAppForm ELSE NULL END), 
						(CASE WHEN wIsNew='Y' Or wRealCustRid=wCustomerRid THEN wAppFormDt ELSE NULL END),	
						--wIDCopy, wIDCopyDt, wPassport, wPassportDt, wPhoto, wPhotoDt, wAppForm, wAppFormDt,					
						wIDNo, wLikeRemark, wFeatureRemark, wUpdBy, wUpdDt, 'N'
					 from #sDupCustomer
				order by wAgentCodeIn, wGroup, wCustCName, wIsNew			

			/*==== Update New Value to Active Customer ================== */
			Update p Set wIDCopy = cpr.wIDCopy,
						 wIDCopyDt = cpr.wIDCopyDt,
						 wPhoto = cpr.wPhoto,
						 wPhotoDt = cpr.wPhotoDt,
						 wPassport = cpr.wPassport,
						 wPassportDt = cpr.wPassportDt,
						 wAppForm = cpr.wAppForm,
						 wAppFormDt = cpr.wAppFormDt
					From mCustomer c
					inner join #sCustomerPhoto p on p.wRefRid = c.RowID
					inner join test.mCustomerDup cpr on cpr.wRealCustRid=c.RowID And cpr.wIsNew='Y'								
			----
			Update c Set wIDNo = cpr.wIDNo,
						 wLikeRemark = cpr.wLikeRemark,
						 wFeatureRemark = cpr.wFeatureRemark
					From mCustomer c
					inner join test.mCustomerDup cpr on cpr.wRealCustRid=c.RowID And cpr.wIsNew='Y'

			/*==== Terminate duplicated Customer================== */
			UPDATE mCustomer SET wStatus = 'T' 
				WHERE RowID IN (SELECT wCustomerRid FROM #sDupCustomer Where wCustomerRid!=wRealCustRid And wIsNew='N') and wStatus = 'A'

			/*==== Update Temp Table Status ================== */
			Update cpr Set wIsUpdated='Y'
				From test.mCustomerDup cpr
				Where cpr.wIsNew='Y'			

			COMMIT
			--ROLLBACK
			SET @prtn = 0
		END TRY
		BEGIN CATCH
			RaisError('Error', 11, 1)
			--IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
				ROLLBACK;
			--END
			SET @prtn = -1
		END CATCH

		IF OBJECT_ID('tempdb..#sRealCustomer') IS NOT NULL
			DROP TABLE #sRealCustomer
		IF OBJECT_ID('tempdb..#sDupCustomer') IS NOT NULL
			DROP TABLE #sDupCustomer
		IF OBJECT_ID('tempdb..#sCustomerList') IS NOT NULL
			DROP TABLE #sCustomerList
		IF OBJECT_ID('tempdb..#sCustomerPhoto') IS NOT NULL
			DROP TABLE #sCustomerPhoto
		IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
			DROP TABLE #sDocument
	END
	-----------
	ELSE IF (@pMode = 'TRAN') BEGIN
		BEGIN TRY
			BEGIN TRAN
			 /*==============*/
			 -- update eIOUTran
			;With cte AS (
				SELECT iou.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, iou.wAgentCodeIn, dup.wGroup 
					FROM eIOUTran iou 
					INNER JOIN test.mCustomerDup dup ON iou.wAgentCodeIn = dup.wAgentCodeIn AND iou.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and iou.wAgentCodeIn = '1000010180'				 
			)
			Select 'IOUTran', count(*) From cte
			--SELECT 'IOUTran',GETDATE() AS DateTimeNow, * FROM cte
			--UPDATE cte SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eChipTran
			;With cteChip AS (
				SELECT chip.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, chip.wAgentCodeIn, dup.wGroup 
					FROM eChipTran chip 
					INNER JOIN test.mCustomerDup dup ON chip.wAgentCodeIn = dup.wAgentCodeIn AND chip.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and chip.wAgentCodeIn = '1000010180'				 
			)
			Select 'ChipTran', count(*) From cteChip
			--SELECT 'ChipTran',GETDATE() AS DateTimeNow, * FROM cteChip
			--UPDATE cteChip SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eSpeicalIOUTran
			;With cteSIOU AS (
				SELECT siou.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, siou.wAgentCodeIn, dup.wGroup 
					FROM eSpecialIOUTran siou 
					INNER JOIN test.mCustomerDup dup ON siou.wAgentCodeIn = dup.wAgentCodeIn AND siou.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and siou.wAgentCodeIn = '1000010180'				 
			)
			Select 'SIOUTran', count(*) From cteSIOU
			--SELECT 'SIOUTran',GETDATE() AS DateTimeNow, * FROM cteSIOU
			--UPDATE cteSIOU SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eCapitalTran
			 ;With cteCap AS (
 				SELECT cap.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, cap.wAgentCodeIn, dup.wGroup 
					FROM eCapitalTran cap 
					INNER JOIN test.mCustomerDup dup ON cap.wAgentCodeIn = dup.wAgentCodeIn AND cap.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'CapitalTran', count(*) From cteCap
			--SELECT 'CapitalTran',GETDATE() AS DateTimeNow, * FROM cteCap
			--UPDATE cteCap SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eOperateTran
			 ;With cteOP AS (
 				SELECT op.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, op.wAgentCodeIn, dup.wGroup 
					FROM eOperateTran op 
					INNER JOIN test.mCustomerDup dup ON op.wAgentCodeIn = dup.wAgentCodeIn AND op.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = 'OP'
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'OPTran', count(*) From cteOP
			--SELECT 'OPTran',GETDATE() AS DateTimeNow, * FROM cteOP
			--UPDATE cteOP SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eForeignTran
			 ;With cteFr AS (
 				SELECT fr.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, fr.wAgentCodeIn, dup.wGroup 
					FROM eForeignTran fr 
					INNER JOIN test.mCustomerDup dup ON fr.wAgentCodeIn = dup.wAgentCodeIn AND fr.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'ForeignTran', count(*) From cteFr
			--SELECT 'ForeignTran',GETDATE() AS DateTimeNow, * FROM cteFr
			--UPDATE cteFr SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eBPlayTran
			 ;With cteBP AS (
 				SELECT b.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, b.wAgentCodeIn, dup.wGroup 
					FROM eBPlayTran b 
					INNER JOIN test.mCustomerDup dup ON b.wAgentCodeIn = dup.wAgentCodeIn AND b.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'BPlayTran', count(*) From cteBP
			--SELECT 'BPlayTran',GETDATE() AS DateTimeNow, * FROM cteBP
			--UPDATE cteBP SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eCustWinLossTran
			 ;With cteAllRollTran AS (
				SELECT ert.wAgentCodeIn, ert.wTranNo FROM dbo.eRollTran AS ert
				UNION
				SELECT vrt.wAgentCodeIn, vrt.wTranNo FROM arch.vwRollTran AS vrt
			   ),
			 cteCustWL AS (
 				SELECT si.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, ert.wAgentCodeIn, dup.wGroup 
					FROM eCustWinLossTran si
					INNER JOIN cteAllRollTran ert ON ert.wTranNo=si.wRollTranNo
					INNER JOIN test.mCustomerDup dup ON ert.wAgentCodeIn = dup.wAgentCodeIn AND si.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = ''
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'eCustWinLossTran', count(*) From cteCustWL
			--SELECT 'eCustWinLossTran',GETDATE() AS DateTimeNow, * FROM cteCustWL
			--UPDATE cteCustWL SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eRoveTran
			 ;With cteRove AS (
 				SELECT si.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, si.wAgentCodeIn, dup.wGroup 
					FROM eRoveTran si 
					INNER JOIN test.mCustomerDup dup ON si.wAgentCodeIn = dup.wAgentCodeIn AND si.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = 'ROVE'
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'eRoveTran', count(*) From cteRove
			--SELECT 'eRoveTran',GETDATE() AS DateTimeNow, * FROM cteRove
			--UPDATE cteRove SET wDupCustRid = wRealCustRid

			 /*==============*/
			 --update eSettleTranInstant
			 ;With cteSetInst AS (
 				SELECT si.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, si.wAgentCodeIn, dup.wGroup 
					FROM eSettleTranInstant si 
					INNER JOIN test.mCustomerDup dup ON si.wAgentCodeIn = dup.wAgentCodeIn AND si.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = 'ST'
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'eSettleTranInstant', count(*) From cteSetInst
			--SELECT 'eSettleTranInstant',GETDATE() AS DateTimeNow, * FROM cteSetInst
			--UPDATE cteSetInst SET wDupCustRid = wRealCustRid

			/*==============*/
			 --update eSettleTran
			;With cteSet AS (
 				SELECT si.wCustomerRid AS wDupCustRid, dup.wRealCustRid AS wRealCustRid, si.wAgentCodeIn, dup.wGroup 
					FROM eSettleTran si 
					INNER JOIN test.mCustomerDup dup ON si.wAgentCodeIn = dup.wAgentCodeIn AND si.wCustomerRid = dup.wCustomerRid AND ISNULL(dup.wGroup, '') = 'ST'
					Where dup.wIsNew='N' And dup.wRealCustRid != dup.wCustomerRid -- and cap.wAgentCodeIn = '1000010180'				 
			)
			Select 'SettleTran', count(*) From cteSet
			--SELECT 'SettleTran',GETDATE() AS DateTimeNow, * FROM cteSet
			--UPDATE cteSet SET wDupCustRid = wRealCustRid

			---------------------
			--COMMIT
			ROLLBACK
			SET @prtn = 0
		END TRY
		BEGIN CATCH
			RaisError('Error', 11, 1)
			--IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
				ROLLBACK;
			--END
			SET @prtn = -1
		END CATCH
	END

--SELECT GETDATE() AS EndDateTime
--SELECT * from eIOUTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0
--SELECT * from eSpecialIOUTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0
--SELECT * from eChipTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0  -- 415 before
--SELECT * from eCapitalTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0
--SELECT * from eSettleTranInstant where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0
--SELECT * from eOperateTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0
--SELECT * from eForeignTran where wCustomerRid NOT IN (SELECT ROWID FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0D FROM mCustomer) and ISNULL(wCustomerRid, 0) <> 0

/*	
	SET ANSI_NULLS ON
	GO

	SET QUOTED_IDENTIFIER ON
	GO

	SET ANSI_PADDING ON
	GO

	CREATE TABLE [test].[mCustomerDup](
		[wIsNew] [varchar](1) NULL,
		[wCustomerRid] [bigint] NULL,
		[wRealCustRid] [bigint] NULL,
		[wAgentCodeIn] [varchar](18) NULL,
		[wGroup] [varchar](10) NULL,
		[wCustCName] [nvarchar](40) NULL,
		[wIDCopy] [varbinary](max) NULL,
		[wIDCopyDt] [datetime2](7) NULL,
		[wPassport] [varbinary](max) NULL,
		[wPassportDt] [datetime2](7) NULL,
		[wPhoto] [varbinary](max) NULL,
		[wPhotoDt] [datetime2](7) NULL,
		[wAppForm] [varbinary](max) NULL,
		[wAppFormDt] [datetime2](7) NULL,
		[wIDNo] [varchar](30) NULL,
		[wLikeRemark] [nvarchar](200) NULL,
		[wFeatureRemark] [nvarchar](200) NULL,
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime2](7) NULL,
		[wIsUpdated] [varchar](1) NULL
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	GO

	SET ANSI_PADDING ON
	GO
*/

END



GO
