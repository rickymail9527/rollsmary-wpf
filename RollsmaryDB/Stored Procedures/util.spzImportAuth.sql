SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzImportAuth]
(
	@pCompNo int,
	@pPreview nvarchar(1),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON;		
	DECLARE @sAuth TABLE
    (
		[wAgentCodeIn] [nvarchar](18) NOT NULL,
		[wAgentCode] [nvarchar](20) NOT NULL,
		[wCName] [nvarchar](30) NULL,
		[wEName] [nvarchar](40) NULL,
		[wTel] [nvarchar](150) NULL,
		[wAuComm] [nvarchar](1) NULL,
		[wAuRoom] [nvarchar](1) NULL,
		[wAuTicket] [nvarchar](1) NULL,
		[wAuStore] [nvarchar](1) NULL,
		[wAuIOU] [nvarchar](1) NULL,
		[wAuOther] [nvarchar](1) NULL,
		[wAuOtherRemark] [nvarchar](100) NULL,
		[wRemark] [nvarchar](500) NULL,
		[wExist] [nvarchar](1) NULL,
		[wRowID] [int]
    );	
    ------------------------------------------------------------------------------------------------------------
    Declare @sStartRID bigint, @sRecCount int, @sRID bigint, @sCurrDate datetime  
    ------------------------------------------------------------------------------------------------------------
    Insert into @sAuth
	Select  wAgentCodeIn, wAgentCode, wCName, wEName, wTel, wAuComm, wAuRoom, wAuTicket, wAuStore, wAuIOU, 
			wAuOther, wAuOtherRemark, wRemark, wExist, wRowID
		From zImportAuth Where wExist ='N' order by wAgentCode	
CREATEREC:
	------------------------------------------------------------------------------------------------------------
	-- Get RowID
	IF (@pPreview = 'Y')
	BEGIN
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCode)), 
				10, '1000000001', wAgentCode, '', @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCode)) , wCName, wEName, 
				'', 'M', null ,'', wTel,
				'' as wTelSMS, '', 'ID', '', 'CHN', '', 'CN', 'en', '', wRemark, '' as wGroupRemark, '', 1, wAgentCodeIn, '', '', 
				'' as wIntroducerRemark, '', '', wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, 'Y', null, wAuOther,
				wAuOtherRemark, '', 'NEW', '', '07/17/2012', null, LEFT(wAgentCode,1), 'A', '', '', 'AUTH', 
				1000000000, @sCurrDate			
			From @sAuth
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		Set @sCurrDate = GETDATE();
		Select @sRecCount = count(*)+1 from @sAuth;	
		EXEC spaGetRowID @pCompNo, 'mAgent', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)
		-- Insert Record
		Insert into mAgent
			(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, 
			 wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, 
			 wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, 
             wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, 
             wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, 
             wRelateAgentCodeIn, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, 
             wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt)
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY s.wAgentCode)), 
				10, '1000000001', s.wAgentCode, '', @sStartRID +(ROW_NUMBER() OVER (ORDER BY s.wAgentCode)) , 
				s.wCName, s.wEName, '', 'M', null ,'', s.wTel,
				'' as wTelSMS, '', 'ID', '', 'CHN', '', 'CN', 'en', '', s.wRemark, '' as wGroupRemark, '', 1, s.wAgentCodeIn, '', '', 
				'' as wIntroducerRemark, '', '', s.wAuComm, s.wAuStore, s.wAuIOU, s.wAuRoom, s.wAuTicket, 'Y', null, s.wAuOther,
				s.wAuOtherRemark, '', 'NEW', '', '07/17/2012', null, LEFT(s.wAgentCode,1), 'A', '', '', 'AUTH', 
				1000000000, @sCurrDate
			From @sAuth s
		--Select * from mAgent Where wStatus ='A' and wType ='AUTH'
	END
END





GO
