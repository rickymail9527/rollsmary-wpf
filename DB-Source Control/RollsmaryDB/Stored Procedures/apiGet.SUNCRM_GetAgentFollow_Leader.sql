SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentFollow_Leader]
(
	/*

	  查數易:CRM曲尺, 跟進人的部份要加入Leader的名稱/電話 -->更改1.跟進人是Leader也顯示到人員組別,  2.Leader組別不管是否是跟進人都顯示,

		EXEC  [apiGet].[SUNCRM_GetAgentFollow_Leader] '1000010233'
	*/
	
	@pAgentCodeIn AS		VARCHAR(14)
)
AS
BEGIN
    
		 ;WITH cteAllFollowDept AS
		 (
			SELECT
     		  maf.wAgentCodeIn,
			  maf.wTeamRid
			FROM dbo.mAgentFollow AS maf
			WHERE maf.wStatus = 'A'
     			AND maf.wYearMth = ''
				AND maf.wAgentCodeIn = @pAgentCodeIn
			GROUP BY maf.wAgentCodeIn,maf.wTeamRid
     		  
		 ),
		cteTeamMembers AS ( 
			SELECT ROW_NUMBER() OVER( PARTITION BY t.RowID ORDER BY tm.wCreateDt DESC)  AS wRowNum, t.RowID AS wTeamRID,t.wName AS wTeamName,
					tm.wUsrRID AS wUsrRID,tm.wRole
			FROM dbo.mTeam AS t 
				INNER JOIN cteAllFollowDept AS af ON t.RowID = af.wTeamRid
				INNER JOIN  dbo.eTeamMembers AS tm ON tm.wTeamRID = t.RowID 
				INNER JOIN dbo.mUsr AS mu ON tm.wUsrRID = mu.RowID AND mu.wStatus = 'ACTIVE'-- OP#18424	[查數易] 不能正常顯示組長(當有某個mUser停掉時)
			WHERE tm.wYearMth = '' AND tm.wRole = 'LEADER' AND tm.wStatus = 'A'
			GROUP BY t.RowID,t.wName ,tm.wUsrRID ,tm.wRole,tm.wCreateDt			
			)
		SELECT	tm.wTeamRID AS wTeamRid,tm.wTeamName AS wTeamName
				,mu.wDept AS wDeptRid,md.wCName AS wDeptName,md.wDeptCode_CRM,
				tm.wUsrRID,mu.wCName AS wUsrCName,mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel AS wPhone,
				'Y' AS wIsMDTranFollow ,'Y' wIsMainInCharge ,tm.wRole
		FROM cteTeamMembers AS tm 
			LEFT JOIN dbo.mUsr AS mu ON tm.wUsrRID = mu.RowID AND mu.wStatus = 'ACTIVE'
			LEFT JOIN dbo.mDepartment AS md ON mu.wDept = md.wCode AND md.wActive = 'A'
		WHERE tm.wRowNum = 1
		GROUP BY tm.wTeamRID,tm.wTeamName 
			,mu.wDept,md.wCName,md.wDeptCode_CRM,
			tm.wUsrRID,mu.wCName,mu.wPrivateTelCountryCode + '-' + mu.wPrivateTel ,
			tm.wRole
	 

	 	
END


GO
