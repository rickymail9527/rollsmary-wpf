SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentTerminateList]
	/*
		版面:戶口-->封存戶口管理 ,OP#38450 [Cage] 封存戶口管理
		2020-06-04 Create SP
		exec [spq].[GetAgentTerminateList] '10000000012299',null,null,null,null,null,1,20
	*/
	@pAgentCodeIn	AS VARCHAR(14),
	@pCName			AS NVARCHAR(50),
    @pTel			AS NVARCHAR(150),
	@pIDNo				AS VARCHAR(50), 
	@pBeginBirthDate    AS DATETIME2(7),
	@pEndBirthDate		AS DATETIME2(7),
	@pPageNum		AS int = 1,
	@pPageSize		AS int = 20
AS
	SET NOCOUNT ON;

	/*
	DECLARE @Result TABLE 
	(
		wAgentCodeIn VARCHAR(14),  
		wAgentCode VARCHAR(20),		--戶口編號
		wCName NVARCHAR(50),		--中午名字
		wSex CHAR(1),				--性別
		wTel NVARCHAR(150),			--電話
		wIDNo VARCHAR(50),			--證件號碼
		wBirthDate DATE,			--出生日期
		wCreateDate DATETIME2(7),	--開戶日期
		wTerminateDate DATETIME2(7),--終止日期
		wAgentLevel INT				--層數
	) 
	Select * from @Result
	--*/

	SET @pTel = ISNULL(@pTel,'');
	SET @pCName = ISNULL(@pCName,'');   
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pIDNo = ISNULL(@pIDNo, '');
	----------------------------------------------------------------------------
	;WITH tSearchAgentLevel AS (
    	SELECT wAgentCodeIn, wAgentLevel, wShareLevel 
		FROM mAgentLevel (NOLOCK) 
		WHERE wIsShareGrp='Y' AND wExpireYearMth='' 
		GROUP BY wAgentCodeIn, wAgentLevel, wShareLevel
    ), tAgent AS (
		SELECT  
			ma.wAgentCodeIn, 
			ma.wAgentCode, 
			ma.wCName,  
			ma.wSex, 
			ma.wIDNo ,
			ma.wBirthDate,
			ma.wCreateDate,
			ma.wTerminateDate ,
			ma.wAgentLevel
		FROM mAgent AS ma 
		WHERE ma.wStatus = 'T'  AND 
			(@pAgentCodeIn = '' OR ma.wAgentCodeIn = @pAgentCodeIn) AND 
			(@pCName = '' OR ma.wCName LIKE '%' + @pCName + '%') AND
			(@pTel = '' OR ma.wTel LIKE '%' + @pTel + '%') AND
			(@pIDNo = '' OR ma.wIDNo LIKE '%' + @pIDNo + '%') AND 
			(  
				(@pBeginBirthDate IS NULL OR ma.wBirthDate >= @pBeginBirthDate ) AND 
				(@pEndBirthDate IS NULL OR ma.wBirthDate <= @pEndBirthDate)
			)  

	),  tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tAgent
	)
	SELECT tAgent.*, wRecordCount
		FROM tAgent,tCount		
		ORDER BY wAgentCode
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
RETURN 0
GO
