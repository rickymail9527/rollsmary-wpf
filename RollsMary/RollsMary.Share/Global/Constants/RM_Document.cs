namespace RollsMary.Share.Global.Constants {
    public static class RM_Document {
        public static readonly DocumentStatus[] STATUS_LIST = new DocumentStatus[3]
            {DocumentStatus.ACTIVE, DocumentStatus.DELETED, DocumentStatus.TERM};
        public static readonly DocumentSizeType[] SIZE_TYPE_LIST = new DocumentSizeType[3]
            {DocumentSizeType.MEDIUM, DocumentSizeType.ORIGIN, DocumentSizeType.SMALL};
    }
}
