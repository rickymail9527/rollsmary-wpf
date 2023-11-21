SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCustomerMerger] (
    @pSourceID				NVARCHAR(MAX),
	@pTargetID				VARCHAR(18),
	@pMasterID				VARCHAR(18),
	@pCustCName				NVARCHAR(50),
	@pUpdBy					VARCHAR(18),
	@rtn AS				INT OUTPUT

	--EXEC [spa].[SetCustomerMerger]  '10084,10085','','10085',N'長',1000001432,0

    --2020-06-30 ,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument
)
AS
BEGIN
	DECLARE @sSourceID TABLE
    (
        wSourceID nvarchar(24)
    );
	INSERT INTO @sSourceID
			SELECT item as wLineGrp FROM RollsMary.dbo.fnSplit(@pSourceID,',') Where item!='';
	declare @tmpTagetID NVARCHAR(18)
	Set @tmpTagetID=@pTargetID

	--print @tmpTagetID
BEGIN TRY
BEGIN TRAN 


	UPDATE RollsMary.dbo.mCustomer SET wStatus='T' where RowID in (Select wSourceID From @sSourceID)

	
		IF(@pCustCName!='') BEGIN
			SELECT *
			Into #tmpmCustomer
			From RollsMary.dbo.mCustomer where RowID=@pMasterID
			--SELECT *
			--INTO #tmpmCustomerPhoto
			--From RollsMary.dbo.mCustomerPhoto where RowID in(Select MAX(RowID) FROM RollsMary.dbo.mCustomerPhoto where wRefRid=@pMasterID)


			declare @nextRowID bigint
			exec RollsMary.dbo.spaGetRowID 10, 'mCustomer', 0, @nextRowID output
			INSERT INTO RollsMary.dbo.mCustomer(wCustCName,RowID,wStatus,wType,wUpdBy,wUpdDt,wCompNo,wCageCodeIn,wAgentCodeIn,wCustEName,wNickName,wFeatureRemark,wLikeRemark,wIDNo,wEliteCodeIn)
			select @pCustCName,@nextRowID,'A','CUST',@pUpdBy,GETDATE(), wCompNo,wCageCodeIn,wAgentCodeIn,wCustEName,wNickName,wFeatureRemark,wLikeRemark,wIDNo,wEliteCodeIn from #tmpmCustomer

			--set @tmpTagetID=@nextRowID
			--exec RollsMary.dbo.spaGetRowID 10, 'mCustomerPhoto', 0, @nextRowID output
			--INSERT INTO RollsMary.dbo.mCustomerPhoto(wRefRid,wUpdDt,wUpdBy,RowID,wPhoto,wIDCopy,wPassport,wAppForm,wPhotoDt,wIDCopyDt,wPassportDt,wAppFormDt)
			--SELECT @tmpTagetID,GETDATE(),@pUpdBy,@nextRowID,wPhoto,wIDCopy,wPassport,wAppForm,wPhotoDt,wIDCopyDt,wPassportDt,wAppFormDt FROM #tmpmCustomerPhoto

			;WITH cteDocList AS (
				SELECT *,RANK() OVER(PARTITION BY ed.wRefRid , ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
				FROM  RollsMary_Doc.dbo.eDocument AS ed
				WHERE ed.wRefTable = 'mCustomer' 
						AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') 
						AND ed.wStatus = 'A'
						AND ed.wRefRid = @pMasterID
			)
			SELECT  ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,* 
			INTO #tmpeDocument
			FROM cteDocList d
			WHERE d.DocRank = 1

			DECLARE @sRecCount	INT	 = 0,
			@sRuningIndex INT = 1,
			@sMainCompNo INT = 0;

			DECLARE @sReturnRowID TABLE (RowID BIGINT);
			
			SET @tmpTagetID = @nextRowID 
			UPDATE #tmpeDocument SET RowID = 0;
			SELECT @sRecCount = COUNT(*)FROM #tmpeDocument;
			WHILE @sRuningIndex <= @sRecCount
			BEGIN
				SELECT @sMainCompNo = wCompNo FROM  #tmpeDocument WHERE wRowNum = @sRuningIndex;
				EXEC RollsMary_Doc.spa.GetRowID @sMainCompNo, 'eDocument', @nextRowID OUTPUT;

				UPDATE #tmpeDocument SET RowID = @nextRowID WHERE wRowNum = @sRuningIndex;
				INSERT INTO @sReturnRowID (RowID) VALUES (@nextRowID);

				SET @sRuningIndex = @sRuningIndex + 1;
			END;
		    INSERT INTO  [RollsMary_Doc].[dbo].[eDocument] (RowID,wCompNo,wCageCodeIn,wRefTable,wRefRID,wDocName,wDocExt,
				 wType,wDesc,wCategory, wUpdBy,wUpdDt,wFileDataStreamID,wFileData,wSysRemark,wGuid,wSizeType)
		    SELECT RowID,wCompNo,wCageCodeIn,wRefTable,@tmpTagetID,wDocName,wDocExt,
				 wType,wDesc,wCategory, @pUpdBy,GETDATE(),NEWID(),wFileData,wSysRemark,wGuid,wSizeType
		    FROM #tmpeDocument 

		END
		ELSE BEGIN
		
				UPDATE MCUST 
					 SET 
						MCUST.wCompNo=tmpMCUST.wCompNo,
						MCUST.wCageCodeIn=tmpMCUST.wCageCodeIn,
						MCUST.wAgentCodeIn=tmpMCUST.wAgentCodeIn,
						MCUST.wCustEName=tmpMCUST.wCustEName,
						MCUST.wNickName=tmpMCUST.wNickName,
						MCUST.wFeatureRemark=tmpMCUST.wFeatureRemark,
						MCUST.wLikeRemark=tmpMCUST.wLikeRemark,
						MCUST.wType='CUST',
						MCUST.wUpdBy=@pUpdBy,
						MCUST.wUpdDt=GETDATE(),
						MCUST.wIDNo=tmpMCUST.wIDNo,
						MCUST.wEliteCodeIn=tmpMCUST.wEliteCodeIn,
						MCUST.wStatus='A'
					FROM 
						RollsMary.dbo.mCustomer  MCUST 
					LEFT JOIN 
						RollsMary.dbo.mCustomer tmpMCUST on  MCUST.wAgentCodeIn=tmpMCUST.wAgentCodeIn
					WHERE
						MCUST.RowID=@tmpTagetID and tmpMCUST.RowID in(Select MAX(RowID) FROM RollsMary.dbo.mCustomer where RowID=@pMasterID)



				--UPDATE MCUST 
				--	 SET 
				--		--MCUST.wRefRid=tmpMCUST.wRefRid,
				--		MCUST.wPhoto=tmpMCUST.wPhoto,
				--		MCUST.wIDCopy=tmpMCUST.wIDCopy,
				--		MCUST.wPassport=tmpMCUST.wPassport,
				--		MCUST.wAppForm=tmpMCUST.wAppForm,
				--		MCUST.wUpdBy=@pUpdBy,
				--		MCUST.wUpdDt=GETDATE(),
				--		MCUST.wPhotoDt=tmpMCUST.wPhotoDt,
				--		MCUST.wIDCopyDt=tmpMCUST.wIDCopyDt,
				--		MCUST.wPassportDt=tmpMCUST.wPassportDt,
				--		MCUST.wAppFormDt=tmpMCUST.wAppFormDt
				--	FROM 
				--		RollsMary.dbo.mCustomerPhoto  MCUST 
				--	LEFT JOIN 
				--		RollsMary.dbo.mCustomerPhoto tmpMCUST ON  MCUST.RowID!=tmpMCUST.RowID
				--	WHERE
				--		MCUST.wRefRid=@tmpTagetID  AND tmpMCUST.RowID IN(SELECT MAX(RowID) FROM RollsMary.dbo.mCustomerPhoto WHERE wRefRid=@pMasterID)

				-- --@pMasterID
				;WITH cteDocList AS (
						SELECT *,RANK() OVER(PARTITION BY ed.wRefRid , ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
						FROM  RollsMary_Doc.dbo.eDocument AS ed
						WHERE ed.wRefTable = 'mCustomer' 
								AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION')
								AND ed.wStatus = 'A'
								AND ed.wRefRid = @pMasterID
					)SELECT * 
						INTO #tmp_eDocument 
						FROM cteDocList d
						WHERE d.DocRank = 1

				--@tmpTagetID
				;WITH cteDocList AS (
						SELECT *,RANK() OVER(PARTITION BY ed.wRefRid , ed.wType, ed.wSizeType  ORDER BY ed.wUpdDt DESC,ed.RowID) AS DocRank 
						FROM  RollsMary_Doc.dbo.eDocument AS ed
						WHERE ed.wRefTable = 'mCustomer' 
								AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION') 
								AND ed.wStatus = 'A'
								AND ed.wRefRid = @tmpTagetID
					)SELECT d.RowID 
						INTO #stmpeDRowID
						FROM cteDocList d
						WHERE d.DocRank = 1


	            UPDATE ED
				SET --ED.wRefRID = temED.wRefRID,
					ED.wDocName = temED.wDocName,
					ED.wDocExt = temED.wDocExt,
				    ED.wType = temED.wType,
					ED.wDesc = temED.wDesc,
					ED.wCategory = temED.wCategory,
					ED.wUpdBy = @pUpdBy,
					ED.wUpdDt = GETDATE(),
					ED.wFileDataStreamID = NEWID(),
					ED.wFileData = temED.wFileData,
					ED.wSysRemark = temED.wSysRemark,
					ED.wGuid = temED.wGuid,
					ED.wSizeType = temED.wSizeType
				FROM [RollsMary_Doc].[dbo].[eDocument] ED
				INNER JOIN #stmpeDRowID tr ON  tr.RowID = ED.RowID
				LEFT JOIN #tmp_eDocument  temED ON  temED.wType = ED.wType 
					AND temED.wSizeType = ED.wSizeType  
					AND temED.wRefTable = ED.wRefTable
					AND temED.RowID ! = ED.RowID
				WHERE ED.wRefRid = @tmpTagetID  
					AND ED.wStatus = 'A' 
					AND temED.wType IN ('PHOTO','ID','PASSPORT', 'APPLICATION')
		END
			
			INSERT INTO RollsMary.dbo.[mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			SELECT 'eChipTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() FROM RollsMary.dbo.eChipTran WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			UPDATE RollsMary.dbo.eChipTran SET wCustomerRid=@tmpTagetID WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)

			INSERT INTO RollsMary.dbo.[mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			SELECT 'eCapitalTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() FROM RollsMary.dbo.eCapitalTran WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			UPDATE RollsMary.dbo.eCapitalTran SET wCustomerRid=@tmpTagetID WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID) 

			INSERT INTO RollsMary.dbo.[mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			SELECT 'eIOUTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() FROM RollsMary.dbo.eIOUTran WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			UPDATE RollsMary.dbo.eIOUTran SET wCustomerRid=@tmpTagetID WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)

			INSERT INTO RollsMary.dbo.[mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			SELECT 'eSpecialIOUTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() FROM RollsMary.dbo.eSpecialIOUTran WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			UPDATE RollsMary.dbo.eSpecialIOUTran SET wCustomerRid=@tmpTagetID WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)

			INSERT INTO RollsMary.dbo.[mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			SELECT 'eCustWinLossTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() FROM RollsMary.dbo.eCustWinLossTran WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			UPDATE RollsMary.dbo.eCustWinLossTran SET wCustomerRid=@tmpTagetID WHERE wCustomerRid IN (SELECT wSourceID FROM @sSourceID)
			
			SET  @rtn =1
			
COMMIT
END TRY
    
BEGIN CATCH
	ROLLBACK
      SET  @rtn = 0
END CATCH		
--SELECT @tmpTagetID
--print @rtn
END



GO
