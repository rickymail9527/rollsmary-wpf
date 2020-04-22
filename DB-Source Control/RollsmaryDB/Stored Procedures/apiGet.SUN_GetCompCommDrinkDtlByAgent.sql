SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetCompCommDrinkDtlByAgent]
(	
    --account_A20
	/*
	
		exec apiGet.SUN_GetCompCommDrinkDtlByAgent 0, '201302', '1000010180','', 'A','',''
	*/
	@pCompNo		int,
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pDnAgentCodeIn VARCHAR(14)='',
    @pSelectType	VARCHAR(1) = 'A',  --A / P / S
	@pCurrCode varchar(3), 
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	
  -- dtml
 --   SELECT
 --   	RowID = CAST(0 AS BIGINT),
 --   	wAgentCodeIn = CAST('' AS varchar(18)),
 --       wAgentCName = CAST('' AS NVARCHAR(50)),
 --       wAgentCode = CAST('' AS NVARCHAR(20)),
	--	wCompNo_TT = CAST('TT_COMPANY' AS VARCHAR(50)),
 --       wCompNo = CAST(0 AS INT),
 --       wCompCName = CAST('' AS NVARCHAR(20)),
	--	wCurrCode_TT = CAST('TT_CURRENCY' AS VARCHAR(50)),
 --       wCurrCode=cast('' as varchar(3)),
	--	wRolling = CAST(0 AS NUMERIC(18,4)),
 --   	wComm = CAST(0 AS NUMERIC(18,4)),
 --       wDrinkShare = CAST(0 AS NUMERIC(18,4)),
 --       wDrinkNonShare = CAST(0 AS NUMERIC(18,4))
	--RETURN;

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma with (nolock) WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma  with (nolock) WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END

	 SET @pSelectType = ISNULL(@pSelectType,'A')
	 SET @pDnAgentCodeIn = ISNULL(@pDnAgentCodeIn,'')

	 SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'Y', '', @pAgentCodeIn, 0, 'N')

	 if @pDnAgentCodeIn <>''
	 begin
		delete  from #subAgentCodeInRolling where wAgentCodeIn <>@pDnAgentCodeIn 
	 end

    CREATE TABLE #sLocalCommRtnList
    (	
		wCompNo int,
		wCompCName nvarchar(30),
		wAgentCode nvarchar(20),
    	wAgentCodeIn varchar(14),
		wAgentCName nvarchar(30),
		wLvlAgentCode nvarchar(20),
		wLvlAgentCodeIn varchar(14),
		wLvlAgentCName nvarchar(30),
		wRolling NUMERIC(22,4) default 0,
		wComm NUMERIC(18,4) default 0,
		wDrinkShare NUMERIC(18,4) default 0,
		wDrinkNonShare NUMERIC(18,4) default 0,
		wType varchar(1),
		wCurrCode varchar(3)
    );
	CREATE TABLE #sRtnLst
	(
		wAgentCodeIn	VARCHAR(14) NOT NULL, 
    	--wAgentCode		NVARCHAR(20), 
       -- wAgentCName		NVARCHAR(30),
      --  wCompNo			int,
		wCurrCode		VARCHAR(3),		
		wAmount			NUMERIC(22, 4),
	)

	
 --   DECLARE @sCurrLst AS TABLE
	--(	
	--	wCurrCode VARCHAR(3)
	--)
	--INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth, wCompNo from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth, wCompNo from dbo.eRollTranDtl WITH (nolock)
	)
	INSERT INTO #sRtnLst (wAgentCodeIn, wCurrCode,	wAmount)
	    SELECT 
            rtd.wAgentCodeIn,
			--rtd.wCompNo,
			rtd.wCurrCode,
			SUM(rtd.wRolling) AS wRolling 
        FROM 
            cteAllRollTranDtl rtd  WITH (index(PI_eRollTranDtl05) NOLOCK)
		INNER JOIN
			cteAllRollTran rt  WITH (index(PI_eRollTran01) NOLOCK ) ON rt.wTranNo = rtd.wTranNo
		INNER JOIN 
			 #subAgentCodeInRolling s on s.wAgentCodeIn=rtd.wAgentCodeIn
        WHERE 
				wYear+wMonth = @pYearMth 
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
			AND
				(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
			--AND
			--	rt.wAgentCodeIn -!= @sAgentCodeIn
			AND (@pCompNo = 0 OR rtd.wCompNo = @pCompNo)
        GROUP BY
            rtd.wAgentCodeIn, 
			--rtd.wCompNo, 
			rtd.wCurrCode

	;WITH cteAgentList AS (
		SELECT  
			wAgentCodeIn , wCurrCode
		FROM 
			#sRtnLst
		where 
			wAmount<>0
		group by 
			wAgentCodeIn, wCurrCode			
		having
			sum(wAmount)<>0
	), cteSettleDtlTran AS
	(
		Select r.wAgentCodeIn, wSettleCompNo AS wCompNo, r.wCurrCode,
		(wC_Roll + wI_Roll + wS_Roll + wCI_Roll + ISNULL(wMI_Roll,0)) AS wRolling,
		(wC_Comm + wI_Comm + wS_Comm + wCI_Comm + ISNULL(wMI_Comm,0)) AS wComm,
		(CASE WHEN e.wDrinkGrp = 0 THEN (wC_Drink + wI_Drink + wCI_Drink + wS_Drink + ISNULL(wMI_Drink,0)) ELSE 0 END) AS wDrinkShare,
		(CASE WHEN e.wDrinkGrp = 1 THEN (wC_Drink + wI_Drink + wCI_Drink + wS_Drink + ISNULL(wMI_Drink,0)) ELSE 0 END) AS wDrinkNonShare
		from eSettleTranDtl e
		INNER JOIN cteAgentList r ON  e.wDnAgentCodeIn = r.wAgentCodeIn AND e.wAgentCodeIn = r.wAgentCodeIn AND r.wCurrCode = e.wCurrCode
		where wYearMth = @pYearMth
	)
	SELECT
    	RowID = ROW_NUMBER() OVER (ORDER BY SUM(wRolling) DESC),
    	sdt.wAgentCodeIn,
		a.wCName AS wAgentCName,
		wAgentCode,
		'TT_COMPANY' as wCompNo_TT,
		sdt.wCompNo,
		c.wCName AS wCompCName, 
		'TT_CURRENCY' as wCurrCode_TT,
		sdt.wCurrCode,
		wRolling = CAST(SUM(wRolling) AS NUMERIC(18, 4)),
    	wComm = CAST(SUM(wComm) AS NUMERIC(18, 4)),
		wDrinkShare = CAST(SUM(wDrinkShare) AS NUMERIC(18, 4)),
		wDrinkNonShare = CAST(SUM(wDrinkNonShare) AS NUMERIC(18, 4))
	FROM
    	cteSettleDtlTran sdt
	LEFT JOIN mAgent a ON sdt.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mCompany c ON c.wCompNo = sdt.wCompNo
	WHERE
    	(@pCompNo = 0 OR sdt.wCompNo = @pCompNo)
	AND (
			@pSelectType = 'A'
    	OR
	    	(@pSelectType = 'P' AND sdt.wAgentCodeIn = @pAgentCodeIn)
    	OR
    		(@pSelectType = 'S' AND sdt.wAgentCodeIn != @pAgentCodeIn)
		)
	AND
		(sdt.wCurrCode =@pCurrCode or @pCurrCode ='')
	AND 
		(@pDnAgentCodeIn = '' OR sdt.wAgentCodeIn = @pDnAgentCodeIn)    
	GROUP BY
    	sdt.wAgentCodeIn, a.wCName, wAgentCode, sdt.wCompNo, c.wCName, sdt.wCurrCode 
	having
		SUM(wRolling)<>0
	ORDER BY
    	SUM(wRolling) DESC
        
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP table #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sLocalCommRtnList') IS NOT NULL
		DROP TABLE #sLocalCommRtnList
END
GO
