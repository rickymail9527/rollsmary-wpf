SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spaCustomerMerger] (
    @pSourceID				NVARCHAR(MAX),
	@pTargetID				NVARCHAR(18),
	@pMasterID				NVARCHAR(18),
	@pCustCName				NVARCHAR(50),
	@pUpdBy					NVARCHAR(18),
	@rtn AS				int OUTPUT
    
	--EXEC [dbo].[spaCustomerMerger] '10084,10085','','10085',N'長',1000001432,0

    --2020-06-30 ,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument
)
AS
BEGIN
	DECLARE @sSourceID TABLE
    (
        wSourceID nvarchar(24)
    );
	INSERT INTO @sSourceID
			SELECT item as wLineGrp FROM dbo.fnSplit(@pSourceID,',') Where item!='';
	declare @tmpTagetID NVARCHAR(18)
	Set @tmpTagetID=@pTargetID

	--print @tmpTagetID
BEGIN TRY
BEGIN TRAN 


	UPDATE mCustomer SET wStatus='T' where RowID in (Select wSourceID From @sSourceID)

	
		IF(@pCustCName!='') BEGIN
			SELECT *
			Into #tmpmCustomer
			From mCustomer where RowID=@pMasterID
			--SELECT *
			--INTO #tmpmCustomerPhoto
			--From mCustomerPhoto where RowID in(Select MAX(RowID) FROM mCustomerPhoto where wRefRid=@pMasterID)


			declare @nextRowID bigint
			exec spaGetRowID 10, 'mCustomer', 0, @nextRowID output
			INSERT INTO mCustomer(wCustCName,RowID,wStatus,wType,wUpdBy,wUpdDt,wCompNo,wCageCodeIn,wAgentCodeIn,wCustEName,wNickName,wFeatureRemark,wLikeRemark,wIDNo,wEliteCodeIn)
			select @pCustCName,@nextRowID,'A','CUST',@pUpdBy,GETDATE(), wCompNo,wCageCodeIn,wAgentCodeIn,wCustEName,wNickName,wFeatureRemark,wLikeRemark,wIDNo,wEliteCodeIn from #tmpmCustomer

			--set @tmpTagetID=@nextRowID
			--exec spaGetRowID 10, 'mCustomerPhoto', 0, @nextRowID output
			--INSERT INTO mCustomerPhoto(wRefRid,wUpdDt,wUpdBy,RowID,wPhoto,wIDCopy,wPassport,wAppForm,wPhotoDt,wIDCopyDt,wPassportDt,wAppFormDt)
			--Select @tmpTagetID,GETDATE(),@pUpdBy,@nextRowID,wPhoto,wIDCopy,wPassport,wAppForm,wPhotoDt,wIDCopyDt,wPassportDt,wAppFormDt FROM #tmpmCustomerPhoto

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
						mCustomer  MCUST 
					LEFT JOIN 
						mCustomer tmpMCUST on  MCUST.wAgentCodeIn=tmpMCUST.wAgentCodeIn
					WHERE
						MCUST.RowID=@tmpTagetID and tmpMCUST.RowID in(Select MAX(RowID) FROM mCustomer where RowID=@pMasterID)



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
				--		mCustomerPhoto  MCUST 
				--	LEFT JOIN 
				--		mCustomerPhoto tmpMCUST on  MCUST.RowID!=tmpMCUST.RowID
				--	WHERE
				--		MCUST.wRefRid=@tmpTagetID  and tmpMCUST.RowID in(Select MAX(RowID) FROM mCustomerPhoto where wRefRid=@pMasterID)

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
			
			INSERT INTO [mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			Select 'eChipTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() from eChipTran where wCustomerRid in (Select wSourceID From @sSourceID)
			Update eChipTran SET wCustomerRid=@tmpTagetID where wCustomerRid in (Select wSourceID From @sSourceID)

			INSERT INTO [mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			Select 'eCapitalTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() from eCapitalTran where wCustomerRid in (Select wSourceID From @sSourceID)
			Update eCapitalTran SET wCustomerRid=@tmpTagetID where wCustomerRid in (Select wSourceID From @sSourceID) 

			INSERT INTO [mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			Select 'eIOUTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() from eIOUTran where wCustomerRid in (Select wSourceID From @sSourceID)
			Update eIOUTran SET wCustomerRid=@tmpTagetID where wCustomerRid in (Select wSourceID From @sSourceID)

			INSERT INTO [mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			Select 'eSpecialIOUTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() from eSpecialIOUTran where wCustomerRid in (Select wSourceID From @sSourceID)
			Update eSpecialIOUTran SET wCustomerRid=@tmpTagetID where wCustomerRid in (Select wSourceID From @sSourceID)

			INSERT INTO [mCustomerMergerLog](wTableName,wTableRowID,wCurrentCustomerID,wUpdateCustomerID,wUpdBy,wUpdDt)
			Select 'eCustWinLossTran', RowID, wCustomerRid,@tmpTagetID,@pUpdBy,GETDATE() from eCustWinLossTran where wCustomerRid in (Select wSourceID From @sSourceID)
			Update eCustWinLossTran SET wCustomerRid=@tmpTagetID where wCustomerRid in (Select wSourceID From @sSourceID)
			
			Set  @rtn =1
			
COMMIT
END TRY
    
BEGIN CATCH
	ROLLBACK
      Set  @rtn = 0
END CATCH		
--SELECT @tmpTagetID
--print @rtn
END




GO
