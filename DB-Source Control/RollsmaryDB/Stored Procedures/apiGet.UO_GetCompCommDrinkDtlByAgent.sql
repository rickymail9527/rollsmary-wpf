SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetCompCommDrinkDtlByAgent]
(	
    --account_A20
	/*
	
		exec apiGet.UO_GetCompCommDrinkDtlByAgent 0, '201512', '1000010180','', 'A','',''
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
		wSeqNo int,
		wCompNo int,
		wCompCName nvarchar(30),
		wAgentCode nvarchar(20),
    	wAgentCodeIn varchar(14),
		wAgentCName nvarchar(50),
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
    	wAgentCode		NVARCHAR(20), 
        wAgentCName		NVARCHAR(50),
        wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(22, 4),
	)

	
    DECLARE @sCurrLst AS TABLE
	(	
		wCurrCode VARCHAR(3)
	)
	INSERT INTO @sCurrLst (wCurrCode) VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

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
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wRolling, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	), cteSorting AS (
	    SELECT 
            rtd.wAgentCodeIn,
			rtd.wCurrCode,
			SUM(rtd.wRolling) AS wRolling 
        FROM 
            cteAllRollTranDtl rtd  WITH (NOLOCK)
		INNER JOIN
			cteAllRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
        WHERE 
            wYear+wMonth = @pYearMth 
			AND ISNULL(rt.wShowType,'') in ('','BX','B','BG','E','BE')
			AND
				(@pCurrCode = '' OR rtd.wCurrCode = @pCurrCode)
			--AND
			--	rt.wAgentCodeIn -!= @sAgentCodeIn
        GROUP BY
            rtd.wAgentCodeIn, rtd.wCurrCode
    )
	INSERT INTO 
		#sRtnLst
    SELECT 
        r.wAgentCodeIn, '', '',
		rtd.wCurrCode,
        wAmount = ISNULL(rtd.wRolling, 0)
    FROM 
        #subAgentCodeInRolling r
    INNER JOIN
        cteSorting rtd ON rtd.wAgentCodeIn = r.wAgentCodeIn



	declare @sCurrCode varchar(3)
	declare @subAgentCodeIn varchar(14)
	DECLARE curAgent CURSOR LOCAL FOR
		SELECT  wAgentCodeIn   
		FROM #sRtnLst
		where wAmount<>0
		group by wAgentCodeIn			
	OPEN curAgent
	FETCH NEXT FROM curAgent INTO @subAgentCodeIn
	WHILE @@FETCH_STATUS = 0
	BEGIN	
			DECLARE cur1 CURSOR LOCAL FOR
				SELECT wCurrCode   
				FROM @sCurrLst 
				WHERE (wCurrCode =@pCurrCode or @pCurrCode ='')		
			OPEN cur1
			FETCH NEXT FROM cur1 INTO @sCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN	
				INSERT INTO #sLocalCommRtnList (wSeqNo,	wCompNo, wCompCName, wAgentCode, wAgentCodeIn, wAgentCName,	wLvlAgentCode,
												wLvlAgentCodeIn, wLvlAgentCName, wRolling, wComm, wDrinkShare, wDrinkNonShare, wType)
					--EXEC dbo.spqGetAgentCommDrinkDtl 0, @pYearMth, @pAgentCodeIn, '', '', '', @pLocationGrp, @sCurrCode
					EXEC spq.GetAgentCommDrinkDtl 0, @pYearMth, @subAgentCodeIn, @subAgentCodeIn, '', '', @pLocationGrp, @sCurrCode		
					update s  set s.wCurrCode=@sCurrCode,
									s.wDrinkShare=isnull(s.wDrinkShare,0), 
									s.wDrinkNonShare=isnull(s.wDrinkNonShare,0)
					from #sLocalCommRtnList s where isnull(wCurrCode,'') =''
				FETCH NEXT FROM cur1 INTO @sCurrCode
			END
			CLOSE cur1
			DEALLOCATE cur1	
		FETCH NEXT FROM curAgent INTO @subAgentCodeIn
	END
	CLOSE curAgent
	DEALLOCATE curAgent	
	SELECT
    	RowID = ROW_NUMBER() OVER (ORDER BY SUM(wRolling) DESC),
    	wAgentCodeIn,
		wAgentCName,
		wAgentCode,
		'TT_COMPANY' as wCompNo_TT,
		wCompNo,
		wCompCName, 
		'TT_CURRENCY' as wCurrCode_TT,
		wCurrCode,
		wRolling = CAST(SUM(wRolling) AS NUMERIC(18, 4)),
    	wComm = CAST(SUM(wComm) AS NUMERIC(18, 4)),
		wDrinkShare = CAST(SUM(wDrinkShare) AS NUMERIC(18, 4)),
		wDrinkNonShare = CAST(SUM(wDrinkNonShare) AS NUMERIC(18, 4))
	FROM
    	#sLocalCommRtnList
	WHERE
    	(@pCompNo = 0 OR wCompNo = @pCompNo)
	AND (
			@pSelectType = 'A'
    	OR
	    	(@pSelectType = 'P' AND wAgentCodeIn = @pAgentCodeIn)
    	OR
    		(@pSelectType = 'S' AND wAgentCodeIn != @pAgentCodeIn)
		)
	AND
		(wCurrCode =@pCurrCode or @pCurrCode ='')
	AND 
		(@pDnAgentCodeIn = '' OR wAgentCodeIn = @pDnAgentCodeIn)    GROUP BY
    	wAgentCodeIn, wAgentCName, wAgentCode, wCompNo, wCompCName, wCurrCode 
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
GRANT EXECUTE ON  [apiGet].[UO_GetCompCommDrinkDtlByAgent] TO [ITUserSU]
GO
