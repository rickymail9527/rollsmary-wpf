namespace SPTest.Models {
    public class GetCustomTestListModel {
        public long? RowID { get; set; }
        public string wListName { get; set; }
        public string wOperateName { get; set; }
        public string wSPName { get; set; }
        public string wNewSPName { get; set; }
        public char? RecordState { get; set; }
        public bool wIsSelected { get; set; }
    }
}
