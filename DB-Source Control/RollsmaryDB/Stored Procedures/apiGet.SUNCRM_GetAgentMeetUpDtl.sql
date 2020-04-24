SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- 1.15 GetAgentMeetUp

/* Terry Info @ 2017-05-31 AM
“MD_FLOOR” = [MD 駐場接觸]
“MD_REP” = [MD原跟進接觸]
呢個是 : Feature #7293 現場客戶接觸記錄系統

“COLD_CALL” = [電話推銷]
呢個是 : rollsmary 而家有的,  戶口 > 代理聯絡管理

“COMP” = [禮遇]
RollsCRM 的 : 送禮/特批
*/
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentMeetUpDtl]
	/*
		EXEC [apiGet].[SUNCRM_GetAgentMeetUp] '1000010180'
		EXEC [apiGet].[SUNCRM_GetAgentMeetUpDtl] '1000010180'
	*/
	@pAgentCodeIn VARCHAR(14)
AS
	BEGIN
		SET NOCOUNT ON;
	
		IF @@TRANCOUNT = 0
			SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	--Declare @tmpRtn TABLE  (
	--  RowID			BIGINT,
	--  wCategory		VARCHAR(50),
	--	wComment		NVARCHAR(MAX), 
	--	wCrtDt			DATETIME2,
	--	wCrtByName		NVARCHAR(100),
	--	wSubject		NVARCHAR(1000)	
	--)
	--Select * from @tmpRtn

	--return
	
	

		CREATE TABLE #tmpRtnMeetupDtl (
			 RowID BIGINT,
			 wCategory VARCHAR(50), -- “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], “COLD_CALL” = [電話推銷], “COMP” = [禮遇]
			 wComment NVARCHAR(MAX),
			 wCrtDt DATETIME2,
			 wCrtByName NVARCHAR(100),
			 wSubject NVARCHAR(1000)
			);

	-- “COMP” = [禮遇]
		

	-- “COLD_CALL” = [電話推銷]
		INSERT	INTO #tmpRtnMeetupDtl
				( RowID,
				  wCategory,
				  wComment,
				  wCrtDt,
				  wCrtByName,
				  wSubject )
		SELECT
			eac.RowID,
			'COLD_CALL' AS wType,
			eac.wRemark,
			eac.wCurDateTime,
			uCrt.wCName,
			ISNULL(md.wCName + ' - ' + meth.wTitle + ' - ' + cat.wTitle, '') AS wSubject
		FROM
			dbo.eAgentContact AS eac
			LEFT JOIN dbo.mUsr AS uCrt ON eac.wCrtBy = uCrt.RowID
			LEFT JOIN dbo.mDepartment AS md ON md.RowID = eac.wDeptRid
			LEFT JOIN dbo.mLookUp AS meth ON meth.wCode = eac.wContactMethod
											 AND meth.wType = 'AG_CON_METH'
			LEFT JOIN dbo.mLookUp AS cat ON cat.wCode = eac.wContactCategory
											AND cat.wType = 'AG_CON_CAT'
		WHERE eac.wAgentCodeIn = @pAgentCodeIn
		ORDER BY
			eac.wUpdDt;

	--  “MD_FLOOR” = [MD 駐場接觸], “MD_REP” = [MD原跟進接觸], 系統未做


		SELECT
			*
		FROM
			#tmpRtnMeetupDtl AS trmd;
	
		DROP TABLE #tmpRtnMeetupDtl;	
	END;
GO
