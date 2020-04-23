SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaGetIOUContractNo]
(
	/*
		Select wIOUContractNo FROM mAgent WHERE wAgentCodeIn = '1000010181'
		Select wIOUContractNo FROM mAgent WHERE wAgentCodeIn = '1000010182'
		-----------------------------------------------------------------
		Declare @sRtn varchar(50)
		exec spaGetIOUContractNo '1000010182', 'IOU', @sRtn output; 
		Select @sRtn;
	*/
	@pAgentCodeIn		varchar(14),
	@pIOUType			NVARCHAR(10),	--IOU for marker, CASHIOU for cash marker (this sp for IOU only, CASHIOU use
    @pRtn AS			NVARCHAR(50) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	SET @pRtn = '';
	IF (@pIOUType = 'IOU') BEGIN
		--To get the contract number from mAgent table
		DECLARE @pContractNoLen int,@p1stHypenPos int ,@p2ndHypenPos int
		DECLARE @p1stWord NVARCHAR(20),@p2ndWord NVARCHAR(20)
		DECLARE @pIOUContractNo NVARCHAR(50)
		DECLARE @pIOUContractNoSuffix bigint
		DECLARE @pGroupNo NVARCHAR(15)
		DECLARE @pAgentNo NVARCHAR(15)
		SELECT @pGroupNo = isnull(wGroupNo,''), @pAgentNo = isnull(wAgentNo,''), @pIOUContractNo = isnull(wIOUContractNo,'') 
			FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn
		---
		IF (isnull(@pGroupNo,'')='' Or isnull(@pAgentNo,'')='') BEGIN
			return;
		END

		---------------------------------------------------------------------------
		-- Split the iou contract No
		if (isnull(@pIOUContractNo,'') != '')
		BEGIN
			SET @p1stHypenPos = (SELECT CHARINDEX('-', @pIOUContractNo))
			SET @p2ndHypenPos = Len(@pIOUContractNo) - (SELECT CHARINDEX('-', REVERSE(@pIOUContractNo))) + 1
			SET @p1stWord = substring(@pIOUContractNo,(@p1stHypenPos+1),(@p2ndHypenPos-(@p1stHypenPos+1)))
			SET @p2ndWord = substring(@pIOUContractNo,(@p2ndHypenPos+1),(len(@pIOUContractNo)-(@p2ndHypenPos)))
			SET @pIOUContractNoSuffix = CONVERT(int,@p2ndWord)
		END
		
		---------------------------------------------------------------------------
		-- Generate New iou Contract No
		Declare @sFillzeroStr nvarchar(10) = Replicate('0', 10);
		DECLARE @sISENABLE NVARCHAR(5), @sAgentCount int;
		if (isnull(@pIOUContractNo,'') = '') BEGIN
			-- Total CreditAmt >0 (check at WCF) and not 外線 and not internal card
			SET @sAgentCount = 
				isnull((Select count(*) From mAgent m  
						Where m.wStatus='A' And m.wType='AGENT' And m.wAgentCodeIn = @pAgentCodeIn						  
						  And isnull(wInternalUse,'')<>'Y'
						  And wLineGrp not in (select wLineGrp from mcompanylinegrp where wLineGrp !='' and wExpireYearMth='')),0)
						  --And m.wAgentCodeIn  
								--in (select wAgentCodeIn from eCreditTran where wAgentCodeIn = @pAgentCodeIn And wStatus='O' And
								--	(wCreditAmt>0 or wMthInterestAmt>0 or  wCapitalAmt>0 or wCreditCapitalAmt>0 or wMasterCasinoCreditAmt>0))

			-- IOUContractNo start from 1
			IF (@sAgentCount > 0) BEGIN
				SET @pIOUContractNoSuffix = 1;
				SET @pRtn= @pGroupNo + @pAgentNo + '-' + 'LANCM' + '-' + RIGHT(@sFillzeroStr + CONVERT(nvarchar, @pIOUContractNoSuffix),3);
			END
		END 
		ELSE
		BEGIN			
			SET @sISENABLE = (SELECT wValue from mSysTable WHERE wItemCode = 'IS_ENABLE_IOUCONTRACTNO')
			if (@sISENABLE = 'Y')
			BEGIN			
				SET @pIOUContractNoSuffix = CONVERT(int,@p2ndWord)
				SET @pRtn= @pGroupNo + @pAgentNo + '-' + @p1stWord + '-' + RIGHT(@sFillzeroStr + CONVERT(nvarchar, @pIOUContractNoSuffix + 1),3);
			END
		END
	END
	/*
	ELSE IF (@pIOUType = 'CASHIOU') BEGIN	
		--- use spqGetAgentIOUContractNoList (每次出 CASH IOU 都 Current Cash IOU Contract No +1)
	END
	*/
END




GO
