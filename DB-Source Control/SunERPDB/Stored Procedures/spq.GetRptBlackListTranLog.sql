SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROC [spq].[GetRptBlackListTranLog]
(
/*
  版面:黑名HIT中的交易Log 報表
  2019-09-04 修改客人類型字段LogType
  2019-09-16 查詢綜合借貸類型時,包括所有借貸類型(綜合借貸,海外借貸,營運借貸,個人借貸)

  EXEC [spq].[GetRptBlackListTranLog] null,null,'',0,''
*/
   @pCrtTimestampFrom DATETIME2 = NULL,
   @pCrtTimestampTo DATETIME2 = NULL,
   @pAgentCodeIn VARCHAR(14) = '',
   @pCompNo INT = 0,
   @pLogTransferType VARCHAR(20) = ''
)
AS
BEGIN
    --日期時間	戶口 	戶口名稱	戶口證件號碼	戶口出生日期	客人名稱	客人證件號碼	客人出生日期	場館	交易類型	類型	交易編號	黑名單類型	黑名單名稱	
	-- 	黑名單證件類型	黑名單證件號碼	黑名單出生日期	戶口 / 客人	條件		經手人	授權人														
	SELECT blt.CrtTimestamp,                            --日期時間
	       blt.AgentCodeIn,                             
		   ma.wAgentCode_Display AS AgentCodeDisplay,   --戶口
		   blt.AgentCName,                              --戶口名稱	
		   blt.AgentIDNo,                               --戶口證件號碼
		   blt.AgentBirthDate,                          --戶口出生日期 
		   blt.CustomerRID,                             
		   blt.CustCName,                               --客人名稱 
		   blt.CustIDNo,                                --客人證件號碼
		   blt.CustBirthDate,                           --客人出生日期
		   cm.wCName AS CompCName,                      --場館	
		   blt.LogTransferType,                         --交易類型
		   blt.LogTranType,                             --類型
		   blt.TranNo,                                  --交易編號
		   blt.BlackListType,                           --黑名單類型
		   blt.BlackListName,                           --黑名單名稱
		   blt.BlackListTransliterate,                  --黑名單譯音
		   blt.BlackListIDTypeName,                     --黑名單證件類型
		   blt.BlackListIDNo,                           --黑名單證件號碼
		   blt.BlackListBirthDate,                      --黑名單出生日期
		   blt.LogType,                                 --戶口 / 客人
		   blt.LogCondition,                            --條件                        
		   uu.wCName AS UpdByCName,                     --經手人
		   ua.wCName AS AuthByCName                     --授權人
	FROM SUNERP.dbo.BlackListTranLog blt
	INNER JOIN RollsMary.dbo.mAgent ma ON blt.AgentCodeIn = ma.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany cm ON blt.CompNo = cm.wCompNo
	LEFT JOIN RollsMary.dbo.mUsr uu ON uu.RowID = blt.UpdBy 
	LEFT JOIN RollsMary.dbo.mUsr ua ON ua.RowID = blt.AuthBy 
	WHERE (@pCrtTimestampFrom IS NULL OR blt.CrtTimestamp >= @pCrtTimestampFrom)
	  AND (@pCrtTimestampTo IS NULL OR blt.CrtTimestamp <= @pCrtTimestampTo)
	  AND (ISNULL(@pAgentCodeIn,'') = '' OR  blt.AgentCodeIn = @pAgentCodeIn)
	  AND (ISNULL(@pCompNo,0) = 0 OR  blt.CompNo = @pCompNo)
	  AND (ISNULL(@pLogTransferType,'') = '' OR blt.LogTransferType = @pLogTransferType 
	      OR (@pLogTransferType = 'MARKERDTLV2' AND blt.LogTransferType IN ('MARKERDTLV2_CH','MARKERDTLV2_Y','MARKERDTLV2_F')))   --2019-09-16 查詢綜合借貸類型時,包括所有借貸類型
	  ORDER BY blt.CrtTimestamp DESC
END
GO
