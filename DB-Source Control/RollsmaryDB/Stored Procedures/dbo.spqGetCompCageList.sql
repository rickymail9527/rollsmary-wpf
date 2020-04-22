SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCompCageList]
(
	/*
		pShowType = 0 - Show All (Comp All, Comp + Cage)
		pShowType = 1 - Show Comp Only (Comp All)
		pShowType = 2 - Show Cage Only (Comp + Cage)
		----------------------------------------------------
		exec spqGetCompCageList -1, 0, '', 0, ''			-- Show All Comp
		exec spqGetCompCageList 10, 0, '', 0, ''			-- Show Macau
		exec spqGetCompCageList 16, 0, '', 1, ''			
		exec spqGetCompCageList 31, 0, '', 0, ''			-- Show AUSTRALIA
	*/	
    @pCompNo int,
    @pShowCompNo int = 0,
    @pShowCageCodeIn varchar(14) = '',
    @pShowType int = 0,
    @pLineGrp nvarchar(10)    
)
AS
BEGIN
	SET NOCOUNT ON;
	CREATE TABLE #sCompCageList
	(
		wRefId varchar(20),
		wRowId bigint,		
		wCompNo int not null,
		wCName nvarchar(30),
		wEName nvarchar(40),
		wShortName nvarchar(10),
		wSortSeq int,
		wCurrCode varchar(3),
		wLocation varchar(50),
		wLocationGrp varchar(15),
		wIsOverseaLocation VARCHAR(1),
		wStatus varchar(2),
		wTerminateDate datetime,
		wUpdBy bigint,
		wUpdDt datetime,
		wShowLocalOnly_Cfg varchar(1),
		wShowLocalOnly_Data varchar(1),   
		wCageCode nvarchar(10),
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30),
		wCageEName nvarchar(40),	
		wCageStatus varchar(2),
		wCageTerminateDate datetime,
		wCageUpdBy bigint,
		wCageUpdDt datetime,
		wFullCName nvarchar(100),
		wFullEName nvarchar(100),
		wNotForRolling smallint,
		wUserGrp varchar(50),
		wCurrCodeAvailable varchar(50),
		wCurrCodeAvailableGrp varchar(400)
	);
	CREATE TABLE #sCompShowList
	(
		wCompNo int,
		wCageCount int
	);
	CREATE TABLE #sCompLst
	(
		wCompNo int
	);
	
	/* for edmx
	DECLARE @sCompCageList TABLE
	(
		wRefId nvarchar(20),
		wRowId bigint,		
		wCompNo int not null,
		wCName nvarchar(30),
		wEName nvarchar(40),
		wShortName nvarchar(10),
		wSortSeq int,
		wCurrCode varchar(3),
		wLocation nvarchar(15),
		wLocationGrp varchar(15),
		wIsOverseaLocation NVARCHAR(1),
		wStatus nvarchar(2),
		wTerminateDate datetime,
		wUpdBy bigint,
		wUpdDt datetime,
		wShowLocalOnly_Cfg varchar(1),
		wShowLocalOnly_Data varchar(1),   
		wCageCode nvarchar(10),
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30),
		wCageEName nvarchar(40),	
		wCageStatus nvarchar(2),
		wCageTerminateDate datetime,
		wCageUpdBy bigint,
		wCageUpdDt datetime,
		wFullCName nvarchar(100),
		wFullEName nvarchar(100),
		wNotForRolling smallint,
		wUserGrp nvarchar(5),
		wCurrCodeAvailable varchar(50),
		wCurrCodeAvailableGrp varchar(400)	
	);
	Select * from @sCompCageList;return;
	*/  
	----------------------------------------------------------------------------------------------------------------------
	DECLARE @sShowLocalOnly_Cfg varchar(1), @sShowLocalOnly_Data varchar(1), @sSwitchCompStr varchar(40), @sLocationGrp varchar(15)
	----------------------------------------------------------------------------------------------------------------------
	-- Get Company List Which allow to switch to (-1 show all, '' show current comp only)
	SET @sShowLocalOnly_Cfg = 'N';
	SET @sShowLocalOnly_Data = 'N';
	Select @sLocationGrp = isnull(wLocationGrp, '') From mCompany Where wCompNo = @pCompNo
	Select @sSwitchCompStr = isnull(wSwitchSiteTo, '') From mCompanyLineGrp Where wCompNo = @pCompNo And wLineGrp = @pLineGrp
	---	
	if @pCompNo = -1 begin		
		Insert into #sCompLst 
			Select wCompNo From mCompany c
	end
	else if @sSwitchCompStr = '-1' begin		
		Insert into #sCompLst 
			Select wCompNo From mCompany c
			-- Select wCompNo From mCompany c Where wLocationGrp = @sLocationGrp -- temporary remark for testing at 2014/05/21
	end
	else if @sSwitchCompStr = '' begin
		Insert into #sCompLst Select @pCompNo
		SET @sShowLocalOnly_Cfg = 'Y';
		SET @sShowLocalOnly_Data = 'Y';
	end
	else begin
		Insert into #sCompLst Select @pCompNo
		Insert into #sCompLst Select item From dbo.fnSplit(@sSwitchCompStr,',') Where item!='' And item != @pCompNo;
	end
--select @sSwitchCompStr, * from #sCompLst;
	--- Get Show List
	Insert into #sCompShowList 
		Select c.wCompNo, (Select count(*) from mCage cg Where cg.wCompNo=c.wCompNo) 
			From mCompany c 
				inner join #sCompLst ct on ct.wCompNo = c.wCompNo
			Where wStatus ='A' And (@pShowCompNo=0 Or c.wCompNo=@pShowCompNo);
--select * from #sCompShowList;
	----------------------------------------------------------------------------------------------------
	-- Only have one Cage
	IF (@pShowType =0 Or @pShowtype=1 Or @pShowtype=2)
	BEGIN
		Insert into #sCompCageList
				(wRefId, wRowId, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wLocationGrp, wIsOverseaLocation, wStatus, 
				wTerminateDate, wUpdBy, wUpdDt, wShowLocalOnly_Cfg, wShowLocalOnly_Data,
				wCageCode, wCageCodeIn, wCageCName, wCageEName, wCageStatus, wCageTerminateDate, 
				wCageUpdBy, wCageUpdDt, wFullCName, wFullEName, wNotForRolling, wUserGrp,wCurrCodeAvailable,wCurrCodeAvailableGrp)
			Select cast(c.wCompNo as nvarchar(2)) + isnull(cg.wCageCodeIn,''), c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode, 
					c.wLocation, c.wLocationGrp, (CASE WHEN c.wLocationGrp != 'mac01' THEN 'Y' ELSE 'N' END) as wIsOverseaLocation,
					c.wStatus, c.wTerminateDate, c.wUpdBy, c.wUpdDt, @sShowLocalOnly_Cfg, @sShowLocalOnly_Data,
					isnull(cg.wCageCode,''), isnull(cg.wCageCodeIn,''), isnull(cg.wCName,''), isnull(cg.wEName,''), isnull(cg.wStatus,''), 
					cg.wTerminateDate, isnull(cg.wUpdby,0), cg.wUpdDt, 
					c.wCName, c.wEName, c.wNotForRolling, c.wUserGrp
					,c.wCurrCodeAvailable,
					(SELECT wCurrCodeAvailable + ',' From
								(Select Bl2.wCurrCodeAvailable as wCurrCodeAvailable
									FROM mCompany Bl2
									WHERE Bl2.wLocationGrp = c.wLocationGrp
								) as comp
								GROUP BY comp.wCurrCodeAvailable
								ORDER BY comp.wCurrCodeAvailable
								FOR XML PATH(''))
				From mCompany c Left Join mCage cg on c.wCompNo = cg.wCompNo
				Where c.wCompNo In (Select wCompNo From #sCompShowList Where wCageCount <=1) And
					(@pShowCageCodeIn='' Or cg.wCageCodeIn=@pShowCageCodeIn)
	END

	-- More than one Cage
	IF (@pShowType =0 Or @pShowtype=1)
	BEGIN
		Insert into #sCompCageList
				(wRefId, wRowId, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wLocationGrp, wIsOverseaLocation, wStatus, 
				wTerminateDate, wUpdBy, wUpdDt, wShowLocalOnly_Cfg, wShowLocalOnly_Data,
				wCageCode, wCageCodeIn, wCageCName, wCageEName, wCageStatus, wCageTerminateDate, 
				wCageUpdBy, wCageUpdDt, wFullCName, wFullEName, wNotForRolling, wUserGrp,wCurrCodeAvailable,wCurrCodeAvailableGrp)
			Select c.wCompNo, c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode, 
					c.wLocation, c.wLocationGrp,  (CASE WHEN c.wLocationGrp != 'mac01' THEN 'Y' ELSE 'N' END) as wIsOverseaLocation,
					c.wStatus, c.wTerminateDate, c.wUpdBy, c.wUpdDt, @sShowLocalOnly_Cfg, @sShowLocalOnly_Data,
					isnull(cg.wCageCode,''), isnull(cg.wCageCodeIn,''), isnull(cg.wCName,''), isnull(cg.wEName,''), isnull(cg.wStatus,''), 
					cg.wTerminateDate, isnull(cg.wUpdby,0), cg.wUpdDt,  
					c.wCName, c.wEName, c.wNotForRolling, c.wUserGrp,c.wCurrCodeAvailable
					,
					(SELECT wCurrCodeAvailable + ',' From
								(Select Bl2.wCurrCodeAvailable as wCurrCodeAvailable
									FROM mCompany Bl2
									WHERE Bl2.wLocationGrp = c.wLocationGrp
								) as comp
								GROUP BY comp.wCurrCodeAvailable
								ORDER BY comp.wCurrCodeAvailable
								FOR XML PATH(''))
				From mCompany c
				INNER JOIN (
					SELECT cg.wCompNo,MIN(cg.wCageCodeIn) AS wCageCodeIn --2018-6-1因為Rollex的UcCompany一個公司多個賬房的時候沒Get到wCageCodeIn，所以參考RollsMary Get第一個wCageCodeIn
					FROM dbo.mCage cg
					GROUP BY cg.wCompNo 
				) AS mcg ON c.wCompNo = mcg.wCompNo
				INNER JOIN dbo.mCage cg ON cg.wCageCodeIn = mcg.wCageCodeIn
				Where c.wCompNo In (Select wCompNo From #sCompShowList Where wCageCount >1) And @pShowCageCodeIn=''
	END
	--
	IF (@pShowType =0 Or @pShowtype=2)
	BEGIN
		Insert into #sCompCageList
				(wRefId, wRowId, wCompNo, wCName, wEName, wShortName, wSortSeq, wCurrCode, wLocation, wLocationGrp, wIsOverseaLocation, wStatus, 
				wTerminateDate, wUpdBy, wUpdDt, wShowLocalOnly_Cfg, wShowLocalOnly_Data,
				wCageCode, wCageCodeIn, wCageCName, wCageEName, wCageStatus, wCageTerminateDate, 
				wCageUpdBy, wCageUpdDt, wFullCName, wFullEName, wNotForRolling, wUserGrp,wCurrCodeAvailable,wCurrCodeAvailableGrp)
			Select cast(c.wCompNo as nvarchar(2)) + cg.wCageCodeIn, c.RowID, c.wCompNo, c.wCName, c.wEName, c.wShortName, c.wSortSeq, c.wCurrCode, 
					c.wLocation, c.wLocationGrp, (CASE WHEN c.wLocationGrp != 'mac01' THEN 'Y' ELSE 'N' END) as wIsOverseaLocation,					
					c.wStatus, c.wTerminateDate, c.wUpdBy, c.wUpdDt, @sShowLocalOnly_Cfg, @sShowLocalOnly_Data,
					isnull(cg.wCageCode,''), isnull(cg.wCageCodeIn,''), isnull(cg.wCName,''), isnull(cg.wEName,''), isnull(cg.wStatus,''), 
					cg.wTerminateDate, isnull(cg.wUpdby,0), cg.wUpdDt, 
					c.wCName + ' - ' + isnull(cg.wCName,''), c.wEName + ' - ' + isnull(cg.wEName,''), c.wNotForRolling, c.wUserGrp,c.wCurrCodeAvailable
					,
					(SELECT wCurrCodeAvailable + ',' From
								(Select Bl2.wCurrCodeAvailable as wCurrCodeAvailable
									FROM mCompany Bl2
									WHERE Bl2.wLocationGrp = c.wLocationGrp
								) as comp
								GROUP BY comp.wCurrCodeAvailable
								ORDER BY comp.wCurrCodeAvailable
								FOR XML PATH(''))
				From mCompany c Left Join mCage cg on c.wCompNo = cg.wCompNo
				Where c.wCompNo In (Select wCompNo From #sCompShowList Where wCageCount >1) And
					(@pShowCageCodeIn='' Or cg.wCageCodeIn=@pShowCageCodeIn)
	END
	----------------------------------------------------------------------------------------------------------------------
	Select * from #sCompCageList

	IF OBJECT_ID('tempdb..#sCompCageList') IS NOT NULL
		DROP TABLE #sCompCageList
	IF OBJECT_ID('tempdb..#sCompShowList') IS NOT NULL 
		DROP TABLE #sCompShowList
	IF OBJECT_ID('tempdb..#sCompLst') IS NOT NULL 
		DROP TABLE #sCompLst

END



GO
