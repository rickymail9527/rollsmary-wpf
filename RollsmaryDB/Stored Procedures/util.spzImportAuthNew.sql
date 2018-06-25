SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzImportAuthNew]
(
	/*
		exec util.spzImportAuthNew 'Y', 0
	*/
	@pPreview nvarchar(1),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON;		
	DECLARE @sAuthNew TABLE
    (
		[wRowID] bigint,
		[wAuthXML] nvarchar(max)
    );	
    ------------------------------------------------------------------------------------------------------------
    Declare @sStartRID bigint, @sRecCount int, @sRID bigint, @sCurrDate datetime  
    ------------------------------------------------------------------------------------------------------------
    Insert into @sAuthNew (wRowID, wAuthXML)
		Select wRowID, 
				(Select * From 
					(Select 0 as RowID, 10 as wCompNo, '1000000001' as wCageCodeIn, a.wAgentCode, '.' as wAgentCodeIn, z.wCName as wCName, z.wEName as wEName, 'M' as wSex, '' as wTelSMS, '' as wTelSMS_Roll,
							'ID' as wIDType, 'CN' as wLang1, 'en' as wLang2, a.wAgentLevel, a.wAgentCodeIn as wUpLvlAgentCodeIn, '' as wIntroducerCodeIn, '' as wIntroducerCodeIn2,
							'' as wRelateAgentCodeIn, 'NORMAL' as wAccountType, Convert(date, getdate()) as wCreateDate, a.wLineGrp, 'A' as wStatus, 'AUTH' as wType, 1000000000 as wUpdBy,
							Convert(date, getdate()) as wUpdDt, 'N' as wStoreLock, 'N' as wStoreNegative, '' as wIsShareGrp, 'N' as wStoreNoInt, z.wAuthIdentity as wAuthIdentity, 
							a.wGroupNo, a.wAgentNo, a.wAgentCode_Old, 
							a.wAgentCode_Src, a.wShareGrp, a.wAgentCode_Display, '' as wSpokenLang, 
							'' as wSpokenOther, '' as wWrittenLang, '' as wContactMethod, '' as wCanBeElite, '' as wIsInterestedInGoft, '' as wIsBindingMobileSunApps, '' as wIsNameCardProvided,
							'' as wOverseasVIPExp, '' as wOverseasVIPExpDtl, '' as wAgentType, '' as wLevelType, 0 as wHoldStoreCashChip,
							z.wNationality as wNationality, z.wProvince as wProvince, z.wCity as wCity, z.wBirthDate as wBirthDate, z.wTel as wTel
						From zImportAuthNew z
							inner join mAgent as a on a.wAgentCodeIn = z.wAgentCodeIn
						Where z.wRowID = t.wRowID) as Record
						FOR XML AUTO, Root('DataSet')) as wRowXML
				From zImportAuthNew as t Where wStatus = ''
CREATEREC:
	------------------------------------------------------------------------------------------------------------
	-- Get RowID
	IF (@pPreview = 'Y')
	BEGIN
		Select * From @sAuthNew Order by wRowID
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		/************ Insert **********************************************************************/
		DECLARE @return_value int, @pRtnCode int;
		DECLARE @pErrMessage nvarchar(2000);
		DECLARE @vDocHandle int, @sTableRowID bigint, @sAuthXML nvarchar(max)

		DECLARE gexp_cursor CURSOR FOR
			Select wRowID, wAuthXML 
				From @sAuthNew Order by wRowID
		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sTableRowID, @sAuthXML
		WHILE @@FETCH_STATUS = 0
		BEGIN
			-----
			SET @pRtnCode = NULL;
			SET @pErrMessage = NULL;
			---
			EXEC @return_value = [spa].[mAgentInsert]
				@pSessionInfo = N'*',
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
				@pRowCompNo = 10,
				@pMAgent = @sAuthXML
			
			Update zImportAuthNew Set wStatus = @pErrMessage Where wRowID = @sTableRowID
			------
			FETCH NEXT FROM gexp_cursor INTO @sTableRowID, @sAuthXML
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
	END
END





GO
