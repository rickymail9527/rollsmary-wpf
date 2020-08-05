SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spaRemoveDupCustomerPhoto]
(
	/*
		exec [util].[spaRemoveDupCustomerPhoto] 0

		--2020-07-09,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
	*/
    @rtn AS				BIGINT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----------------------------------------------------------------------------------------	
	CREATE Table #sRealCustomerPhoto
	(
		wIsNew			varchar(1),
		wRid			BIGINT,
		wRefRid			BIGINT,
		wIDCopy			VARBINARY(MAX),
		wIDCopyDt		DATETIME2(7),
		wPassport		VARBINARY(MAX),
		wPassportDt		DATETIME2(7),
		wPhoto			VARBINARY(MAX),
		wPhotoDt		DATETIME2(7),
		wAppForm		VARBINARY(MAX),
		wAppFormDt		DATETIME2(7),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME2(7)
	) 
	CREATE CLUSTERED INDEX IDX_Real1 ON #sRealCustomerPhoto (wRefRid)

	CREATE Table #sDupCustomerPhoto
	(
		wIsNew			varchar(1),
		wRid			BIGINT,
		wRefRid			BIGINT,
		wIDCopy			VARBINARY(MAX),
		wIDCopyDt		DATETIME2(7),
		wPassport		VARBINARY(MAX),
		wPassportDt		DATETIME2(7),
		wPhoto			VARBINARY(MAX),
		wPhotoDt		DATETIME2(7),
		wAppForm		VARBINARY(MAX),
		wAppFormDt		DATETIME2(7),
		wUpdBy			BIGINT,
		wUpdDt			DATETIME2(7)
	)
	CREATE CLUSTERED INDEX IDX_Dup1 ON #sDupCustomerPhoto (wRefRid)
	
	-- list of real Customers
	INSERT INTO #sRealCustomerPhoto (wIsNew, wRid, wRefRid)
		Select 'Y', RowID = min(RowID), wRefRid
		From test.mCustomerPhotoDup
		group by wRefRid

	--2020-07-09,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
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
	INSERT INTO #sDupCustomerPhoto (wIsNew, wRid, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wUpdBy, wUpdDt)
		SELECT 'N', c.RowID, c.wRefRid, c.wPhoto, c.wIDCopy, c.wPassport, c.wAppForm, c.wPhotoDt, c.wIDCopyDt, c.wPassportDt, c.wAppFormDt, c.wUpdBy, c.wUpdDt
		FROM #sCustomerPhoto c 
		INNER JOIN #sRealCustomerPhoto r ON c.wRefRid = r.wRefRid
	
	UPDATE #sRealCustomerPhoto SET wIDCopy = cp.wIDCopy,
									wIDCopyDt = cp.wIDCopyDt
						FROM 
							(SELECT  wRefRid, wIDCopy, wIDCopyDt, ROW_NUMBER() OVER (PARTITION BY wRefRid ORDER BY wIDCopyDt DESC) RN FROM #sCustomerPhoto) cp 
							WHERE #sRealCustomerPhoto.wRefRid = cp.wRefRid AND RN = 1

	UPDATE #sRealCustomerPhoto SET wPhoto = cp.wPhoto,
									wPhotoDt = cp.wPhotoDt
						FROM 
							(SELECT wRefRid, wPhoto, wPhotoDt, ROW_NUMBER() OVER (PARTITION BY wRefRid ORDER BY wPhotoDt DESC) RN FROM #sCustomerPhoto) cp 
							WHERE #sRealCustomerPhoto.wRefRid = cp.wRefRid AND RN = 1

	UPDATE #sRealCustomerPhoto SET wPassport = cp.wPassport,
									wPassportDt = cp.wPassportDt
						FROM 
							(SELECT wRefRid, wPassport, wPassportDt, ROW_NUMBER() OVER (PARTITION BY wRefRid ORDER BY wPassportDt DESC) RN FROM #sCustomerPhoto) cp 
							WHERE #sRealCustomerPhoto.wRefRid = cp.wRefRid AND RN = 1

	UPDATE #sRealCustomerPhoto SET wAppForm = cp.wAppForm,
									wAppFormDt = cp.wAppFormDt
						FROM 
							(SELECT wRefRid, wAppForm, wAppFormDt, ROW_NUMBER() OVER (PARTITION BY wRefRid ORDER BY wAppFormDt DESC) RN FROM #sCustomerPhoto) cp 
							WHERE #sRealCustomerPhoto.wRefRid = cp.wRefRid AND RN = 1

	UPDATE #sRealCustomerPhoto SET wUpdBy = cp.wUpdBy,
									wUpdDt = cp.wUpdDt
						FROM 
							(SELECT wRefRid, wUpdBy, wUpdDt, ROW_NUMBER() OVER (PARTITION BY wRefRid ORDER BY wUpdDt DESC) RN FROM #sCustomerPhoto) cp 
							WHERE #sRealCustomerPhoto.wRefRid = cp.wRefRid AND RN = 1

	-----------------------------------
	Select * from #sRealCustomerPhoto
	union all
	Select * from #sDupCustomerPhoto
	Order by wRefRid, wIsNew desc

	-----------------------------------
	IF (select count(*) from test.mCustomerPhotoDup Where wIsNew='Y')=0 BEGIN 
		Insert into test.mCustomerPhotoDup
				(RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid, wIsNew)
			Select wRid, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, null, 'Y'
				FROM #sRealCustomerPhoto
	END

	IF OBJECT_ID('tempdb..#sCustomerList') IS NOT NULL
		DROP TABLE #sCustomerList
	IF OBJECT_ID('tempdb..#sCustomerPhoto') IS NOT NULL
		DROP TABLE #sCustomerPhoto
	IF OBJECT_ID('tempdb..#sDocument') IS NOT NULL
		DROP TABLE #sDocument			
	/*
		----------------------------------------------------------------
		CREATE TABLE [test].[mCustomerPhotoDupCount](
			[wRowID] [bigint] IDENTITY(1,1) NOT NULL,
			[wRefRid] [bigint] NOT NULL,
			[wRid] [bigint] NULL,
			[wCount] [bigint] NOT NULL,
			[wEmptyCount] [bigint] NOT NULL,
			CONSTRAINT [PK_mCustomerPhotoDupCount] PRIMARY KEY CLUSTERED 
		(
			[wRowID] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
		) ON [PRIMARY]
		----------------
		CREATE TABLE [test].[mCustomerPhotoDup](
			[RID] [bigint] IDENTITY(1,1) NOT NULL,
			[RowID] [bigint] NOT NULL,
			[wRefRid] [bigint] NOT NULL,
			[wPhoto] [varbinary](max) NULL,
			[wIDCopy] [varbinary](max) NULL,
			[wPassport] [varbinary](max) NULL,
			[wAppForm] [varbinary](max) NULL,
			[wUpdBy] [bigint] NULL,
			[wUpdDt] [datetime] NULL,
			[wPhotoDt] [datetime2](6) NULL,
			[wIDCopyDt] [datetime2](6) NULL,
			[wPassportDt] [datetime2](6) NULL,
			[wAppFormDt] [datetime2](6) NULL,
			[wImportRid] [bigint] NULL,
			[wIsNew] [varchar](1) NULL,
			CONSTRAINT [PK__mCustomerPhotoDup_3864608B] PRIMARY KEY CLUSTERED 
		(
			[RID] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
		) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
		----------------------------------------------------------------
		--- Update Dup Count Table
			Select count(*) from test.mCustomerPhotoDupCount
			Select sum(wCount) from test.mCustomerPhotoDupCount
			truncate table test.mCustomerPhotoDupCount
			;with cteDupCust as (
				select wRefRid, count(*) as wCount from mCustomerPhoto cp
					inner join mCustomer c on c.RowID=cp.wRefRid
				Group by wRefRid
				having count(*)>1
			)
			Insert into test.mCustomerPhotoDupCount
				select		 
					wRefRid, min(RowID), count(*) as wCount, 
					sum((CASE WHEN (wPhoto is null and widcopy is null and wPassport is null and wappform is null) THEN 1 ELSE 0 END))  as wEmptyCount
				From mCustomerPhoto
				Where wRefRid In (select wrefrid from cteDupCust)
				group by wRefRid

		--- Clear Temp Customer Dup Photo Table
			Select count(*) from test.mCustomerPhotoDup
			truncate table test.mCustomerPhotoDup
			--
			Insert into test.mCustomerPhotoDup
					(RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid, wIsNew)
				Select RowID, wRefRid, wPhoto, wIDCopy, wPassport, wAppForm, wUpdBy, wUpdDt, wPhotoDt, wIDCopyDt, wPassportDt, wAppFormDt, wImportRid, 'N'
					FROM dbo.mCustomerPhoto
					Where wRefRid In (Select wRefRid From test.mCustomerPhotoDupCount)

		--- Run Sp
			exec [util].[spaRemoveDupCustomerPhoto] 0

		--- Run Query to Delete and update Dup Customer Photo
			declare @sContext_info varbinary(128)
			set @sContext_info = cast('skipTableLog' as varbinary(128))
			set Context_info @sContext_info
			----
			Select * from test.mCustomerPhotoDup Where wIsNew='Y'
			Select count(*) from test.mCustomerPhotoDup Where wIsNew='Y'
			/*
				--6906 record
				Update c Set wIDCopy = cp.wIDCopy,
							 wIDCopyDt = cp.wIDCopyDt,
							 wPhoto = cp.wPhoto,
							 wPhotoDt = cp.wPhotoDt,
							 wPassport = cp.wPassport,
							 wPassportDt = cp.wPassportDt,
							 wAppForm = cp.wAppForm,
							 wAppFormDt = cp.wAppFormDt,
							 wUpdBy = cp.wUpdBy,
							 wUpdDt = cp.wUpdDt
					--Select *
					From mCustomerPhoto c
					inner join test.mCustomerPhotoDup cp on cp.RowID=c.RowID And cp.wIsNew='Y'
					--Order by c.wRefRid
				
				---
				--8292 record
				Delete c 
					--Select *
					from mCustomerPhoto c
					inner join test.mCustomerPhotoDup cp on cp.RowID=c.RowID And cp.wIsNew='N'
					Where c.RowID Not In (Select RowId From test.mCustomerPhotoDup Where wIsNew='Y')
					--Order by c.wRefRid
			*/
		
	*/
END




GO
