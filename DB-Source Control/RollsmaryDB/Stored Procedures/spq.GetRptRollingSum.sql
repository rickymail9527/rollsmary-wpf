SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRollingSum]
(

/* 
 轉碼總報表

 Note :
 if ShowSubLevel is 'Y' must input the agentcode
 
 if AgentLevel = 0 ,
 - allow to select AgentCode
 -   AgentCode not allow empty
 - ShowSubLevel allow N & Y

 if AgentLevel is 1 or 2
 - allow to select AgentCode
 - showSubLevel must be 'G'

 if AgentLevel is 3 or 4
 - allow to select AgentCode
 - showSubLevel can be 'N' or 'G'
*/

-- AgentLevel =0
 -- exec [spq].[GetRptRollingSum] 0, '', '', 'N', '55', '', '', '202305', 0, 'N', 'ZU', 'Y','', '', 'N'
 -- exec [spq].[GetRptRollingSum] 0, '', '', 'N', '21', '', '', '201405', 0, 'N', 'ZU', 'Y','', ''
 -- exec [spq].[GetRptRollingSum] 0, '', '', 'N', '55', '05/01/2023', '05/26/2023', '', 0, 'Y', '', 'Y','T','N'
 -- exec [spq].[GetRptRollingSum] 0, '1000010180', '', 'Y', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95,30,33,34,36,37,38,35,31,96', null, null, '201410', 0, 'Y', '', 'Y','N'
 -- exec [spq].[GetRptRollingSum] 0, '', '', 'N', '10,40,50,90,27,16,86,19,21,24,22,60,70,18,61,15,23,25,26,80,28,85,62,95', null, null, '201410', 0, 'N', '', 'Y', 'Y', '', 'HKD', 'mac01', '', ''

-- AgentLevel >0 
 -- exec [spq].[GetRptRollingSum] 3, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '', 0, 'Y', '', 'Y'
 -- exec [spq].[GetRptRollingSum] 3, '1000033701', '', 'G', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', null, null, '201301', 0, 'Y', '', 'N'
 -- exec [spq].[GetRptRollingSum] 7, '', '', 'N', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '08/31/2012', '09/29/2012', '201301', 0, 'Y', '', 'Y'
 -- exec [spq].[GetRptRollingSum] 1, '', 'Z', 'G', '16', '', '', '201501', 0, 'Y', '', 'Y', '', '', 'mac01', 'A'

 --EXEC [spq].[GetRptRollingSum] 0, '', '', 'N', '10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95,30,33,34,36,37,38,35,31,96','', NULL, NULL, '201510', 0, 'N', '', 'N', 'N', '','','','A', '','','','','Y'

 /*
  declare @sCompNoXML xml
  set @sCompNoXML=convert(xml,N'<DataSet><Record wCompNo="10"/><Record wCompNo="10"/><Record wCompNo="62"/><Record wCompNo="18"/><Record wCompNo="61"/><Record wCompNo="70"/></DataSet>')
  declare @sCageXML xml
  set @sCageXML=convert(xml,N'<DataSet><Record wCageCodeIn="1000000001"/><Record wCageCodeIn="1000000002"/><Record wCageCodeIn="6200000001"/><Record wCageCodeIn="1800000001"/><Record wCageCodeIn="6100000001"/><Record wCageCodeIn="7000000001"/></DataSet>')
  EXEC spq.GetRptRollingSum 
   @pAgentLevel = 0, -- int
   @pAgentCodeIn = '', -- varchar(14)
   @pShowLineGrp = N'', -- nvarchar(10)
   @pShowSubLevel = 'Y', -- varchar(1)
   @pCompNoXML = @sCompNoXML,
   @pCageXML = @sCageXML, 
   @pFromDate = null, -- datetime
   @pToDate = null, -- datetime
   @pYearMth = '201510', -- varchar(6)
   @pRollingAmt = NULL, -- numeric
   @pIncludeOthLineGrp = 'N', -- varchar(1)
   @pLineGrp = N'', -- nvarchar(10)
   @pGroupByCardCode = 'N', -- varchar(1)
   @pGroupByMType = 'N', -- varchar(1)
   @pShowTour = '', -- varchar(1)
   @pRtnCur = 'HKD', -- varchar(3)
   @pLocationGrp = 'mac01', -- varchar(15)
   @pChipType = '', -- varchar(1)
   @pChipCode = '', -- varchar(10)
   @pCurrCode = '', -- varchar(3)
   @pPlayType = '', -- varchar(10)
   @pCustType = '', -- varchar(1)
   @pIsCompAcc = 'N', -- varchar(1)
   @pIsSCMTelB = 'N', -- varchar(1)
   @pLang = 'zh-TW', -- varchar(5)
   @pIncludeInactiveAccount = 'N'  -- varchar(1)
 */
 
 @pAgentLevel  AS INT ,  -- 層 : 0 = 全部, 1 = 大股東, 2 = 股東組, 3 = 股東, 7 = 代理  (vwLevelSet)
 @pAgentCodeIn   AS VARCHAR(14),       -- (available if @pAgentLevel = 0 else set empty)
 @pShowLineGrp   as NVARCHAR(10),  -- 只顯示 one line Group (A-Z)
 @pShowSubLevel      AS VARCHAR(1),  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    @pCompNoXML   AS XML,
    --@pCompNo    VARCHAR(200) = NULL,
 @pCageXML   AS XML,
 --@pCageCodeIn   VARCHAR(2000) = NULL,
    @pFromDate   AS DATETIME = NULL,
 @pToDate   AS DATETIME = NULL,
 @pYearMth    as VARCHAR(6),
 @pRollingAmt  AS NUMERIC(18,4),
 @pIncludeOthLineGrp as VARCHAR(1),   -- Include Other Line Group Counter (Y/N)
 @pLineGrp    as NVARCHAR(10),
 @pGroupByCardCode AS VARCHAR(1),   -- Whether group by card code (Y) or not (N)
 @pGroupByMType  AS VARCHAR(1),   -- Whether group by M現金,海外本地現金出碼,數類 (Y) or not (N)
 @pShowTour   AS VARCHAR(1)='',  -- ''= 所有 / N = 非海外團 / T = 海外團 
 @pRtnCur   AS VARCHAR(3) = 'HKD',  -- HKD: 以港幣結算
 @pLocationGrp   as VARCHAR(15) = 'mac01',
 @pChipType   AS VARCHAR(1) = '',
 @pChipCode    as VARCHAR(10) = '',
 @pCurrCode    as VARCHAR(3) = '',
 @pPlayType   AS VARCHAR(10) = '',
 @pCustType   AS VARCHAR(1) = '',
 @pIsCompAcc   AS VARCHAR(1) = 'N',
 @pIsSCMTelB   AS VARCHAR(1) = 'N',
 @pAgentCodeIn_CompRelate AS VARCHAR(14) = '',
 @pIsSpecialCashAcc AS VARCHAR(1) = 'N',
 @pIsSpecialMAcc  AS VARCHAR(1) = 'N', 
 @pIsSpecAppMAcc  AS VARCHAR(1) = 'N', --2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項，  特批現金M戶口
 @pIsEasyBet   AS VARCHAR(1) = 'N', --2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項，  好E投
 @pLang    AS VARCHAR(5)='zh-TW',
 @pIsIncludeSecLine	AS VARCHAR(1) = 'N', --2018-10-19 OP#20931,優化轉碼報表連下線條件， 加CHECKBOX包下線連二線
 @pIncludeInactiveAccount AS			VARCHAR(1),
 @pIsExcludePropsChipAcctRolling AS VARCHAR(1) = 'N', --2019-04-10 R#57369,OP#56821,轉碼報表 5 份,加上一個CHECKBOX 叫 "不包括柴戶口轉碼",意思不顯示JJ88889, JJ88888 的轉碼數
 @pIncludeProgramRolling AS VARCHAR(1) = 'N', --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
 @pWithHiddenPlay AS VARCHAR(1)='N',		--OP#44929,保密玩, as not affect the return data set, only add the related flag upto #sRollTran
 @pIncludeStore AS VARCHAR(1)='N' --OP#604,新增包含內部卡
)
AS
BEGIN
 SET NOCOUNT ON
 DECLARE @sDocHandle INT;
 --DECLARE @pGroupByMType AS nvarchar(1) = 'N'
 DECLARE @sCompList TABLE
 (
  wCompNo Int
 );

 DECLARE @sCageList TABLE
    (
  wCageCodeIn VARCHAR(14) PRIMARY KEY
 )

 --dbml
 
  DECLARE @sRollList TABLE (
  RecType NVARCHAR(2),
  wCompNo INT,
  wCageCodeIn VARCHAR(14),
  wCompName NVARCHAR(30),
  wCompName_LANG NVARCHAR(50),
  wCageCName NVARCHAR(30),
  wCageCName_TT NVARCHAR(100),
  wAgentCodeIn VARCHAR(14),
  wAgentCode NVARCHAR(20),
  wAgentCode_Display NVARCHAR(30),
  wAgentCName NVARCHAR(50),
  wAgentType VARCHAR(15),
  wLineGrp NVARCHAR(10),
  wViewGrp NVARCHAR(10),
  wSort1 NVARCHAR(20),
  wSort2 NVARCHAR(20),
  wSort3 NVARCHAR(20),
  wIsMthInterestRoll VARCHAR(1) DEFAULT N'',
  wIsLocalCapital VARCHAR(1) DEFAULT N'',
  wShowType VARCHAR(3) DEFAULT N'',
  wTotRollAmt NUMERIC(22, 4) DEFAULT 0,
  wCashRollS NUMERIC(22, 4) DEFAULT 0,
  wCashRollC NUMERIC(22, 4) DEFAULT 0,
  wIOURoll NUMERIC(22, 4) DEFAULT 0,
  wCIOURoll NUMERIC(22, 4) DEFAULT 0,
  wMIOURoll NUMERIC(22, 4) DEFAULT 0,
  wCardCode NVARCHAR(5) DEFAULT N'',
  wCurrCode VARCHAR(3) DEFAULT '',
  wSettleCurrCode VARCHAR(3) DEFAULT '',
  wCustType VARCHAR(1) NULL DEFAULT '',
  wPlayType VARCHAR(10) NULL DEFAULT ''
  );
 --SELECT * FROM @sRollList;
 --RETURN  
 
 

 
 

 CREATE TABLE #sRollTran(
  wCompNo INT,
  wCageCodeIn VARCHAR(14),
  wAgentCodeIn VARCHAR(14),
  wTotRollAmt NUMERIC(22, 4),
  wCashRollS NUMERIC(22, 4),
  wCashRollC NUMERIC(22, 4),
  wIOURoll NUMERIC(22, 4),
  wCIOURoll NUMERIC(22, 4),
  wMIOURoll NUMERIC(22, 4),
  wCardCode NVARCHAR(5),
  wCurrCode VARCHAR(3),
  wSettleCurrCode VARCHAR(3),
  wIsMthInterestRoll VARCHAR(1),
  wIsLocalCapital VARCHAR(1),
  wShowType VARCHAR(3),
  wCustType VARCHAR(1),
  wPlayType VARCHAR(10),
  wChipCode VARCHAR(10),
  wTranNo VARCHAR(14),
  wIsHiddenPlay CHAR(1)
 )

 Create table #sRollList (
  wRowID int IDENTITY(1,1) NOT NULL,
  wCompNo int,
  wCageCodeIn VARCHAR(14),
  wAgentCodeIn varchar(14),
  wAgentCode nvarchar(20),
  wAgentCode_Display nvarchar(30),
  wAgentCName nvarchar(50),
  wAgentType nvarchar(15),
  wLineGrp nvarchar(10),
  wViewGrp nvarchar(10),
  wYearMth varchar(6),
  wDate datetime,  
        wTotRollAmt NUMERIC(22,4) default 0,
  wCashRollS NUMERIC(22,4) default 0,
  wCashRollC NUMERIC(22,4) default 0,
  wIOURoll NUMERIC(22,4) default 0,
  wCIOURoll NUMERIC(22,4) default 0,
  wMIOURoll NUMERIC(22,4) DEFAULT 0,
        wRecType varchar(2),
        wSort1 nvarchar(20),
  wSort2 nvarchar(20),
  wSort3 nvarchar(20),
  wCardCode varchar(5) default N'',
  wCurrCode varchar(3) NULL DEFAULT '',
  wSettleCurrCode VARCHAR(3) NULL DEFAULT '',
  wIsMthInterestRoll varchar(1) default N'',
  wIsLocalCapital varchar(1) default N'',
  wShowType varchar(3) default N'',
  wCustType varchar(1) DEFAULT N'',
  wPlayType varchar(5),
  wChipCode varchar(10)
 )

 Create table #sRollListResult (
  RecType NVARCHAR(2),
  wCompNo INT,
  wCageCodeIn VARCHAR(14),
  wAgentCodeIn VARCHAR(14),
  wAgentCode NVARCHAR(20),
  wAgentCode_Display NVARCHAR(30),
  wAgentCName NVARCHAR(50),
  wAgentType VARCHAR(15),
  wLineGrp NVARCHAR(10),
  wViewGrp NVARCHAR(10),
  wSort1 NVARCHAR(20),
  wSort2 NVARCHAR(20),
  wSort3 NVARCHAR(20),
  wIsMthInterestRoll VARCHAR(1) DEFAULT N'',
  wIsLocalCapital VARCHAR(1) DEFAULT N'',
  wShowType VARCHAR(3) DEFAULT N'',
  wTotRollAmt NUMERIC(22, 4) DEFAULT 0,
  wCashRollS NUMERIC(22, 4) DEFAULT 0,
  wCashRollC NUMERIC(22, 4) DEFAULT 0,
  wIOURoll NUMERIC(22, 4) DEFAULT 0,
  wCIOURoll NUMERIC(22, 4) DEFAULT 0,
  wMIOURoll NUMERIC(22, 4) DEFAULT 0,
  wCardCode NVARCHAR(5) DEFAULT N'',
  wCurrCode VARCHAR(3) DEFAULT '',
  wSettleCurrCode VARCHAR(3) DEFAULT '',
  wCustType VARCHAR(1) NULL DEFAULT '',
  wPlayType VARCHAR(10) NULL DEFAULT ''
 );

 Create table #sTmpLevelList (  
  wAgentCodeIn varchar(14),
  wLvlAgentCodeIn varchar(14),
  wShareLevel int,
  wLevel int
 )
 CREATE NONCLUSTERED INDEX IDX_AgentCodeIn ON #sTmpLevelList (wAgentCodeIn)
 
 Create table #sTmpLevelListOwn (  
  wAgentCodeIn varchar(14),
  wAgentCode nvarchar(20),
  wAgentCode_Display nvarchar(30),
  wAgentCName nvarchar(50),
  wSort1 nvarchar(20),
  wSort2 nvarchar(20),
  wSort3 nvarchar(20),
  wShareLevel int,
  wLineGrp nvarchar(10),
  wViewGrp nvarchar(10),
  wAgentType nvarchar(15)
 )
 CREATE NONCLUSTERED INDEX IDX_AgentCodeIn ON #sTmpLevelListOwn (wAgentCodeIn)

 CREATE TABLE #sCompAccLst (
  wAgentCodeIn VARCHAR(14)
 )
 
 CREATE TABLE #sSpecialCashAccLst (
  wAgentCodeIn VARCHAR(14)
 )

 CREATE TABLE #sSpecialMAccLst (
  wAgentCodeIn VARCHAR(14)
 )

 CREATE TABLE #sSpecAppMAccLst (
  wAgentCodeIn VARCHAR(14)
 )

 CREATE TABLE #sAgentTypeRatioLst
 (
  wAgentCodeIn varchar(14),
  wAgentCount int,
  wGamblersCount int,
  wAgentCapital numeric(22,4),
  wGamblersCapital numeric(22,4),
  wAgentType varchar(15)
 )

 CREATE TABLE #sPropsChipAcct
 (
	wAgentCodeIn VARCHAR(14)
 )

 CREATE TABLE #sTelebetTranAPlayBEX
 (
	AdmissionID BIGINT
 )

 --Create table #sCurrListTemp
 --   ( 
 -- wCurr nvarchar(10),
 -- wCName nvarchar(20),
 -- wEName nvarchar(20),
 -- wFxRate NUMERIC(18,4) default 0,
 -- wFxRateDivide numeric(18,4) default 0,
 -- wToCurr nvarchar(10)  
 --   );
 --Create table #sCurrList
 --   ( 
 -- wYearMth varchar(6),
 -- wCurr nvarchar(10),
 -- wCName nvarchar(20),
 -- wEName nvarchar(20),
 -- wFxRate NUMERIC(18,4) default 0,
 -- wFxRateDivide numeric(18,4) default 0,
 -- wToCurr nvarchar(10)  
 --   );
  
    Declare @sYear varchar(4), @sMonth varchar(2)
 DECLARE @sFromDate DATE, @sToDate DATE
    declare @sDefaultMainCompNo int, @sDefaultMainCage VARCHAR(14)

    Declare @taExcludeAgentLst table 
 (
  wRowID int IDENTITY(1,1) NOT NULL primary key,
  rCompNo   INT,
  rAgentCodeIn varchar(14),
  unique (rCompNo, rAgentCodeIn)
 ) 
 
 -------------------------------------------------------------------------------
    --Insert into @sCompList Select item from dbo.fnSplit(@pCompNo, ',');
 --Delete from @sCompList Where wCompNo is null;
 -------------------------------------------------------------------------------
 --Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    --Delete from @sCageList Where wCageCodeIn is NULL
 EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
     
 INSERT INTO
  @sCompList
 SELECT distinct
  * 
 FROM
  OPENXML (@sDocHandle, 'DataSet/Record', 1)
  WITH (
   wCompNo INT
     );

 EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCageXML;
     
 INSERT INTO
  @sCageList
 SELECT distinct
  * 
 FROM
  OPENXML (@sDocHandle, 'DataSet/Record', 1)
  WITH (
   wCageCodeIn VARCHAR(14)
     );
 
 -------------------------------------------------------------------------------
 --Handle Parameter is Empty eg. UO API
 SET @pIsCompAcc = (CASE WHEN ISNULL(@pIsCompAcc,'')='' THEN 'N' ELSE @pIsCompAcc END)
 SET @pIsSCMTelB = (CASE WHEN ISNULL(@pIsSCMTelB,'')='' THEN 'N' ELSE @pIsSCMTelB END)
 SET @pIsSpecialCashAcc = (CASE WHEN ISNULL(@pIsSpecialCashAcc,'')='' THEN 'N' ELSE @pIsSpecialCashAcc END)
 SET @pIsSpecialMAcc = (CASE WHEN ISNULL(@pIsSpecialMAcc,'')='' THEN 'N' ELSE @pIsSpecialMAcc END)
 SET @pIsSpecAppMAcc = (CASE WHEN ISNULL(@pIsSpecAppMAcc,'')='' THEN 'N' ELSE @pIsSpecAppMAcc END)
 SET @pIsEasyBet = (CASE WHEN ISNULL(@pIsEasyBet,'')='' THEN 'N' ELSE @pIsEasyBet END)
 SET @pIsIncludeSecLine = (CASE WHEN ISNULL(@pIsIncludeSecLine,'')='' THEN 'N' ELSE @pIsIncludeSecLine END)
 SET @pIsExcludePropsChipAcctRolling = (CASE WHEN ISNULL(@pIsExcludePropsChipAcctRolling,'')='' THEN 'N' ELSE @pIsExcludePropsChipAcctRolling END)

 INSERT INTO #sPropsChipAcct(wAgentCodeIn)
 SELECT wValue
 FROM dbo.mSysTable 
 WHERE wItemCode IN ('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') --JJ88888 和 JJ88889

 --Handle No Cage Input from API Problem
 IF NOT EXISTS (SELECT 1 from @sCageList where wCageCodeIn != '')  
 BEGIN
  INSERT INTO @sCageList
  SELECT distinct ca.wCageCodeIn
  from dbo.mCage ca
  INNER JOIN @sCompList sc ON sc.wCompNo = ca.wCompNo
 END 
    -------------------------------------------------------------------------------

 Declare @sLocationGrp varchar(15)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
 SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wCompNo In (Select wCompNo From @sCompList))
    SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
 SET @sDefaultMainCage = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sDefaultMainCompNo)
 IF (@pFromDate IS NOT NULL)
 BEGIN
  SET @sFromDate = convert(date, @pFromDate)
 END
 IF (@pToDate IS NOT NULL)
 BEGIN
  SET @sToDate = convert(date, @pToDate)
 END 
    
    IF (@pIncludeOthLineGrp = 'N') begin
  Insert into @taExcludeAgentLst (rAgentCodeIn,rCompNo)
   select rAgentCodeIn, rCompNo FROM dbo.fnCounterExcludeLineGrpByStr((SELECT stuff( (SELECT ','+ CONVERT(varchar(15),c.wCompNo)
               FROM @sCompList c
               FOR XML PATH(''), TYPE).value('.', 'varchar(200)'),1,1,'')))
 END
 
 -------------------------------------------------------------------------------
 Declare @sYearMth varchar(6)
 if (@pYearMth <> '') begin
  Set @sYearMth = @pYearMth;
 end
 else begin
  Select @sYearMth=wYear+wMonth from mSettlePeriod Where wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCage And @sToDate between wStartDate And wEndDate
 end
 
 -- SHR_MODE ---------------------------------------------------------------- 
 Declare @sSHRInterfaceOn VARCHAR(1) = 'N' 
    DECLARE @sSHRMode VARCHAR(1) = 'N'
    SELECT @sSHRMode = wValue FROM mSysTable WHERE wItemCode = 'SHR_MODE' AND wType = 'COMP_CTRL'     
 --
 IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' Or (@pAgentLevel=1 AND @sSHRMode = 'Y') BEGIN
  SET @sSHRInterfaceOn = 'Y';
 END
    ----------------------------------------------------------------------------
 declare @sCompAll nvarchar(30)=N'集團'
 if (isnull(@pLang,'') !='')
 begin
  select top 1 @sCompAll=wValue from mRptLang where wFieldName='txtCompAll' and wLang=@pLang
 end
    ----------------------------------------------------------------------------
 if @pAgentLevel = 0 begin
  Insert into #sTmpLevelList
   --Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wShareLevel, 0 as mAgentLevel
   --From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
   -- --Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
   -- where
   -- ((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
   -- (@pShowSubLevel In ('Y','G')))

  SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn, mal.wShareLevel, 0
  FROM mAgentLevel mal
  WHERE 
   wEffectYearMth <= @sYearMth
   AND (
    wExpireYearMth = ''
    OR wExpireYearMth >= @sYearMth
    )
   AND (mal.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
   AND ((@pShowSubLevel = 'N' And mal.wAgentCodeIn = mal.wLvlAgentCodeIn) Or
    (@pShowSubLevel In ('Y','G')))

  Insert #sTmpLevelListOwn
   Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp, m.wAgentType
    From mAgentLevel vs
     Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
    Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
      vs.wAgentCodeIn = vs.wLvlAgentCodeIn
 end
 else begin
  Insert into #sTmpLevelList
   --Select vs.wAgentCodeIn, vs.wLvlAgentCodeIn, 0, wLevel
   --From dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'Y','',@pAgentCodeIn,@pAgentLevel,'Y') vs 
   -- --Left Join mAgent ag on ag.wAgentCodeIn=vs.wAgentCodeIn
   -- where wLevel = @pAgentLevel And
   -- ((@pShowSubLevel = 'N' And vs.wAgentCodeIn = vs.wLvlAgentCodeIn) Or
   -- (@pShowSubLevel In ('Y','G')))

   SELECT mal.wAgentCodeIn, mal.wLvlAgentCodeIn, 0, mal.wAgentLevel
   FROM mAgentLevel mal
   WHERE 
    wEffectYearMth <= @sYearMth
    AND (
     wExpireYearMth = ''
     OR wExpireYearMth >= @sYearMth
     )
    AND (mal.wLvlAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
    AND wAgentLevel = @pAgentLevel
    AND ((@pShowSubLevel = 'N' And mal.wAgentCodeIn = mal.wLvlAgentCodeIn) Or
     (@pShowSubLevel In ('Y','G')))

  Insert #sTmpLevelListOwn
   Select vs.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, vs.wShareLevel, m.wLineGrp, m.wViewGrp, m.wAgentType
    From mAgentLevel vs
     Left Join mAgent m on m.wAgentCodeIn = vs.wAgentCodeIn 
    Where (vs.wEffectYearMth <= @sYearMth And (vs.wExpireYearMth ='' Or vs.wExpireYearMth >= @sYearMth)) And
      vs.wAgentCodeIn = vs.wLvlAgentCodeIn

 end

--select * from #sTmpLevelList;return;
--SELECT * FROM #sRollList
--PRINT 'A'

---------------------------------------------------------------
 -- OP#604 包含內部卡
 IF(@pIncludeStore = 'Y')
	 BEGIN
		Insert INTO #sTmpLevelList
		SELECT  m.wAgentCodeIn, 0, m.wShareLevel, m.wAgentLevel
		FROM dbo.mAgent m
		WHERE m.wType IN ('STORE', 'STOREC')
		
		INSERT INTO #sTmpLevelListOwn
		Select m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, m.wShareLevel, m.wLineGrp, m.wViewGrp, m.wAgentType
		From mAgent m
		WHERE m.wType IN ('STORE', 'STOREC')
		 
	 END



---------------------------------------------------------------
--Add company account list in temp table.
 INSERT INTO #sCompAccLst (wAgentCodeIn)
 SELECT mac.wValue
 FROM dbo.mAgentCategory mac
 WHERE mac.wType = 'COMP_ACC'
  AND mac.wYearMth = @sYearMth

--Add special cash account list in temp table.
 INSERT INTO #sSpecialCashAccLst (wAgentCodeIn)
 SELECT mac.wValue
 FROM dbo.mAgentCategory mac
 WHERE mac.wType = 'SPECIAL_CASH_ACC'

--Add special m account list in temp table.
 INSERT INTO #sSpecialMAccLst (wAgentCodeIn)
 SELECT mac.wValue
 FROM dbo.mAgentCategory mac
 WHERE mac.wType = 'SPECIAL_M_ACC'

--2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項，  特批現金M戶口
 INSERT INTO #sSpecAppMAccLst (wAgentCodeIn)
 SELECT mac.wValue
 FROM dbo.mAgentCategory mac
 WHERE mac.wType = 'SPECAPP_M_ACC'

 --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
 INSERT INTO #sTelebetTranAPlayBEX(AdmissionID)
 SELECT tt.AdmissionID
 FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
 INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
 INNER JOIN dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
 INNER JOIN dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
 WHERE ebpta.wRatio = 0
 GROUP BY tt.AdmissionID;

 --DECLARE @sUseArch VARCHAR(1)
 --SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@sFromDate, '1900-01-01'))

 DECLARE @sTable VARCHAR(50),
    @sDateTime VARCHAR(20),
    @sUseArchTelebetTran VARCHAR(1),
    @sUseArchRollTran VARCHAR(1);

  SET @sTable = 'eTelebetTran';
  SET @sDateTime = ISNULL(@sFromDate, '1900-01-01');
  EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
                      @pDateTime = @sDateTime,  -- varchar(20)
       @pUseArch = @sUseArchTelebetTran OUTPUT; --varchar(1)

  SET @sTable = 'eRollTran';
  SET @sDateTime = ISNULL(@sFromDate, '1900-01-01');
  EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
                              @pDateTime = @sDateTime, -- varchar(20)
         @pUseArch = @sUseArchRollTran OUTPUT; --varchar(1)

 if @pYearMth <> '' begin
  -- All RollTranDtl 
  ;WITH cteAllRollTranDtl AS
  (
	   Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
	   wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wSettleCurrCode
	   from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
	   UNION ALL
	   Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
	   wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wSettleCurrCode
	   from dbo.eRollTranDtl WITH (nolock)
  )
  SELECT rtd.* INTO #sAllRollTranDtlByPeriod
  FROM cteAllRollTranDtl rtd WITH (nolock) 
  inner Join #sTmpLevelList v on v.wAgentCodeIn = rtd.wAgentCodeIn 
  WHERE rtd.wCompNo in (select wCompNo from @sCompList)
  AND (rtd.wYear = @sYear And rtd.wMonth = @sMonth)

  ;WITH cteAllRollTran AS
  (
   Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType, wTelbSessionID
   , wCompNo, wCardCode, wSettleCurrCode, wIsHiddenPlay
   from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
   AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
   
   UNION ALL
   Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType, wTelbSessionID
   , wCompNo, wCardCode, wSettleCurrCode,wIsHiddenPlay
   from dbo.eRollTran WITH (nolock)
   WHERE ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
  ),
  cteAllRollTranDtlForeign AS (
    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
    UNION ALL
    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
  ),cteAllTelebetTran AS (
    SELECT ett.RowID,ett.wSessionID FROM dbo.eTelebetTran AS ett
    UNION ALL
    SELECT vtt.RowID,vtt.wSessionID FROM arch.vwTelebetTran AS vtt WHERE @sUseArchTelebetTran = 'Y'
  )
  SELECT DISTINCT rt.* INTO #sAllRollTranByPeriod --2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項 #sAllRollTranByPeriod已經Filter了條件了，後面的所有條件都是inner join，所以後面不需要再加Filter
  FROM cteAllRollTran rt
  inner join #sAllRollTranDtlByPeriod rtd ON rt.wTranNo = rtd.wTranNo
  LEFT JOIN cteAllTelebetTran att ON att.wSessionID = rt.wTelbSessionID -- 2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項，  eTelebetTran有記錄就代表是 好E投
  LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
  WHERE rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
  And (@pShowTour ='' or 
   (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
   (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
  AND (@pChipType = '' OR 
   (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR --注意，這裡只是Filter用，暫時select出來的wShowType不變先，因為後面也有判斷
   (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --注意，這裡只是Filter用，暫時select出來的wShowType不變先，因為後面也有判斷
  AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
  AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
  AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
  AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
  AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
  AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
  AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
  AND (@pIsSpecAppMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT samal.wAgentCodeIn FROM #sSpecAppMAccLst samal)))
  AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
  AND (@pIsEasyBet = 'N' OR att.RowID IS NOT NULL)
  AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y') --OP#44929,保密玩
    
  if @pAgentLevel = 0 begin
   -- 顯示所有
   ;WITH cteAllRollTranDtlForeign AS (
    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
    UNION ALL
    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
       ),
   cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
     INNER JOIN #sAllRollTranDtlByPeriod sartdbp ON sartdbp.RowID = ertdr.wReferRID
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr 
     INNER JOIN #sAllRollTranDtlByPeriod sartdbp ON sartdbp.RowID = vrtdr.wReferRID
     WHERE @sUseArchRollTran = 'Y'
       )
   INSERT INTO #sRollTran
    (
        wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo,wIsHiddenPlay
    )
    Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
     Sum(CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
     Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN  rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
     Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
     Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
     rt.wCardCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
     wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
     wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
     wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
     wCustType = ISNULL(rt.wCustType,''),
     wPlayType = ISNULL(rt.wPlayType,''),
     wChipCode = ISNULL(rt.wChipCode,''),
     rt.wTranNo,
	 rt.wIsHiddenPlay--OP#44929,保密玩
    From #sAllRollTranDtlByPeriod rd
     inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn 
     inner Join #sAllRollTranByPeriod rt on rt.wTranNo = rd.wTranNo
     inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
     INNER JOIN @sCompList scl ON scl.wCompNo = rd.wCompNo
     INNER JOIN @sCageList scl2 ON scl2.wCageCodeIn = rd.wCageCodeIn
	 LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
    Where rd.wYear = @sYear And rd.wMonth = @sMonth
      and (@pShowTour ='' or 
            (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
         (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
      AND (@pChipType = '' OR 
        (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL)) ) OR --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
       (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
      AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
      AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
      AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
      AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
      AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
      AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
      AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
    Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, 
     rt.wCardCode, rt.wCurrCode,rd.wSettleCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
   ---
   ;with RollSum as (
    SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
    Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    FROM #sRollTran
    Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
   )
   Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp, wViewGrp,
     wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode, wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
    Select rs.wCompNo, rs.wCageCodeIn,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentType ELSE m.wAgentType END) AS wAgentType,
     m.wLineGrp, m.wViewGrp,
     rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,rs.wMIOURoll,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
     rs.wCardCode,
     rs.wCurrCode,
     rs.wSettleCurrCode,
     wIsMthInterestRoll,
     wIsLocalCapital,
     wShowType,
     rs.wCustType,
     rs.wPlayType,
     rs.wChipCode 
    From RollSum rs
     inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn
     Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
     Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn
    Where (@pShowLineGrp='' or (m2.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
     AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
     AND (v.wShareLevel is null or v.wShareLevel=m.wShareLevel OR @pIsIncludeSecLine = 'Y') --2018-10-19 OP#20931,優化轉碼報表連下線條件， 加CHECKBOX包下線連二線

--select 1, * from #sRollList
  end
  -- for case of AgentLevel > 0
  else begin
   -- 不包括下線
   if @pShowSubLevel ='N' begin
    --;with RollSum as (
    WITH cteAllRollTranDtlForeign AS (
        SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
        UNION ALL
        SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
        ),
    cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
        )
    INSERT INTO #sRollTran
    (
        wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo,wIsHiddenPlay
    )
    Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
     Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip  ELSE  rr.wRollRatio END) as wTotRollAmt,
     Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
     Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
     Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
     rt.wCardCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
     wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
     wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
     wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
     wCustType = ISNULL(rt.wCustType,''),
     wPlayType = ISNULL(rt.wPlayType,''),
     wChipCode = ISNULL(rt.wChipCode,''),
     rt.wTranNo,
	 rt.wIsHiddenPlay--OP#44929,保密玩
    From #sAllRollTranDtlByPeriod rd
     inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn  
     inner Join #sAllRollTranByPeriod rt on rt.wTranNo = rd.wTranNo
     inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
     inner join mCompany mc on rd.wCompNo = mc.wCompNo
     INNER JOIN dbo.mCage mca ON rd.wCageCodeIn = mca.wCageCodeIn
	 LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
    Where rd.wYear = @sYear And rd.wMonth = @sMonth
      AND rd.wCompNo in (select wCompNo from @sCompList)
      AND rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
      and (@pShowTour ='' or 
           (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
        (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
      AND (@pChipType = '' OR 
       (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
      AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
      AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
      AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
      AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
      AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
      AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
      AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
    Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, --rd.wYear, rd.wMonth, 
     rt.wCardCode, rt.wCurrCode, rd.wSettleCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
    ---
    ;with RollSum as (
     SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
     Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode, wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
     FROM #sRollTran
     Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode, wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    )
    Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp, wViewGrp,
      wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode, wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
     Select rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wAgentType, m.wLineGrp, m.wViewGrp,
      rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,rs.wMIOURoll,
      m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,rs.wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
      rs.wCustType, rs.wPlayType, rs.wChipCode 
     From RollSum rs 
      inner join #sTmpLevelList v on v.wAgentCodeIn=rs.wAgentCodeIn
      Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
     Where 
      (@pShowLineGrp='' or (m.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
      AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)

   end
   -- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
   else if @pShowSubLevel ='G' BEGIN
     WITH cteAllRollTranDtlForeign AS (
        SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
        UNION ALL
        SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
         ),
     cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
         )
     INSERT INTO #sRollTran
     (
         wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo,wIsHiddenPlay
     )
     Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, 
      Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
      Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
      Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
      Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
      rt.wCardCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
      wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
      wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
      wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      wCustType = ISNULL(rt.wCustType,''),
      wPlayType = ISNULL(rt.wPlayType,''),
      wChipCode = ISNULL(rt.wChipCode,''),
      rt.wTranNo,
	  rt.wIsHiddenPlay--OP#44929,保密玩
     From #sAllRollTranDtlByPeriod rd
      inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn 
      inner Join #sAllRollTranByPeriod rt on rt.wTranNo = rd.wTranNo
      inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
      inner join mCompany mc on rd.wCompNo = mc.wCompNo
      INNER JOIN dbo.mCage mca ON rd.wCageCodeIn = mca.wCageCodeIn
	  LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
     Where rd.wYear = @sYear And rd.wMonth = @sMonth
      AND rd.wCompNo in (select wCompNo from @sCompList)
      AND rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
      and (@pShowTour ='' or 
            (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from eRollTranDtlForeign)) or
         (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from eRollTranDtlForeign)) )
      AND (@pChipType = '' OR 
        (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
       (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL)))) --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
      AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
      AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
      AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
      AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
      AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
      AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
      AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
     Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, 
      rt.wCardCode, rt.wCurrCode, rd.wSettleCurrCode, rt.wCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
    ---
    ;with RollSum as (
     SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
     Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
     FROM #sRollTran
     Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    )
    Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,wAgentType, wLineGrp, wViewGrp,
      wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode )
     Select rs.wCompNo, rs.wCageCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wAgentType, m.wLineGrp, wViewGrp,
      rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,rs.wMIOURoll,
      m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode,rs.wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
      rs.wCustType, rs.wPlayType, rs.wChipCode
     From RollSum rs
      inner join #sTmpLevelList v on v.wAgentCodeIn=rs.wAgentCodeIn
      Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn
     Where 
      (@pShowLineGrp='' or (m.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
      AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
   end
            
   -- SHR_MODE ----------------------------------------------------------------
   -- Regroup the Amount by mAgentGroup
   --IF @pAgentLevel = 1 AND @sSHRMode = 'Y' BEGIN  
   -- SELECT
   --  r.wCompNo, 
   --  ISNULL(ag.wAgentCodeIn_Grp, r.wAgentCodeIn) AS wAgentCodeIn,
   --  wAgentCode = ISNULL(a.wAgentCode, r.wAgentCode), 
   --  wAgentCode_Display = ISNULL(a.wAgentCode_Display, r.wAgentCode_Display), 
   --  wAgentCName = ISNULL(a.wCName, r.wAgentCName), 
   --  wLineGrp = ISNULL(a.wLineGrp, r.wLineGrp),
   --                 wTotRollAmt = SUM(wTotRollAmt),
   --  wCashRollS = SUM(wCashRollS), wCashRollC = SUM(wCashRollC), 
   --  wIOURoll = SUM(wIOURoll), wCIOURoll = SUM(wCIOURoll), 
   --  wSort1 = ISNULL(a.wSort1, r.wSort1), 
   --  wSort2 = ISNULL(a.wSort2, r.wSort2), 
   --  wSort3 = ISNULL(a.wSort3, r.wSort3)
   -- INTO
   --  #sRollListTmp
   -- FROM
   --  #sRollList r
   -- LEFT JOIN
   --  mAgentGroup ag ON r.wAgentCodeIn = ag.wAgentCodeIn
   -- LEFT JOIN
   --  mAgent a ON ag.wAgentCodeIn_Grp = a.wAgentCodeIn
   -- GROUP BY
   --  ISNULL(ag.wAgentCodeIn_Grp, r.wAgentCodeIn),
   --  r.wCompNo, ISNULL(a.wAgentCode, r.wAgentCode), ISNULL(a.wAgentCode_Display, r.wAgentCode_Display), 
   --  ISNULL(a.wCName, r.wAgentCName), ISNULL(a.wLineGrp, r.wLineGrp),
   --  ISNULL(a.wSort1, r.wSort1), ISNULL(a.wSort2, r.wSort2), ISNULL(a.wSort3, r.wSort3)
    
   -- SELECT  * FROM #sRollListTmp order by wsort1, wsort2, wsort3;
   -- RETURN;
    
   -- TRUNCATE TABLE #sRollList;
   -- INSERT INTO #sRollList (wCompNo, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wLineGrp, 
   --   wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll, wSort1, wSort2, wSort3) 
   -- SELECT * FROM #sRollListTmp;
   -- DROP #sRollListTmp;            
   --END
   ----------------------------------------------------------------------------
  end
 end
  -- case if Date Range is selected
 else begin
  -- All RollTranDtl By Date Range
  ;WITH cteAllRollTranDtl AS
  (
   Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
   wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wSettleCurrCode
   from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
   UNION ALL
   Select RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, 
   wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital, wSettleCurrCode
   from dbo.eRollTranDtl WITH (nolock)
  )
  SELECT rtd.* INTO #sAllRollTranDtlByDR 
  FROM cteAllRollTranDtl rtd WITH (nolock) 
  inner Join #sTmpLevelList v on v.wAgentCodeIn = rtd.wAgentCodeIn 
  WHERE rtd.wCompNo in (select wCompNo from @sCompList)
  AND (@sFromDate is null or rtd.wDate >= @sFromDate) 

  ;WITH cteAllRollTran AS
  (
   Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType, wTelbSessionID
   , wCompNo, wCardCode, wSettleCurrCode, wIsHiddenPlay
   from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
   AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
   UNION ALL
   Select RowID, wTranNo, wAgentCodeIn, wShowType, wCurrCode, wCageCodeIn, wPlayType, wChipCode, wCustType, wTelbSessionID
   , wCompNo, wCardCode, wSettleCurrCode, wIsHiddenPlay
   from dbo.eRollTran WITH (nolock)
   where ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
  ),
  cteAllRollTranDtlForeign AS (
    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
    UNION ALL
    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
  ),cteAllTelebetTran AS (
    SELECT ett.RowID,ett.wSessionID FROM dbo.eTelebetTran AS ett
    UNION ALL
    SELECT vtt.RowID,vtt.wSessionID FROM arch.vwTelebetTran AS vtt WHERE @sUseArchTelebetTran = 'Y'
  )
  SELECT DISTINCT rt.* INTO #sAllRollTranByDR --2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項 #sAllRollTranByDR已經Filter了條件了，後面的所有條件都是inner join，所以後面不需要再加Filter
  FROM cteAllRollTran rt
  inner join #sAllRollTranDtlByDR rtd ON rt.wTranNo = rtd.wTranNo
  LEFT JOIN cteAllTelebetTran att ON att.wSessionID = rt.wTelbSessionID -- 2018-02-13 R#44040, OP#16388,轉碼總數表新增兩個選項，  eTelebetTran有記錄就代表是 好E投
  LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
  WHERE rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
  And (@pShowTour ='' or 
   (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
   (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
  AND (@pChipType = '' OR 
   (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
   (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
  AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
  AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
  AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
  AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
  AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
  AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
  AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
  AND (@pIsSpecAppMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT samal.wAgentCodeIn FROM #sSpecAppMAccLst samal)))
  AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
  AND (@pIsEasyBet = 'N' OR att.RowID IS NOT NULL)
  AND (rt.wIsHiddenPlay = 'N' OR @pWithHiddenPlay = 'Y') --OP#44929,保密玩

  if @pAgentLevel = 0 BEGIN
   WITH cteAllRollTranDtlForeign AS (
    SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
    UNION ALL
    SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
       ),
   cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
       )
   INSERT INTO #sRollTran
    (
        wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo, wIsHiddenPlay
    )
    Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
     Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
     Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
     Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
     Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
     Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
     rt.wCardCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
     CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
     wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
     wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
     wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
     wCustType = ISNULL(rt.wCustType,''),
     wPlayType = ISNULL(rt.wPlayType,''),
     wChipCode = ISNULL(rt.wChipCode,''),
     rt.wTranNo,
	 rt.wIsHiddenPlay--OP#44929,保密玩
    From #sAllRollTranDtlByDR rd
     inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn  
     inner Join #sAllRollTranByDR rt on rt.wTranNo = rd.wTranNo
     inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
     inner join mCompany mc on rd.wCompNo = mc.wCompNo
     INNER JOIN dbo.mCage mca ON rd.wCageCodeIn = mca.wCageCodeIn
	 LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數    
    Where (@sFromDate is null or rd.wDate >= @sFromDate) 
     AND rd.wCompNo in (select wCompNo from @sCompList)
     AND rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
     And (@sToDate is null or rd.wDate <= @sToDate)
     And (@pShowTour ='' or 
            (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
         (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
     AND (@pChipType = '' OR 
        (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
       (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
     AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
     AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
     AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
     AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
     AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
     AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
     AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
     AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
    Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode, rd.wSettleCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
   ---
   ;with RollSum as (
    SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
    Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    FROM #sRollTran
    Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
   )
   Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp, wViewGrp,
     wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
    Select rs.wCompNo, rs.wCageCodeIn,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCodeIn ELSE m.wAgentCodeIn END) as wAgentCodeIn, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode ELSE m.wAgentCode END) as wAgentCode, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentCode_Display ELSE m.wAgentCode_Display END) as wAgentCode_Display, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wCName ELSE m.wAgentCName END) as wCName, 
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wAgentType ELSE m.wAgentType END) AS wAgentType,
     m.wLineGrp, m.wViewGrp,   
     rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,rs.wMIOURoll,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort1 ELSE m.wSort1 END) as wSort1,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort2 ELSE m.wSort2 END) as wSort2,
     (CASE WHEN @pShowSubLevel = 'G' THEN m2.wSort3 ELSE m.wSort3 END) as wSort3,
     rs.wCardCode,
     rs.wCurrCode,rs.wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
     rs.wCustType, 
     rs.wPlayType,
     rs.wChipCode 
    From RollSum rs 
     inner Join #sTmpLevelList v on v.wAgentCodeIn = rs.wAgentCodeIn
     Left Join #sTmpLevelListOwn m on m.wAgentCodeIn = rs.wAgentCodeIn
     Left Join mAgent m2 on m2.wAgentCodeIn = v.wLvlAgentCodeIn 
    Where 
     (@pShowLineGrp='' or (m2.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
     AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
     And (v.wShareLevel is null or v.wShareLevel=m.wShareLevel OR @pIsIncludeSecLine = 'Y') --2018-10-19 OP#20931,優化轉碼報表連下線條件， 加CHECKBOX包下線連二線
   
  end
  -- for case of AgentLevel > 0
  else begin
   -- 不包括下線
   if @pShowSubLevel ='N' BEGIN
    WITH cteAllRollTranDtlForeign AS (
        SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
        UNION ALL
        SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
        ),
    cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
        )
     INSERT INTO #sRollTran
    (
        wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo,wIsHiddenPlay
    )
     Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
      Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
      Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
      Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
      Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
      rt.wCardCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
      wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
      wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
      wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX
      wCustType = ISNULL(rt.wCustType,''),
      wPlayType = ISNULL(rt.wPlayType,''),
      wChipCode = ISNULL(rt.wChipCode,''),
      rt.wTranNo,
	  rt.wIsHiddenPlay--OP#44929,保密玩
     From #sAllRollTranDtlByDR rd
      inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn  
      inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
      inner Join #sAllRollTranByDR rt on rt.wTranNo = rd.wTranNo
      inner join mCompany mc on rd.wCompNo = mc.wCompNo
      INNER JOIN dbo.mCage mca ON rd.wCageCodeIn = mca.wCageCodeIn
	  LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
     Where (@sFromDate is null or rd.wDate >= @sFromDate) 
      AND rd.wCompNo in (select wCompNo from @sCompList)
      AND rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
      And (@sToDate is null or rd.wDate <= @sToDate)
      And (@pShowTour ='' or 
            (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
         (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) )
      AND (@pChipType = '' OR 
        (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
       (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
      AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
      AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
      AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
      AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
      AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
      AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
      AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
      AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
     Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode, rd.wSettleCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
    ---
    ;with RollSum as (
     SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
     Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
     FROM #sRollTran
     Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    )
    Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,wAgentType, wLineGrp, wViewGrp,
      wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode, wSettleCurrCode, wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
     SELECT rs.wCompNo, rs.wCageCodeIn, m.wAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName,m.wAgentType, m.wLineGrp, m.wViewGrp,
      rs.wTotRollAmt, rs.wCashRollS, rs.wCashRollC, rs.wIOURoll, rs.wCIOURoll,rs.wMIOURoll,
      m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode, rs.wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
      rs.wCustType, rs.wPlayType, rs.wChipCode
     From RollSum rs
      inner join #sTmpLevelList v on v.wAgentCodeIn=rs.wAgentCodeIn
      Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
     Where 
      (@pShowLineGrp='' or (m.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
      AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
   end
   -- 包括下線, 不需顯示下線 (ie agent rolling amount included all sub-agent)
   else if @pShowSubLevel ='G' BEGIN
    WITH cteAllRollTranDtlForeign AS (
        SELECT wTranNo FROM dbo.eRollTranDtlForeign AS ertdf
        UNION ALL
        SELECT wTranNo FROM arch.vwRollTranDtlForeign AS vrtdf WHERE @sUseArchRollTran = 'Y'
        ), 
    cteAllRollTranDtlRatio AS (
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
        UNION ALL
        SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
        )
    INSERT INTO #sRollTran
    (
        wCompNo,wCageCodeIn,wAgentCodeIn,wTotRollAmt,wCashRollS,wCashRollC,wIOURoll,wCIOURoll,wMIOURoll,wCardCode,wCurrCode, wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode,wTranNo,wIsHiddenPlay
    )
     Select rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn,
      Sum(CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) as wTotRollAmt,
      Sum((CASE WHEN rr.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollS,
      Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCashRollC,
      Sum((CASE WHEN rr.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wCIOURoll,
      Sum((CASE WHEN rr.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN rr.wRollRatio * rd.wFxRate * rd.wFxRateChip ELSE  rr.wRollRatio END) ELSE 0 END)) as wMIOURoll,
      rt.wCardCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rt.wCurrCode END AS wCurrCode,
      CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE rd.wSettleCurrCode END AS wSettleCurrCode, --OP#25229，報表加入"結算貨幣"
      wIsMthInterestRoll = ISNULL(rd.wIsMthInterestRoll,'N') ,
      wIsLocalCapital =  ISNULL(rd.wIsLocalCapital,'N'),
      wShowType = IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')), --2019-04-15 E城碼特別Handle BE 的B數偷食算A數,顯示為BEX,
      wCustType = ISNULL(rt.wCustType,''),
      wPlayType = ISNULL(rt.wPlayType,''),
      wChipCode = ISNULL(rt.wChipCode,''),
      rt.wTranNo,
	  rt.wIsHiddenPlay--OP#44929,保密玩
     From #sAllRollTranDtlByDR rd
      inner Join #sTmpLevelList v on v.wAgentCodeIn = rd.wAgentCodeIn  
      inner Join #sAllRollTranByDR rt on rt.wTranNo = rd.wTranNo
      inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
      inner join mCompany mc on rd.wCompNo = mc.wCompNo
      INNER JOIN dbo.mCage mca ON rd.wCageCodeIn = mca.wCageCodeIn
	  LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-15 E城碼特別Handle BE 的B數偷食算A數
     Where (@sFromDate is null or rd.wDate >= @sFromDate) 
      AND rd.wCompNo in (select wCompNo from @sCompList)
      AND rt.wCageCodeIn in (select wCageCodeIn from @sCageList)
      And (@sToDate is null or rd.wDate <= @sToDate)
      And (@pShowTour ='' or 
            (@pShowTour ='N' and rt.wTranNo not in (Select distinct wTranNo from cteAllRollTranDtlForeign)) or
         (@pShowTour ='T' and rt.wTranNo in (Select distinct wTranNo from cteAllRollTranDtlForeign)) ) 
      AND (@pChipType = '' OR 
        (@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))) OR
       (@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NULL))))
      AND (@pPlayType = '' or @pPlayType = isnull(rt.wPlayType,''))
      AND (@pChipCode = '' or @pChipCode = rt.wChipCode)
      AND (@pCurrCode = '' or @pCurrCode = rt.wCurrCode)
      AND (@pCustType = '' or @pCustType = isnull(rt.wCustType,'N'))
      AND (@pIsCompAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)))
      AND (@pIsSpecialCashAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT scal.wAgentCodeIn FROM #sSpecialCashAccLst scal)))
      AND (@pIsSpecialMAcc = 'N' OR (rt.wAgentCodeIn IN (SELECT smal.wAgentCodeIn FROM #sSpecialMAccLst smal)))
      AND (@pIsSCMTelB = 'N' OR isnull(rt.wTelbSessionID,0) <> 0)
     Group by rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn, rt.wCardCode, rt.wCurrCode, rd.wSettleCurrCode,rd.wIsMthInterestRoll,rd.wIsLocalCapital,IIF(rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL,'BEX',ISNULL(rt.wShowType,'')),rt.wCustType,rt.wPlayType,rt.wChipCode,rt.wTranNo,rt.wIsHiddenPlay
    ---
    ;with RollSum as (
     SELECT wCompNo, wCageCodeIn, wAgentCodeIn, Sum(wTotRollAmt) AS wTotRollAmt, Sum(wCashRollS) AS wCashRollS, Sum(wCashRollC) AS wCashRollC, Sum(wIOURoll) AS wIOURoll,
     Sum(wCIOURoll) AS wCIOURoll, Sum(wMIOURoll) AS wMIOURoll, wCardCode,wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
     FROM #sRollTran
     Group by wCompNo, wCageCodeIn, wAgentCodeIn, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode
    )
    Insert into #sRollList (wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,wAgentType, wLineGrp, wViewGrp,
      wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll, wSort1, wSort2, wSort3, wCardCode, wCurrCode,wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,wCustType,wPlayType,wChipCode)
     Select rs.wCompNo, rs.wCageCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m.wAgentCode_Display, m.wCName,m.wAgentType, m.wLineGrp, m.wViewGrp,
      wTotRollAmt, wCashRollS, wCashRollC, wIOURoll, wCIOURoll,wMIOURoll,
      m.wSort1, m.wSort2, m.wSort3, rs.wCardCode, rs.wCurrCode, rs.wSettleCurrCode,wIsMthInterestRoll,wIsLocalCapital,wShowType,
      rs.wCustType, rs.wPlayType, rs.wChipCode
     From RollSum rs
      inner join #sTmpLevelList v on v.wAgentCodeIn=rs.wAgentCodeIn
      Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn
     Where 
      (@pShowLineGrp='' or (m.wLineGrp=@pShowLineGrp AND v.wAgentCodeIn = v.wLvlAgentCodeIn))
      AND (@pLineGrp = '' OR m.wLineGrp = @pLineGrp OR m.wViewGrp = @pLineGrp)
   end
  end -- end of case of AgentLevel > 0
 end

 

 delete from #sRollList
  from #sRollList m 
  where (@pRollingAmt <> 0 and abs(wTotRollAmt) < @pRollingAmt )
  or not ((@pLineGrp = '' and not exists (select * from @taExcludeAgentLst tmp where tmp.rCompNo=m.wCompNo and tmp.rAgentCodeIn=m.wAgentCodeIn))
    or
     (m.wLineGrp =  @pLineGrp OR m.wViewGrp = @pLineGrp)
    )
 
 DECLARE
 @pEndMonth varchar(2) = @sMonth,
 @pEndYear varchar(4) = @sYear,
 @pNumOfMonth int = 3


 DECLARE @tmpPeriodList TABLE(
  wYear varchar(4),
  wMonth varchar(2)
 )

 -------Agent Type----------------------------------------------------------
 --DECLARE @sYear int, @sMonth int, @sNumOfMonth int
 --DECLARE @sMonthDigits INT = 2
 --DECLARE @sYearDigits INT = 4
 --SET @sYear = CONVERT(INT, @pEndYear);
 --SET @sMonth = CONVERT(INT, @pEndMonth);
 --SET @sNumOfMonth = @pNumOfMonth

 --WHILE(@sNumOfMonth > 0) BEGIN
 -- IF @sMonth < 1 BEGIN
 --  Set @sYear = @sYear -1
 --  SET @sMonth = 12
 -- END

 -- INSERT INTO @tmpPeriodList
 -- (
 --     wYear,
 --     wMonth
 -- )
 -- VALUES
 -- (
 --     RIGHT(REPLICATE('0', @sYearDigits) + CAST(@sYear as VARCHAR), @sYearDigits), -- wYear - varchar
 --     RIGHT(REPLICATE('0', @sMonthDigits) + CAST(@sMonth as VARCHAR), @sMonthDigits) -- wMonth - varchar
 -- )
   
 -- SET @sNumOfMonth = @sNumOfMonth - 1
 -- SET @sMonth = @sMonth -1
 --END

 --CREATE TABLE #tmpRollTran(
 -- wTranRowID bigint,
 -- wTranNo varchar(14),
 -- wAgentCodeIn varchar(14),
 -- wCurrCode varchar(3),
 -- wFxRate numeric(12,6),
 -- wPeriodCodeIn varchar(14)
 --)

 --CREATE TABLE #tmpCustWinLossSammary(
 -- wCustWLRowID bigint,
 -- wAgentCodeIn varchar(14),
 -- wCustomerRID bigint,
 -- wCapitalAmount numeric(18,4),
 -- wCurrCode varchar(3),
 -- wFxRate numeric(12,6),
 -- wAgentType varchar(15),
 -- wYear varchar(4),
 -- wMonth varchar(2),
 -- wCompNo int,
 -- wMaxDate date
 --)

 --CREATE TABLE #tmpCustWinLossCapital(
 -- wCustWLRowID bigint,
 -- wCapitalAmount numeric(18,4),
 -- wAgentType varchar(15),
 -- wYear varchar(4),
 -- wMonth varchar(2)
 --)

 --SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

 --INSERT INTO #tmpRollTran
 --(
 --    wTranRowID,wTranNo, wAgentCodeIn, wCurrCode, wFxRate, wPeriodCodeIn
 --)
 --SELECT  ert.RowID, ert.wTranNo, ert.wAgentCodeIn, ert.wCurrCode, ert.wFxRate, ert.wPeriodCodeIn
 --FROM dbo.eRollTran ert
 --INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
 --INNER JOIN @tmpPeriodList tpl ON msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear
 --WHERE (ert.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')

 --場面數
 --;WITH cteCustWinLossTran AS (
 -- SELECT ecwlt.RowID, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wDate
 -- FROM #sRollTran trt 
 -- INNER JOIN eCustWinLossTran ecwlt ON ecwlt.wRollTranNo = trt.wTranNo
 -- --FROM dbo.eCustWinLossTran ecwlt
 -- --INNER JOIN #sRollTran trt ON ecwlt.wRollTranNo = trt.wTranNo
 --)
 --,tmpCustWinLossTran AS (
 -- SELECT Max(cte.wDate) AS wMaxDate, cte.wRelateCustWLTranRID
 -- FROM cteCustWinLossTran cte
 -- GROUP BY cte.wRelateCustWLTranRID
 --)
 --INSERT INTO #tmpCustWinLossSammary
 --(
 --    wCustWLRowID, wAgentCodeIn, wCustomerRID, wCapitalAmount, wCurrCode, wFxRate,wAgentType, wCompNo, wMaxDate
 --)
 --SELECT ecwlt.RowID AS wCustWLRowID, ert.wAgentCodeIn, ecwlt.wCustomerRid, 0 AS wCapitalAmount, ecwlt.wCurrCode, ecwlt.wFxRate, ISNULL(ecwlt.wAgentType,'AGENT'),
 --  ecwlt.wCompNo, tcwlt.wMaxDate
 --FROM #sRollTran ert
 --INNER JOIN dbo.eCustWinLossTran ecwlt ON ert.wTranNo = ecwlt.wRollTranNo
 --INNER JOIN tmpCustWinLossTran tcwlt ON ecwlt.wDate = tcwlt.wMaxDate AND (tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID)
 --WHERE msp.wMonth = tpl.wMonth AND msp.wYear = tpl.wYear

 --INSERT INTO #tmpCustWinLossCapital 
 -- ( wCustWLRowID, wCapitalAmount,wAgentType, wYear, wMonth)
 --SELECT ecwlr.wCustWinLossTranRID, SUM(ecwlr.wAmt * stcwls.wFxRate), stcwls.wAgentType, p.wYear, p.wMonth
 --FROM #tmpCustWinLossSammary stcwls
 --INNER JOIN dbo.eCustWinLossRemark ecwlr ON stcwls.wCustWLRowID = ecwlr.wCustWinLossTranRID
 --INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK) on p.wCompNo=stcwls.wCompNo AND isnull(ecwlr.wDate,stcwls.wMaxDate) BETWEEN  p.wStartDate AND p.wEndDate 
 --WHERE ecwlr.wRemarkType = 'CAPITAL' AND ecwlr.wIsAddCapital = 'Y'
 --GROUP BY ecwlr.wCustWinLossTranRID, stcwls.wAgentType, p.wYear, p.wMonth


 -- Using New Rule to define AgentType

 -- Get Agent/Gambler Ratio
 INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
  EXEC [spq].[GetAgentTypeRatioV2] '','','',0
 

 --UPDATE tr SET
 -- tr.wAgentCapital = (SELECT ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'AGENT' THEN tcwlc.wCapitalAmount ELSE 0 END),0) FROM #tmpCustWinLossCapital tcwlc WHERE tr.wYearMonth = tcwlc.wYear + tcwlc.wMonth), 
 -- tr.wGamblersCapital = (SELECT ISNULL(SUM(CASE WHEN tcwlc.wAgentType = 'GAMBLERS' THEN tcwlc.wCapitalAmount ELSE 0 END),0) FROM #tmpCustWinLossCapital tcwlc WHERE tr.wYearMonth = tcwlc.wYear + tcwlc.wMonth)
 --FROM #tmpRtn tr

 --SELECT wAgentCodeIn,SUM(wAgentCount) AS wAgentCount,SUM(wGamblersCount) AS wGamblersCount,SUM(wAgentCapital) AS wAgentCapital,SUM(wGamblersCapital) AS wGamblersCapital 
 --FROM #tmpRtn
 --GROUP BY #tmpRtn.wAgentCodeIn
 -- Output the result

 if @pGroupByCardCode = N'N' BEGIN
  IF @pGroupByMType = N'N' BEGIN
   if (select count(*) from @sCompList) > 1 BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn , m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, N'' as wCardCode, m.wCurrCode, m.wSettleCurrCode,
      wCustType = '', m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn    
     Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, m.wAgentType,tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll) <>0
    UNION all
    Select 'S' as RecType, 0, '' AS wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
      sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), N'' as wCardCode, m.wCurrCode, m.wSettleCurrCode,
      wCustType = '', m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     group by m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType,tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0  OR SUM(wMIOURoll) <>0
    order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end
   else begin 
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType ) 
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
     wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
     sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
     sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, N'' as wCardCode, m.wCurrCode, m.wSettleCurrCode,
     wCustType = '', m.wPlayType
    From #sRollList m 
    LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
    Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, m.wAgentType,tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
    Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0  OR SUM(wMIOURoll) <>0
    order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end 
  END 
  ELSE BEGIN
   if (select count(*) from @sCompList) > 1 BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, N'' as wCardCode, m.wCurrCode, m.wSettleCurrCode,
      m.wCustType, m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn     
     Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,m.wCurrCode,m.wSettleCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll)<>0
    union all
    Select 'S' as RecType, 0, '' as wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), N'' as wCardCode, m.wCurrCode, m.wSettleCurrCode,
      m.wCustType, m.wPlayType
     From #sRollList m
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     group by m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode,m.wSettleCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll)<>0
    order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end
   else begin 
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode,wSettleCurrCode, wCustType, wPlayType ) 
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, N'' as wCardCode, m.wCurrCode,m.wSettleCurrCode,
      m.wCustType, m.wPlayType
    From #sRollList m  
    LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
    Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCurrCode, m.wCurrCode, m.wSettleCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
    Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll)<>0
    order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end 
  END 
 end
 else BEGIN
 IF @pGroupByMType = N'N' BEGIN
   if (select count(*) from @sCompList) > 1 BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, m.wCardCode, m.wCurrCode, m.wSettleCurrCode,
      wCustType = '', m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll) <> 0
    union all
    Select 'S' as RecType, 0, '' as wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
      sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), m.wCardCode, m.wCurrCode, m.wSettleCurrCode,
      wCustType = '', m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     group by m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(m.wMIOURoll) <> 0
    order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end
   else BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = '',wIsLocalCapital = '',wShowType = '',
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, m.wCardCode, m.wCurrCode, m.wSettleCurrCode,
      wCustType = '', m.wPlayType
    From #sRollList m 
    LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
    Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode, m.wPlayType
    Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll) <> 0
    order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
  
   END 
  END 
  ELSE BEGIN
   if (select count(*) from @sCompList) > 1 BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, m.wCardCode, m.wCurrCode, m.wSettleCurrCode,
      m.wCustType, m.wPlayType
     From #sRollList m 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode, wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll)<>0
    union all
    Select 'S' as RecType, 0, '' as wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC), sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), m.wCardCode, m.wCurrCode, m.wSettleCurrCode,
      m.wCustType, m.wPlayType
     From #sRollList m inner join mCompany comp on m.wCompNo = comp.wCompNo 
     LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
     group by m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode,wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
     Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0 OR SUM(wMIOURoll)<>0
    order by RecType, m.wCompNo, m.wSort1, m.wSort2, m.wSort3
   end
   else BEGIN
    INSERT INTO #sRollListResult
      ( RecType, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, wAgentType, wLineGrp,
       wViewGrp, wSort1, wSort2, wSort3, wIsMthInterestRoll, wIsLocalCapital, wShowType, wTotRollAmt, wCashRollS,
       wCashRollC, wIOURoll, wCIOURoll, wMIOURoll, wCardCode, wCurrCode, wSettleCurrCode, wCustType, wPlayType )  
    Select 'D' as RecType, m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3,
      wIsMthInterestRoll = CASE WHEN ISNULL(wIsMthInterestRoll,'') != 'Y' THEN '' ELSE 'Y' END,
      wIsLocalCapital = CASE WHEN ISNULL(wIsLocalCapital,'') != 'Y' THEN '' ELSE 'Y' END,
      wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END,
      sum(wTotRollAmt) as wTotRollAmt, sum(wCashRollS) as wCashRollS, sum(wCashRollC) as wCashRollC, 
      sum(wIOURoll) as wIOURoll, sum(wCIOURoll) as wCIOURoll,SUM(wMIOURoll) AS wMIOURoll, m.wCardCode, (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wCurrCode END) AS wCurrCode,
      (CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE m.wSettleCurrCode END) AS wSettleCurrCode,
      m.wCustType, m.wPlayType
    From #sRollList m 
    LEFT JOIN #sAgentTypeRatioLst tat ON m.wAgentCodeIn = tat.wAgentCodeIn
    Group by m.wCompNo, m.wCageCodeIn, m.wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCName,m.wAgentType, tat.wAgentType, wLineGrp, wViewGrp, m.wSort1, m.wSort2, m.wSort3, m.wCardCode, m.wCurrCode, m.wSettleCurrCode, wIsMthInterestRoll ,wIsLocalCapital,wShowType, m.wCustType, m.wPlayType 
    Having sum(wCashRollS)<> 0 Or sum(wCashRollC) <>0 Or sum(wIOURoll) <>0 Or sum(wCIOURoll) <> 0
    order by m.wCompNo, m.wSort1, m.wSort2, m.wSort3
  
   END 
  END 
 end 

 select 
  r.RecType, 
  r.wCompNo, 
  r.wCageCodeIn,
  mc.wCName as wCompName,
  mlul.wTitle as wCompName_LANG,
  mc2.wCName AS wCageCName,
  ISNULL(cage.wTitle, mc2.wCageCodeIn) AS wCageCName_TT,
  r.wAgentCodeIn, 
  r.wAgentCode, 
  r.wAgentCode_Display, 
  r.wAgentCName,
  mlu.wTitle + CASE WHEN r.wCurrCode <> r.wSettleCurrCode THEN '('+r.wSettleCurrCode+')' ELSE '' END as wAgentType, 
  r.wLineGrp, 
  r.wViewGrp, 
  r.wSort1, 
  r.wSort2, 
  r.wSort3, 
  r.wIsMthInterestRoll, 
  r.wIsLocalCapital,
  r.wShowType, 
  r.wTotRollAmt, 
  r.wCashRollS, 
  r.wCashRollC, 
  r.wIOURoll, 
  r.wCIOURoll, 
  r.wMIOURoll, 
  r.wCardCode,
  r.wCurrCode, 
  r.wSettleCurrCode,
  r.wCustType, 
  r.wPlayType 
 FROM #sRollListResult r
 left JOIN dbo.mAgent ma
  ON r.wAgentCodeIn = ma.wAgentCodeIn
 left JOIN dbo.mCompany mc 
  ON mc.wCompNo = r.wCompNo
 left JOIN dbo.mCage mc2
  ON mc2.wCageCodeIn = r.wCageCodeIn
 LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENTTYPE' AND mlu.wCode = ma.wAgentType
 left join dbo.mLookUpLang mlul on mlul.wType = 'TT_COMPANY' and mlul.wLang = @pLang and mlul.wCode = r.wCompNo
 LEFT JOIN dbo.mLookUpLang cage ON cage.wType = 'TT_CAGE' AND cage.wCode = r.wCageCodeIn AND cage.wLang = @pLang
 LEFT JOIN #sPropsChipAcct pca ON pca.wAgentCodeIn = r.wAgentCodeIn
 WHERE ma.wAgentCodeIn IS NOT NULL AND 
	  (ma.wStatus='A' OR @pIncludeInactiveAccount='Y') AND
	  (pca.wAgentCodeIn IS NULL OR @pIsExcludePropsChipAcctRolling = 'N')

 --select * from @sRollList
 IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
  DROP TABLE #sRollList
 IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL 
  DROP TABLE #sTmpLevelList
 --IF OBJECT_ID('tempdb..#sTmpLevelListown') IS NOT NULL 
 -- DROP TABLE #sTmpLevelListown

 --IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
 -- DROP TABLE #sCurrListTemp
 --IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
 -- DROP TABLE #sCurrList
 IF OBJECT_ID('tempdb..#sCompAccLst') IS NOT NULL
  DROP TABLE #sCompAccLst

 IF OBJECT_ID('tempdb..#sSpecialCashAccLst') IS NOT NULL
  DROP TABLE #sSpecialCashAccLst

 IF OBJECT_ID('tempdb..#sSpecialMAccLst') IS NOT NULL
  DROP TABLE #sSpecialMAccLst

 IF OBJECT_ID('tempdb..#sSpecAppMAccLst') IS NOT NULL
  DROP TABLE #sSpecAppMAccLst

 IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
  DROP TABLE #sRollTran

 IF OBJECT_ID('tempdb..#sRollListResult') IS NOT NULL
  DROP TABLE #sRollListResult

--AgentType
 --IF OBJECT_ID('tempdb..#tmpCustWinLossResult') IS NOT NULL
 --DROP TABLE #tmpCustWinLossResult

 --IF OBJECT_ID('tempdb..#tmpCustWinLossSammary') IS NOT NULL
 --DROP TABLE #tmpCustWinLossSammary

 --IF OBJECT_ID('tempdb..#tmpCustWinLossCapital') IS NOT NULL
 --DROP TABLE #tmpCustWinLossCapital

 --IF OBJECT_ID('tempdb..#tmpRollTran') IS NOT NULL
 --DROP TABLE #tmpRollTran

 --IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
 --DROP TABLE #sCurrRate

 --IF OBJECT_ID('tempdb..#tmpCurrList') IS NOT NULL
 --DROP TABLE #tmpCurrList

 IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
 DROP TABLE #sAgentTypeRatioLst
 
 IF OBJECT_ID('tempdb..#sAllRollTranByPeriod') IS NOT NULL
  DROP TABLE #sAllRollTranByPeriod

 IF OBJECT_ID('tempdb..#sAllRollTranDtlByPeriod') IS NOT NULL
  DROP TABLE #sAllRollTranDtlByPeriod

 IF OBJECT_ID('tempdb..#sAllRollTranDtlByDR') IS NOT NULL
  DROP TABLE #sAllRollTranDtlByDR

 IF OBJECT_ID('tempdb..#sAllRollTranByDR') IS NOT NULL
  DROP TABLE #sAllRollTranByDR


 IF OBJECT_ID('tempdb..#sTmpLevelListOwn') IS NOT NULL
  DROP TABLE #sTmpLevelListOwn

 IF OBJECT_ID('tempdb..#sPropsChipAcct') IS NOT NULL
  DROP TABLE #sPropsChipAcct

 IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
  DROP TABLE #sTelebetTranAPlayBEX

 EXEC sp_xml_removedocument @sDocHandle

END

GO
