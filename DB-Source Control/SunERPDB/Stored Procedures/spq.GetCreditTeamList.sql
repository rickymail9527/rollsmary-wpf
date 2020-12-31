SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditTeamList]
	-- EXEC spq.GetCreditTeamList
AS
BEGIN
	
	SET NOCOUNT ON;
	/*
		Create @resultTab Table(
			TeamName nvarchar(100), 
			TeamRID BIGINT,
			MemberRID BIGINT,  -- 成員 numberpart
			UsrID varchar(15),
			CName nvarchar(30),   -- 成員 name
			DeskTel varchar(20), -- 枱頭電話
			CrtTimestamp DATETIME2(7), 
			CrtDate DATE, -- 建立日期
			UserRID BIGINT,
			IsLeader CHAR(1),
			GroupID varchar(20),
			UpdBy BIGINT,
			UpdByCName nvarchar(30) -- 最後修改人
		)
	*/
	
	;WITH cteMemberLst AS ( 
		SELECT 
			ctm.TeamRID,
			ctm.RowID AS MemberRID, 
			ctm.UserRID,
			ISNULL(u.wCName, '') AS CName, 
			ISNULL(u.wDeskTel, '') AS DeskTel,
			ctm.CrtTimestamp,
			ctm.IsLeader,
			ctm.UpdBy,
			ISNULL(v.wCName, '') AS UpdByCName
		FROM dbo.CreditTeamMember ctm 
		LEFT JOIN RollsMary.dbo.mUsr u 
			ON u.RowID = ctm.UserRID
		LEFT JOIN RollsMary.dbo.mUsr v 
			ON v.RowID = ctm.UpdBy
		WHERE 
			ctm.RecStatus = 'A'
	)
	 SELECT 
		ct.TeamName,
		ct.RowID AS TeamRID,
		ISNULL(ctm.MemberRID, 0 ) AS MemberRID, 
		ISNULL(ctm.UserRID, '') AS UsrID,
		ISNULL(ctm.CName, '') AS CName, 
		ISNULL(ctm.DeskTel, '') AS DeskTel,		
		ISNULL(ctm.CrtTimestamp, ct.CrtTimestamp) AS CrtTimestamp,
		ISNULL(CAST(ctm.CrtTimestamp AS DATE), CAST(ct.CrtTimestamp AS DATE)) AS CrtDate,
		ISNULL(ctm.UserRID, 0) AS UserRID,
		ISNULL(ctm.IsLeader, '') AS IsLeader,
		ct.GroupID,
		ISNULL(ctm.UpdBy, 0) AS UpdBy,
		ISNULL(ctm.UpdByCName, '') AS UpdByCName
	FROM dbo.CreditTeam ct
	LEFT JOIN cteMemberLst ctm 
		ON ctm.TeamRID = ct.RowID
	WHERE 
		ct.RecStatus = 'A'
	ORDER BY 
		ISNULL(ctm.CrtTimestamp, ct.CrtTimestamp) DESC


END



				
GO
