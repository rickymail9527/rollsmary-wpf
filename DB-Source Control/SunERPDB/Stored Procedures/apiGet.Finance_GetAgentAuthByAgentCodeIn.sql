SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[Finance_GetAgentAuthByAgentCodeIn] 
    @pAgentCodeIn NVARCHAR(100), 
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
	
	--EXEC [apiGet].[Finance_GetAgentAuthByAgentCodeIn] '30000000010020' , '2' , 'a'
	--EXEC [apiGet].[Finance_GetAgentAuthByAgentCodeIn] '30000000010022' , '2' , 'a'	

AS
    BEGIN
        SET NOCOUNT ON;

		DECLARE  @sRtnLst AS TABLE
		( 
			RowNum				VARCHAR(20),
			wType				varchar(50),
			wAgentCodeIn		VARCHAR(20),
			wAgentCode_Display  nvarchar(30),
			wAgentCode			nvarchar(20),
			wAgentCode_Old		nvarchar(20),
			wAgentCName			nvarchar(50),
			wAgentEName			nvarchar(40),
			wAgentCode_Src		NVARCHAR(14),
			wCompNo				int,
			wCageCodeIn			varchar(14),
			wAgentNickName		nvarchar(40),
			wUpLvlAgentCodeIn	VARCHAR(20)
		);

		--SELECT * FROM @sRtnLst RETURN

    
        DECLARE @sAgentCodeIn   VARCHAR(14) = @pAgentCodeIn,
				@sAgentType		NVARCHAR(10);

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        SET @sAgentCodeIn = NULLIF(@sAgentCodeIn, '');
		SET @sAgentType = (SELECT TOP 1 ma.wType FROM Rollsmary.dbo.mAgent ma  WHERE ma.wAgentCodeIn = @sAgentCodeIn)
		

        IF NULLIF(@pErrMsg, '') IS NULL AND @sAgentCodeIn IS NULL
            SET @pErrMsg = N'戶口不能為空';

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL AND NULLIF(@sAgentCodeIn, '') IS NOT NULL
        BEGIN
            ------------------------------------------------戶口---------------------------------------------------

			SELECT RowNum = ma.RowID,
					wType = ma.wType,
					wAgentCodeIn = ma.wAgentCodeIn,
					wAgentCode_Display = ma.wAgentCode_Display,
					wAgentCode = ma.wAgentCode,
					wAgentCode_Old = ma.wAgentCode_Old,
					wAgentCName = ma.wCName,
					wAgentEName = ma.wEName,
					wAgentCode_Src= ma.wAgentCode_Src,
					wCompNo = ma.wCompNo,
					wCageCodeIn = ma.wCageCodeIn,
					wAgentNickName =  ma.wNickName,
					wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
            INTO #vAgent
            FROM Rollsmary.dbo.mAgent ma
            WHERE ma.wAgentCodeIn = @sAgentCodeIn;

            ----------------------------------------------END 戶口-------------------------------------------------

			-----------------------------------------------授權人--------------------------------------------------

			SELECT RowNum = ma.RowID,
					wType = ma.wType,
					wAgentCodeIn = ma.wAgentCodeIn,
					wAgentCode_Display = ma.wAgentCode_Display,
					wAgentCode = ma.wAgentCode,
					wAgentCode_Old = ma.wAgentCode_Old,
					wAgentCName = ma.wCName,
					wAgentEName = ma.wEName,
					wAgentCode_Src= ma.wAgentCode_Src,
					wCompNo = ma.wCompNo,
					wCageCodeIn = ma.wCageCodeIn,
					wAgentNickName =  ma.wNickName,
					wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
			INTO #vAuth
			FROM Rollsmary.dbo.mAgent ma
			WHERE ma.wStatus = 'A' 
				AND ma.wType = 'AUTH'
				AND ma.wUpLvlAgentCodeIn = @sAgentCodeIn
				AND @sAgentType = 'AGENT'

			------------------------------------------------------------------------------------------------------

			SELECT RowNum = ma.RowID,
				    wType = ma.wType,
					wAgentCodeIn = ma.wAgentCodeIn,
					wAgentCode_Display = ma.wAgentCode_Display,
					wAgentCode = ma.wAgentCode,
					wAgentCode_Old = ma.wAgentCode_Old,
					wAgentCName = ma.wCName,
					wAgentEName = ma.wEName,
					wAgentCode_Src= ma.wAgentCode_Src,
					wCompNo = ma.wCompNo,
					wCageCodeIn = ma.wCageCodeIn,
					wAgentNickName =  ma.wNickName,
					wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
			INTO #vAuthAgent
			FROM RollsMary.dbo.mAgent ma
			WHERE wStatus IN ('A', 'I')
					AND ma.wAgentCodeIn = (SELECT TOP 1 ma.wUpLvlAgentCodeIn FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn)
					AND @sAgentType = 'AUTH'
				
            ---------------------------------------------END 授權人------------------------------------------------
			
			------------------------------

			INSERT INTO @sRtnLst
			SELECT * FROM #vAuth va
			UNION ALL
			SELECT * FROM #vAgent
			UNION ALL
			SELECT * FROM #vAuthAgent

			------------------------------

			SELECT * FROM  @sRtnLst

			------------------------------

        END

        IF OBJECT_ID('tempdb..#vAuthAgent') IS NOT NULL
            DROP TABLE #vAuth;

        IF OBJECT_ID('tempdb..#vAgent') IS NOT NULL
            DROP TABLE #vAgent;

        IF OBJECT_ID('tempdb..#vAuth') IS NOT NULL
            DROP TABLE #vAuth;
    END
GO
