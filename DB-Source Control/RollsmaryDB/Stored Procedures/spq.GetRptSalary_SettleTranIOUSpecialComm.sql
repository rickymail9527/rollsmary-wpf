SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSalary_SettleTranIOUSpecialComm](
	/*
	  OP#21076  M特批佣金明細, 出糧總表
	  版面：
	  exec [spq].[GetRptSalary_SettleTranIOUSpecialComm] '201807','1000010180','','mac01','Y'

	  Remark: 月結出糧總表-->列印出糧總報表、列印預視出糧總報表
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pLocationGrp VARCHAR(15) = '',
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranIOUSpecialComm_TryRun
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRtnReult AS TABLE(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode	 VARCHAR(10), --OP#24105,因為澳洲和韓國的地區需要顯示，結算貨幣，所以用wCurrCode>wSettleCurrCode的形式顯示，例如：KRW>HKD
		wRecType	 VARCHAR(20),
		wSpecialComm DECIMAL(18,4), --佣金差額
		wOrder		 INT
	);

	IF (@pTryRunMode = 'Y')
	BEGIN  
		;WITH cteSettleTranIOUSpecialComm_TryRun AS(
			SELECT esti.wAgentCodeIn, mc.wLocationGrp, IIF(mc.wLocationGrp IN ('aust01','kor01') AND esti.wCurrCode <> esti.wSettleCurrCode,CONCAT(esti.wCurrCode,'>',esti.wSettleCurrCode), esti.wCurrCode) AS wCurrCode,--OP#24105,因為澳洲和韓國的地區需要顯示，結算貨幣，所以用wCurrCode>wSettleCurrCode的形式顯示，例如：KRW>HKD
				   esti.wRecType, SUM(esti.wSpecialComm) AS wSpecialComm,
				   (CASE WHEN esti.wRecType = 'HOLD_COMM' THEN 1 --保留佣金差額
						 WHEN esti.wRecType = 'BF_COMM' THEN 2 --前佣金差額
						 WHEN esti.wRecType = 'EXPIRE_COMM' THEN 3 --過期佣金差額
						 WHEN esti.wRecType = 'BF_EXPIRE_COMM' THEN 4 --前過期佣金差額
						 ELSE 5 END) AS wOrder
			FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
			LEFT JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = esti.wAgentCodeIn
			LEFT JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = esti.wSettleCompNo
			WHERE 	
				(ISNULL(@pAgentCodeIn,'') = '' OR esti.wAgentCodeIn = @pAgentCodeIn) AND
				(ISNULL(@pYearMth,'') = '' OR esti.wYearMth = @pYearMth) AND
				(ISNULL(@pLineGrp,'') = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) AND
				(ISNULL(@pLocationGrp,'') = '' OR mc.wLocationGrp = @pLocationGrp) AND
				esti.wRecType IN ('HOLD_COMM','BF_COMM','EXPIRE_COMM','BF_EXPIRE_COMM')
			GROUP BY esti.wAgentCodeIn, mc.wLocationGrp, IIF(mc.wLocationGrp IN ('aust01','kor01') AND esti.wCurrCode <> esti.wSettleCurrCode,CONCAT(esti.wCurrCode,'>',esti.wSettleCurrCode), esti.wCurrCode), esti.wRecType
		)
		INSERT INTO @sRtnReult
		(
			wAgentCodeIn,
			wLocationGrp,
			wCurrCode,
			wRecType,
			wSpecialComm,
			wOrder
		)
		SELECT cstis.wAgentCodeIn,
			cstis.wLocationGrp,
			cstis.wCurrCode,
			cstis.wRecType,
			cstis.wSpecialComm,
			cstis.wOrder
		FROM cteSettleTranIOUSpecialComm_TryRun cstis
				
	END	
	ELSE	
	BEGIN
		;WITH cteSettleTranIOUSpecialComm AS(
			SELECT esti.wAgentCodeIn, mc.wLocationGrp, IIF(mc.wLocationGrp IN ('aust01','kor01') AND esti.wCurrCode <> esti.wSettleCurrCode,CONCAT(esti.wCurrCode,'>',esti.wSettleCurrCode), esti.wCurrCode) AS wCurrCode,--OP#24105,因為澳洲和韓國的地區需要顯示，結算貨幣，所以用wCurrCode>wSettleCurrCode的形式顯示，例如：KRW>HKD
				   esti.wRecType, SUM(esti.wSpecialComm) AS wSpecialComm,
					(CASE WHEN esti.wRecType = 'HOLD_COMM' THEN 1 --保留佣金差額
						  WHEN esti.wRecType = 'BF_COMM' THEN 2 --前佣金差額
						  WHEN esti.wRecType = 'EXPIRE_COMM' THEN 3 --過期佣金差額
						  WHEN esti.wRecType = 'BF_EXPIRE_COMM' THEN 4 --前過期佣金差額
						  ELSE 5 END) AS wOrder
			FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
			LEFT JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = esti.wAgentCodeIn
			LEFT JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = esti.wSettleCompNo
			WHERE 	
				(ISNULL(@pAgentCodeIn,'') = '' OR esti.wAgentCodeIn = @pAgentCodeIn) AND
				(ISNULL(@pYearMth,'') = '' OR esti.wYearMth = @pYearMth) AND
				(ISNULL(@pLineGrp,'') = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) AND
				(ISNULL(@pLocationGrp,'') = '' OR mc.wLocationGrp = @pLocationGrp) AND
				esti.wRecType IN ('HOLD_COMM','BF_COMM','EXPIRE_COMM','BF_EXPIRE_COMM')
			GROUP BY esti.wAgentCodeIn, mc.wLocationGrp, IIF(mc.wLocationGrp IN ('aust01','kor01') AND esti.wCurrCode <> esti.wSettleCurrCode,CONCAT(esti.wCurrCode,'>',esti.wSettleCurrCode), esti.wCurrCode), esti.wRecType
		)
		INSERT INTO @sRtnReult
		(
			wAgentCodeIn,
			wLocationGrp,
			wCurrCode,
			wRecType,
			wSpecialComm,
			wOrder
		)
		SELECT cstis.wAgentCodeIn,
			cstis.wLocationGrp,
			cstis.wCurrCode,
			cstis.wRecType,
			cstis.wSpecialComm,
			cstis.wOrder
		FROM cteSettleTranIOUSpecialComm cstis
	END

	
  	
	SELECT rr.wAgentCodeIn,
		rr.wLocationGrp,
		rr.wCurrCode,
		rr.wRecType,
		rr.wSpecialComm,
		rr.wOrder
	FROM @sRtnReult rr
	ORDER BY rr.wOrder
END
GO
