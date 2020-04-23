SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentIOUContractNo] (
	/*	
		IOU is 借貸  CASHIOU is 現金借貸
		get the edit record contract no
		select * from magent where wagentcode_old='aa10'		 
		exec [dbo].[spqGetAgentIOUContractNo] '1000010181','CASHIOU',1000008522,''
		exec [dbo].[spqGetAgentIOUContractNo] '1000034055','IOU',1000044281,''
		exec [dbo].[spqGetAgentIOUContractNo] '1600031920','IOU',0,''
		exec [dbo].[spqGetAgentIOUContractNo] '1600010282','IOU',0,''

		insert get new contract no record of CASHIOU
		exec [dbo].[spqGetAgentIOUContractNo] '1000010188','CASHIOU',0,'I'
	*/

	@pAgentCodeIn		VARCHAR(14),
	@pIOUType			VARCHAR(10),--IOU for marker CASHIOU for cash marker
	@pRowID				bigint,		 -- get the edit record of eIOUTran	
	@pAction			VARCHAR(1) = ''
   
)
AS
BEGIN
	SET NOCOUNT ON;


	CREATE TABLE #UpperLineCreditIOUContractNo(
		
		RowID				bigInt,
		wAgentCodeIn		VARCHAR(14) NOT NULL,
		wLvlAgentCodeIn		VARCHAR(14) NOT NULL,
		wAgentLevel			INT,
		wCreditBal			NUMERIC(18,4),
		wCapitalBal         NUMERIC(18,4),
		wMthInterestBal     NUMERIC(18,4),
		wMasterCasinoCreditBal NUMERIC(18,4),
		wCreditCapitalBal	NUMERIC(18,4),
		wAgentIOUContractNo NVARCHAR(50) NULL DEFAULT '',
		wAgentCode_Display  NVARCHAR(30) NULL DEFAULT '',
		wAgentCName			NVARCHAR(30) NULL DEFAULT '',
		wGroupNo			NVARCHAR(15) NULL DEFAULT '',
		wAgentNo			NVARCHAR(20) NULL DEFAULT ''
	)


	if(@pIOUType = 'IOU') 
	BEGIN
		declare @sYearMth varchar(6), @sDefaltMainCompNo int

		 -- Get AgentLevel List
		SET @sDefaltMainCompNo=(SELECT wCompNo FROM mCompany WHERE wMain=1)
		SELECT @sYearMth=wYear+wMonth FROM mSettlePeriod WHERE wCompNo = @sDefaltMainCompNo And CONVERT(DATE, GETDATE()) between wStartDate And wEndDate 
		
		INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,
					wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
			SELECT mAgl.wAgentCodeIn,mAgl.wLvlAgentCodeIn,mAgl.wAgentLevel,0,0,0,0,0,isnull(mAg.wIOUContractNo,'') as wIOUContractNo,mAg.wAgentCode_Display,
				   mAg.wCName,mAg.wGroupNo,mAg.wAgentNo
			FROM  mAgentLevel mAgl
				INNER JOIN mAgent mAg ON mAgl.wLvlAgentCodeIn = mAg.wAgentCodeIn
			WHERE mAgl.wAgentCodeIn = @pAgentCodeIn 
					--or  @pAgentCodeIn = mAgl.wLvlAgentCodeIn 
					AND (mAgl.wEffectYearMth <= @sYearMth And (mAgl.wExpireYearMth ='' Or mAgl.wExpireYearMth >= @sYearMth))
					AND (isnull(mAg.wInternalUse,'') = '' and mAg.wType = 'AGENT') --過數卡及授權人 and wInternalUse = 'Y'  不顯示 
					AND mAg.wLineGrp not in (select wLineGrp from mcompanylinegrp where wLineGrp !='' and wExpireYearMth='')
--select * from #UpperLineCreditIOUContractNo return;

		  --When Edit Record of marker
		  if (@pRowID != 0)
		  BEGIN
			Declare @pIOUContractNoAgentCodeIn varchar(14) 
			SET @pIOUContractNoAgentCodeIn = (SELECT wIOUContractNoAgentCodeIn from eIOUTran Where RowID = @pRowID)

			if ((SELECT count(*) from #UpperLineCreditIOUContractNo WHERE wLvlAgentCodeIn = @pIOUContractNoAgentCodeIn) = 1)
			BEGIN
			  --if upper agent is not moved
			  UPDATE u SET  u.wAgentIOUContractNo =  e.wIOUContractNo
			  FROM #UpperLineCreditIOUContractNo u
			  INNER JOIN eIOUTran e on e.wIOUContractNoAgentCodeIn = u.wLvlAgentCodeIn
			  WHERE e.RowID = @pRowID
											 
			END
			ELSE
			BEGIN
			 -- if upper agnet is moved
				INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,
					wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
				SELECT e.wAgentCodeIn,e.wIOUContractNoAgentCodeIn,0,0,0,0,0,0,isnull(e.wIOUContractNo,'') as wIOUContractNo,m.wAgentCode_Display,m.wCName,wGroupNo,wAgentNo  
				FROM  eIOUTran e
				INNER JOIN mAgent m
				ON e.wIOUContractNoAgentCodeIn = m.wAgentCodeIn
				WHERE e.RowID = @pRowID
			END
		END
     --select * from #UpperLineCreditIOUContractNo return;
	 END
	 ------------
	 ELSE IF (@pIOUType = 'CASHIOU')
	 BEGIN
	 --To get the contract number from mAgent table
		DECLARE @pContractNoLen int,@p1stHypenPos int ,@p2ndHypenPos int
		DECLARE @p1stWord NVARCHAR(20),@p2ndWord NVARCHAR(20)
		DECLARE @pCashIOUContractNo NVARCHAR(50)
		DECLARE @pCashIOUContractNoSuffix bigint
		DECLARE @pGroupNo NVARCHAR(15)
		DECLARE @pAgentNo NVARCHAR(20)
		SET @pCashIOUContractNo = (SELECT  isnull(wCashIOUContractNo,'') as wCashIOUContractNo FROM  mAgent	WHERE wAgentCodeIn = @pAgentCodeIn)
		SET @pGroupNo = (SELECT  isnull(wGroupNo,'') as wGroupNo FROM  mAgent WHERE wAgentCodeIn = @pAgentCodeIn)
		SET @pAgentNo = (SELECT  isnull(wAgentNo,'') as wAgentNo FROM  mAgent WHERE wAgentCodeIn = @pAgentCodeIn)

		if (isnull(@pCashIOUContractNo,'') != '')
		BEGIN
			SET @p1stHypenPos = (SELECT CHARINDEX('-', @pCashIOUContractNo))
			SET @p2ndHypenPos = Len(@pCashIOUContractNo) - (SELECT CHARINDEX('-', REVERSE(@pCashIOUContractNo))) + 1
			SET @p1stWord = substring(@pCashIOUContractNo,(@p1stHypenPos+1),(@p2ndHypenPos-(@p1stHypenPos+1)))
			SET @p2ndWord = substring(@pCashIOUContractNo,(@p2ndHypenPos+1),(len(@pCashIOUContractNo)-(@p2ndHypenPos)))
			SET @pCashIOUContractNoSuffix = CONVERT(int,@p2ndWord)
		END

		if(@pAction = 'I')
		BEGIN
			if (isnull(@pCashIOUContractNo,'') = '')
			BEGIN
				--CashIOUContractNo start from 1
				SET @pCashIOUContractNoSuffix = 1;
				UPDATE mAgent set wCashIOUContractNo = (@pGroupNo + @pAgentNo + '-' + 'LACM' + '-' + LTRIM(RTRIM(CONVERT(nvarchar,@pCashIOUContractNoSuffix))))
				WHERE rowID = @pAgentCodeIn;
			END 
			ELSE
			BEGIN
				DECLARE @ISENABLE NVARCHAR(5)
				SET @ISENABLE = (SELECT wValue from mSysTable WHERE wItemCode = 'IS_ENABLE_CASHCONTRACTNO')
				if (@ISENABLE = 'Y')
				BEGIN
					
					SET @pCashIOUContractNoSuffix = CONVERT(int,@p2ndWord)
					UPDATE mAgent set wCashIOUContractNo = (@pGroupNo + @pAgentNo + '-' + @p1stWord + '-' + LTRIM(RTRIM(CONVERT(nvarchar,@pCashIOUContractNoSuffix + 1))) )
					Where rowID = @pAgentCodeIn
				END
			END
			
			INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,
					wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
			SELECT wAgentCodeIn,wAgentCodeIn,0,0,0,0,0,0,isnull(wCashIOUContractNo,'') as wCashIOUContractNo,wAgentCode_Display,wCName,wGroupNo,wAgentNo 
			FROM  mAgent
			WHERE RowID = @pAgentCodeIn		
--select * from #UpperLineCreditIOUContractNo return;
		END
		ELSE IF (@pAction = 'E')--for EDit
		BEGIN
			DECLARE @pTempContractNo nvarchar(50)
			SET @pTempContractNo = (SELECT wIOUContractNo from eIOUTran where RowID = @pRowID)

			INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,
				wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
			SELECT e.wAgentCodeIn,e.wAgentCodeIn,0,0,0,0,0,0,isnull(e.wCashIOUContractNo,'') as wCashIOUContractNo,m.wAgentCode_Display,m.wCName,wGroupNo,wAgentNo  
			FROM  eIOUTran e
			INNER JOIN mAgent m
			ON e.wAgentCodeIn = m.wAgentCodeIn
			WHERE e.RowID = @pRowID
		END
		ELSE IF (@pAction = 'D') --for DELTE
		BEGIN
			--to get the record of wCashIOUContractNo from eCreditTran
			DECLARE @pTempCashIOUContractNo NVARCHAR(50)
			DECLARE @pTempContractNoLen int,@pTemp1stHypenPos int ,@pTemp2ndHypenPos int
			DECLARE @pTemp1stWord NVARCHAR(20),@pTemp2ndWord NVARCHAR(20)
			DECLARE @ptempCashIOUContractNoSuffix bigint
			SET @pTempCashIOUContractNo = (SELECT wCashIOUContractNo FROM eIOUTran WHERE RowID =  @pRowID)
			SET @pTemp1stHypenPos = (SELECT CHARINDEX('-', @pTempCashIOUContractNo))
			SET @pTemp2ndHypenPos = Len(@pTempCashIOUContractNo) - (SELECT CHARINDEX('-', REVERSE(@pTempCashIOUContractNo))) + 1
			SET @pTemp1stWord = substring(@pTempCashIOUContractNo,(@pTemp1stHypenPos+1),(@pTemp2ndHypenPos-(@pTemp1stHypenPos+1)))
			SET @pTemp2ndWord = substring(@pTempCashIOUContractNo,(@pTemp2ndHypenPos+1),(len(@pTempCashIOUContractNo)-(@pTemp2ndHypenPos)))
			SET @ptempCashIOUContractNoSuffix = CONVERT(int,@pTemp2ndWord)

			if (@ptempCashIOUContractNoSuffix >= @pCashIOUContractNoSuffix)
			BEGIN
				UPDATE mAgent set wCashIOUContractNo = (@pGroupNo + @pAgentNo + '-' + @pTemp1stWord + '-' + LTRIM(RTRIM(CONVERT(nvarchar,(@ptempCashIOUContractNoSuffix - 1)))))
				where rowID = @pAgentCodeIn
			END

			--use the same tempTable 
			INSERT INTO #UpperLineCreditIOUContractNo(wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel,
				wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo)
			SELECT wAgentCodeIn,wAgentCodeIn,0,0,0,0,0,0,isnull(wCashIOUContractNo,'') as wCashIOUContractNo,wAgentCode_Display,wCName ,wGroupNo,wAgentNo 
			FROM  mAgent
			WHERE wAgentCodeIn = @pAgentCodeIn
		END
	END
	
	 --select * from #UpperLineCreditIOUContractNo return;
	--To get the agentCodeIn preSet credit Amount
	UPDATE u SET u.wCreditBal =  isnull(e.wCreditAmt,0) ,
				 u.wCapitalBal = isnull(e.wCapitalAmt,0),
				 u.wMthInterestBal = isnull(e.wMthInterestAmt,0),
				 u.wMasterCasinoCreditBal =  isnull(e.wMasterCasinoCreditAmt,0),
				 u.wCreditCapitalBal =  isnull(e.wCreditCapitalAmt,0)
	 FROM  #UpperLineCreditIOUContractNo u
	 LEFT JOIN eCreditTran e on u.wLvlAgentCodeIn = e.wAgentCodeIn
	 WHERE e.wStatus = 'O' and (isnull(e.wCreditAmt,0) != 0 or isnull(e.wCapitalAmt,0) != 0 or isnull(e.wMthInterestAmt,0) != 0 
								or isnull(e.wMasterCasinoCreditAmt,0) != 0 or isnull(e.wCreditCapitalAmt,0) != 0 )	

	-- select * from #UpperLineCreditIOUContractNo return;
	if (@pIOUType = 'IOU')
	BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY wAgentLevel) AS RowID, wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel ,
					wCreditBal,wCapitalBal,wMthInterestBal,wMasterCasinoCreditBal,wCreditCapitalBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo
		from #UpperLineCreditIOUContractNo 
		where (isnull(wCreditBal,0) != 0 or isnull(wCapitalBal,0) != 0 or isnull(wMthInterestBal,0) != 0 or isnull(wMasterCasinoCreditBal,0) != 0 or 
				isnull(wCreditCapitalBal,0) != 0 )
				and isnull(wAgentIOUContractNo,'') != '' order by wAgentLevel
	 END
	 else if (@pIOUType = 'CASHIOU')
	 BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY wAgentLevel) AS RowID, wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel ,wCreditBal,wAgentIOUContractNo,wAgentCode_Display,wAgentCName,wGroupNo,wAgentNo
		from #UpperLineCreditIOUContractNo  order by wAgentLevel
	 END

	 IF OBJECT_ID('tempdb..#UpperLineCreditIOUContractNo') IS NOT NULL
		DROP TABLE #UpperLineCreditIOUContractNo

END




GO
