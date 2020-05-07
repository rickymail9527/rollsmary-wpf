namespace RollsMary.Data.RequestModels.Base {
    public class SetDocumentSUNERPModel {
        public System.Nullable<long> RowID { get; set; }

        public System.Nullable<int> CompNo { get; set; }

        public string CageCodeIn { get; set; }

        public string RefTable { get; set; }

        public System.Nullable<long> RefRID { get; set; }

        public System.Nullable<System.Guid> FileDataStreamID { get; set; }

        public System.Data.Linq.Binary FileData { get; set; }

        public string DocName { get; set; }

        public string DocExt { get; set; }

        public string DocType { get; set; }

        public string Category { get; set; }

        public string DocDesc { get; set; }

        public System.Nullable<char> RecStatus { get; set; }

        public System.Nullable<long> UpdBy { get; set; }

        public System.Nullable<System.DateTime> UpdDt { get; set; }

        public string SysRemark { get; set; }

        public string UUID { get; set; }

        public System.Nullable<char> SizeType { get; set; }
    }
}
