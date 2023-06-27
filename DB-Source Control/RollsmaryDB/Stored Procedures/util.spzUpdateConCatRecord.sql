SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
		Update Duplicate Customer Status to 'T'
*/
CREATE PROCEDURE [util].[spzUpdateConCatRecord]

AS

BEGIN
/*
	Update status to 'T' 重覆Agent In and CustName (結合所有wCustEName,wNickName,wLikeRemark,wFeatureRemark 到 Active Record 及把最新更新的照片到 Active Record)

	-- 2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 

*/

Declare @sRecCount int,  @sStartRID bigint,@sRID bigint
--Insert mCustomerPhoto (For mCustomer and mCustomerPhoto can one to one releationship)
--Select @sRecCount = count(*)+1 from mCustomer as MC 
--	left Join 
--		mCustomerPhoto as MCP 
--	on  MC.RowID=MCP.wRefRid 
--where 
--	MCP.RowID is null;	
--		EXEC spaGetRowID 10, 'mCustomerPhoto', @sRecCount, @rtn = @sRID output ;
--		SET @sStartRID = @sRID - (@sRecCount-1)

SELECT @sRecCount = COUNT(*)+1 FROM mCustomer as MC 
	LEFT JOIN  RollsMary_Doc.dbo.eDocument ed ON MC.RowID = ed.wRefRid 
		AND ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A' 
		AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION')
	WHERE  ed.RowID IS NULL;	

		EXEC RollsMary_Doc.spa.GetRowID 10, 'eDocument', @sRID OUTPUT;			
		SET @sStartRID = @sRID - (@sRecCount-1)

BEGIN TRY

BEGIN TRAN 
--Insert into mCustomerPhoto ( RowID,wRefRid)	
--select 

--	@sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),Mc.RowID as wRefRID
	
--from 
--		mCustomer as MC 
--	left Join 
--		mCustomerPhoto as MCP 
--	on  MC.RowID=MCP.wRefRid 
--where 
--	MCP.RowID is null
INSERT INTO  RollsMary_Doc.dbo.eDocument (RowID,wCompNo,wCageCodeIn,wRefTable,wRefRID)
SELECT  
	@sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),10,'1000000001','mCustomer',Mc.RowID as wRefRID
FROM  mCustomer as MC 
LEFT JOIN  RollsMary_Doc.dbo.eDocument ed ON MC.RowID = ed.wRefRid 
		AND ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A' 
		AND ed.wType IN('PHOTO','ID','PASSPORT', 'APPLICATION')
	WHERE  ed.RowID IS NULL;




 -- ConCatRecord
 -- mCustomer
	SELECT mcb.wAgentCodeIn,
			mcb.wCustCName ,
			 STUFF((
    SELECT '' + CAST(wCustEName AS VARCHAR(MAX))
    FROM mCustomer Where 
			wAgentCodeIn =mcb.wAgentCodeIn 
					and 
						wCustCName=mcb.wCustCName  
					and 				wStatus='A' 
    FOR XML PATH(''),TYPE 
     /* Use .value to uncomment XML entities e.g. &gt; &lt; etc*/
    ).value('.','VARCHAR(MAX)') 
  ,1,0,'')

 as wCustEName,
 		 STUFF((
    SELECT '' + CAST(wNickName AS VARCHAR(MAX))
    FROM mCustomer Where 
			wAgentCodeIn =mcb.wAgentCodeIn 
					and 
						wCustCName=mcb.wCustCName  
					and 				wStatus='A' 
    FOR XML PATH(''),TYPE 
     /* Use .value to uncomment XML entities e.g. &gt; &lt; etc*/
    ).value('.','VARCHAR(MAX)') 
  ,1,0,'')

 as wNickName,
 		 STUFF((
    SELECT '' + CAST(wLikeRemark AS VARCHAR(MAX))
    FROM mCustomer Where 
			wAgentCodeIn =mcb.wAgentCodeIn 
					and 
						wCustCName=mcb.wCustCName  
					and 				wStatus='A' 
    FOR XML PATH(''),TYPE 
     /* Use .value to uncomment XML entities e.g. &gt; &lt; etc*/
    ).value('.','VARCHAR(MAX)') 
  ,1,0,'')

 as wLikeRemark,
 		 STUFF((
    SELECT '' + CAST(wFeatureRemark AS VARCHAR(MAX))
    FROM mCustomer Where 
			wAgentCodeIn =mcb.wAgentCodeIn 
					and 
						wCustCName=mcb.wCustCName  
					and 				wStatus='A' 
    FOR XML PATH(''),TYPE 
     /* Use .value to uncomment XML entities e.g. &gt; &lt; etc*/
    ).value('.','VARCHAR(MAX)') 
  ,1,0,'')

 as wFeatureRemark
			
	INTO #ConCatmCustomer
	FROM mCustomer as mcb 
	

	WHERE 
		wStatus='A' 
	
	group by 
			mcb.wAgentCodeIn,
			mcb.wCustCName

	----mCustomerPhoto
	--SELECT
	--	mc.wAgentCodeIn,
	--	mc.wCustCName,
	--	mcp.wIDCopy 
	--INTO #ConCatwIDCopy
	--FROM 
	--		mCustomer as mc 
	--	inner join 
	--		mCustomerPhoto as mcp 
	--ON 
	--		mc.RowID=mcp.wRefRid 
	--	and  
	--		(wIDCopy!='' or wIDCopy is not null)
	--	and  
	--		mcp.wUpdDt=(
	--			SELECT 
	--				max(ib.wUpdDt) 
	--			FROM 
	--				mCustomer as ia 
	--			inner join 
	--				mCustomerPhoto as ib 
	--			ON 
	--					ia.RowID=ib.wRefRid 
	--			WHERE 
	--					ia.wAgentCodeIn=mc.wAgentCodeIn 
	--				and 
	--					ia.wCustCName=mc.wCustCName 
	--				and 
	--					(wIDCopy!='' or wIDCopy is not null)
	--			group by 
	--				ia.wAgentCodeIn,
	--				ia.wCustCName
	--		)
	--	and mc.wStatus='A'

	--SELECT 
	--	mc.wAgentCodeIn,
	--	mc.wCustCName,
	--	mcp.wPhoto 
	--INTO #ConCatwPhoto
	--FROM 
	--		mCustomer as mc 
	--	inner join 
	--		mCustomerPhoto as mcp 
	--ON 
	--		mc.RowID=mcp.wRefRid 
	--	and  
	--		(wPhoto!='' or wPhoto is not null)
	--	and  
	--		mcp.wUpdDt=(
	--			SELECT 
	--				max(ib.wUpdDt) 
	--			FROM 
	--				mCustomer as ia 
	--			inner join 
	--				mCustomerPhoto as ib 
	--			ON 
	--					ia.RowID=ib.wRefRid 
	--			WHERE 
	--					ia.wAgentCodeIn=mc.wAgentCodeIn 
	--				and 
	--					ia.wCustCName=mc.wCustCName 
	--				and 
	--					(wPhoto!='' or wPhoto is not null)
	--			group by 
	--				ia.wAgentCodeIn,
	--				ia.wCustCName
	--		)
	--	and mc.wStatus='A'

	

	--SELECT 
	--	mc.wAgentCodeIn,
	--	mc.wCustCName,
	--	mcp.wPassport 
	--INTO #ConCatwPassport
	--FROM 
	--		mCustomer as mc 
	--	inner join 
	--		mCustomerPhoto as mcp 
	--ON 
	--		mc.RowID=mcp.wRefRid 
	--	and  
	--		(wPassport!='' or wPassport is not null)
	--	and  
	--		mcp.wUpdDt=(
	--			SELECT 
	--				max(ib.wUpdDt) 
	--			FROM 
	--				mCustomer as ia 
	--			inner join 
	--				mCustomerPhoto as ib 
	--			ON 
	--					ia.RowID=ib.wRefRid 
	--			WHERE 
	--					ia.wAgentCodeIn=mc.wAgentCodeIn 
	--				and 
	--					ia.wCustCName=mc.wCustCName 
	--				and 
	--					(wPassport!='' or wPassport is not null)
	--			group by 
	--				ia.wAgentCodeIn,
	--				ia.wCustCName
	--		)
	--	and mc.wStatus='A'

	--SELECT 
	--	mc.wAgentCodeIn,
	--	mc.wCustCName,
	--	mcp.wAppForm 
	--INTO #ConCatwAppForm
	--FROM 
	--		mCustomer as mc 
	--	inner join 
	--		mCustomerPhoto as mcp 
	--ON 
	--		mc.RowID=mcp.wRefRid 
	--	and  
	--		(wAppForm!='' or  wAppForm is not null)
	--	and  
	--		mcp.wUpdDt=(
	--			SELECT 
	--				max(ib.wUpdDt) 
	--			FROM 
	--				mCustomer as ia 
	--			inner join 
	--				mCustomerPhoto as ib 
	--			ON 
	--					ia.RowID=ib.wRefRid 
	--			WHERE 
	--					ia.wAgentCodeIn=mc.wAgentCodeIn 
	--				and 
	--					ia.wCustCName=mc.wCustCName 
	--				and 
	--					(wAppForm!='' or  wAppForm is not null)
	--			group by 
	--				ia.wAgentCodeIn,
	--				ia.wCustCName
	--		)
	--	and mc.wStatus='A'
	SELECT
		mc.wAgentCodeIn,
		mc.wCustCName,
		ed.wFileData AS wIDCopy 
	INTO #ConCatwIDCopy
	FROM mCustomer as mc 
	INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
	ON mc.RowID=ed.wRefRid  
			AND ed.wRefTable ='mCustomer' 
			AND ed.wStatus = 'A' 
			AND ed.wType ='ID'
		and  
			(ed.wFileData!='' or ed.wFileData is not null)
		and  
			ed.wUpdDt=(
				SELECT 
					MAX(ed.wUpdDt) 
				FROM 
					mCustomer as ia 
				INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
					ON ia.RowID=ed.wRefRid  
					AND ed.wRefTable ='mCustomer' 
					AND ed.wStatus = 'A' 
					AND ed.wType ='ID'
				WHERE 
						ia.wAgentCodeIn=mc.wAgentCodeIn 
					and 
						ia.wCustCName=mc.wCustCName 
					and 
						(ed.wFileData!='' or ed.wFileData is not null)
				group by 
					ia.wAgentCodeIn,
					ia.wCustCName
			)
		and mc.wStatus='A'

	SELECT 
		mc.wAgentCodeIn,
		mc.wCustCName,
		ed.wFileData AS wPhoto 
	INTO #ConCatwPhoto
	FROM mCustomer as mc 
	INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
		ON mc.RowID=ed.wRefRid  
		AND ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A' 
		AND ed.wType ='PHOTO'
		AND (ed.wFileData!='' or ed.wFileData is not null)
		AND ed.wUpdDt=(
				SELECT 
					MAX(ed.wUpdDt) 
				FROM 
					mCustomer as ia 
			    INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
					ON ia.RowID=ed.wRefRid  
					AND ed.wRefTable ='mCustomer' 
					AND ed.wStatus = 'A' 
					AND ed.wType ='PHOTO'
				WHERE 
						ia.wAgentCodeIn=mc.wAgentCodeIn 
					and 
						ia.wCustCName=mc.wCustCName 
					and 
						(ed.wFileData!='' or ed.wFileData is not null)
				group by 
					ia.wAgentCodeIn,
					ia.wCustCName
			)
		and mc.wStatus='A'

	

	SELECT 
		mc.wAgentCodeIn,
		mc.wCustCName,
		ed.wFileData AS wPassport 
	INTO #ConCatwPassport
	FROM mCustomer as mc 
	INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
		ON mc.RowID=ed.wRefRid  
		AND ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A' 
		AND ed.wType ='PASSPORT'
		AND (ed.wFileData!='' or ed.wFileData is not null)
		AND ed.wUpdDt=(
				SELECT 
					MAX(ed.wUpdDt) 
				FROM 
					mCustomer as ia 
			    INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
					ON ia.RowID=ed.wRefRid  
					AND ed.wRefTable ='mCustomer' 
					AND ed.wStatus = 'A' 
					AND ed.wType ='PASSPORT'
				WHERE 
						ia.wAgentCodeIn=mc.wAgentCodeIn 
					and 
						ia.wCustCName=mc.wCustCName 
					and 
						(ed.wFileData!='' or ed.wFileData is not null)
				group by 
					ia.wAgentCodeIn,
					ia.wCustCName
			)
		and mc.wStatus='A'

	SELECT 
		mc.wAgentCodeIn,
		mc.wCustCName,
		ed.wFileData AS wAppForm 
	INTO #ConCatwAppForm
	FROM mCustomer as mc 
	INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
		ON mc.RowID=ed.wRefRid  
		AND ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A' 
		AND ed.wType ='APPLICATION'
		AND (ed.wFileData!='' or ed.wFileData is not null)
		AND ed.wUpdDt=(
				SELECT 
					MAX(ed.wUpdDt) 
				FROM 
					mCustomer as ia 
			    INNER JOIN RollsMary_Doc.dbo.eDocument as ed 
					ON ia.RowID=ed.wRefRid  
					AND ed.wRefTable ='mCustomer' 
					AND ed.wStatus = 'A' 
					AND ed.wType ='APPLICATION'
				WHERE 
						ia.wAgentCodeIn=mc.wAgentCodeIn 
					and 
						ia.wCustCName=mc.wCustCName 
					and 
					   (ed.wFileData!='' or ed.wFileData is not null)
				group by 
					ia.wAgentCodeIn,
					ia.wCustCName
			)
		and mc.wStatus='A'

--Update ConCat mCustomer (wCustEName,wNickName,wLikeRemark,wFeatureRemark) Record to First Record
	Update 
		mCustomer 
	set 
		mCustomer.wCustEName=(Select wCustEname From #ConCatmCustomer Where #ConCatmCustomer.wAgentCodeIn=MC.wAgentCodeIn and #ConCatmCustomer.wCustCName=MC.wCustCName)
	From 
			mCustomer as MC 
		
	where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer 
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

	Update 
		mCustomer 
	set 
		mCustomer.wNickName=(Select wNickName From #ConCatmCustomer Where #ConCatmCustomer.wAgentCodeIn=MC.wAgentCodeIn and #ConCatmCustomer.wCustCName=MC.wCustCName)
	From 
			mCustomer as MC 
		
	where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer 
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

	Update 
		mCustomer 
	set 
		mCustomer.wLikeRemark=(Select wLikeRemark From #ConCatmCustomer Where #ConCatmCustomer.wAgentCodeIn=MC.wAgentCodeIn and #ConCatmCustomer.wCustCName=MC.wCustCName)
	From 
			mCustomer as MC 
		
	where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

	Update 
		mCustomer 
	set 
		mCustomer.wFeatureRemark=(Select wFeatureRemark From #ConCatmCustomer Where #ConCatmCustomer.wAgentCodeIn=MC.wAgentCodeIn and #ConCatmCustomer.wCustCName=MC.wCustCName)
	From 
			mCustomer as MC 
		
	where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)
----Update the Last Update Date wPhoto Record to First Record
	--Update
	--	mCustomerPhoto
	--Set 
	--	mCustomerPhoto.wPhoto=(Select wPhoto From #ConCatwPhoto Where MC.wAgentCodeIn=#ConCatwPhoto.wAgentCodeIn and MC.wCustCName=#ConCatwPhoto.wCustCName)
	--From
	--		mCustomer as MC 
	--	inner join 
	--		mCustomerPhoto as MCP 
	--	on 
	--		MC.RowID=MCP.wRefRid
	--Where 
	--	MC.RowID in(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomer
	--			where 
	--				wStatus='A'
	--			GROUP by 
	--				wAgentCodeIn,wCustCName 
	--				)
	Update
		ed
	Set 
		ed.wFileData = (Select wPhoto From #ConCatwPhoto Where MC.wAgentCodeIn=#ConCatwPhoto.wAgentCodeIn and MC.wCustCName=#ConCatwPhoto.wCustCName)
	From
			mCustomer as MC 
		inner join 
			RollsMary_Doc.dbo.eDocument as ed 
		on 
			MC.RowID = ed.wRefRid
	Where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

----Update the Last Update Date wIDCopy Record to First Record
	--Update
	--	mCustomerPhoto
	--Set 
	--	mCustomerPhoto.wIDCopy=(Select wIDCopy From #ConCatwIDCopy Where MC.wAgentCodeIn=#ConCatwIDCopy.wAgentCodeIn and MC.wCustCName=#ConCatwIDCopy.wCustCName)
	--From
	--		mCustomer as MC 
	--	inner join 
	--		mCustomerPhoto as MCP 
	--	on 
	--		MC.RowID=MCP.wRefRid
	--Where 
	--	MC.RowID in(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomer
	--			where 
	--				wStatus='A'
	--			GROUP by 
	--				wAgentCodeIn,wCustCName 
	--				)
	Update
		ed
	Set 
		ed.wFileData=(Select wIDCopy From #ConCatwIDCopy Where MC.wAgentCodeIn=#ConCatwIDCopy.wAgentCodeIn and MC.wCustCName=#ConCatwIDCopy.wCustCName)
	From
			mCustomer as MC 
		inner join 
			RollsMary_Doc.dbo.eDocument as ed 
		on 
			MC.RowID=ed.wRefRid
	Where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

----Update the Last Update Date wAppForm Record to First Record
	--Update
	--	mCustomerPhoto
	--Set 
	--	mCustomerPhoto.wAppForm=(Select wAppForm From #ConCatwAppForm Where MC.wAgentCodeIn=#ConCatwAppForm.wAgentCodeIn and MC.wCustCName=#ConCatwAppForm.wCustCName)
	--From
	--		mCustomer as MC 
	--	inner join 
	--		mCustomerPhoto as MCP 
	--	on 
	--		MC.RowID=MCP.wRefRid
	--Where 
	--	MC.RowID in(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomer
	--			where 
	--				wStatus='A'
	--			GROUP by 
	--				wAgentCodeIn,wCustCName 
	--				)

	Update
		ed
	Set 
		ed.wFileData =(Select wAppForm From #ConCatwAppForm Where MC.wAgentCodeIn=#ConCatwAppForm.wAgentCodeIn and MC.wCustCName=#ConCatwAppForm.wCustCName)
	From
			mCustomer as MC 
		inner join 
			RollsMary_Doc.dbo.eDocument as ed 
		on 
			MC.RowID=ed.wRefRid
	Where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

----Update the Last Update Date wPassport Record to First Record
	--Update
	--	mCustomerPhoto
	--Set 
	--	mCustomerPhoto.wPassport=(Select wPassport From #ConCatwPassport Where MC.wAgentCodeIn=#ConCatwPassport.wAgentCodeIn and MC.wCustCName=#ConCatwPassport.wCustCName)
	--From
	--		mCustomer as MC 
	--	inner join 
	--		mCustomerPhoto as MCP 
	--	on 
	--		MC.RowID=MCP.wRefRid
	--Where 
	--	MC.RowID in(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomer
	--			where 
	--				wStatus='A'
	--			GROUP by 
	--				wAgentCodeIn,wCustCName 
	--				)
	Update
		ed
	Set 
		ed.wFileData=(Select wPassport From #ConCatwPassport Where MC.wAgentCodeIn=#ConCatwPassport.wAgentCodeIn and MC.wCustCName=#ConCatwPassport.wCustCName)
	From
			mCustomer as MC 
		inner join 
			RollsMary_Doc.dbo.eDocument as ed 
		on 
			MC.RowID=ed.wRefRid
	Where 
		MC.RowID in(
				Select 
					Min(RowID) 
				From
					mCustomer
				where 
					wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)

--Update to Duplicate Record Status to 'T'
	--Update 
	--	mCustomer
	--Set
	--	wUpdDt = GETDATE(),
	--	wUpdBy = 0,
	--	wStatus='T'
	--Where
	--	RowID Not In(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomer
	--			Where 
	--						wStatus='A'
	--			GROUP by 
	--				wAgentCodeIn,wCustCName 
	--				)
	--	AND wStatus='A'


	--Update 
	--	mCustomerPhoto
	--Set
	--	wRefRid=wRefRid*10
	--where
	--	RowID Not In(
	--			Select 
	--				Min(RowID) 
	--			From
	--				mCustomerPhoto
	--			group by wRefRid
	--		)
	Update 
		mCustomer
	Set
		wUpdDt = GETDATE(),
		wUpdBy = 0,
		wStatus='T'
	Where
		RowID Not In(
				Select 
					Min(RowID) 
				From
					mCustomer
				Where 
							wStatus='A'
				GROUP by 
					wAgentCodeIn,wCustCName 
					)
		AND wStatus='A'


	Update 
		RollsMary_Doc.dbo.eDocument
	Set
		wRefRid=wRefRid*10
	where
		RowID Not In(
				Select 
					Min(RowID) 
				From
					RollsMary_Doc.dbo.eDocument
				group by wRefRid
			)


COMMIT
END TRY
    
BEGIN CATCH
	ROLLBACK
      
END CATCH			    
      
	  

	END

GO
