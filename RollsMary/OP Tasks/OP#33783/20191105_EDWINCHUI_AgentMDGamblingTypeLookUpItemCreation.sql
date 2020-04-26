  INSERT INTO dbo.LookUpItem
(
    RecType,
    RecCode,
    SeqNo,
    Title,
    RecDesc,
    RecStatus,
    UpdBy,
    UpdDT,
    UserLineGrp,
    ParentCode,
    CanEdit,
    CanSelect
)
VALUES
( 'MD_GAMBLING_TYPE', 'POKER', 1, N'POKER', N'', 'A', 1000000000, GETDATE(), N'', '', 'Y', 'Y' ),
( 'EDITABLE_TYPE', 'MD_GAMBLING_TYPE', 3, N'博彩產品', N'', 'A', 1000000000, GETDATE(), N'', '', 'N', 'Y' )