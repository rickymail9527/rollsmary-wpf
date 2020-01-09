SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec  [spq].[GetTeamMemberList_MDD] 0 ,''
CREATE PROCEDURE [spq].[GetTeamMemberList_MDD] ( 
	@pUsrRID BIGINT  ,
	@pYearMth VARCHAR(6) = ''
)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;

	/*
	Declare @sRtnTable TABLE
            (
              wTeamRID BigInt ,
              wName VARCHAR(50) ,
              wUsrRID BigInt ,
              wCName VARCHAR(50) ,
              wRole NVARCHAR(50)
             
            );
			select * from @sRtnTable
			return;
			--*/

	SET @pYearMth = ISNULL(@pYearMth,'')
	IF	@pYearMth >= FORMAT(dbo.fnUTC8Now(),'yyyyMM')
	BEGIN
		SET @pYearMth = ''
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1);

		SET @sTable = 'eTeamMembers';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchTeamMembers OUTPUT;	--varchar(1)

	;WITH cteTeamData AS (
		SELECT etm.RowID,etm.wTeamRID,etm.wUsrRID,etm.wCreateDt,etm.wStatus,etm.wYearMth,etm.wOrgRID,etm.wRole
		FROM dbo.eTeamMembers etm WHERE etm.wYearMth = @pYearMth AND etm.wStatus = 'A'
		UNION ALL
		SELECT vetm.RowID,vetm.wTeamRID,vetm.wUsrRID,vetm.wCreateDt,vetm.wStatus,vetm.wYearMth,vetm.wOrgRID,vetm.wRole
		FROM arch.vwTeamMembers vetm WHERE @sUseArchTeamMembers = 'Y' AND @pYearMth != '' AND vetm.wYearMth = @pYearMth AND vetm.wStatus = 'A'
	),cteTeam AS (
		SELECT etm.wTeamRID FROM cteTeamData etm WHERE etm.wUsrRID = @pUsrRID 
	),cteMembers AS (
		SELECT etm.RowID,etm.wTeamRID,etm.wUsrRID,etm.wCreateDt,etm.wStatus,etm.wYearMth,etm.wOrgRID,etm.wRole 
		FROM cteTeamData etm INNER JOIN cteTeam ct ON etm.wTeamRID = ct.wTeamRID
	)

	SELECT 
		etm.wTeamRID, 
		mt.wName, 
		etm.wUsrRID, 
		mu.wCName, 
		etm.wRole
	FROM cteMembers etm
	INNER JOIN dbo.mUsr mu
		ON mu.RowID = etm.wUsrRID
	INNER JOIN dbo.mTeam mt
		ON etm.wTeamRID = mt.RowId
	WHERE 
		etm.wStatus = 'A'
	ORDER BY etm.wRole

END
GO
