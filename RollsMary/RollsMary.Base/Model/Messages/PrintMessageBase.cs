namespace RollsMary.Base.Model.Messages {

    public class PrintMessageBase {
        public long RowID { get; set; }
        public string wCompGroupID { get; set; }
        public int wCompNo { get; set; }
        public string wCageCodeIn { get; set; }
        public string wLineGrp { get; set; }
        public string wTableName { get; set; }
        public string wPrinterName { get; set; }
        public object wSource { get; set; }

        public PrintMessageBase() {
            RowID = -1;
            wCompGroupID = string.Empty;
            wCompNo = -1;
            wCageCodeIn = "";
            wLineGrp = string.Empty;
            wTableName = string.Empty;
            wPrinterName = string.Empty;
        }
    }
}