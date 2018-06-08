namespace RollsMary.Share.Models {
    public class OfflineTranDtlMappingModel {
        public long? RowID { get; set; }

        public long? wHeadTranDtlRID { get; set; }

        public long? wTailTranDtlRID { get; set; }

        public string wTableName { get; set; }

        public long? wOfflineRID { get; set; }

        public long? wOnlineRID { get; set; }

        public char? wIsDeleted { get; set; }

        public OfflineTranDtlMappingModel(string pTableName, long? pOfflineRID) {
            RowID = 0;
            wHeadTranDtlRID = 0;
            wTailTranDtlRID = 0;
            wTableName = pTableName;
            wOfflineRID = pOfflineRID;
            wOnlineRID = 0;
            wIsDeleted = 'Y';
        }
    }
}
