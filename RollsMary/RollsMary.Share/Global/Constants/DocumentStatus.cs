namespace RollsMary.Share.Global.Constants {

    public enum DocumentStatus {
        ACTIVE = 'A',
        DELETED = 'D',
        TERM = 'T'
    }
    public class Doc {
        public static readonly DocumentStatus[] VALID_STATUS_LIST = new DocumentStatus[3] {
            DocumentStatus.ACTIVE, DocumentStatus.DELETED, DocumentStatus.TERM
        };

        public static readonly DocumentSizeType[] VALID_SIZE_TYPE_LIST = new DocumentSizeType[3] {
            DocumentSizeType.MEDIUM, DocumentSizeType.ORIGIN, DocumentSizeType.SMALL
        };
    }
}
